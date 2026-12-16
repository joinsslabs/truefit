// App-wide state: local persistence + real-time Cloud Firestore sync for orders, admin styles, and studio settings.
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';
import 'firestore_service.dart';
import 'models.dart';

enum AppTab { home, gallery, studio, book, saved, orders, profile, tailorDesk, sketchpad }

class AppState extends ChangeNotifier {
  late SharedPreferences _p;
  UserAccount? user;
  bool isAdmin = false;
  List<String> favorites = [];
  List<FitProfile> profiles = [];
  String activeProfileId = 'profile-primary';
  List<TailoringOrder> orders = [];
  List<Outfit> adminStyles = [];
  AtelierSettings atelierSettings = const AtelierSettings();
  List<String> adminEmails = const [primaryAdminEmail];
  bool notifications = true, measurementPrivacy = true, useInches = true;
  bool cloudWorkspaceSynced = false;

  DesignPreferences designPrefs = DesignPreferences();
  List<GalleryItem> generatedGallery = [];

  AppTab tab = AppTab.home;
  AppTab previousTab = AppTab.home;
  Outfit? preselected;
  PreselectedGalleryDesign? preselectedGallery;
  bool showWelcomeBanner = false;

  StreamSubscription<List<TailoringOrder>>? _ordersSub;
  StreamSubscription<List<Outfit>>? _stylesSub;
  StreamSubscription<AtelierSettings>? _settingsSub;
  StreamSubscription<List<String>>? _adminsSub;
  StreamSubscription<UserWorkspace?>? _workspaceSub;
  Timer? _workspaceSyncTimer;
  int _lastWorkspaceUpdatedMs = 0;
  bool _initialWorkspaceLoaded = false;

  String get unitLabel => useInches ? 'in' : 'cm';
  String fmt(double cm, {bool showUnit = true}) => formatMeasure(cm, useInches: useInches, showUnit: showUnit);
  String fmtHeight(double cm) => formatHeight(cm, useInches: useInches);

  String get timeGreeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Combined lookbook: Admin-uploaded live styles first, followed by built-in Luzige couture collection.
  List<Outfit> get allOutfits => [...adminStyles, ...outfits];

  Outfit findOutfitById(String id) => allOutfits.firstWhere((o) => o.id == id, orElse: () => allOutfits.first);

  /// Featured gallery items including any Admin-uploaded styles marked as featured.
  List<GalleryItem> get allFeaturedGallery => [
        for (final s in adminStyles.where((x) => x.featured))
          GalleryItem(
            id: 'style-${s.id}',
            prompt: '${s.name}: ${s.description.isNotEmpty ? s.description : s.fabric}',
            imageBytes: s.imageBytes,
            imageUrl: s.imageUrl,
            imageAsset: s.imageBytes == null && s.imageUrl == null ? s.image : null,
            timestamp: 'New by Luzige Admin · ${s.priceLabel}',
            likes: 12,
          ),
        ...featuredGalleryItems(),
      ];

  /// Short messages shown as a toast (the main shell listens and shows a SnackBar).
  final toasts = ValueNotifier<String?>(null);
  void notify(String msg) => toasts.value = msg;

  static const _k = (
    user: 'truefit_user_v1',
    favorites: 'truefit_favorites_v1',
    profiles: 'truefit_fit_profiles_v1',
    active: 'truefit_active_profile_v1',
    orders: 'truefit_orders_v2',
    settings: 'truefit_settings_v1',
    designPrefs: 'luzige_design_prefs_v1',
    gallery: 'luzige_gallery_v1',
  );

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    T? read<T>(String key, T Function(dynamic) f) {
      final s = _p.getString(key);
      if (s == null) return null;
      try {
        return f(jsonDecode(s));
      } catch (_) {
        return null;
      }
    }

    user = read(_k.user, (j) => UserAccount.fromJson(j));
    favorites = read(_k.favorites, (j) => [for (final x in j) '$x']) ?? [];
    profiles = read(_k.profiles, (j) => [for (final x in j) FitProfile.fromJson(x)]) ?? [];
    if (profiles.isEmpty) {
      profiles = [
        FitProfile(id: 'profile-primary', label: 'My Prom & Gala Profile', heightCm: 170, updatedAt: 'US Standard'),
      ];
    }
    activeProfileId = read(_k.active, (j) => '$j') ?? profiles.first.id;
    orders = read(_k.orders, (j) => [for (final x in j) TailoringOrder.fromJson(x)]) ?? [];
    final s = read(_k.settings, (j) => j as Map);
    if (s != null) {
      notifications = s['notifications'] ?? true;
      measurementPrivacy = s['measurementPrivacy'] ?? true;
      useInches = s['useInches'] ?? true;
    }
    designPrefs = read(_k.designPrefs, (j) => DesignPreferences.fromJson(j as Map)) ?? DesignPreferences();
    generatedGallery = (read(_k.gallery, (j) => [for (final x in j) GalleryItem.fromJson(x as Map)]) ?? [])
        .where((g) => !(g.imageUrl ?? '').contains('pollinations.ai'))
        .toList();
  }

  /// Start real-time Firestore listeners for public catalog/settings + user/admin orders + personal workspace.
  Future<void> startCloudSync() async {
    _stylesSub?.cancel();
    _settingsSub?.cancel();
    try {
      _stylesSub = FirestoreService.watchStyles().listen(
        (list) {
          adminStyles = list;
          notifyListeners();
        },
        onError: (_) {},
      );
      _settingsSub = FirestoreService.watchSettings().listen(
        (cfg) {
          atelierSettings = cfg;
          notifyListeners();
        },
        onError: (_) {},
      );
    } catch (_) {}
    await _syncUserStreams();
  }

  Future<void> _syncUserStreams() async {
    _ordersSub?.cancel();
    _adminsSub?.cancel();
    _workspaceSub?.cancel();
    _workspaceSyncTimer?.cancel();
    _initialWorkspaceLoaded = false;
    _lastWorkspaceUpdatedMs = 0;
    cloudWorkspaceSynced = false;

    isAdmin = await FirestoreService.checkIsAdmin(user);
    final uid = FirestoreService.currentUid;
    if (user == null || user!.isGuest || uid == null) {
      notifyListeners();
      return;
    }
    try {
      _ordersSub = FirestoreService.watchOrders(uid: uid, isAdmin: isAdmin).listen(
        (cloudOrders) {
          orders = cloudOrders;
          _save();
          notifyListeners();
        },
        onError: (_) {},
      );
      _workspaceSub = FirestoreService.watchUserWorkspace(uid).listen(
        (cloud) => _onCloudWorkspace(uid, cloud),
        onError: (_) {},
      );
      if (isAdmin) {
        _adminsSub = FirestoreService.watchAdmins().listen(
          (list) {
            adminEmails = list;
            notifyListeners();
          },
          onError: (_) {},
        );
      }
    } catch (_) {}
    notifyListeners();
  }

  void _onCloudWorkspace(String uid, UserWorkspace? cloud) {
    if (!_initialWorkspaceLoaded) {
      _initialWorkspaceLoaded = true;
      if (cloud == null) {
        // First time this user signs in: upload their local workspace to the cloud immediately.
        _pushWorkspaceNow();
        return;
      }
      // Cloud workspace exists: apply it, and merge any local pre-signin favorites or extra profiles so nothing is lost.
      var mergedBack = false;
      final mergedFavs = <String>{...cloud.favorites, ...favorites}.toList();
      if (mergedFavs.length != cloud.favorites.length) mergedBack = true;

      final cloudProfiles = cloud.profiles.isNotEmpty ? List<FitProfile>.from(cloud.profiles) : List<FitProfile>.from(profiles);
      for (final lp in profiles) {
        final isCustomLocal = lp.id != 'profile-primary' && cloudProfiles.every((cp) => cp.id != lp.id);
        if (isCustomLocal) {
          cloudProfiles.add(lp);
          mergedBack = true;
        }
      }

      // Preserve local sketchpad if cloud sketchpad is empty and local has drawings/notes
      final mergedPrefs = (!cloud.designPrefs.hasAny && designPrefs.hasAny) ? designPrefs : cloud.designPrefs;
      if (!cloud.designPrefs.hasAny && designPrefs.hasAny) mergedBack = true;

      // Merge AI gallery renders by ID (ignoring any legacy Pollinations URLs, preserving in-memory imageBytes)
      final localById = {for (final x in generatedGallery) x.id: x};
      final seenGal = <String>{};
      final mergedGal = <GalleryItem>[];
      for (final item in [...cloud.generatedGallery, ...generatedGallery]) {
        if ((item.imageUrl ?? '').contains('pollinations.ai')) continue;
        if (!seenGal.add(item.id)) continue;
        final local = localById[item.id];
        if (item.imageBytes == null && local?.imageBytes != null) {
          mergedGal.add(GalleryItem(
            id: item.id,
            prompt: item.prompt,
            timestamp: item.timestamp,
            imageAsset: item.imageAsset,
            imageUrl: item.imageUrl,
            imageBytes: local!.imageBytes,
            likes: item.likes,
            saved: item.saved,
          ));
        } else {
          mergedGal.add(item);
        }
      }
      if (mergedGal.length > 24) mergedGal.removeRange(24, mergedGal.length);
      if (mergedGal.length != cloud.generatedGallery.length) mergedBack = true;

      favorites = mergedFavs;
      profiles = cloudProfiles;
      activeProfileId = profiles.any((p) => p.id == cloud.activeProfileId) ? cloud.activeProfileId : profiles.first.id;
      designPrefs = mergedPrefs;
      generatedGallery = mergedGal;
      useInches = cloud.useInches;
      notifications = cloud.notifications;
      measurementPrivacy = cloud.measurementPrivacy;
      _lastWorkspaceUpdatedMs = cloud.updatedAtMs;
      cloudWorkspaceSynced = true;
      _save();
      notifyListeners();
      if (mergedBack) _pushWorkspaceNow();
      return;
    }

    // Subsequent real-time updates from another device
    if (cloud == null || cloud.updatedAtMs <= _lastWorkspaceUpdatedMs) return;
    _lastWorkspaceUpdatedMs = cloud.updatedAtMs;
    favorites = List<String>.from(cloud.favorites);
    if (cloud.profiles.isNotEmpty) profiles = List<FitProfile>.from(cloud.profiles);
    activeProfileId = profiles.any((p) => p.id == cloud.activeProfileId) ? cloud.activeProfileId : profiles.first.id;
    designPrefs = cloud.designPrefs;
    final prevGalById = {for (final x in generatedGallery) x.id: x};
    generatedGallery = [
      for (final item in cloud.generatedGallery)
        if (!(item.imageUrl ?? '').contains('pollinations.ai'))
          (item.imageBytes == null && prevGalById[item.id]?.imageBytes != null)
              ? GalleryItem(
                  id: item.id,
                  prompt: item.prompt,
                  timestamp: item.timestamp,
                  imageAsset: item.imageAsset,
                  imageUrl: item.imageUrl,
                  imageBytes: prevGalById[item.id]!.imageBytes,
                  likes: item.likes,
                  saved: item.saved,
                )
              : item,
    ];
    useInches = cloud.useInches;
    notifications = cloud.notifications;
    measurementPrivacy = cloud.measurementPrivacy;
    cloudWorkspaceSynced = true;
    _save();
    notifyListeners();
  }

  void _scheduleWorkspaceSync() {
    final uid = FirestoreService.currentUid;
    if (user == null || user!.isGuest || uid == null || !_initialWorkspaceLoaded) return;
    _workspaceSyncTimer?.cancel();
    _workspaceSyncTimer = Timer(const Duration(milliseconds: 450), _pushWorkspaceNow);
  }

  Future<void> _pushWorkspaceNow() async {
    final uid = FirestoreService.currentUid;
    final u = user;
    if (u == null || u.isGuest || uid == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    _lastWorkspaceUpdatedMs = now > _lastWorkspaceUpdatedMs ? now : _lastWorkspaceUpdatedMs + 1;
    final ws = UserWorkspace(
      uid: uid,
      displayName: u.name,
      email: u.email,
      useInches: useInches,
      notifications: notifications,
      measurementPrivacy: measurementPrivacy,
      favorites: favorites,
      activeProfileId: activeProfileId,
      profiles: profiles,
      designPrefs: designPrefs,
      generatedGallery: generatedGallery,
      updatedAtMs: _lastWorkspaceUpdatedMs,
    );
    try {
      await FirestoreService.saveUserWorkspace(ws);
      if (!cloudWorkspaceSynced) {
        cloudWorkspaceSynced = true;
        notifyListeners();
      }
    } catch (_) {}
  }

  void _save() {
    final u = user;
    u == null ? _p.remove(_k.user) : _p.setString(_k.user, jsonEncode(u.toJson()));
    _p.setString(_k.favorites, jsonEncode(favorites));
    _p.setString(_k.profiles, jsonEncode([for (final x in profiles) x.toJson()]));
    _p.setString(_k.active, jsonEncode(activeProfileId));
    _p.setString(_k.orders, jsonEncode([for (final x in orders) x.toJson()]));
    _p.setString(_k.settings, jsonEncode({
      'notifications': notifications,
      'measurementPrivacy': measurementPrivacy,
      'useInches': useInches,
    }));
    _p.setString(_k.designPrefs, jsonEncode(designPrefs.toJson()));
    try {
      _p.setString(
        _k.gallery,
        jsonEncode([
          for (var i = 0; i < generatedGallery.length; i++) generatedGallery[i].toJson(includeBytes: i < 4),
        ]),
      );
    } catch (_) {
      // Fallback if browser localStorage quota is tight: save metadata without large base64 payloads
      _p.setString(_k.gallery, jsonEncode([for (final x in generatedGallery) x.toJson(includeBytes: false)]));
    }
  }

  void changed({bool syncCloud = true}) {
    _save();
    notifyListeners();
    if (syncCloud) _scheduleWorkspaceSync();
  }

  void setUseInches(bool v) {
    if (useInches == v) return;
    useInches = v;
    changed();
    notify(v ? 'Switched measurements to Inches (in).' : 'Switched measurements to Centimeters (cm).');
  }

  FitProfile get activeProfile => profiles.firstWhere((p) => p.id == activeProfileId, orElse: () => profiles.first);

  void go(AppTab t) {
    if (t == AppTab.tailorDesk && !isAdmin) {
      notify('Admin Studio is restricted to Luzige Couture administrators.');
      return;
    }
    if (t != tab) previousTab = tab;
    tab = t;
    notifyListeners();
  }

  void openSketchpad() {
    previousTab = tab == AppTab.sketchpad ? AppTab.home : tab;
    tab = AppTab.sketchpad;
    notifyListeners();
  }

  void signIn(UserAccount u) {
    user = u;
    tab = AppTab.home;
    showWelcomeBanner = !u.isGuest;
    if (!u.isGuest &&
        profiles.isNotEmpty &&
        (profiles.first.label == 'My Prom & Gala Profile' || profiles.first.label == 'My Fit Profile')) {
      profiles.first.label = "${u.firstName}'s Fit Profile";
    }
    changed(syncCloud: false);
    _syncUserStreams();
  }

  void dismissWelcomeBanner() {
    if (!showWelcomeBanner) return;
    showWelcomeBanner = false;
    notifyListeners();
  }

  void signOut() {
    if (_workspaceSyncTimer?.isActive == true) {
      _workspaceSyncTimer?.cancel();
      _pushWorkspaceNow();
    }
    user = null;
    isAdmin = false;
    cloudWorkspaceSynced = false;
    showWelcomeBanner = false;
    _ordersSub?.cancel();
    _adminsSub?.cancel();
    _workspaceSub?.cancel();
    _workspaceSyncTimer?.cancel();
    _initialWorkspaceLoaded = false;
    orders = [];
    AuthService.signOut();
    changed(syncCloud: false);
    notify('Signed out.');
  }

  /// Permanently deletes the signed-in user's cloud workspace and Firebase Auth account (Play Store policy).
  Future<void> deleteAccount() async {
    final uid = FirestoreService.currentUid;
    _workspaceSyncTimer?.cancel();
    if (uid != null && user != null && !user!.isGuest) {
      try {
        await FirestoreService.deleteUserWorkspace(uid);
      } catch (_) {}
    }
    await AuthService.deleteAccount();
    user = null;
    isAdmin = false;
    cloudWorkspaceSynced = false;
    showWelcomeBanner = false;
    _ordersSub?.cancel();
    _adminsSub?.cancel();
    _workspaceSub?.cancel();
    _initialWorkspaceLoaded = false;
    orders = [];
    favorites = [];
    generatedGallery = [];
    designPrefs = DesignPreferences();
    profiles = [
      FitProfile(id: 'profile-primary', label: 'My Prom & Gala Profile', heightCm: 170, updatedAt: 'US Standard'),
    ];
    activeProfileId = profiles.first.id;
    changed(syncCloud: false);
    notify('Your Luzige Fit account and personal data have been permanently deleted.');
  }

  void toggleFavorite(String id) {
    final had = favorites.remove(id);
    if (!had) favorites.add(id);
    notify(had ? 'Removed from Saved Looks.' : 'Added to Saved Looks.');
    changed();
  }

  void selectProfile(String id) {
    activeProfileId = id;
    changed();
  }

  void createProfile(String label) {
    final p = FitProfile(id: 'profile-${DateTime.now().millisecondsSinceEpoch}', label: label);
    profiles.add(p);
    activeProfileId = p.id;
    notify('Created profile "$label".');
    changed();
  }

  void deleteActiveProfile() {
    if (profiles.length <= 1) return;
    profiles.removeWhere((p) => p.id == activeProfileId);
    activeProfileId = profiles.first.id;
    notify('Fit profile removed.');
    changed();
  }

  void saveProfile() {
    changed(syncCloud: false);
    _workspaceSyncTimer?.cancel();
    _pushWorkspaceNow();
    notify(user?.isGuest == false ? '"${activeProfile.label}" saved & synced to cloud.' : '"${activeProfile.label}" saved.');
  }

  List<GalleryItem> get savedAiDesigns => generatedGallery.where((g) => g.saved).toList();
  int get totalSavedCount => favorites.length + savedAiDesigns.length;

  void addGalleryItem(GalleryItem item) {
    generatedGallery.insert(0, item);
    if (generatedGallery.length > 24) generatedGallery = generatedGallery.sublist(0, 24);
    changed();
  }

  void removeGalleryItem(String id) {
    final before = generatedGallery.length;
    generatedGallery.removeWhere((x) => x.id == id);
    if (generatedGallery.length == before) return;
    changed();
    notify('Generated design discarded.');
  }

  void toggleGalleryLike(GalleryItem item) {
    item.saved = !item.saved;
    item.likes += item.saved ? 1 : -1;
    changed();
    notify(item.saved ? 'Saved to your Profile (Saved Looks)!' : 'Removed from Saved Looks.');
  }

  void saveAiDesignToProfile(GalleryItem item) {
    final existing = generatedGallery.where((x) => x.id == item.id).firstOrNull;
    if (existing != null) {
      if (!existing.saved) {
        existing.saved = true;
        existing.likes += 1;
      }
    } else {
      item.saved = true;
      generatedGallery.insert(0, item);
      if (generatedGallery.length > 24) generatedGallery = generatedGallery.sublist(0, 24);
    }
    changed();
    notify('Saved to your Profile (Saved Looks)!');
  }

  void bookOutfit(Outfit o) {
    preselected = o;
    preselectedGallery = null;
    go(AppTab.book);
  }

  void orderGalleryDesign(GalleryItem item) {
    preselected = null;
    preselectedGallery = PreselectedGalleryDesign(
      prompt: item.prompt,
      imageAsset: item.imageAsset,
      imageUrl: item.imageUrl,
      imageBytes: item.imageBytes,
    );
    go(AppTab.book);
    notify('Design loaded into Custom Order. Choose fabric & date below.');
  }

  void clearPreselectedGallery() {
    preselectedGallery = null;
    notifyListeners();
  }

  void saveDesignPrefs() {
    changed(syncCloud: false);
    _workspaceSyncTimer?.cancel();
    _pushWorkspaceNow();
  }

  Future<void> placeOrder({
    required String outfitName,
    required OrderImage image,
    required String priceLabel,
    required bool isCustom,
    StyleAnalysis? style,
    required String fabricChoice,
    required String fabricNote,
    String? eventDate,
    required bool isRush,
    required String slot,
    required FitProfile profile,
  }) async {
    final guidance = [
      if (profile.analysis?.easeRecommendation.isNotEmpty ?? false) 'Ease: ${profile.analysis!.easeRecommendation}',
      if (profile.analysis?.details.postureNote.isNotEmpty ?? false) 'Posture: ${profile.analysis!.details.postureNote}',
      if (style != null) 'Yardage: ${style.estimatedYards} (${style.suggestedFabric})',
    ].join(' · ');

    final summary = designPrefs.buildSummary();
    // Cap moodboard photos attached to cloud doc so total doc stays comfortably under 1MB
    final attachedMoodboard = [
      for (final m in designPrefs.moodboard.take(3)) MoodboardPhoto(id: m.id, bytes: m.bytes, caption: m.caption),
    ];

    final uid = FirestoreService.currentUid ?? '';
    final o = TailoringOrder(
      id: 'LZ-${1000 + Random().nextInt(9000)}',
      customerUid: uid,
      customerName: user?.name ?? 'Luzige Client',
      customerEmail: user?.email ?? '',
      outfitName: outfitName,
      image: image,
      isCustomInspiration: isCustom,
      styleAnalysis: style,
      atelierName: houseAtelier.name,
      atelierLocation: houseAtelier.location,
      priceLabel: priceLabel,
      stage: orderStages.first,
      paymentStatus: paymentOptions.first,
      createdAt: shortDate(DateTime.now(), year: true),
      eventDate: eventDate,
      isRushOrder: isRush,
      appointmentSlot: slot,
      fabricChoice: fabricChoice,
      fabricNote: fabricNote,
      fitProfileLabel: profile.label,
      measurements: Map.of(profile.measurements),
      tailorGuidance: guidance.isEmpty ? null : guidance,
      designSummary: summary.isEmpty ? null : summary,
      moodboard: attachedMoodboard,
    );

    if (orders.every((x) => x.id != o.id)) {
      orders.insert(0, o);
    }
    preselected = null;
    preselectedGallery = null;
    tab = AppTab.orders;
    changed();

    if (uid.isNotEmpty && user != null && !user!.isGuest) {
      try {
        await FirestoreService.createOrder(o);
        notify('Order ${o.id} sent live to ${houseAtelier.name}!');
      } catch (e) {
        notify('Order ${o.id} saved locally (cloud sync retry needed: $e).');
      }
    } else {
      notify('Order ${o.id} saved on this device. Sign in with Google/Email to send orders live to the studio.');
    }
  }

  Future<void> setStage(TailoringOrder o, String s) async {
    o.stage = s;
    changed();
    if (isAdmin && o.customerUid.isNotEmpty) {
      try {
        await FirestoreService.updateOrderAsAdmin(o);
      } catch (_) {}
    }
    notify('Order ${o.id} moved to "$s".');
  }

  Future<void> setPayment(TailoringOrder o, String s) async {
    o.paymentStatus = s;
    changed();
    if (isAdmin && o.customerUid.isNotEmpty) {
      try {
        await FirestoreService.updateOrderAsAdmin(o);
      } catch (_) {}
    }
    notify('Payment status updated to "$s".');
  }

  Future<void> deleteOrder(TailoringOrder o) async {
    if (!isAdmin) return;
    orders.removeWhere((x) => x.id == o.id);
    changed();
    try {
      await FirestoreService.deleteOrder(o.id);
      notify('Order ${o.id} deleted.');
    } catch (e) {
      notify('Could not delete order from cloud: $e');
    }
  }

  Future<void> postMessage(TailoringOrder o, String sender, String text, [Uint8List? image]) async {
    final t = TimeOfDay.now();
    final ts = '${t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod}:${t.minute.toString().padLeft(2, '0')} ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
    o.messages.add(OrderMessage('msg-${DateTime.now().millisecondsSinceEpoch}', sender, text, ts, image));
    changed();
    if (o.customerUid.isNotEmpty) {
      try {
        if (isAdmin && sender == 'Tailor') {
          await FirestoreService.updateOrderAsAdmin(o);
        } else {
          await FirestoreService.appendCustomerMessage(o);
        }
      } catch (_) {}
    }
    notify(sender == 'Tailor' ? 'Fitting update sent to ${o.customerName}.' : 'Message sent to the studio.');
  }

  // ---- Admin Style & Studio Management ----

  Future<void> uploadAdminStyle(Outfit style) async {
    if (!isAdmin) return;
    await FirestoreService.saveStyle(style, createdBy: user?.email ?? primaryAdminEmail);
    notify('Style "${style.name}" published live for all customers!');
  }

  Future<void> removeAdminStyle(Outfit style) async {
    if (!isAdmin) return;
    await FirestoreService.deleteStyle(style.id);
    notify('Style "${style.name}" removed.');
  }

  Future<void> updateAtelierSettings(AtelierSettings next) async {
    if (!isAdmin) return;
    await FirestoreService.saveSettings(next);
    atelierSettings = next;
    notifyListeners();
    notify('Studio settings published live!');
  }

  Future<void> addAdminEmail(String email) async {
    if (!isAdmin) return;
    await FirestoreService.addAdmin(email, addedBy: user?.email ?? primaryAdminEmail);
    notify('Admin access granted to ${email.trim().toLowerCase()}.');
  }

  Future<void> removeAdminEmail(String email) async {
    if (!isAdmin) return;
    await FirestoreService.removeAdmin(email);
    notify('Removed admin access for $email.');
  }

  void setSettings({bool? notif, bool? privacy}) {
    notifications = notif ?? notifications;
    measurementPrivacy = privacy ?? measurementPrivacy;
    notify('Preferences updated.');
    changed();
  }

  @override
  void dispose() {
    _ordersSub?.cancel();
    _stylesSub?.cancel();
    _settingsSub?.cancel();
    _adminsSub?.cancel();
    _workspaceSub?.cancel();
    _workspaceSyncTimer?.cancel();
    super.dispose();
  }
}

String shortDate(DateTime d, {bool year = false}) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${m[d.month - 1]} ${d.day}${year ? ', ${d.year}' : ''}';
}

/// Lets any screen reach the app state.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

// Luzige Fit data types, US Prom & Gala couture catalog, AI Studio Gallery, and Sketchpad models.
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Offset;

enum OutfitCategory { prom, evening, bridal, pageant, cocktail }

const categoryLabel = {
  OutfitCategory.prom: 'Prom',
  OutfitCategory.evening: 'Evening',
  OutfitCategory.bridal: 'Bridal',
  OutfitCategory.pageant: 'Pageant',
  OutfitCategory.cocktail: 'Cocktail',
};

const primaryAdminEmail = 'rdgabmomoh@gmail.com';

class Outfit {
  final String id, name, priceLabel, image, fabric, leadTime, description;
  final OutfitCategory category;
  final int priceNaira, minDays, tint, createdAtMs;
  final double aspect; // width / height
  final Uint8List? imageBytes;
  final String? imageUrl;
  final bool isAdminStyle, featured;

  const Outfit({
    required this.id,
    required this.name,
    required this.category,
    required this.priceNaira,
    required this.priceLabel,
    required this.image,
    required this.tint,
    required this.aspect,
    required this.fabric,
    required this.leadTime,
    required this.minDays,
    required this.description,
    this.imageBytes,
    this.imageUrl,
    this.isAdminStyle = false,
    this.featured = false,
    this.createdAtMs = 0,
  });

  factory Outfit.fromFirestore(Map<String, dynamic> j) {
    final catName = '${j['category'] ?? 'prom'}'.toLowerCase();
    final cat = OutfitCategory.values.firstWhere((c) => c.name == catName, orElse: () => OutfitCategory.prom);
    final b64 = j['imageBase64'] as String?;
    return Outfit(
      id: '${j['id'] ?? ''}',
      name: '${j['name'] ?? 'Couture Style'}',
      category: cat,
      priceNaira: (j['priceNaira'] as num?)?.toInt() ?? 500,
      priceLabel: '${j['priceLabel'] ?? 'From \$500'}',
      image: heroImage,
      tint: 0xFFFBF7EE,
      aspect: 3 / 4,
      fabric: '${j['fabric'] ?? 'Bespoke Couture Fabric'}',
      leadTime: '${j['leadTime'] ?? '3–4 weeks'}',
      minDays: (j['minDays'] as num?)?.toInt() ?? 21,
      description: '${j['description'] ?? ''}',
      imageBytes: (b64 != null && b64.isNotEmpty) ? base64Decode(b64) : null,
      imageUrl: j['imageUrl'] as String?,
      isAdminStyle: true,
      featured: j['featured'] == true,
      createdAtMs: (j['createdAtMs'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toFirestore({required String createdBy}) => {
        'id': id,
        'name': name,
        'category': category.name,
        'priceNaira': priceNaira,
        'priceLabel': priceLabel,
        'imageBase64': imageBytes == null ? null : base64Encode(imageBytes!),
        'imageUrl': imageUrl,
        'fabric': fabric,
        'leadTime': leadTime,
        'minDays': minDays,
        'description': description,
        'featured': featured,
        'createdAtMs': createdAtMs,
        'createdBy': createdBy,
      };
}

class AtelierSettings {
  final String announcement;
  final String turnaround;
  final bool rushAvailable;
  final int updatedAtMs;
  final String updatedBy;

  const AtelierSettings({
    this.announcement = '',
    this.turnaround = '3–4 weeks (Rush 14 days available)',
    this.rushAvailable = true,
    this.updatedAtMs = 0,
    this.updatedBy = '',
  });

  factory AtelierSettings.fromFirestore(Map<String, dynamic> j) => AtelierSettings(
        announcement: '${j['announcement'] ?? ''}',
        turnaround: '${j['turnaround'] ?? '3–4 weeks (Rush 14 days available)'}',
        rushAvailable: j['rushAvailable'] != false,
        updatedAtMs: (j['updatedAtMs'] as num?)?.toInt() ?? 0,
        updatedBy: '${j['updatedBy'] ?? ''}',
      );

  Map<String, dynamic> toFirestore() => {
        'announcement': announcement,
        'turnaround': turnaround,
        'rushAvailable': rushAvailable,
        'updatedAtMs': updatedAtMs,
        'updatedBy': updatedBy,
      };
}

class Atelier {
  final String id, name, location, specialty, turnaround, bio, startingPrice;
  final double rating;
  final int completedCount, tint;
  const Atelier({
    required this.id,
    required this.name,
    required this.location,
    required this.specialty,
    required this.rating,
    required this.completedCount,
    required this.turnaround,
    required this.tint,
    required this.bio,
    required this.startingPrice,
  });
}

const measurementKeys = ['Chest', 'Waist', 'Hip', 'Shoulder', 'Sleeve', 'Inseam'];
typedef Measurements = Map<String, double>;

class Bound {
  final double min, max;
  final String helper;
  const Bound(this.min, this.max, this.helper);
}

const measurementBounds = {
  'Chest': Bound(70, 140, 'Fullest part of chest / bust'),
  'Waist': Bound(55, 130, 'Natural waistline above navel'),
  'Hip': Bound(75, 145, 'Widest point across seat'),
  'Shoulder': Bound(34, 60, 'Acromion bone to bone'),
  'Sleeve': Bound(48, 75, 'Shoulder seam to wrist bone'),
  'Inseam': Bound(62, 96, 'Inner thigh to ankle'),
};

Measurements defaultMeasurements() => {'Chest': 91, 'Waist': 71, 'Hip': 97, 'Shoulder': 40, 'Sleeve': 58, 'Inseam': 79};

Measurements _measures(dynamic j) => {for (final k in measurementKeys) k: ((j?[k] ?? defaultMeasurements()[k]) as num).toDouble()};

// ---- Imperial (in) / Metric (cm) Unit Helpers ----

double cmToInches(double cm) => cm / 2.54;
double inchesToCm(double inches) => inches * 2.54;

String formatMeasure(double cm, {required bool useInches, bool showUnit = true}) {
  final val = useInches ? cm / 2.54 : cm;
  final numStr = val.toStringAsFixed(1);
  if (!showUnit) return numStr;
  return '$numStr ${useInches ? 'in' : 'cm'}';
}

(int feet, int inches) cmToFeetInches(double cm) {
  final totalIn = (cm / 2.54).round();
  return (totalIn ~/ 12, totalIn % 12);
}

double feetInchesToCm(int feet, int inches) => ((feet * 12) + inches) * 2.54;

String formatHeight(double cm, {required bool useInches}) {
  if (!useInches) return '${cm.round()} cm';
  final (ft, inch) = cmToFeetInches(cm);
  return "$ft' $inch\"";
}

class ExtractedDetails {
  final String bodyBuild, shoulderProfile, torsoProportion, postureNote, recommendedBaseSize, lightingAndFraming;
  ExtractedDetails(this.bodyBuild, this.shoulderProfile, this.torsoProportion, this.postureNote, this.recommendedBaseSize, this.lightingAndFraming);
  factory ExtractedDetails.fromJson(Map j) => ExtractedDetails(
        '${j['bodyBuild'] ?? ''}',
        '${j['shoulderProfile'] ?? ''}',
        '${j['torsoProportion'] ?? ''}',
        '${j['postureNote'] ?? ''}',
        '${j['recommendedBaseSize'] ?? ''}',
        '${j['lightingAndFraming'] ?? ''}',
      );
  Map<String, dynamic> toJson() => {
        'bodyBuild': bodyBuild,
        'shoulderProfile': shoulderProfile,
        'torsoProportion': torsoProportion,
        'postureNote': postureNote,
        'recommendedBaseSize': recommendedBaseSize,
        'lightingAndFraming': lightingAndFraming,
      };
}

class FitAnalysis {
  final Measurements measurements;
  final ExtractedDetails details;
  final String silhouetteNote, easeRecommendation;
  final List<String> tailorNotes;
  FitAnalysis(this.measurements, this.details, this.silhouetteNote, this.easeRecommendation, this.tailorNotes);
  factory FitAnalysis.fromJson(Map j) => FitAnalysis(
        _measures(j['measurements']),
        ExtractedDetails.fromJson(j['extractedDetails'] ?? {}),
        '${j['silhouetteNote'] ?? ''}',
        '${j['easeRecommendation'] ?? ''}',
        [for (final n in (j['tailorNotes'] as List? ?? [])) '$n'],
      );
  Map<String, dynamic> toJson() => {
        'measurements': measurements,
        'extractedDetails': details.toJson(),
        'silhouetteNote': silhouetteNote,
        'easeRecommendation': easeRecommendation,
        'tailorNotes': tailorNotes,
      };
}

class FitProfile {
  final String id;
  String label, fitPreference, updatedAt;
  double heightCm;
  Measurements measurements;
  FitAnalysis? analysis;
  FitProfile({
    required this.id,
    required this.label,
    this.heightCm = 170,
    this.fitPreference = 'Tailored',
    Measurements? measurements,
    this.analysis,
    this.updatedAt = 'New profile',
  }) : measurements = measurements ?? defaultMeasurements();
  factory FitProfile.fromJson(Map j) => FitProfile(
        id: j['id'],
        label: j['label'],
        heightCm: (j['heightCm'] as num).toDouble(),
        fitPreference: j['fitPreference'],
        measurements: _measures(j['measurements']),
        analysis: j['analysis'] == null ? null : FitAnalysis.fromJson(j['analysis']),
        updatedAt: j['updatedAt'] ?? '',
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'heightCm': heightCm,
        'fitPreference': fitPreference,
        'measurements': measurements,
        'analysis': analysis?.toJson(),
        'updatedAt': updatedAt,
      };
}

class StyleAnalysis {
  final String garmentTitle, categoryGuess, suggestedFabric, estimatedYards, estimatedLeadTime;
  final List<String> constructionDetails;
  StyleAnalysis(this.garmentTitle, this.categoryGuess, this.suggestedFabric, this.estimatedYards, this.constructionDetails, this.estimatedLeadTime);
  factory StyleAnalysis.fromJson(Map j) => StyleAnalysis(
        '${j['garmentTitle'] ?? ''}',
        '${j['categoryGuess'] ?? ''}',
        '${j['suggestedFabric'] ?? ''}',
        '${j['estimatedYards'] ?? ''}',
        [for (final d in (j['constructionDetails'] as List? ?? [])) '$d'],
        '${j['estimatedLeadTime'] ?? ''}',
      );
  Map<String, dynamic> toJson() => {
        'garmentTitle': garmentTitle,
        'categoryGuess': categoryGuess,
        'suggestedFabric': suggestedFabric,
        'estimatedYards': estimatedYards,
        'constructionDetails': constructionDetails,
        'estimatedLeadTime': estimatedLeadTime,
      };
}

// ---- AI Studio Gallery & Sketchpad Models ----

class GalleryItem {
  final String id, prompt, timestamp;
  final String? imageAsset, imageUrl;
  final Uint8List? imageBytes;
  int likes;
  bool saved;
  GalleryItem({
    required this.id,
    required this.prompt,
    required this.timestamp,
    this.imageAsset,
    this.imageUrl,
    this.imageBytes,
    this.likes = 1,
    this.saved = false,
  });
  factory GalleryItem.fromJson(Map j) {
    final b64 = j['imageBase64'] as String?;
    return GalleryItem(
      id: '${j['id']}',
      prompt: '${j['prompt']}',
      timestamp: '${j['timestamp'] ?? 'AI Studio Render'}',
      imageAsset: j['imageAsset'] as String?,
      imageUrl: j['imageUrl'] as String?,
      imageBytes: (b64 != null && b64.isNotEmpty) ? base64Decode(b64) : null,
      likes: (j['likes'] as num?)?.toInt() ?? 1,
      saved: j['saved'] == true,
    );
  }
  Map<String, dynamic> toJson({bool includeBytes = true}) => {
        'id': id,
        'prompt': prompt,
        'timestamp': timestamp,
        'imageAsset': imageAsset,
        'imageUrl': imageUrl,
        if (includeBytes && imageBytes != null) 'imageBase64': base64Encode(imageBytes!),
        'likes': likes,
        'saved': saved,
      };
}

class PreselectedGalleryDesign {
  final String prompt;
  final String? imageAsset;
  final String? imageUrl;
  final Uint8List? imageBytes;
  const PreselectedGalleryDesign({required this.prompt, this.imageAsset, this.imageUrl, this.imageBytes});
}

class SketchStroke {
  final List<Offset> points;
  final int colorValue;
  final double width;
  final bool isEraser;
  const SketchStroke({required this.points, required this.colorValue, required this.width, this.isEraser = false});
  factory SketchStroke.fromJson(Map j) {
    final raw = j['points'] as List? ?? const [];
    final pts = <Offset>[];
    if (raw.isNotEmpty) {
      if (raw.first is num) {
        // Firestore-safe flat coordinate list: [x0, y0, x1, y1, ...]
        for (var i = 0; i + 1 < raw.length; i += 2) {
          pts.add(Offset((raw[i] as num).toDouble(), (raw[i + 1] as num).toDouble()));
        }
      } else if (raw.first is List) {
        // Backward-compatible legacy [[x, y], ...] format
        for (final pt in raw) {
          final pair = pt as List;
          if (pair.length >= 2) {
            pts.add(Offset((pair[0] as num).toDouble(), (pair[1] as num).toDouble()));
          }
        }
      } else if (raw.first is Map) {
        for (final pt in raw) {
          final m = pt as Map;
          pts.add(Offset((m['x'] as num).toDouble(), (m['y'] as num).toDouble()));
        }
      }
    }
    return SketchStroke(
      points: pts,
      colorValue: (j['colorValue'] as num?)?.toInt() ?? 0xFFC1A765,
      width: (j['width'] as num?)?.toDouble() ?? 4.0,
      isEraser: j['isEraser'] == true,
    );
  }

  /// Serializes points as a flat 1D double list [x0, y0, x1, y1, ...] (Firestore does not allow nested arrays).
  Map<String, dynamic> toJson() => {
        'points': [
          for (final p in points) ...[
            double.parse(p.dx.toStringAsFixed(1)),
            double.parse(p.dy.toStringAsFixed(1)),
          ],
        ],
        'colorValue': colorValue,
        'width': width,
        'isEraser': isEraser,
      };
}

class MoodboardPhoto {
  final String id;
  final Uint8List bytes;
  String caption;
  MoodboardPhoto({required this.id, required this.bytes, this.caption = ''});
  factory MoodboardPhoto.fromJson(Map j) => MoodboardPhoto(
        id: '${j['id']}',
        bytes: base64Decode('${j['bytes']}'),
        caption: '${j['caption'] ?? ''}',
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'bytes': base64Encode(bytes),
        'caption': caption,
      };
}

class DesignPreferences {
  List<String> likes;
  List<String> dislikes;
  String notes;
  String mannequinGuide; // 'gown' | 'mermaid' | 'blank'
  List<SketchStroke> strokes;
  List<MoodboardPhoto> moodboard;

  DesignPreferences({
    List<String>? likes,
    List<String>? dislikes,
    this.notes = '',
    this.mannequinGuide = 'gown',
    List<SketchStroke>? strokes,
    List<MoodboardPhoto>? moodboard,
  })  : likes = likes ?? [],
        dislikes = dislikes ?? [],
        strokes = strokes ?? [],
        moodboard = moodboard ?? [];

  bool get hasAny =>
      strokes.isNotEmpty || likes.isNotEmpty || dislikes.isNotEmpty || notes.trim().isNotEmpty || moodboard.isNotEmpty;

  String buildSummary() {
    final parts = <String>[];
    if (strokes.isNotEmpty) {
      parts.add('Sketchpad: ${strokes.length} stroke(s) on $mannequinGuide mannequin');
    }
    if (likes.isNotEmpty) {
      parts.add('I love: ${likes.join(', ')}');
    }
    if (dislikes.isNotEmpty) {
      parts.add('Please avoid: ${dislikes.join(', ')}');
    }
    if (notes.trim().isNotEmpty) {
      parts.add('Style notes: ${notes.trim()}');
    }
    if (moodboard.isNotEmpty) {
      final caps = moodboard.map((m) => m.caption.trim()).where((c) => c.isNotEmpty).toList();
      parts.add('Moodboard: ${moodboard.length} photo(s)${caps.isEmpty ? '' : ' (${caps.join('; ')})'}');
    }
    return parts.join(' · ');
  }

  factory DesignPreferences.fromJson(Map j) => DesignPreferences(
        likes: [for (final x in (j['likes'] as List? ?? [])) '$x'],
        dislikes: [for (final x in (j['dislikes'] as List? ?? [])) '$x'],
        notes: '${j['notes'] ?? ''}',
        mannequinGuide: '${j['mannequinGuide'] ?? 'gown'}',
        strokes: [for (final s in (j['strokes'] as List? ?? [])) SketchStroke.fromJson(s as Map)],
        moodboard: [for (final m in (j['moodboard'] as List? ?? [])) MoodboardPhoto.fromJson(m as Map)],
      );

  Map<String, dynamic> toJson() => {
        'likes': likes,
        'dislikes': dislikes,
        'notes': notes,
        'mannequinGuide': mannequinGuide,
        'strokes': [for (final s in strokes) s.toJson()],
        'moodboard': [for (final m in moodboard) m.toJson()],
      };
}

// ---- Orders ----

const orderStages = ['Design selected', 'Tailor confirmed', 'In production', 'Ready for delivery'];
const orderStageInfo = {
  'Design selected': 'Your custom dress sketch, photos, and measurements are logged.',
  'Tailor confirmed': 'Luzige Couture master tailor confirms fabric cut schedule and event timeline.',
  'In production': 'Your bespoke gown is hand-beaded, cut, and assembled.',
  'Ready for delivery': 'Your couture gown completed final quality check and is ready for dispatch.',
};
const paymentOptions = ['Deposit pending', '50% deposit paid', 'Paid in full'];

class OrderMessage {
  final String id, sender, text, timestamp; // sender: Client | Tailor
  final Uint8List? image;
  OrderMessage(this.id, this.sender, this.text, this.timestamp, [this.image]);
  factory OrderMessage.fromJson(Map j) =>
      OrderMessage(j['id'], j['sender'], j['text'], j['timestamp'], j['image'] == null ? null : base64Decode(j['image']));
  Map<String, dynamic> toJson() => {'id': id, 'sender': sender, 'text': text, 'timestamp': timestamp, 'image': image == null ? null : base64Encode(image!)};
}

/// An order's picture: a lookbook asset, an uploaded photo, or a generated gallery URL.
class OrderImage {
  final String? asset;
  final Uint8List? bytes;
  final String? url;
  const OrderImage({this.asset, this.bytes, this.url});
  Map<String, dynamic> toJson() => {
        'asset': asset,
        'bytes': bytes == null ? null : base64Encode(bytes!),
        'url': url,
      };
  factory OrderImage.fromJson(Map j) => OrderImage(
        asset: j['asset'],
        bytes: j['bytes'] == null ? null : base64Decode(j['bytes']),
        url: j['url'],
      );
}

class TailoringOrder {
  final String id, outfitName, atelierName, atelierLocation, priceLabel, createdAt, fabricChoice, fabricNote, fitProfileLabel;
  final String customerUid, customerName, customerEmail;
  final int createdAtMs;
  final OrderImage image;
  final bool isCustomInspiration, isRushOrder;
  final StyleAnalysis? styleAnalysis;
  final String? eventDate, appointmentSlot, tailorGuidance, designSummary;
  final Measurements measurements;
  final List<MoodboardPhoto> moodboard;
  String stage, paymentStatus;
  final List<OrderMessage> messages;

  TailoringOrder({
    required this.id,
    this.customerUid = '',
    this.customerName = 'Luzige Client',
    this.customerEmail = '',
    int? createdAtMs,
    required this.outfitName,
    required this.image,
    required this.isCustomInspiration,
    this.styleAnalysis,
    required this.atelierName,
    required this.atelierLocation,
    required this.priceLabel,
    required this.stage,
    required this.paymentStatus,
    required this.createdAt,
    this.eventDate,
    required this.isRushOrder,
    this.appointmentSlot,
    required this.fabricChoice,
    required this.fabricNote,
    required this.fitProfileLabel,
    required this.measurements,
    this.tailorGuidance,
    this.designSummary,
    List<MoodboardPhoto>? moodboard,
    List<OrderMessage>? messages,
  })  : createdAtMs = createdAtMs ?? DateTime.now().millisecondsSinceEpoch,
        moodboard = moodboard ?? [],
        messages = messages ?? [];

  factory TailoringOrder.fromJson(Map j) => TailoringOrder(
        id: j['id'],
        customerUid: '${j['customerUid'] ?? ''}',
        customerName: '${j['customerName'] ?? 'Luzige Client'}',
        customerEmail: '${j['customerEmail'] ?? ''}',
        createdAtMs: (j['createdAtMs'] as num?)?.toInt() ?? 0,
        outfitName: j['outfitName'],
        image: OrderImage.fromJson(j['image'] ?? {}),
        isCustomInspiration: j['isCustomInspiration'] ?? false,
        styleAnalysis: j['styleAnalysis'] == null ? null : StyleAnalysis.fromJson(j['styleAnalysis']),
        atelierName: j['atelierName'] ?? houseAtelier.name,
        atelierLocation: j['atelierLocation'] ?? houseAtelier.location,
        priceLabel: j['priceLabel'] ?? '',
        stage: j['stage'] ?? orderStages.first,
        paymentStatus: j['paymentStatus'] ?? paymentOptions.first,
        createdAt: j['createdAt'] ?? '',
        eventDate: j['eventDate'],
        isRushOrder: j['isRushOrder'] ?? false,
        appointmentSlot: j['appointmentSlot'],
        fabricChoice: j['fabricChoice'] ?? '',
        fabricNote: j['fabricNote'] ?? '',
        fitProfileLabel: j['fitProfileLabel'] ?? '',
        measurements: _measures(j['measurements']),
        tailorGuidance: j['tailorGuidance'],
        designSummary: j['designSummary'],
        moodboard: [for (final m in (j['moodboard'] as List? ?? [])) MoodboardPhoto.fromJson(m as Map)],
        messages: [for (final m in (j['messages'] as List? ?? [])) OrderMessage.fromJson(m as Map)],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerUid': customerUid,
        'customerName': customerName,
        'customerEmail': customerEmail,
        'createdAtMs': createdAtMs,
        'outfitName': outfitName,
        'image': image.toJson(),
        'isCustomInspiration': isCustomInspiration,
        'styleAnalysis': styleAnalysis?.toJson(),
        'atelierName': atelierName,
        'atelierLocation': atelierLocation,
        'priceLabel': priceLabel,
        'stage': stage,
        'paymentStatus': paymentStatus,
        'createdAt': createdAt,
        'eventDate': eventDate,
        'isRushOrder': isRushOrder,
        'appointmentSlot': appointmentSlot,
        'fabricChoice': fabricChoice,
        'fabricNote': fabricNote,
        'fitProfileLabel': fitProfileLabel,
        'measurements': measurements,
        'tailorGuidance': tailorGuidance,
        'designSummary': designSummary,
        'moodboard': [for (final m in moodboard) m.toJson()],
        'messages': [for (final m in messages) m.toJson()],
      };
}

class UserAccount {
  final String name, email;
  final bool isGuest;
  final String? photoUrl;
  final String provider; // 'google' | 'email' | 'guest'

  const UserAccount(
    this.name,
    this.email, {
    this.isGuest = false,
    this.photoUrl,
    this.provider = 'email',
  });

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'L';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory UserAccount.fromJson(Map j) => UserAccount(
        j['name'] ?? 'Atelier Guest',
        j['email'] ?? '',
        isGuest: j['isGuest'] ?? false,
        photoUrl: j['photoUrl'] as String?,
        provider: '${j['provider'] ?? (j['isGuest'] == true ? 'guest' : 'email')}',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'isGuest': isGuest,
        'photoUrl': photoUrl,
        'provider': provider,
      };
}

/// Cloud-synced personal workspace stored at Firestore `users/{uid}`.
class UserWorkspace {
  final String uid, displayName, email, activeProfileId;
  final bool useInches, notifications, measurementPrivacy;
  final List<String> favorites;
  final List<FitProfile> profiles;
  final DesignPreferences designPrefs;
  final List<GalleryItem> generatedGallery;
  final int updatedAtMs;

  const UserWorkspace({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.useInches,
    required this.notifications,
    required this.measurementPrivacy,
    required this.favorites,
    required this.activeProfileId,
    required this.profiles,
    required this.designPrefs,
    required this.generatedGallery,
    required this.updatedAtMs,
  });

  factory UserWorkspace.fromFirestore(Map<String, dynamic> j) => UserWorkspace(
        uid: '${j['uid'] ?? ''}',
        displayName: '${j['displayName'] ?? ''}',
        email: '${j['email'] ?? ''}',
        useInches: j['useInches'] != false,
        notifications: j['notifications'] != false,
        measurementPrivacy: j['measurementPrivacy'] != false,
        favorites: [for (final x in (j['favorites'] as List? ?? const [])) '$x'],
        activeProfileId: '${j['activeProfileId'] ?? 'profile-primary'}',
        profiles: [for (final p in (j['profiles'] as List? ?? const [])) FitProfile.fromJson(p as Map)],
        designPrefs: j['designPrefs'] is Map ? DesignPreferences.fromJson(j['designPrefs'] as Map) : DesignPreferences(),
        generatedGallery: [for (final g in (j['generatedGallery'] as List? ?? const [])) GalleryItem.fromJson(g as Map)],
        updatedAtMs: (j['updatedAtMs'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toFirestore() {
    // Cap cloud payload sizes so document stays comfortably below Firestore's 1 MiB ceiling.
    final safePrefs = DesignPreferences(
      likes: designPrefs.likes.take(50).toList(),
      dislikes: designPrefs.dislikes.take(50).toList(),
      notes: designPrefs.notes.length > 2000 ? designPrefs.notes.substring(0, 2000) : designPrefs.notes,
      mannequinGuide: const {'gown', 'mermaid', 'blank'}.contains(designPrefs.mannequinGuide)
          ? designPrefs.mannequinGuide
          : 'gown',
      strokes: designPrefs.strokes.take(150).toList(),
      moodboard: designPrefs.moodboard.take(3).toList(),
    );
    return {
      'uid': uid,
      'displayName': displayName.length > 120 ? displayName.substring(0, 120) : displayName,
      'email': email,
      'useInches': useInches,
      'notifications': notifications,
      'measurementPrivacy': measurementPrivacy,
      'favorites': favorites.take(200).toList(),
      'activeProfileId': activeProfileId.isEmpty ? 'profile-primary' : activeProfileId,
      'profiles': [for (final p in profiles.take(20)) p.toJson()],
      'designPrefs': safePrefs.toJson(),
      // Pack full image bytes for saved & newest AI renders up to ~560 KB raw (~750 KB base64) so users/{uid} stays safely under Firestore's 1 MiB ceiling.
      'generatedGallery': () {
        var budget = 560000;
        final out = <Map<String, dynamic>>[];
        final ordered = [
          ...generatedGallery.where((g) => g.saved),
          ...generatedGallery.where((g) => !g.saved),
        ].take(24);
        for (final g in ordered) {
          final len = g.imageBytes?.length ?? 0;
          final keepBytes = len > 0 && len <= budget;
          if (keepBytes) budget -= len;
          out.add(g.toJson(includeBytes: keepBytes));
        }
        return out;
      }(),
      'updatedAtMs': updatedAtMs,
    };
  }
}

// ---- Luzige Couture US Prom & Gala Catalog ----

const heroImage = 'assets/images/pageant_queen_gold.jpg';
const luzigeLogoGold = 'assets/images/luzige_logo_gold.png';
const luzigeCrest = 'assets/images/luzige_crest.png';

const houseAtelier = Atelier(
  id: 'luzige-couture',
  name: 'Luzige Couture',
  location: 'New York & Abuja · Shipping Nationwide Across the US',
  specialty: 'Bespoke US Prom Gowns, Pageant, Bridal & Gala Haute Couture',
  rating: 4.98,
  completedCount: 620,
  turnaround: '3–4 weeks (Rush 14 days available)',
  tint: 0xFFFBF7EE,
  startingPrice: 'From \$450',
  bio: 'Luxury couture fashion house specializing in showstopping custom Prom gowns, sculpted corset mermaid silhouettes, floor-sweeping gala dresses, and red carpet bespoke creations.',
);

const studioFabrics = [
  'Use Lookbook House Couture Fabric',
  'Heavy Stretch Mikado Silk',
  'Lustrous Silk Charmeuse & Chiffon',
  'Sparkly Beaded French Lace & Tulle',
  'Liquid Velvet with Stretch',
  'Illusion Mesh with Swarovski Elements',
  'Client Providing Custom Fabric',
];

const fittingSlots = [
  'No appointment needed (measurements already scanned)',
  'Virtual Prom Consultation · Tomorrow 4:00 PM EST',
  'Virtual Prom Consultation · Saturday 1:00 PM EST',
  'Private Studio Fitting · New York / Abuja',
  'Rush Prom Fitting Consultation (Priority)',
];

const outfits = [
  Outfit(
    id: 'prom-royal-champagne',
    name: 'Luzige Royal Prom Gown',
    category: OutfitCategory.prom,
    priceNaira: 650,
    priceLabel: 'From \$650',
    image: 'assets/images/prom_royal_champagne.jpg',
    tint: 0xFFFBF7EE,
    aspect: 3 / 4,
    fabric: 'Crystal-Embellished Tulle & Satin',
    leadTime: '3–4 weeks',
    minDays: 21,
    description:
        'A showstopping US Prom favorite: sculpted corseted bodice with shimmering crystal beadwork, thigh-high slit, and dramatic floor-sweeping train tailored to your exact height.',
  ),
  Outfit(
    id: 'sparkly-organza-trumpet',
    name: 'Asymmetrical Sparkly Organza Gown',
    category: OutfitCategory.evening,
    priceNaira: 580,
    priceLabel: 'From \$580',
    image: 'assets/images/sparkly_organza_trumpet.webp',
    tint: 0xFFFAF8FC,
    aspect: 3 / 4,
    fabric: 'Sparkly Sleeveless Organza & Charmeuse',
    leadTime: '2–3 weeks',
    minDays: 14,
    description:
        'Modern asymmetrical trumpet gown featuring glistening organza fabric that captures every studio light, engineered for red carpets, galas, and prom royalty.',
  ),
  Outfit(
    id: 'mikado-gala-mauve',
    name: 'Emerald & Mauve Stretch Mikado Gown',
    category: OutfitCategory.evening,
    priceNaira: 520,
    priceLabel: 'From \$520',
    image: 'assets/images/mikado_gala_mauve.webp',
    tint: 0xFFF6F3F9,
    aspect: 3 / 4,
    fabric: 'Premium Stretch Mikado Silk',
    leadTime: '2–3 weeks',
    minDays: 14,
    description:
        'Timeless luxury silhouette featuring a sculpted neckline, tailored waist cinch, and fluid column skirt crafted in ultra-comfort Stretch Mikado.',
  ),
  Outfit(
    id: 'pageant-queen-gold',
    name: 'Luzige Gold Pageant & Gala Robe',
    category: OutfitCategory.pageant,
    priceNaira: 890,
    priceLabel: 'From \$890',
    image: 'assets/images/pageant_queen_gold.jpg',
    tint: 0xFFFBF7EE,
    aspect: 3 / 4,
    fabric: 'Gold Thread Embroidery & Chiffon',
    leadTime: '4 weeks',
    minDays: 28,
    description:
        'High-impact pageant dress with intricate metallic gold embroidery, sculpted sweetheart bodice, and dramatic flowing cape sleeves.',
  ),
  Outfit(
    id: 'couture-bridal-reception',
    name: 'Haute Couture Bridal & Reception Gown',
    category: OutfitCategory.bridal,
    priceNaira: 1200,
    priceLabel: 'From \$1,200',
    image: 'assets/images/couture_bridal.png',
    tint: 0xFFFAF9F5,
    aspect: 3 / 4,
    fabric: 'Silk Crepe & Hand-Beaded French Pearls',
    leadTime: '4–6 weeks',
    minDays: 30,
    description:
        'Exclusive bespoke bridal gown featuring cathedral train options, hand-stitched pearl appliques, and a corset bodice calibrated to your exact posture.',
  ),
  Outfit(
    id: 'cocktail-luxe',
    name: 'Sculpted Hourglass Cocktail Dress',
    category: OutfitCategory.cocktail,
    priceNaira: 390,
    priceLabel: 'From \$390',
    image: 'assets/images/cocktail_luxe.jpg',
    tint: 0xFFFDF5F7,
    aspect: 3 / 4,
    fabric: 'Double-Weave Crepe',
    leadTime: '10–14 days',
    minDays: 10,
    description:
        'Chic, modern midi cocktail silhouette perfect for prom after-parties, semi-formals, and milestone celebrations.',
  ),
];

List<GalleryItem> featuredGalleryItems() => [
      GalleryItem(
        id: 'gal-1',
        prompt: 'Emerald & Mauve Long Stretch Mikado Gala Dress with structured drape',
        imageAsset: 'assets/images/mikado_gala_mauve.webp',
        timestamp: 'Luzige Couture Collection',
        likes: 42,
      ),
      GalleryItem(
        id: 'gal-2',
        prompt: 'Asymmetrical Trumpet Sparkly Sleeveless Organza Evening Dress with starry shimmer',
        imageAsset: 'assets/images/sparkly_organza_trumpet.webp',
        timestamp: 'Spring Gala Collection',
        likes: 68,
      ),
      GalleryItem(
        id: 'gal-3',
        prompt: 'Luzige Royal Prom Couture: High-slit crystal corset gown in opulent champagne',
        imageAsset: 'assets/images/prom_royal_champagne.jpg',
        timestamp: 'Bespoke US Prom',
        likes: 95,
      ),
      GalleryItem(
        id: 'gal-4',
        prompt: 'Pageant & Red Carpet Gold Embroidered Gown with sweeping cape',
        imageAsset: 'assets/images/pageant_queen_gold.jpg',
        timestamp: 'Pageant Edition',
        likes: 114,
      ),
    ];

Outfit outfitById(String id) => outfits.firstWhere((o) => o.id == id, orElse: () => outfits.first);

const howItWorks = [
  ('01', 'Dream or sketch your look', 'Pick a US Prom gown, sketch on our canvas, or generate a look in AI Studio Gallery.'),
  ('02', 'Scan your fit profile', 'Capture front & optional side measurements in Fit Studio.'),
  ('03', 'Attach preferences & moodboard', 'Add your I-love / please-avoid tags, fabric choice, and inspiration photos.'),
  ('04', 'Track tailoring & US delivery', 'Receive fitting photos, cut-sheets, stage updates, and tracked delivery.'),
];

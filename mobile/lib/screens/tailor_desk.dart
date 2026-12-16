// Admin Studio Portal: live customer order queue, 1-tap Start Working, WIP updates, Upload New Styles, Studio Announcement & Admin Accounts.
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../state.dart';
import '../ui.dart';
import 'orders.dart';

class TailorDeskScreen extends StatefulWidget {
  const TailorDeskScreen({super.key});
  @override
  State<TailorDeskScreen> createState() => _TailorDeskScreenState();
}

class _TailorDeskScreenState extends State<TailorDeskScreen> {
  int _tab = 0; // 0 = Orders, 1 = Upload Styles, 2 = Studio & Admins
  String _orderFilter = 'All';

  // Order messaging drafts & WIP photos
  final replies = <String, TextEditingController>{};
  final wip = <String, Uint8List>{};

  // Upload Style form controllers
  final _styleName = TextEditingController();
  final _stylePrice = TextEditingController(text: '650');
  final _styleFabric = TextEditingController(text: 'Crystal-Embellished Satin & Tulle');
  final _styleLead = TextEditingController(text: '3–4 weeks');
  final _styleDesc = TextEditingController();
  final _styleUrl = TextEditingController();
  OutfitCategory _styleCat = OutfitCategory.prom;
  bool _styleFeatured = true;
  Uint8List? _styleBytes;
  bool _publishingStyle = false;

  // Studio settings & admin email form
  final _announceCtrl = TextEditingController();
  final _turnaroundCtrl = TextEditingController();
  final _adminEmailCtrl = TextEditingController();
  bool _rushAvailable = true;
  bool _settingsLoaded = false;
  bool _savingSettings = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_settingsLoaded) {
      final cfg = AppScope.of(context).atelierSettings;
      _announceCtrl.text = cfg.announcement;
      _turnaroundCtrl.text = cfg.turnaround;
      _rushAvailable = cfg.rushAvailable;
      _settingsLoaded = true;
    }
  }

  @override
  void dispose() {
    for (final c in replies.values) {
      c.dispose();
    }
    _styleName.dispose();
    _stylePrice.dispose();
    _styleFabric.dispose();
    _styleLead.dispose();
    _styleDesc.dispose();
    _styleUrl.dispose();
    _announceCtrl.dispose();
    _turnaroundCtrl.dispose();
    _adminEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickStylePhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 900, imageQuality: 74);
    if (x == null) return;
    final b = await x.readAsBytes();
    if (b.length > 650 * 1024) {
      if (mounted) {
        AppScope.of(context).notify('Photo is quite large — try a smaller image or paste an image URL below.');
      }
      return;
    }
    if (mounted) setState(() => _styleBytes = b);
  }

  Future<void> _publishStyle(AppState s) async {
    final name = _styleName.text.trim();
    if (name.isEmpty) return s.notify('Enter a name for the new couture style.');
    final url = _styleUrl.text.trim();
    if (_styleBytes == null && url.isEmpty) {
      return s.notify('Upload a photo or paste an image URL for the new style.');
    }
    final priceNum = int.tryParse(_stylePrice.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 650;
    setState(() => _publishingStyle = true);
    try {
      final style = Outfit(
        id: 'style-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        category: _styleCat,
        priceNaira: priceNum,
        priceLabel: 'From \$$priceNum',
        image: heroImage,
        tint: 0xFFFBF7EE,
        aspect: 3 / 4,
        fabric: _styleFabric.text.trim().isEmpty ? 'Luzige Bespoke Couture Fabric' : _styleFabric.text.trim(),
        leadTime: _styleLead.text.trim().isEmpty ? '3–4 weeks' : _styleLead.text.trim(),
        minDays: 14,
        description: _styleDesc.text.trim().isEmpty ? 'Bespoke couture creation by Luzige Couture.' : _styleDesc.text.trim(),
        imageBytes: _styleBytes,
        imageUrl: url.isEmpty ? null : url,
        isAdminStyle: true,
        featured: _styleFeatured,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      await s.uploadAdminStyle(style);
      if (!mounted) return;
      _styleName.clear();
      _styleDesc.clear();
      _styleUrl.clear();
      setState(() => _styleBytes = null);
    } catch (e) {
      s.notify('Could not publish style: $e');
    } finally {
      if (mounted) setState(() => _publishingStyle = false);
    }
  }

  Future<void> _saveStudioSettings(AppState s) async {
    setState(() => _savingSettings = true);
    try {
      await s.updateAtelierSettings(AtelierSettings(
        announcement: _announceCtrl.text.trim(),
        turnaround: _turnaroundCtrl.text.trim().isEmpty ? houseAtelier.turnaround : _turnaroundCtrl.text.trim(),
        rushAvailable: _rushAvailable,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
        updatedBy: s.user?.email ?? primaryAdminEmail,
      ));
    } catch (e) {
      s.notify('Could not save settings: $e');
    } finally {
      if (mounted) setState(() => _savingSettings = false);
    }
  }

  Future<void> _addAdmin(AppState s) async {
    final e = _adminEmailCtrl.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return s.notify('Enter a valid Gmail or email address.');
    }
    try {
      await s.addAdminEmail(e);
      _adminEmailCtrl.clear();
    } catch (err) {
      s.notify('Could not add admin: $err');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    if (!s.isAdmin) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: card(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.lock_outline, color: purple, size: 40),
              const SizedBox(height: 12),
              Text('Admin Studio Only', style: display(20)),
              const SizedBox(height: 6),
              const Text(
                'Sign in with an authorized Luzige Couture admin account to manage incoming customer orders and publish new styles.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: () => s.go(AppTab.home), child: const Text('Back to Home')),
            ]),
          ),
        ),
      );
    }

    final newCount = s.orders.where((o) => o.stage == orderStages.first).length;
    final inProd = s.orders.where((o) => o.stage == 'Tailor confirmed' || o.stage == 'In production').length;
    final rush = s.orders.where((o) => o.isRushOrder).length;

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 28), children: [
      // Luxury dark-gold Admin Studio header
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF14121A), Color(0xFF282018)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: gold.withValues(alpha: 0.45)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: gold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(11)),
              child: const Icon(Icons.admin_panel_settings, color: gold, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('LUZIGE ADMIN STUDIO', style: TextStyle(color: goldLight, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1)),
                Text('Welcome, ${s.user!.firstName}', style: display(20, color: Colors.white)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _stat(Icons.receipt_long, '${s.orders.length}', 'All Orders', lavender),
            _stat(Icons.fiber_new, '$newCount', 'New', const Color(0xFFFDE68A)),
            _stat(Icons.content_cut, '$inProd', 'Working', const Color(0xFFDDF5E8)),
            _stat(Icons.bolt, '$rush', 'Rush', const Color(0xFFFBCFE8), last: true),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            _tabBtn(0, Icons.receipt_long, 'Orders (${s.orders.length})'),
            const SizedBox(width: 6),
            _tabBtn(1, Icons.add_photo_alternate, 'Styles (${s.adminStyles.length})'),
            const SizedBox(width: 6),
            _tabBtn(2, Icons.tune, 'Studio'),
          ]),
        ]),
      ),

      const SizedBox(height: 14),

      if (_tab == 0) _buildOrdersTab(s),
      if (_tab == 1) _buildStylesTab(s),
      if (_tab == 2) _buildStudioTab(s),
    ]);
  }

  Widget _tabBtn(int idx, IconData icon, String label) {
    final active = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? gold : const Color(0xFF231F2E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? gold : gold.withValues(alpha: 0.28)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 14, color: active ? const Color(0xFF14121A) : Colors.white),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: active ? const Color(0xFF14121A) : Colors.white),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _stat(IconData icon, String v, String k, Color tint, {bool last = false}) => Expanded(
        child: Container(
          height: 60,
          margin: EdgeInsets.only(right: last ? 0 : 6),
          padding: const EdgeInsets.fromLTRB(8, 7, 6, 7),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Container(width: 20, height: 20, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(6)), child: Icon(icon, size: 12, color: dark)),
              const SizedBox(width: 5),
              Text(v, style: const TextStyle(color: dark, fontSize: 16, fontWeight: FontWeight.w900, height: 1)),
            ]),
            Text(k, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 10.5, fontWeight: FontWeight.w700)),
          ]),
        ),
      );

  Widget _buildOrdersTab(AppState s) {
    final filters = ['All', 'New', 'Working', 'Ready', 'Rush'];
    final list = s.orders.where((o) {
      switch (_orderFilter) {
        case 'New':
          return o.stage == orderStages.first;
        case 'Working':
          return o.stage == 'Tailor confirmed' || o.stage == 'In production';
        case 'Ready':
          return o.stage == orderStages.last;
        case 'Rush':
          return o.isRushOrder;
        default:
          return true;
      }
    }).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: 38,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final f in filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(f),
                selected: _orderFilter == f,
                showCheckmark: false,
                onSelected: (_) => setState(() => _orderFilter = f),
                selectedColor: dark,
                labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _orderFilter == f ? goldLight : dark),
                backgroundColor: Colors.white,
                side: const BorderSide(color: line),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 12),
      if (list.isEmpty)
        card(
          padding: const EdgeInsets.all(26),
          child: Column(children: [
            const Icon(Icons.shopping_bag_outlined, color: purple, size: 34),
            const SizedBox(height: 10),
            Text(_orderFilter == 'All' ? 'No customer orders yet' : 'No $_orderFilter orders', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            const Text(
              'Whenever any customer submits a fitting order from any device, it appears here live with their measurements, sketch brief, and moodboard.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
          ]),
        )
      else
        for (final o in list) Padding(padding: const EdgeInsets.only(bottom: 14), child: _orderCard(s, o)),
    ]);
  }

  Widget _orderCard(AppState s, TailoringOrder o) {
    final reply = replies.putIfAbsent(o.id, TextEditingController.new);
    final m = o.measurements;
    final nextStage = switch (o.stage) {
      'Design selected' => ('Accept & Start Working', 'In production'),
      'Tailor confirmed' => ('Start Production', 'In production'),
      'In production' => ('Mark Ready for Delivery', 'Ready for delivery'),
      _ => null,
    };

    return card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Customer identity banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(color: const Color(0xFFFBF7EE), borderRadius: BorderRadius.circular(12), border: Border.all(color: gold.withValues(alpha: 0.4))),
          child: Row(children: [
            const Icon(Icons.person, size: 16, color: amber),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${o.customerName}${o.customerEmail.isNotEmpty ? ' · ${o.customerEmail}' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: dark),
              ),
            ),
            IconButton(
              tooltip: 'Delete order',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => s.deleteOrder(o),
              icon: const Icon(Icons.delete_outline, size: 18, color: muted),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 74, height: 96, child: orderImage(o.image))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${o.id} · ${o.createdAt}${o.isRushOrder ? ' · RUSH' : ''}',
                  style: TextStyle(color: o.isRushOrder ? rose : muted, fontSize: 11.5, fontWeight: FontWeight.w700)),
              Text(o.outfitName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text('Profile: ${o.fitProfileLabel} · ${o.priceLabel}', style: const TextStyle(color: muted, fontSize: 12)),
              Text('Fabric: ${o.fabricChoice}', style: const TextStyle(color: muted, fontSize: 12)),
              Text('${o.eventDate != null ? 'Event: ${o.eventDate} · ' : ''}${o.appointmentSlot ?? 'Measurements attached'}',
                  style: const TextStyle(color: muted, fontSize: 12)),
              Text('Note: ${o.fabricNote}', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          if (nextStage != null)
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: goldLight),
                onPressed: () => s.setStage(o, nextStage.$2),
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(nextStage.$1),
              ),
            ),
          if (nextStage != null) const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => showCutSheet(context, o),
            icon: const Icon(Icons.description_outlined, size: 17),
            label: const Text('Cut-Sheet'),
          ),
        ]),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.content_cut, size: 16, color: purple),
              const SizedBox(width: 6),
              Expanded(child: Text('Cutting measurements (${s.unitLabel})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
              unitTogglePill(s),
            ]),
            const SizedBox(height: 6),
            Wrap(spacing: 12, runSpacing: 4, children: [
              for (final k in measurementKeys) Text('$k ${s.fmt(m[k]!, showUnit: false)}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            ]),
            if (o.tailorGuidance != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(o.tailorGuidance!, style: const TextStyle(color: muted, fontSize: 12))),
            if (o.designSummary != null && o.designSummary!.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text('Brief: ${o.designSummary!}', style: const TextStyle(color: amber, fontSize: 12, fontWeight: FontWeight.w600))),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: o.stage,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Production stage', isDense: true),
              items: [for (final x in orderStages) DropdownMenuItem(value: x, child: Text(x, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => s.setStage(o, v!),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: o.paymentStatus,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Payment', isDense: true),
              items: [for (final x in paymentOptions) DropdownMenuItem(value: x, child: Text(x, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => s.setPayment(o, v!),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Text('Message ${o.customerName} / Send WIP Photo', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 8),
        if (o.messages.isNotEmpty) for (final msg in o.messages) messageBubble(o, msg),
        if (wip[o.id] != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(wip[o.id]!, width: 64, height: 64, fit: BoxFit.cover)),
              TextButton(onPressed: () => setState(() => wip.remove(o.id)), child: const Text('Remove photo')),
            ]),
          ),
        TextField(controller: reply, decoration: const InputDecoration(isDense: true, hintText: 'e.g. Corset bodice basted — ready for fitting check...')),
        const SizedBox(height: 8),
        Row(children: [
          OutlinedButton.icon(
            onPressed: () async {
              final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 900, imageQuality: 72);
              if (x != null) {
                final b = await x.readAsBytes();
                setState(() => wip[o.id] = b);
              }
            },
            icon: const Icon(Icons.photo_camera_outlined, size: 18),
            label: const Text('WIP Photo'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.icon(
              onPressed: () {
                final t = reply.text.trim(), img = wip[o.id];
                if (t.isEmpty && img == null) return;
                s.postMessage(o, 'Tailor', t.isEmpty ? 'Work-in-progress fitting photo uploaded.' : t, img);
                reply.clear();
                setState(() => wip.remove(o.id));
              },
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Send Update'),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _buildStylesTab(AppState s) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Upload New Couture Style', style: display(19)),
          const SizedBox(height: 4),
          const Text('Published styles immediately appear in every customer’s Lookbook, Booking dropdown, and AI Studio Gallery.',
              style: TextStyle(color: muted, fontSize: 12.5)),
          const SizedBox(height: 14),
          Material(
            color: const Color(0xFFFBF7EE),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: _pickStylePhoto,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: gold.withValues(alpha: 0.5))),
                child: _styleBytes != null
                    ? Column(children: [
                        ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(_styleBytes!, height: 200, width: double.infinity, fit: BoxFit.cover)),
                        const SizedBox(height: 8),
                        const Text('Tap to change style photo', style: TextStyle(color: amber, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ])
                    : const Column(children: [
                        Icon(Icons.add_photo_alternate_outlined, color: amber, size: 32),
                        SizedBox(height: 6),
                        Text('Tap to Upload Style Photo', style: TextStyle(fontWeight: FontWeight.w800, color: dark)),
                        Text('Recommended portrait photo (JPG / PNG / WebP)', style: TextStyle(color: muted, fontSize: 12)),
                      ]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _styleUrl,
            decoration: const InputDecoration(isDense: true, labelText: 'Or paste image URL (optional)', hintText: 'https://luzige.com/...'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _styleName,
            decoration: const InputDecoration(isDense: true, labelText: 'Style Name', hintText: 'e.g. Royal Emerald Crystal Prom Gown'),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<OutfitCategory>(
                initialValue: _styleCat,
                isExpanded: true,
                decoration: const InputDecoration(isDense: true, labelText: 'Category'),
                items: [for (final c in OutfitCategory.values) DropdownMenuItem(value: c, child: Text(categoryLabel[c]!))],
                onChanged: (v) => setState(() => _styleCat = v!),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _stylePrice,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(isDense: true, labelText: 'Starting Price (\$)', prefixText: '\$'),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _styleFabric, decoration: const InputDecoration(isDense: true, labelText: 'Fabric'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _styleLead, decoration: const InputDecoration(isDense: true, labelText: 'Lead time'))),
          ]),
          const SizedBox(height: 10),
          TextField(
            controller: _styleDesc,
            maxLines: 3,
            decoration: const InputDecoration(isDense: true, labelText: 'Style Description', hintText: 'Describe silhouette, beadwork, neckline, and train...'),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _styleFeatured,
            onChanged: (v) => setState(() => _styleFeatured = v),
            title: const Text('Also feature in AI Studio Gallery', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: gold, foregroundColor: const Color(0xFF14121A)),
            onPressed: _publishingStyle ? null : () => _publishStyle(s),
            icon: _publishingStyle
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF14121A)))
                : const Icon(Icons.publish),
            label: Text(_publishingStyle ? 'Publishing Live...' : 'Publish Style Live'),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Text('Admin-Uploaded Styles (${s.adminStyles.length})', style: display(18)),
      const SizedBox(height: 10),
      if (s.adminStyles.isEmpty)
        card(
          child: const Text('No custom styles uploaded yet. Use the form above to add new gowns live to the catalog.',
              style: TextStyle(color: muted, fontSize: 13)),
        )
      else
        for (final st in s.adminStyles)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: card(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 60, height: 78, child: outfitImage(st))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${categoryLabel[st.category]} · ${st.leadTime}', style: const TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w700)),
                    Text(st.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    Text(st.priceLabel, style: const TextStyle(color: purple, fontWeight: FontWeight.w800, fontSize: 13)),
                  ]),
                ),
                IconButton(
                  tooltip: 'Remove style',
                  onPressed: () => s.removeAdminStyle(st),
                  icon: const Icon(Icons.delete_outline, color: rose),
                ),
              ]),
            ),
          ),
    ]);
  }

  Widget _buildStudioTab(AppState s) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Studio Announcement & Availability', style: display(18)),
          const SizedBox(height: 4),
          const Text('Publish a live banner on every customer’s Home screen and update default studio turnaround.',
              style: TextStyle(color: muted, fontSize: 12.5)),
          const SizedBox(height: 12),
          TextField(
            controller: _announceCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Live Home Announcement Banner (leave blank to hide)',
              hintText: 'e.g. Priority Prom rush slots open now — nationwide US express delivery!',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _turnaroundCtrl,
            decoration: const InputDecoration(labelText: 'Studio Turnaround Text'),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _rushAvailable,
            onChanged: (v) => setState(() => _rushAvailable = v),
            title: const Text('Accepting Rush Orders', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: _savingSettings ? null : () => _saveStudioSettings(s),
            icon: const Icon(Icons.save_outlined),
            label: Text(_savingSettings ? 'Saving...' : 'Save Studio Settings'),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Admin Accounts', style: display(18)),
          const SizedBox(height: 4),
          const Text('Authorized Gmail / email accounts that receive all customer orders and can upload styles.',
              style: TextStyle(color: muted, fontSize: 12.5)),
          const SizedBox(height: 12),
          for (final email in s.adminEmails)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: const Color(0xFFFBF7EE), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.verified_user_outlined, color: amber, size: 18),
              ),
              title: Text(email, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
              subtitle: Text(email == primaryAdminEmail ? 'Primary Owner Admin' : 'Co-Admin / Tailor', style: const TextStyle(fontSize: 11.5, color: muted)),
              trailing: email == primaryAdminEmail
                  ? null
                  : IconButton(
                      tooltip: 'Remove admin',
                      onPressed: () => s.removeAdminEmail(email),
                      icon: const Icon(Icons.close, color: rose, size: 18),
                    ),
            ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _adminEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(isDense: true, hintText: 'Add tailor/co-admin Gmail...'),
                onSubmitted: (_) => _addAdmin(s),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: () => _addAdmin(s), child: const Text('Add')),
          ]),
        ]),
      ),
    ]);
  }
}

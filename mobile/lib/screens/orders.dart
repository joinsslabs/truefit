// Saved looks, my orders (with studio message thread) and the profile / settings screen.
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../state.dart';
import '../ui.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final savedOutfits = s.allOutfits.where((o) => s.favorites.contains(o.id)).toList();
    final savedAi = s.savedAiDesigns;
    final total = savedOutfits.length + savedAi.length;
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      pageHeader('Saved Looks', 'Your saved couture styles & AI designs, ready to order.',
          image: 'assets/images/prom_royal_champagne.jpg', icon: Icons.favorite_border, eyebrow: 'Your profile collection', tint: const Color(0xFFFFE4EF),
          trailing: bannerChip(Icons.favorite, '$total saved')),
      if (total == 0)
        _empty(Icons.favorite_border, 'No saved looks yet', 'Save lookbook dresses or AI Studio renders to build your personal prom collection.', 'Open AI Studio', () => s.go(AppTab.gallery))
      else ...[
        if (savedAi.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(children: [
              Expanded(child: Text('Saved AI Designs (${savedAi.length})', style: display(19))),
              TextButton(onPressed: () => s.go(AppTab.gallery), child: const Text('AI Studio')),
            ]),
          ),
          for (final g in savedAi)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: card(
                padding: EdgeInsets.zero,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (g.imageBytes != null || g.imageAsset != null || (g.imageUrl?.isNotEmpty ?? false))
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                      child: AspectRatio(
                        aspectRatio: 4 / 5,
                        child: orderImage(OrderImage(bytes: g.imageBytes, asset: g.imageAsset, url: g.imageUrl)),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(g.timestamp.toUpperCase(), style: eyebrow),
                      const SizedBox(height: 4),
                      Text(g.prompt, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: dark, height: 1.35)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: goldLight),
                            onPressed: () => s.orderGalleryDesign(g),
                            icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                            label: const Text('Order This Dress'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(foregroundColor: rose, side: BorderSide(color: rose.withValues(alpha: 0.4))),
                          onPressed: () => s.removeGalleryItem(g.id),
                          icon: const Icon(Icons.delete_outline, size: 17),
                          label: const Text('Discard'),
                        ),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
        ],
        if (savedOutfits.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Text('Saved Lookbook Styles (${savedOutfits.length})', style: display(19)),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: LookbookGrid(items: savedOutfits)),
        ],
      ],
    ]);
  }
}

Widget _empty(IconData icon, String title, String text, String? action, VoidCallback? on) => Padding(
      padding: const EdgeInsets.all(16),
      child: card(padding: const EdgeInsets.all(28), child: Column(children: [
        Container(width: 64, height: 64, decoration: const BoxDecoration(color: lavender, shape: BoxShape.circle), child: Icon(icon, color: purple, size: 30)),
        const SizedBox(height: 14),
        Text(title, style: display(18), textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(text, textAlign: TextAlign.center, style: const TextStyle(color: muted, height: 1.4)),
        if (action != null) ...[const SizedBox(height: 16), FilledButton(onPressed: on, child: Text(action))],
      ])),
    );

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final drafts = <String, TextEditingController>{};

  @override
  void dispose() {
    for (final c in drafts.values) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      pageHeader('My Orders', 'Track each garment, fitting updates and cut-sheets.',
          image: 'assets/images/sparkly_organza_trumpet.webp', icon: Icons.shopping_bag_outlined, eyebrow: 'Your commissions', tint: const Color(0xFFE0ECFF),
          trailing: bannerChip(Icons.receipt_long, '${s.orders.length} ${s.orders.length == 1 ? 'order' : 'orders'}')),
      if (s.isAdmin) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), backgroundColor: const Color(0xFF14121A), foregroundColor: goldLight),
            onPressed: () => s.go(AppTab.tailorDesk),
            icon: const Icon(Icons.admin_panel_settings),
            label: const Text('Open Admin Studio Portal'),
          ),
        ),
        const SizedBox(height: 8),
      ],
      if (s.orders.isEmpty)
        _empty(Icons.shopping_bag_outlined, 'Your tailoring orders', 'Your custom commissions will appear here once you submit a fitting request.', 'Book a Fitting', () => s.go(AppTab.book))
      else
        for (final o in s.orders) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: _order(s, o)),
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: Text('Order journey', style: display(20))),
      for (final st in orderStages) Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 0), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.check_circle_outline, color: purple, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(st, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(orderStageInfo[st]!, style: const TextStyle(color: muted, fontSize: 12.5)),
        ])),
      ])),
    ]);
  }

  Widget _order(AppState s, TailoringOrder o) {
    final idx = orderStages.indexOf(o.stage);
    final draft = drafts.putIfAbsent(o.id, TextEditingController.new);
    void send() { if (draft.text.trim().isEmpty) return; s.postMessage(o, 'Client', draft.text.trim()); draft.clear(); }
    return card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 76, height: 96, child: orderImage(o.image))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${o.id} · ${o.createdAt}${o.isRushOrder ? ' · Rush request' : ''}', style: const TextStyle(color: muted, fontSize: 11.5)),
          Text(o.outfitName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          Text('${o.atelierName} · ${o.fitProfileLabel} · ${o.priceLabel}', style: const TextStyle(color: muted, fontSize: 12)),
          Text('Fabric: ${o.fabricChoice}${o.eventDate != null ? ' · Event: ${o.eventDate}' : ''}', style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 6),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(8)),
              child: Text('${o.stage} · ${o.paymentStatus}', style: const TextStyle(color: purple, fontSize: 11.5, fontWeight: FontWeight.w700))),
        ])),
      ]),
      const SizedBox(height: 10),
      Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => showCutSheet(context, o), icon: const Icon(Icons.description_outlined, size: 18), label: const Text('Cut-Sheet'))),
      Row(children: [
        for (var i = 0; i < orderStages.length; i++) ...[
          Expanded(child: Column(children: [
            AnimatedContainer(duration: const Duration(milliseconds: 300), width: 34, height: 34,
                decoration: BoxDecoration(shape: BoxShape.circle, color: i <= idx ? purple : lavender,
                    boxShadow: i == idx ? [BoxShadow(color: purple.withValues(alpha: 0.35), blurRadius: 10)] : null),
                child: Icon(const [Icons.checkroom, Icons.handshake_outlined, Icons.content_cut, Icons.local_shipping_outlined][i],
                    size: 17, color: i <= idx ? Colors.white : purple)),
            const SizedBox(height: 6),
            Text(orderStages[i], textAlign: TextAlign.center, style: TextStyle(fontSize: 10, height: 1.2, fontWeight: FontWeight.w700, color: i <= idx ? dark : muted)),
          ])),
          if (i < orderStages.length - 1) Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 24),
              child: Container(height: 3, decoration: BoxDecoration(color: i < idx ? purple : lavender, borderRadius: BorderRadius.circular(2))))),
        ],
      ]),
      const SizedBox(height: 14),
      const Row(children: [Icon(Icons.forum_outlined, size: 18, color: purple), SizedBox(width: 6), Text('Studio Updates & Fitting Notes', style: TextStyle(fontWeight: FontWeight.w800))]),
      const SizedBox(height: 8),
      if (o.messages.isEmpty)
        const Text('No fitting photos or notes posted yet. Leave a question for the studio below.', style: TextStyle(color: muted, fontSize: 12.5))
      else
        for (final m in o.messages) _bubble(o, m),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final q in const ['When is my fitting?', 'Can I change the fabric?', 'Is it ready yet?', 'Please send a photo'])
          ActionChip(label: Text(q, style: const TextStyle(fontSize: 12)), backgroundColor: bg, side: const BorderSide(color: line),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), onPressed: () => s.postMessage(o, 'Client', q)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: TextField(controller: draft, onSubmitted: (_) => send(), textInputAction: TextInputAction.send,
            decoration: const InputDecoration(isDense: true, hintText: 'Message the studio about your fitting...'))),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: send, icon: const Icon(Icons.send)),
      ]),
    ]));
  }
}

Widget _bubble(TailoringOrder o, OrderMessage m) {
  final tailor = m.sender == 'Tailor';
  return Container(
    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: tailor ? lavender.withValues(alpha: 0.55) : bg, borderRadius: BorderRadius.circular(16), border: tailor ? null : Border.all(color: line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(tailor ? o.atelierName : 'You', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12))),
        Text(m.timestamp, style: const TextStyle(color: muted, fontSize: 11)),
      ]),
      const SizedBox(height: 4),
      Text(m.text, style: const TextStyle(fontSize: 13)),
      if (m.image != null) Padding(padding: const EdgeInsets.only(top: 8), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(m.image!, height: 180, fit: BoxFit.cover))),
    ]),
  );
}

Widget messageBubble(TailoringOrder o, OrderMessage m) => _bubble(o, m);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final u = s.user!;
    String n(int c, String one, String many) => '$c ${c == 1 ? one : many}';
    final rows = <(IconData, String, String, VoidCallback)>[
      if (s.isAdmin)
        (Icons.admin_panel_settings, 'Admin Studio Portal', '${s.orders.length} orders · Upload styles & settings', () => s.go(AppTab.tailorDesk)),
      (Icons.auto_awesome_outlined, 'AI Studio Gallery', 'Generate custom prom gowns', () => s.go(AppTab.gallery)),
      (Icons.brush_outlined, 'Sketchpad & Moodboard', s.designPrefs.hasAny ? 'Design brief saved' : 'Draw & add preferences', s.openSketchpad),
      (Icons.favorite_border, 'Saved Looks', n(s.totalSavedCount, 'saved design', 'saved designs'), () => s.go(AppTab.saved)),
      (Icons.straighten, 'My Fit Profiles', n(s.profiles.length, 'profile saved', 'profiles saved'), () => s.go(AppTab.studio)),
      (Icons.shopping_bag_outlined, 'My Orders', n(s.orders.length, 'custom order', 'custom orders'), () => s.go(AppTab.orders)),
      (Icons.storefront_outlined, 'Book a Fitting', 'Pick a style, fabric and date', () => s.go(AppTab.book)),
      (Icons.settings_outlined, 'Settings & Units', 'Units: ${s.useInches ? 'Inches (in)' : 'Centimeters (cm)'} · Privacy', () => _sheet(context, 'settings')),
      (Icons.help_outline, 'Help & Support', 'Measuring tips and help', () => _sheet(context, 'help')),
    ];
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF16131D), Color(0xFF2A2218)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: gold.withValues(alpha: 0.45)),
          ),
          child: Row(children: [
            userAvatar(u, size: 58),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: gold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      s.isAdmin
                          ? 'LUZIGE STUDIO ADMIN'
                          : (u.isGuest
                              ? 'GUEST EXPLORER'
                              : (u.provider == 'google' ? 'SIGNED IN WITH GOOGLE' : 'LUZIGE COUTURE MEMBER')),
                      style: const TextStyle(color: goldLight, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                    ),
                  ),
                  if (s.cloudWorkspaceSynced)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.cloud_done_outlined, size: 11, color: goldLight),
                        SizedBox(width: 4),
                        Text('SYNCED', style: TextStyle(color: goldLight, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
                      ]),
                    ),
                ]),
                const SizedBox(height: 6),
                Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(21, color: Colors.white)),
                const SizedBox(height: 2),
                Text(u.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 12.5)),
                const SizedBox(height: 8),
                Text(
                  '${s.totalSavedCount} saved · ${s.orders.length} orders · ${s.profiles.length} fit ${s.profiles.length == 1 ? 'profile' : 'profiles'}',
                  style: const TextStyle(color: goldLight, fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ]),
            ),
          ]),
        ),
      ),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.5,
        children: [
          for (final (i, r) in rows.indexed) _tile(r.$1, r.$2, r.$3, r.$4, const [
            Color(0xFFFFE4EF), Color(0xFFEAE3FF), Color(0xFFE0ECFF), Color(0xFFFFF1D6), Color(0xFFE5ECF6), Color(0xFFF1F5F9), Color(0xFFFFE9D9),
          ][i % 7]),
        ],
      )),
      const SizedBox(height: 14),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), foregroundColor: rose, backgroundColor: Colors.white),
          onPressed: s.signOut, icon: const Icon(Icons.logout), label: const Text('Sign Out'))),
    ]);
  }

  Widget _tile(IconData icon, String title, String sub, VoidCallback on, Color tint) => Material(
        color: tint, borderRadius: BorderRadius.circular(20),
        child: InkWell(borderRadius: BorderRadius.circular(20), onTap: on, child: Padding(padding: const EdgeInsets.all(14), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: purple, size: 19)),
            const Spacer(),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 2),
            Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 11.5, height: 1.3)),
          ],
        ))),
      );

  void _sheet(BuildContext context, String which) {
    showModalBottomSheet(context: context, isScrollControlled: true, useSafeArea: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (c) => _InfoSheet(start: which));
  }
}

class _InfoSheet extends StatefulWidget {
  final String start;
  const _InfoSheet({required this.start});
  @override
  State<_InfoSheet> createState() => _InfoSheetState();
}

class _InfoSheetState extends State<_InfoSheet> {
  late String view = widget.start;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final title = {'settings': 'Settings & Privacy', 'terms': 'Terms & Conditions', 'privacy': 'Privacy Policy', 'help': 'Help & Support', 'delete': 'Delete Account'}[view]!;
    Widget back() => TextButton(onPressed: () => setState(() => view = 'settings'), child: const Text('Back to Settings'));
    return Padding(padding: const EdgeInsets.fromLTRB(22, 18, 22, 28), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(title, style: display(20))), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))]),
      const SizedBox(height: 8),
      if (view == 'settings') ...[
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Measurement units', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(s.useInches ? 'Imperial — Inches (in) & Feet/Inches' : 'Metric — Centimeters (cm)'),
          trailing: unitTogglePill(s),
        ),
        SwitchListTile(contentPadding: EdgeInsets.zero, value: s.notifications, onChanged: (v) => s.setSettings(notif: v),
            title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: const Text('Style curation and tailoring order updates')),
        SwitchListTile(contentPadding: EdgeInsets.zero, value: s.measurementPrivacy, onChanged: (v) => s.setSettings(privacy: v),
            title: const Text('Measurement privacy', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: const Text('Share measurements only when submitting a custom order')),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.description_outlined), title: const Text('Terms & Conditions'), onTap: () => setState(() => view = 'terms')),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.shield_outlined), title: const Text('Privacy Policy'), onTap: () => setState(() => view = 'privacy')),
        if (s.user != null && !s.user!.isGuest)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.delete_forever_outlined, color: rose),
            title: const Text('Delete Account & Data', style: TextStyle(color: rose, fontWeight: FontWeight.w700)),
            subtitle: const Text('Permanently delete your account, fit profiles & saved designs'),
            onTap: () => setState(() => view = 'delete'),
          ),
      ],
      if (view == 'delete') ...[
        const Text(
          'This permanently deletes your Luzige Fit account, cloud-synced fit profiles, saved looks, AI gallery renders, and sketchpad data. This action cannot be undone.',
          style: TextStyle(height: 1.45),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), backgroundColor: rose, foregroundColor: Colors.white),
          onPressed: () async {
            final nav = Navigator.of(context);
            try {
              await s.deleteAccount();
              if (mounted) nav.pop();
            } catch (e) {
              s.notify('$e');
            }
          },
          icon: const Icon(Icons.delete_forever),
          label: const Text('Permanently Delete My Account'),
        ),
        const SizedBox(height: 6),
        back(),
      ],
      if (view == 'terms') ...[
        const Text('Luzige Fit provides style inspiration, AI-assisted measurement estimates, and custom fitting workflows for the studio.'),
        const SizedBox(height: 8),
        const Text('Always review AI-generated measurements against a physical tape measure before final cutting on bespoke commissions.'),
        back(),
      ],
      if (view == 'privacy') ...[
        const Text('When signed in, your fit profiles, saved looks, AI gallery concepts, sketchpad, and unit preferences sync privately to your personal Luzige Fit account across devices.'),
        const SizedBox(height: 8),
        const Text('Your measurements and order records are shared with Luzige Couture only when you submit a custom fitting request.'),
        back(),
      ],
      if (view == 'help') ...[
        const Text('Tips for accurate AI Fit Studio scans', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        for (final t in const ['Stand straight in natural daylight wearing fitted clothing.', 'Add an optional side-profile photo for sharper bust/waist/hip depth.',
            'Save separate profiles for group or Aso-ebi orders in Fit Studio.'])
          Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $t')),
      ],
    ]));
  }
}

// Home: editorial US Prom hero, dark gold "Design your dream prom gown" card, style journey, lookbook, booking banner.
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../state.dart';
import '../ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  OutfitCategory? category; // null = For You

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final u = s.user!;
    final first = u.firstName;
    final catalog = s.allOutfits;
    final shown = category == null ? catalog : catalog.where((o) => o.category == category).toList();
    final String personalLine;
    if (s.orders.isNotEmpty) {
      final latest = s.orders.first;
      personalLine = 'Your ${latest.outfitName} is currently "${latest.stage}".';
    } else if (s.designPrefs.hasAny || s.favorites.isNotEmpty) {
      final bits = <String>[
        if (s.favorites.isNotEmpty) '${s.favorites.length} saved ${s.favorites.length == 1 ? 'look' : 'looks'}',
        if (s.designPrefs.hasAny) 'your sketch & preferences',
      ];
      personalLine = 'Ready whenever you are — ${bits.join(' and ')} saved to your atelier.';
    } else {
      personalLine = 'Your bespoke atelier is ready. Let’s create something unforgettable.';
    }

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      // Personalized Welcome Bar
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: gold.withValues(alpha: 0.35)),
          boxShadow: const [BoxShadow(color: Color(0x0D211D2B), blurRadius: 14, offset: Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            GestureDetector(onTap: () => s.go(AppTab.profile), child: userAvatar(u, size: 46)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  u.isGuest ? 'Welcome to Luzige Fit' : '${s.timeGreeting}, $first',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: display(19),
                ),
                const SizedBox(height: 2),
                Text(personalLine, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 12.5, height: 1.35)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 6, children: [
            _personalPill(Icons.straighten, s.activeProfile.label, () => s.go(AppTab.studio)),
            if (s.favorites.isNotEmpty) _personalPill(Icons.favorite, '${s.favorites.length} saved', () => s.go(AppTab.saved)),
            if (s.orders.isNotEmpty) _personalPill(Icons.shopping_bag_outlined, '${s.orders.length} ${s.orders.length == 1 ? 'order' : 'orders'}', () => s.go(AppTab.orders)),
            if (s.designPrefs.hasAny) _personalPill(Icons.brush, 'Design brief saved', s.openSketchpad),
          ]),
        ]),
      ),

      // Warm first-time welcome banner shown right after signing in
      if (s.showWelcomeBanner) ...[
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1625), Color(0xFF2D2317)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: gold.withValues(alpha: 0.6)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.auto_awesome, color: gold, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Welcome to Luzige Fit, $first!',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: s.dismissWelcomeBanner,
                icon: Icon(Icons.close, color: Colors.white.withValues(alpha: 0.7), size: 18),
              ),
            ]),
            const SizedBox(height: 6),
            Text(
              'We’ve set up ${s.activeProfile.label} for you. Pick where you’d like to begin:',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12.5, height: 1.4),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: const Color(0xFF14121A),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                  onPressed: () {
                    s.dismissWelcomeBanner();
                    s.go(AppTab.gallery);
                  },
                  child: const FittedBox(fit: BoxFit.scaleDown, child: Text('AI Gallery')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: goldLight,
                    side: BorderSide(color: gold.withValues(alpha: 0.55)),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                  onPressed: () {
                    s.dismissWelcomeBanner();
                    s.openSketchpad();
                  },
                  child: const FittedBox(fit: BoxFit.scaleDown, child: Text('Sketchpad')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                  onPressed: () {
                    s.dismissWelcomeBanner();
                    s.go(AppTab.studio);
                  },
                  child: const FittedBox(fit: BoxFit.scaleDown, child: Text('Scan Fit')),
                ),
              ),
            ]),
          ]),
        ),
      ],

      const SizedBox(height: 14),
      if (s.atelierSettings.announcement.isNotEmpty) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF7EE),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: gold.withValues(alpha: 0.55)),
          ),
          child: Row(children: [
            const Icon(Icons.campaign_outlined, color: amber, size: 19),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                s.atelierSettings.announcement,
                style: const TextStyle(color: dark, fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.35),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
      ],
      if (s.isAdmin) ...[
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => s.go(AppTab.tailorDesk),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF14121A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold.withValues(alpha: 0.6)),
            ),
            child: Row(children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: gold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(11)),
                child: const Icon(Icons.admin_panel_settings, color: gold, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Admin Studio Portal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5)),
                  Text(
                    '${s.orders.length} customer ${s.orders.length == 1 ? 'order' : 'orders'} · ${s.adminStyles.length} uploaded ${s.adminStyles.length == 1 ? 'style' : 'styles'}',
                    style: const TextStyle(color: goldLight, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ]),
              ),
              const Icon(Icons.chevron_right, color: goldLight),
            ]),
          ),
        ),
        const SizedBox(height: 12),
      ],
      // Hero
      ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: SizedBox(
          height: 410,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(heroImage, fit: BoxFit.cover, alignment: Alignment.topCenter),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0014121A), Color(0x6614121A), Color(0xF514121A)],
                  stops: [0.15, 0.45, 0.85],
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xDD14121A), borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withValues(alpha: 0.55))),
                child: const Text('Luzige Couture · US Prom', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: goldLight)),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Turn every head.\n1-of-1 bespoke couture.', style: display(28, color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  'US Prom gowns, pageant & red-carpet couture tailored to your exact AI-scanned measurements.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.84), height: 1.4, fontSize: 13.5),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: gold,
                        foregroundColor: const Color(0xFF14121A),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () => s.go(AppTab.gallery),
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: const FittedBox(fit: BoxFit.scaleDown, child: Text('AI Gallery', maxLines: 1)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: Colors.white,
                        foregroundColor: dark,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () => s.go(AppTab.book),
                      icon: const Icon(Icons.content_cut, size: 18),
                      label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Book fitting', maxLines: 1)),
                    ),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      ),

      const SizedBox(height: 16),

      // Dark gold "Design your dream prom gown" card connecting Gallery & Sketchpad
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF16131D), Color(0xFF2A2218)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: gold.withValues(alpha: 0.5)),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 6))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: gold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(11)),
              child: const Icon(Icons.auto_awesome, color: gold, size: 19),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'DESIGN YOUR DREAM PROM GOWN',
                style: TextStyle(color: goldLight, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Text('Design your dream prom gown', style: display(22, color: Colors.white)),
          const SizedBox(height: 6),
          Text(
            'Generate custom couture concepts in AI Studio Gallery or sketch your own gown with preferences & a photo moodboard.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  backgroundColor: gold,
                  foregroundColor: const Color(0xFF14121A),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: () => s.go(AppTab.gallery),
                icon: const Icon(Icons.auto_fix_high, size: 17),
                label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Studio Gallery', maxLines: 1)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  foregroundColor: goldLight,
                  side: BorderSide(color: gold.withValues(alpha: 0.6)),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: s.openSketchpad,
                icon: const Icon(Icons.brush, size: 17),
                label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Sketchpad', maxLines: 1)),
              ),
            ),
          ]),
        ]),
      ),

      const SizedBox(height: 16),
      _journey(s),
      const SizedBox(height: 26),
      Text(u.isGuest ? 'Find your next look' : 'Curated for $first', style: display(24)),
      const SizedBox(height: 12),
      SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final c in <OutfitCategory?>[null, ...OutfitCategory.values])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(c == null ? 'For You' : categoryLabel[c]!),
                selected: category == c,
                showCheckmark: false,
                onSelected: (_) => setState(() => category = c),
                selectedColor: purple,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: category == c ? Colors.white : dark),
                backgroundColor: Colors.white,
                side: const BorderSide(color: line),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      LookbookGrid(items: shown),
      const SizedBox(height: 8),
      // Booking banner
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: peach, borderRadius: BorderRadius.circular(26)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.storefront, color: amber),
          const SizedBox(height: 8),
          Text('Ready for your custom piece?', style: display(22)),
          const SizedBox(height: 6),
          Text(
            'Choose a lookbook gown, visualize a look in AI Studio Gallery, or attach your sketch & moodboard directly with ${houseAtelier.name}.',
            style: const TextStyle(color: Color(0xFF5B4636), height: 1.45),
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: dark, minimumSize: const Size(0, 50)),
            onPressed: () => s.go(AppTab.book),
            child: const Text('Book Your Fitting'),
          ),
        ]),
      ),
    ]);
  }

  /// "Your style journey": a checklist with a progress ring that always offers the next step.
  Widget _journey(AppState s) {
    final measured = s.profiles.any((p) => p.analysis != null || !(p.updatedAt == 'US Standard 2026' || p.updatedAt == 'Baseline profile' || p.updatedAt == 'New profile'));
    final steps = <(String, String, IconData, bool, VoidCallback)>[
      ('Get measured', 'Scan or set your measurements', Icons.straighten, measured, () => s.go(AppTab.studio)),
      ('Sketch or add preferences', 'Draw a gown, pick tags & moodboard', Icons.brush_outlined, s.designPrefs.hasAny, s.openSketchpad),
      ('Visualize in AI Studio Gallery', 'Generate a 1-of-1 prom gown concept', Icons.auto_awesome_outlined, s.generatedGallery.isNotEmpty, () => s.go(AppTab.gallery)),
      ('Book your custom fitting', 'Choose a style, fabric and event date', Icons.content_cut, s.orders.isNotEmpty, () => s.go(AppTab.book)),
    ];
    final done = steps.where((x) => x.$4).length;
    final next = steps.where((x) => !x.$4).firstOrNull;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: line),
        boxShadow: const [BoxShadow(color: Color(0x0F211D2B), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          SizedBox(
            width: 52,
            height: 52,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: done / steps.length),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => CircularProgressIndicator(
                    value: v,
                    strokeWidth: 6,
                    backgroundColor: lavender,
                    valueColor: const AlwaysStoppedAnimation(purple),
                    strokeCap: StrokeCap.round,
                  ),
                ),
              ),
              Text('$done/${steps.length}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
            ]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.user!.isGuest ? 'Your couture journey' : "${s.user!.firstName}'s couture journey", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(height: 2),
              Text(
                next == null ? 'All done. Your studio is ready for you.' : 'Next: ${next.$1.toLowerCase()}',
                style: const TextStyle(color: muted, fontSize: 12.5),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        for (final (title, sub, icon, ok, go) in steps)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: ok ? null : go,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: ok ? purple : lavender, borderRadius: BorderRadius.circular(10)),
                  child: Icon(ok ? Icons.check_rounded : icon, size: 17, color: ok ? Colors.white : purple),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: ok ? muted : dark,
                        decoration: ok ? TextDecoration.lineThrough : null,
                        decorationColor: muted,
                      ),
                    ),
                    Text(sub, style: const TextStyle(color: muted, fontSize: 11.5)),
                  ]),
                ),
                if (!ok) const Icon(Icons.chevron_right, color: muted, size: 20),
              ]),
            ),
          ),
        if (next != null) ...[
          const SizedBox(height: 8),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)), onPressed: next.$5, child: Text(next.$1)),
        ],
      ]),
    );
  }

  Widget _personalPill(IconData icon, String label, VoidCallback onTap) => Material(
        color: const Color(0xFFF6F2FA),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 13, color: purple),
              const SizedBox(width: 5),
              Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: dark)),
            ]),
          ),
        ),
      );
}

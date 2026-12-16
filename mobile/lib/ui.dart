// Shared colours and widgets: lookbook grid, outfit detail sheet, cut-sheet, order image.
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'state.dart';

const purple = Color(0xFF7654E8);
const purpleDark = Color(0xFF6442D6);
const gold = Color(0xFFC1A765);
const goldLight = Color(0xFFE5D39C);
const dark = Color(0xFF211D2B);
const bg = Color(0xFFFAF8FC);
const muted = Color(0xFF6E687B);
const lavender = Color(0xFFEAE3FF);
const peach = Color(0xFFFFE9D9);
const rose = Color(0xFFE11D48);
const amber = Color(0xFFB45309);
const line = Color(0x14211D2B);

/// True while a dark full-screen view is showing, so the browser phone frame draws a light status bar.
final darkStatusBar = ValueNotifier<bool>(false);

TextStyle display(double size, {Color color = dark}) =>
    TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: color, letterSpacing: -0.5, height: 1.1);
const eyebrow = TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: purple);

Widget card({required Widget child, EdgeInsets padding = const EdgeInsets.all(18), Color color = Colors.white}) => Container(
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22), border: Border.all(color: line)),
      child: child,
    );

/// Circular user avatar showing their Google photo when available, or a sleek dark-gold monogram.
Widget userAvatar(UserAccount u, {double size = 40}) {
  Widget fallback() => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1A1625), Color(0xFF2E2419)]),
          shape: BoxShape.circle,
          border: Border.all(color: gold.withValues(alpha: 0.75), width: 1.5),
        ),
        child: Text(
          u.initials,
          style: TextStyle(color: goldLight, fontWeight: FontWeight.w800, fontSize: size * 0.38, letterSpacing: 0.3),
        ),
      );
  if (u.photoUrl != null && u.photoUrl!.isNotEmpty) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: gold.withValues(alpha: 0.75), width: 1.5),
      ),
      child: ClipOval(
        child: Image.network(
          u.photoUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback(),
        ),
      ),
    );
  }
  return fallback();
}

/// Compact, friendly banner at the top of each screen: pastel card, icon, title, one short line,
/// and a rounded studio photo on the right. Optional extra content (stats) sits underneath.
Widget pageHeader(
  String title,
  String subtitle, {
  required String image,
  required IconData icon,
  String? eyebrow,
  Widget? trailing,
  Widget? child,
  Alignment focus = const Alignment(0, -0.3),
  bool inset = true,
  Color tint = lavender,
}) =>
    Padding(
      padding: inset ? const EdgeInsets.fromLTRB(16, 6, 16, 12) : const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: tint.withValues(alpha: 0.6), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, color: purple, size: 17),
                  ),
                  if (eyebrow != null) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        eyebrow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: purple, fontSize: 11.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 10),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(22)),
                const SizedBox(height: 3),
                Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 12.5, height: 1.35)),
                if (trailing != null) ...[const SizedBox(height: 10), trailing],
              ]),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: 84,
                height: 104,
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                  alignment: focus,
                  errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF14121A), child: Icon(Icons.auto_awesome, color: gold)),
                ),
              ),
            ),
          ]),
          if (child != null) ...[const SizedBox(height: 12), child],
        ]),
      ),
    );

/// Compact 1-tap `in | cm` toggle pill synced app-wide via AppState.
Widget unitTogglePill(AppState s) => Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: line),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final (isIn, label) in const [(true, 'in'), (false, 'cm')])
          GestureDetector(
            onTap: () => s.setUseInches(isIn),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: s.useInches == isIn ? purple : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: s.useInches == isIn ? Colors.white : muted,
                ),
              ),
            ),
          ),
      ]),
    );

/// A small frosted chip for banners (e.g. a rating or a count).
Widget bannerChip(IconData icon, String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: purple),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: dark, fontSize: 11.5, fontWeight: FontWeight.w700)),
      ]),
    );

Widget orderImage(OrderImage img, {BoxFit fit = BoxFit.cover}) {
  if (img.bytes != null) return Image.memory(img.bytes!, fit: fit);
  if (img.url != null && img.url!.isNotEmpty) {
    return Image.network(
      img.url!,
      fit: fit,
      errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF14121A), child: Center(child: Icon(Icons.auto_awesome, color: gold))),
    );
  }
  return Image.asset(
    img.asset ?? heroImage,
    fit: fit,
    errorBuilder: (_, _, _) => const ColoredBox(color: lavender, child: Center(child: Icon(Icons.checkroom, color: purple))),
  );
}

Widget outfitImage(Outfit o, {BoxFit fit = BoxFit.cover, Alignment alignment = Alignment.topCenter}) {
  if (o.imageBytes != null) {
    return Image.memory(o.imageBytes!, fit: fit, alignment: alignment);
  }
  if (o.imageUrl != null && o.imageUrl!.isNotEmpty) {
    return Image.network(
      o.imageUrl!,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, _, _) => const ColoredBox(color: lavender, child: Center(child: Icon(Icons.auto_awesome, color: purple))),
    );
  }
  return Image.asset(
    o.image,
    fit: fit,
    alignment: alignment,
    errorBuilder: (_, _, _) => const ColoredBox(color: lavender, child: Center(child: Icon(Icons.auto_awesome, color: purple))),
  );
}

/// Two staggered columns of outfit cards, like the web lookbook.
class LookbookGrid extends StatelessWidget {
  final List<Outfit> items;
  const LookbookGrid({super.key, required this.items});
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          const Icon(Icons.checkroom, size: 40, color: purple),
          const SizedBox(height: 10),
          Text('No looks match this category', style: display(17)),
          const SizedBox(height: 4),
          const Text('Select "For You" to browse the full Luzige Fit lookbook.', textAlign: TextAlign.center, style: TextStyle(color: muted)),
        ]),
      );
    }
    final left = [for (var i = 0; i < items.length; i += 2) items[i]];
    final right = [for (var i = 1; i < items.length; i += 2) items[i]];
    Widget col(List<Outfit> l) => Expanded(
          child: Column(children: [for (final o in l) Padding(padding: const EdgeInsets.only(bottom: 16), child: OutfitCard(outfit: o))]),
        );
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [col(left), const SizedBox(width: 12), col(right)]);
  }
}

class OutfitCard extends StatelessWidget {
  final Outfit outfit;
  const OutfitCard({super.key, required this.outfit});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final saved = s.favorites.contains(outfit.id);
    return GestureDetector(
      onTap: () => showOutfit(context, outfit),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: outfit.aspect,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(fit: StackFit.expand, children: [
              ColoredBox(color: Color(outfit.tint)),
              Hero(
                tag: 'outfit-${outfit.id}',
                child: outfitImage(outfit),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => s.toggleFavorite(outfit.id),
                    icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? rose : dark, size: 20),
                  ),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Text('${categoryLabel[outfit.category]} · ${outfit.leadTime}', style: const TextStyle(fontSize: 11, color: muted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(outfit.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: dark)),
        Text(outfit.priceLabel, style: const TextStyle(fontWeight: FontWeight.w700, color: purple, fontSize: 13)),
      ]),
    );
  }
}

void showOutfit(BuildContext context, Outfit o) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (c) {
      final s = AppScope.of(c);
      final saved = s.favorites.contains(o.id);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        maxChildSize: 0.95,
        builder: (c, scroll) => ListView(controller: scroll, padding: EdgeInsets.zero, children: [
          Stack(children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: Container(
                color: Color(o.tint),
                height: 380,
                width: double.infinity,
                child: Hero(tag: 'outfit-${o.id}', child: outfitImage(o)),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: IconButton(onPressed: () => Navigator.pop(c), icon: const Icon(Icons.close)),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${categoryLabel[o.category]!.toUpperCase()} · ${o.leadTime}', style: eyebrow),
              const SizedBox(height: 6),
              Text(o.name, style: display(28)),
              const SizedBox(height: 6),
              Text(o.priceLabel, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: purple)),
              const SizedBox(height: 12),
              Text(o.description, style: const TextStyle(color: muted, height: 1.5, fontSize: 15)),
              const SizedBox(height: 16),
              _kv('Fabric', o.fabric),
              _kv('Crafted by', '${houseAtelier.name} · ${houseAtelier.location}'),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: saved ? const Color(0xFF9F1239) : dark,
                      backgroundColor: saved ? const Color(0xFFFFE4EF) : null,
                    ),
                    onPressed: () {
                      s.toggleFavorite(o.id);
                      Navigator.pop(c);
                    },
                    icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
                    label: Text(saved ? 'Saved' : 'Save Look'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    onPressed: () {
                      Navigator.pop(c);
                      s.bookOutfit(o);
                    },
                    icon: const Icon(Icons.content_cut),
                    label: const Text('Book Fitting'),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      );
    },
  );
}

Widget _kv(String k, String v) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 96, child: Text(k, style: const TextStyle(color: muted, fontSize: 13))),
        Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: dark))),
      ]),
    );

/// The tailor's pattern cut-sheet for an order.
void showCutSheet(BuildContext context, TailoringOrder o) {
  final s = AppScope.of(context);
  final preferIn = s.useInches;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (c) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      builder: (c, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.all(22),
        children: [
          Row(children: [
            Expanded(child: Text('BESPOKE PATTERN CUT-SHEET · ${o.id}', style: eyebrow)),
            IconButton(onPressed: () => Navigator.pop(c), icon: const Icon(Icons.close)),
          ]),
          Text(o.outfitName, style: display(24)),
          const SizedBox(height: 4),
          Text('${o.atelierName} · Profile: ${o.fitProfileLabel} · Ordered ${o.createdAt}', style: const TextStyle(color: muted)),
          const SizedBox(height: 16),
          ClipRRect(borderRadius: BorderRadius.circular(18), child: SizedBox(height: 220, width: double.infinity, child: orderImage(o.image))),
          const SizedBox(height: 18),
          const Text('Garment Measurements', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          Table(
            border: TableBorder(horizontalInside: BorderSide(color: dark.withValues(alpha: 0.08))),
            columnWidths: const {0: FlexColumnWidth(1.3)},
            children: [
              TableRow(children: [
                const _Th('Dimension'),
                _Th(preferIn ? 'Imperial (in)' : 'Metric (cm)'),
                _Th(preferIn ? 'Metric (cm)' : 'Imperial (in)'),
              ]),
              for (final k in measurementKeys)
                TableRow(children: [
                  _Td(k, bold: true),
                  _Td(
                    preferIn
                        ? '${(o.measurements[k]! / 2.54).toStringAsFixed(1)} in'
                        : '${o.measurements[k]!.toStringAsFixed(1)} cm',
                    bold: true,
                  ),
                  _Td(
                    preferIn
                        ? '${o.measurements[k]!.toStringAsFixed(1)} cm'
                        : '${(o.measurements[k]! / 2.54).toStringAsFixed(1)} in',
                  ),
                ]),
            ],
          ),
          const SizedBox(height: 18),
          _kv('Fabric', o.fabricChoice),
          _kv('Event date', '${o.eventDate ?? 'Standard turnaround'}${o.isRushOrder ? ' (Rush)' : ''}'),
          _kv('Fitting slot', o.appointmentSlot ?? 'Measurements attached'),
          _kv('Payment', o.paymentStatus),
          _kv('Client notes', o.fabricNote),
          if (o.tailorGuidance != null) _kv('AI notes', o.tailorGuidance!),
          if (o.designSummary != null && o.designSummary!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF7EE),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: gold.withValues(alpha: 0.45)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('SKETCHPAD & PREFERENCES SUMMARY', style: TextStyle(color: amber, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                const SizedBox(height: 6),
                Text(o.designSummary!, style: const TextStyle(fontSize: 13, color: dark, height: 1.45)),
              ]),
            ),
          ],
          if (o.moodboard.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Client Moodboard Photos', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 8),
            for (final m in o.moodboard)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(m.bytes, height: 160, width: double.infinity, fit: BoxFit.cover)),
                  if (m.caption.trim().isNotEmpty)
                    Padding(padding: const EdgeInsets.only(top: 4), child: Text(m.caption, style: const TextStyle(color: muted, fontSize: 12.5))),
                ]),
              ),
          ],
        ],
      ),
    ),
  );
}

class _Th extends StatelessWidget {
  final String t;
  const _Th(this.t);
  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(t, style: const TextStyle(fontSize: 12, color: muted, fontWeight: FontWeight.w700)));
}

class _Td extends StatelessWidget {
  final String t;
  final bool bold;
  const _Td(this.t, {this.bold = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(t, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: dark)),
      );
}

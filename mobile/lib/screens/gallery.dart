// AI Studio Gallery: visualize custom prom & gala gowns with watermark-free Flux AI, tap trending US prom ideas, or order featured Luzige couture.
import 'package:material_ui/material_ui.dart';

import '../ai.dart';
import '../models.dart';
import '../state.dart';
import '../ui.dart';

const _promPresets = [
  'Emerald green satin off-shoulder mermaid prom gown with Swarovski crystals and a sweeping train',
  'Royal blue corset gown with high leg slit and celestial crystal constellation beading',
  'Champagne gold sparkly sleeveless trumpet evening dress with asymmetrical sheer organza back',
  'Ruby red strapless velvet ballgown with structured corset boning and hidden pockets',
  'Lavender Stretch Mikado gala dress with sculpted floral shoulder drape and pearl accents',
  'Onyx black feather-trimmed sheer backless column gown with starry shimmer',
];

const _colors = ['Emerald Green', 'Royal Blue', 'Champagne Gold', 'Ruby Red', 'Lavender', 'Onyx Black', 'Ivory Pearl'];
const _silhouettes = ['Mermaid / Trumpet', 'Ballgown', 'High-Slit Corset', 'A-Line Couture', 'Sleek Column'];
const _fabrics = ['Silk Satin & Organza', 'Stretch Mikado', 'Liquid Velvet', 'Beaded Lace & Tulle', 'Crystal Mesh'];
const _accents = ['Swarovski Crystals', 'Feather Trim', 'Pearl Appliqué', 'Sheer Illusion Back', 'Dramatic Train'];

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final _promptCtrl = TextEditingController();
  String _color = _colors.first;
  String _silhouette = _silhouettes.first;
  String _fabric = _fabrics.first;
  String _accent = _accents.first;
  bool _generating = false;

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate(AppState s, [String? preset]) async {
    final text = (preset ?? _promptCtrl.text).trim();
    if (text.isEmpty) {
      s.notify('Describe your dream gown or tap one of the trending prom ideas.');
      return;
    }
    if (preset != null) _promptCtrl.text = preset;
    setState(() => _generating = true);

    try {
      final bytes = await generateGownImage(
        prompt: text,
        color: _color,
        silhouette: _silhouette,
        fabric: _fabric,
        accent: _accent,
      );
      if (!mounted) return;
      s.addGalleryItem(GalleryItem(
        id: 'gen-${DateTime.now().millisecondsSinceEpoch}',
        prompt: text,
        imageBytes: bytes,
        timestamp: 'Just now · Luzige AI Studio',
        likes: 1,
      ));
      s.notify('Couture gown rendered! Tap Order to commission this look.');
    } on AiError catch (e) {
      if (mounted) s.notify(e.message);
    } catch (_) {
      if (mounted) s.notify('Could not render gown right now. Please try again.');
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Widget _selector(String label, String value, List<String> options, ValueChanged<String> onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: goldLight, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        dropdownColor: const Color(0xFF1D1A26),
        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
        iconEnabledColor: gold,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: const Color(0xFF1A1724),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: gold.withValues(alpha: 0.35))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: gold, width: 1.5)),
        ),
        items: [for (final o in options) DropdownMenuItem(value: o, child: Text(o, overflow: TextOverflow.ellipsis))],
        onChanged: (v) { if (v != null) onChanged(v); },
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final allItems = [...s.generatedGallery, ...s.allFeaturedGallery];

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 28), children: [
      // Dark gold couture generator card
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF121018),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: gold.withValues(alpha: 0.35)),
          boxShadow: const [BoxShadow(color: Color(0x2A000000), blurRadius: 20, offset: Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: gold.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.auto_awesome, color: gold, size: 14),
              SizedBox(width: 6),
              Text('LUZIGE AI STUDIO GALLERY', style: TextStyle(color: gold, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1)),
            ]),
          ),
          const SizedBox(height: 12),
          Text(
            s.user?.isGuest == false ? 'Design Your Dream Gown, ${s.user!.firstName}' : 'Visualize Your Dream Prom Gown',
            style: display(24, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            'Describe a dress, pick your colour, silhouette, fabric & accents, or tap a trending US prom idea below.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.74), fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _promptCtrl,
            maxLines: 2,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'e.g. Emerald satin corset gown with high slit & pearl drape...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 13),
              filled: true,
              fillColor: const Color(0xFF1A1724),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: gold.withValues(alpha: 0.35))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: gold, width: 1.5)),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _selector('COLOUR', _color, _colors, (v) => setState(() => _color = v))),
            const SizedBox(width: 10),
            Expanded(child: _selector('SILHOUETTE', _silhouette, _silhouettes, (v) => setState(() => _silhouette = v))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _selector('FABRIC', _fabric, _fabrics, (v) => setState(() => _fabric = v))),
            const SizedBox(width: 10),
            Expanded(child: _selector('ACCENTS', _accent, _accents, (v) => setState(() => _accent = v))),
          ]),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: gold,
              foregroundColor: const Color(0xFF121018),
            ),
            onPressed: _generating ? null : () => _generate(s),
            icon: _generating
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF121018)))
                : const Icon(Icons.auto_fix_high, size: 19),
            label: Text(_generating ? 'Visualizing Couture Look...' : 'Generate Custom Gown'),
          ),
          const SizedBox(height: 16),
          const Text('TRENDING US PROM IDEAS (ONE TAP)', style: TextStyle(color: goldLight, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final idea in _promPresets)
              Material(
                color: const Color(0xFF242031),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: gold.withValues(alpha: 0.4))),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _generating ? null : () => _generate(s, idea),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.bolt, size: 14, color: gold),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          idea.length > 52 ? '${idea.substring(0, 52)}…' : idea,
                          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
          ]),
        ]),
      ),

      const SizedBox(height: 20),
      Row(children: [
        Expanded(child: Text('Couture Lookbook & Renders', style: display(21))),
        Text('${allItems.length} designs', style: const TextStyle(color: muted, fontSize: 12.5, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 12),

      for (final item in allItems)
        Builder(builder: (context) {
          final isGenerated = item.id.startsWith('gen-');
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: card(
              padding: EdgeInsets.zero,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                  child: AspectRatio(
                    aspectRatio: 4 / 5,
                    child: Stack(fit: StackFit.expand, children: [
                      const ColoredBox(color: Color(0xFFF3EFE6)),
                      if (item.imageBytes != null)
                        Image.memory(item.imageBytes!, fit: BoxFit.cover, alignment: Alignment.topCenter)
                      else if (item.imageAsset != null)
                        Image.asset(item.imageAsset!, fit: BoxFit.cover, alignment: Alignment.topCenter)
                      else if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                        Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          loadingBuilder: (_, child, p) => p == null
                              ? child
                              : const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                                  CircularProgressIndicator(color: gold),
                                  SizedBox(height: 10),
                                  Text('Rendering AI couture gown...', style: TextStyle(color: muted, fontSize: 12.5, fontWeight: FontWeight.w600)),
                                ])),
                          errorBuilder: (_, _, _) => Container(
                            color: const Color(0xFF1A1724),
                            padding: const EdgeInsets.all(24),
                            alignment: Alignment.center,
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.auto_awesome, color: gold, size: 36),
                              const SizedBox(height: 10),
                              Text(item.prompt, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        )
                      else
                        Container(
                          color: const Color(0xFF1A1724),
                          padding: const EdgeInsets.all(24),
                          alignment: Alignment.center,
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.auto_awesome, color: gold, size: 36),
                            const SizedBox(height: 10),
                            Text(item.prompt, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: const Color(0xFF14121A)),
                              onPressed: _generating ? null : () => _generate(s, item.prompt),
                              icon: const Icon(Icons.refresh, size: 17),
                              label: const Text('Re-render Gown'),
                            ),
                          ]),
                        ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: const Color(0xCC121018), borderRadius: BorderRadius.circular(20)),
                          child: Text(item.timestamp, style: const TextStyle(color: goldLight, fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Material(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => setState(() => s.toggleGalleryLike(item)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(item.saved ? Icons.favorite : Icons.favorite_border, color: item.saved ? rose : dark, size: 17),
                                  const SizedBox(width: 4),
                                  Text('${item.likes}', style: const TextStyle(color: dark, fontSize: 12, fontWeight: FontWeight.w800)),
                                ]),
                              ),
                            ),
                          ),
                          if (isGenerated) ...[
                            const SizedBox(width: 6),
                            Material(
                              color: const Color(0xCC121018),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Report inappropriate AI image',
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                                padding: EdgeInsets.zero,
                                onPressed: () {
                                  s.removeGalleryItem(item.id);
                                  s.notify('AI image reported and removed from your studio.');
                                },
                                icon: const Icon(Icons.flag_outlined, color: Colors.white, size: 17),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Material(
                              color: const Color(0xCC121018),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: 'Discard render',
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                                padding: EdgeInsets.zero,
                                onPressed: () => s.removeGalleryItem(item.id),
                                icon: const Icon(Icons.delete_outline, color: Colors.white, size: 18),
                              ),
                            ),
                          ],
                        ]),
                      ),
                    ]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.prompt, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: dark, height: 1.35)),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        backgroundColor: dark,
                        foregroundColor: goldLight,
                      ),
                      onPressed: () => s.orderGalleryDesign(item),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: const Text('Order This Custom Dress'),
                    ),
                    if (isGenerated) ...[
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              backgroundColor: item.saved ? lavender.withValues(alpha: 0.65) : Colors.white,
                              foregroundColor: item.saved ? purple : dark,
                              side: BorderSide(color: item.saved ? purple : line),
                            ),
                            onPressed: () => setState(() => s.toggleGalleryLike(item)),
                            icon: Icon(item.saved ? Icons.bookmark : Icons.bookmark_border, size: 17),
                            label: Text(item.saved ? 'Saved to Profile' : 'Save to Profile'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            foregroundColor: rose,
                            side: BorderSide(color: rose.withValues(alpha: 0.4)),
                          ),
                          onPressed: () => s.removeGalleryItem(item.id),
                          icon: const Icon(Icons.delete_outline, size: 17),
                          label: const Text('Discard'),
                        ),
                      ]),
                    ],
                  ]),
                ),
              ]),
            ),
          );
        }),
    ]);
  }
}

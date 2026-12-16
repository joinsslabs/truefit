// Effortless AI-enabled Sketchpad (Mirror Symmetry, 1-tap dress stamps, AI Auto-Sketch, Sketch-to-Couture AI),
// style preferences ("I love" / "Please avoid" tags + notes), and photo moodboard.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../ai.dart';
import '../models.dart';
import '../state.dart';
import '../ui.dart';

const _palette = [
  Color(0xFFC1A765), // Luzige Gold
  Color(0xFF14121A), // Onyx
  Color(0xFF7654E8), // Royal Violet
  Color(0xFFD90429), // Crimson Red
  Color(0xFF0F4C81), // Sapphire Blue
  Color(0xFF0B6E4F), // Emerald Green
  Color(0xFFE8A0AC), // Rose Blush
  Color(0xFFFFFFFF), // Pure White
];

const _popularLikes = [
  'Corset Boning',
  'High Slit',
  'Mermaid Silhouette',
  'Sparkly Crystals',
  'Off-The-Shoulder',
  'Dramatic Train',
  'Cowl Neckline',
  'Sheer Illusion Mesh',
  'Stretch Mikado',
  'Silk Charmeuse',
  'Feather Accents',
  'Open Back',
];

const _popularDislikes = [
  'No Itchy Lace',
  'No Puffy Sleeves',
  'No Deep Back',
  'No High Slit',
  'Avoid Stiff Fabrics',
  'No Heavy Trains',
  'No High Necklines',
  'No Strapless',
];

const _stampItems = <(String id, String label, IconData icon)>[
  ('sweetheart', 'Sweetheart', Icons.favorite_border),
  ('off_shoulder', 'Off-Shoulder', Icons.checkroom),
  ('v_neck', 'Deep V-Neck', Icons.change_history),
  ('halter', 'Halter Neck', Icons.architecture),
  ('corset', 'Corset Boning', Icons.grid_on),
  ('belt', 'Crystal Belt', Icons.auto_awesome),
  ('mermaid', 'Mermaid Skirt', Icons.waves),
  ('ballgown', 'Ballgown Skirt', Icons.wb_sunny_outlined),
  ('slit', 'High Leg Slit', Icons.content_cut),
  ('sleeves', 'Cape Sleeves', Icons.air),
  ('train', 'Dramatic Train', Icons.gesture),
];

class SketchpadScreen extends StatefulWidget {
  const SketchpadScreen({super.key});
  @override
  State<SketchpadScreen> createState() => _SketchpadScreenState();
}

class _SketchpadScreenState extends State<SketchpadScreen> {
  int _section = 0; // 0 = Sketchpad, 1 = Preferences, 2 = Moodboard
  Color _color = _palette.first;
  double _brush = 4.5;
  bool _eraser = false;
  bool _mirror = true; // Symmetry ON by default so anyone can draw balanced gowns effortlessly
  double _canvasWidth = 320;
  SketchStroke? _activeStroke;
  SketchStroke? _activeMirrorStroke;

  final _canvasKey = GlobalKey();
  final _aiIdeaCtrl = TextEditingController();
  final _likeInput = TextEditingController();
  final _dislikeInput = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _notesLoaded = false;

  bool _renderingAi = false;
  SketchCoutureResult? _aiResult;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_notesLoaded) {
      _notesCtrl.text = AppScope.of(context).designPrefs.notes;
      _notesLoaded = true;
    }
  }

  @override
  void dispose() {
    _aiIdeaCtrl.dispose();
    _likeInput.dispose();
    _dislikeInput.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Offset _mirrorPt(Offset p) => Offset((_canvasWidth - p.dx).clamp(0, _canvasWidth), p.dy);

  void _addCustomTag(AppState s, bool isLike) {
    final ctrl = isLike ? _likeInput : _dislikeInput;
    final val = ctrl.text.trim();
    if (val.isEmpty) return;
    final list = isLike ? s.designPrefs.likes : s.designPrefs.dislikes;
    if (!list.contains(val)) {
      setState(() => list.add(val));
      s.saveDesignPrefs();
    }
    ctrl.clear();
  }

  Future<void> _addMoodPhoto(AppState s) async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 82);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (!mounted) return;
    setState(() {
      s.designPrefs.moodboard.insert(
        0,
        MoodboardPhoto(id: 'mb-${DateTime.now().millisecondsSinceEpoch}', bytes: bytes, caption: ''),
      );
    });
    s.saveDesignPrefs();
    s.notify('Reference photo added to your moodboard.');
  }

  /// Drops crisp mannequin-aligned couture strokes onto the canvas in 1 tap.
  void _applyStamp(AppState s, String id, {Color? overrideColor, bool silent = false}) {
    final prefs = s.designPrefs;
    final cx = _canvasWidth / 2;
    final cVal = (overrideColor ?? _color).toARGB32();
    final w = _brush.clamp(3.0, 6.0);

    SketchStroke mk(List<Offset> pts, {double? width}) =>
        SketchStroke(points: pts, colorValue: cVal, width: width ?? w);

    final added = <SketchStroke>[];
    switch (id) {
      case 'sweetheart':
        added.add(mk([
          Offset(cx - 28, 86),
          Offset(cx - 18, 76),
          Offset(cx - 8, 78),
          Offset(cx, 90),
          Offset(cx + 8, 78),
          Offset(cx + 18, 76),
          Offset(cx + 28, 86),
        ]));
        break;
      case 'off_shoulder':
        added.add(mk([
          Offset(cx - 46, 86),
          Offset(cx - 32, 76),
          Offset(cx - 14, 82),
          Offset(cx, 85),
          Offset(cx + 14, 82),
          Offset(cx + 32, 76),
          Offset(cx + 46, 86),
        ]));
        added.add(mk([Offset(cx - 46, 86), Offset(cx - 42, 98), Offset(cx - 28, 92)]));
        added.add(mk([Offset(cx + 46, 86), Offset(cx + 42, 98), Offset(cx + 28, 92)]));
        break;
      case 'v_neck':
        added.add(mk([
          Offset(cx - 28, 66),
          Offset(cx - 16, 92),
          Offset(cx, 118),
          Offset(cx + 16, 92),
          Offset(cx + 28, 66),
        ]));
        break;
      case 'halter':
        added.add(mk([Offset(cx - 7, 56), Offset(cx - 26, 92), Offset(cx - 20, 144)]));
        added.add(mk([Offset(cx + 7, 56), Offset(cx + 26, 92), Offset(cx + 20, 144)]));
        added.add(mk([Offset(cx - 9, 56), Offset(cx, 60), Offset(cx + 9, 56)]));
        break;
      case 'corset':
        added.add(mk([Offset(cx - 25, 86), Offset(cx - 20, 146)], width: w * 0.85));
        added.add(mk([Offset(cx + 25, 86), Offset(cx + 20, 146)], width: w * 0.85));
        added.add(mk([Offset(cx - 12, 88), Offset(cx - 10, 147)], width: w * 0.7));
        added.add(mk([Offset(cx + 12, 88), Offset(cx + 10, 147)], width: w * 0.7));
        added.add(mk([Offset(cx, 92), Offset(cx, 148)], width: w * 0.7));
        added.add(mk([Offset(cx - 20, 146), Offset(cx, 156), Offset(cx + 20, 146)]));
        break;
      case 'belt':
        added.add(mk([Offset(cx - 24, 144), Offset(cx, 149), Offset(cx + 24, 144)], width: w * 1.25));
        added.add(mk([Offset(cx - 22, 150), Offset(cx, 154), Offset(cx + 22, 150)], width: w * 0.8));
        break;
      case 'mermaid':
        prefs.mannequinGuide = 'mermaid';
        added.add(mk([
          Offset(cx - 22, 148),
          Offset(cx - 35, 182),
          Offset(cx - 24, 224),
          Offset(cx - 50, 272),
          Offset(cx - 68, 308),
          Offset(cx, 314),
          Offset(cx + 68, 308),
          Offset(cx + 50, 272),
          Offset(cx + 24, 224),
          Offset(cx + 35, 182),
          Offset(cx + 22, 148),
        ]));
        break;
      case 'ballgown':
        prefs.mannequinGuide = 'gown';
        added.add(mk([
          Offset(cx - 22, 148),
          Offset(cx - 58, 195),
          Offset(cx - 88, 256),
          Offset(cx - 98, 308),
          Offset(cx, 316),
          Offset(cx + 98, 308),
          Offset(cx + 88, 256),
          Offset(cx + 58, 195),
          Offset(cx + 22, 148),
        ]));
        break;
      case 'slit':
        added.add(mk([
          Offset(cx + 20, 196),
          Offset(cx + 28, 242),
          Offset(cx + 38, 308),
        ]));
        added.add(mk([
          Offset(cx + 20, 196),
          Offset(cx + 12, 248),
          Offset(cx + 10, 308),
        ]));
        break;
      case 'sleeves':
        added.add(mk([
          Offset(cx - 34, 68),
          Offset(cx - 62, 118),
          Offset(cx - 72, 200),
          Offset(cx - 56, 260),
        ]));
        added.add(mk([
          Offset(cx + 34, 68),
          Offset(cx + 62, 118),
          Offset(cx + 72, 200),
          Offset(cx + 56, 260),
        ]));
        break;
      case 'train':
        added.add(mk([
          Offset(cx + 56, 274),
          Offset(cx + 98, 296),
          Offset(cx + 122, 316),
          Offset(cx + 52, 318),
        ]));
        break;
    }

    if (added.isEmpty) return;
    setState(() {
      _eraser = false;
      prefs.strokes.addAll(added);
    });
    s.saveDesignPrefs();
    if (!silent) {
      final label = _stampItems.firstWhere((x) => x.$1 == id, orElse: () => (id, id, Icons.brush)).$2;
      s.notify('Added $label to your sketch.');
    }
  }

  /// Instant AI Auto-Sketch: parses natural-language dress description, chooses matching palette color,
  /// stamps matching neckline/bodice/skirt/details onto the canvas, and adds matching preference tags!
  void _aiAutoSketch(AppState s) {
    final text = _aiIdeaCtrl.text.trim();
    if (text.isEmpty) {
      return s.notify('Type a quick idea first, e.g. "emerald off-shoulder mermaid with high slit".');
    }
    final q = text.toLowerCase();

    // Detect color
    Color chosen = _color;
    if (q.contains('emerald') || q.contains('green')) {
      chosen = const Color(0xFF0B6E4F);
    } else if (q.contains('blue') || q.contains('sapphire') || q.contains('navy') || q.contains('royal')) {
      chosen = const Color(0xFF0F4C81);
    } else if (q.contains('red') || q.contains('ruby') || q.contains('crimson') || q.contains('burgundy')) {
      chosen = const Color(0xFFD90429);
    } else if (q.contains('purple') || q.contains('violet') || q.contains('lavender') || q.contains('lilac')) {
      chosen = const Color(0xFF7654E8);
    } else if (q.contains('pink') || q.contains('rose') || q.contains('blush')) {
      chosen = const Color(0xFFE8A0AC);
    } else if (q.contains('black') || q.contains('onyx')) {
      chosen = const Color(0xFF14121A);
    } else if (q.contains('gold') || q.contains('champagne')) {
      chosen = const Color(0xFFC1A765);
    }

    setState(() {
      _color = chosen;
      _eraser = false;
      s.designPrefs.strokes.clear();
    });

    // Neckline
    if (q.contains('off-shoulder') || q.contains('off shoulder')) {
      _applyStamp(s, 'off_shoulder', overrideColor: chosen, silent: true);
    } else if (q.contains('halter')) {
      _applyStamp(s, 'halter', overrideColor: chosen, silent: true);
    } else if (q.contains('v-neck') || q.contains('v neck') || q.contains('plunge')) {
      _applyStamp(s, 'v_neck', overrideColor: chosen, silent: true);
    } else {
      _applyStamp(s, 'sweetheart', overrideColor: chosen, silent: true);
    }

    // Bodice / waist
    _applyStamp(s, 'corset', overrideColor: chosen, silent: true);
    if (q.contains('belt') || q.contains('crystal') || q.contains('pearl') || q.contains('sparkl') || q.contains('bead')) {
      _applyStamp(s, 'belt', overrideColor: const Color(0xFFC1A765), silent: true);
    }

    // Skirt silhouette
    if (q.contains('ballgown') || q.contains('ball gown') || q.contains('princess') || q.contains('a-line')) {
      _applyStamp(s, 'ballgown', overrideColor: chosen, silent: true);
    } else {
      _applyStamp(s, 'mermaid', overrideColor: chosen, silent: true);
    }

    // Extras
    if (q.contains('slit')) _applyStamp(s, 'slit', overrideColor: chosen, silent: true);
    if (q.contains('cape') || q.contains('sleeve')) _applyStamp(s, 'sleeves', overrideColor: chosen, silent: true);
    if (q.contains('train') || q.contains('sweep')) _applyStamp(s, 'train', overrideColor: chosen, silent: true);

    s.notify('Base sketch drawn! Tweak with your finger or tap "Turn Sketch into Real Gown (AI)".');
  }

  Future<Uint8List?> _captureCanvasPng() async {
    try {
      final boundary = _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final img = await boundary.toImage(pixelRatio: 2.0);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> _turnSketchIntoCouture(AppState s) async {
    final prefs = s.designPrefs;
    if (prefs.strokes.isEmpty && _aiIdeaCtrl.text.trim().isEmpty && prefs.likes.isEmpty) {
      return s.notify('Tap a dress stamp, draw a quick outline, or type a short idea first.');
    }
    setState(() => _renderingAi = true);
    try {
      final png = prefs.strokes.isNotEmpty ? await _captureCanvasPng() : null;
      final res = await sketchToCouture(
        sketchPng: png,
        mannequinGuide: prefs.mannequinGuide,
        prompt: _aiIdeaCtrl.text.trim(),
        likes: prefs.likes,
        dislikes: prefs.dislikes,
        notes: _notesCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() => _aiResult = res);
      s.notify('AI turned your sketch into "${res.gownTitle}"!');
    } on AiError catch (e) {
      if (mounted) s.notify(e.message);
    } catch (_) {
      if (mounted) s.notify('Could not render couture gown from sketch. Please try again.');
    } finally {
      if (mounted) setState(() => _renderingAi = false);
    }
  }

  void _applyAiBriefToPrefs(AppState s, SketchCoutureResult res) {
    final prefs = s.designPrefs;
    for (final tag in res.suggestedTags) {
      if (tag.trim().isNotEmpty && !prefs.likes.contains(tag.trim())) {
        prefs.likes.add(tag.trim());
      }
    }
    final addition = 'AI Sketch Brief (${res.gownTitle}): ${res.tailorBrief} Recommended fabric: ${res.suggestedFabric}.';
    if (!_notesCtrl.text.contains(res.gownTitle)) {
      _notesCtrl.text = _notesCtrl.text.trim().isEmpty ? addition : '${_notesCtrl.text.trim()}\n\n$addition';
      prefs.notes = _notesCtrl.text;
    }
    s.saveDesignPrefs();
    setState(() {});
    s.notify('AI tailor brief & style tags added to your preferences!');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final prefs = s.designPrefs;

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 28), children: [
      // Dark gold header
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF14121A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: gold.withValues(alpha: 0.35)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: gold.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.auto_awesome, color: gold, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('AI Sketchpad & Moodboard', style: display(20, color: Colors.white)),
                Text(
                  s.cloudWorkspaceSynced
                      ? 'Cloud synced · Draw, stamp, or let AI turn your sketch into a real gown.'
                      : 'Tap dress stamps, draw with symmetry, or turn your sketch into a real gown with AI.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 12),
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            _tabBtn(0, Icons.draw, 'AI Sketch'),
            const SizedBox(width: 6),
            _tabBtn(1, Icons.favorite_outline, 'Preferences'),
            const SizedBox(width: 6),
            _tabBtn(2, Icons.photo_library_outlined, 'Moodboard (${prefs.moodboard.length})'),
          ]),
        ]),
      ),

      const SizedBox(height: 14),

      if (_section == 0) _buildSketchpad(s, prefs),
      if (_section == 1) _buildPreferences(s, prefs),
      if (_section == 2) _buildMoodboard(s, prefs),

      const SizedBox(height: 16),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: gold,
          foregroundColor: const Color(0xFF14121A),
        ),
        onPressed: () {
          prefs.notes = _notesCtrl.text;
          s.saveDesignPrefs();
          s.go(AppTab.book);
          s.notify('Sketch, preferences & moodboard ready for your order.');
        },
        icon: const Icon(Icons.check_circle_outline),
        label: const Text('Save & Attach to Custom Order'),
      ),
    ]);
  }

  Widget _tabBtn(int idx, IconData icon, String label) {
    final active = _section == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _section = idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? gold : const Color(0xFF231F2E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? gold : gold.withValues(alpha: 0.25)),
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

  Widget _buildSketchpad(AppState s, DesignPreferences prefs) {
    Widget guideBtn(String id, String label) {
      final active = prefs.mannequinGuide == id;
      return Expanded(
        child: Material(
          color: active ? dark : const Color(0xFFF2EFF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: active ? dark : const Color(0x26211D2B)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() => prefs.mannequinGuide = id);
              s.saveDesignPrefs();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: active ? Colors.white : dark),
              ),
            ),
          ),
        ),
      );
    }

    return Column(children: [
      // AI Quick-Start Bar
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFBF7EE),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withValues(alpha: 0.55)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.auto_fix_high, size: 16, color: amber),
            SizedBox(width: 6),
            Text('AI SKETCH ASSIST — NO DRAWING SKILLS NEEDED', style: TextStyle(color: amber, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.7)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _aiIdeaCtrl,
                onSubmitted: (_) => _aiAutoSketch(s),
                decoration: const InputDecoration(
                  isDense: true,
                  fillColor: Colors.white,
                  filled: true,
                  hintText: 'e.g. Emerald off-shoulder mermaid with high slit...',
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: goldLight, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
              onPressed: () => _aiAutoSketch(s),
              icon: const Icon(Icons.bolt, size: 16),
              label: const Text('Sketch'),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: 12),

      card(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Guide + Mirror Symmetry toggle
          Row(children: [
            const Expanded(child: Text('Mannequin & Symmetry', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: dark))),
            GestureDetector(
              onTap: () => setState(() => _mirror = !_mirror),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _mirror ? purple : const Color(0xFFF2EFF7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.flip, size: 14, color: _mirror ? Colors.white : muted),
                  const SizedBox(width: 4),
                  Text(
                    _mirror ? 'Mirror: ON' : 'Mirror: OFF',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _mirror ? Colors.white : dark),
                  ),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            guideBtn('gown', 'Gown Guide'),
            const SizedBox(width: 8),
            guideBtn('mermaid', 'Mermaid Guide'),
            const SizedBox(width: 8),
            guideBtn('blank', 'Blank Canvas'),
          ]),
          const SizedBox(height: 10),

          // 1-Tap Couture Part Stamps
          const Text('1-Tap Dress Stamps (tap to build your gown)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5, color: muted)),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _stampItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) {
                final st = _stampItems[i];
                return ActionChip(
                  avatar: Icon(st.$3, size: 15, color: purple),
                  label: Text(st.$2, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: dark)),
                  backgroundColor: const Color(0xFFF6F3FC),
                  side: BorderSide(color: purple.withValues(alpha: 0.25)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  onPressed: () => _applyStamp(s, st.$1),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Interactive canvas wrapped in RepaintBoundary so AI can inspect the exact sketch
          LayoutBuilder(
            builder: (context, constraints) {
              _canvasWidth = constraints.maxWidth;
              return ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: RepaintBoundary(
                  key: _canvasKey,
                  child: Container(
                    height: 330,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0x26211D2B), width: 1.5),
                    ),
                    child: GestureDetector(
                      onPanStart: (d) {
                        final cVal = _eraser ? 0xFFFFFFFF : _color.toARGB32();
                        final w = _eraser ? _brush * 2.2 : _brush;
                        setState(() {
                          _activeStroke = SketchStroke(points: [d.localPosition], colorValue: cVal, width: w, isEraser: _eraser);
                          _activeMirrorStroke = (_mirror && !_eraser)
                              ? SketchStroke(points: [_mirrorPt(d.localPosition)], colorValue: cVal, width: w)
                              : null;
                        });
                      },
                      onPanUpdate: (d) {
                        if (_activeStroke == null) return;
                        setState(() {
                          _activeStroke = SketchStroke(
                            points: [..._activeStroke!.points, d.localPosition],
                            colorValue: _activeStroke!.colorValue,
                            width: _activeStroke!.width,
                            isEraser: _activeStroke!.isEraser,
                          );
                          if (_activeMirrorStroke != null) {
                            _activeMirrorStroke = SketchStroke(
                              points: [..._activeMirrorStroke!.points, _mirrorPt(d.localPosition)],
                              colorValue: _activeMirrorStroke!.colorValue,
                              width: _activeMirrorStroke!.width,
                            );
                          }
                        });
                      },
                      onPanEnd: (_) {
                        if (_activeStroke == null) return;
                        setState(() {
                          prefs.strokes.add(_activeStroke!);
                          if (_activeMirrorStroke != null) prefs.strokes.add(_activeMirrorStroke!);
                          _activeStroke = null;
                          _activeMirrorStroke = null;
                        });
                        s.saveDesignPrefs();
                      },
                      child: CustomPaint(
                        painter: _SketchPainter(
                          guide: prefs.mannequinGuide,
                          showSymmetryAxis: _mirror,
                          strokes: [
                            ...prefs.strokes,
                            ?_activeStroke,
                            ?_activeMirrorStroke,
                          ],
                        ),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // 8 Colours
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final c in _palette)
              GestureDetector(
                onTap: () => setState(() {
                  _color = c;
                  _eraser = false;
                }),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (!_eraser && _color == c) ? purple : const Color(0x44211D2B),
                      width: (!_eraser && _color == c) ? 3 : 1.5,
                    ),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 10),

          // Brush size + Eraser + Undo + Clear
          Row(children: [
            const Text('Brush', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: muted)),
            Expanded(
              child: Slider(
                min: 2,
                max: 16,
                value: _brush,
                activeColor: dark,
                onChanged: (v) => setState(() => _brush = v),
              ),
            ),
            Text('${_brush.round()}px', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: dark)),
          ]),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: _eraser ? dark : Colors.white,
                  foregroundColor: _eraser ? Colors.white : dark,
                ),
                onPressed: () => setState(() => _eraser = !_eraser),
                icon: const Icon(Icons.auto_fix_normal, size: 17),
                label: Text(_eraser ? 'Erasing' : 'Eraser'),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: prefs.strokes.isEmpty
                  ? null
                  : () {
                      setState(() => prefs.strokes.removeLast());
                      s.saveDesignPrefs();
                    },
              icon: const Icon(Icons.undo, size: 17),
              label: const Text('Undo'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: rose),
              onPressed: prefs.strokes.isEmpty
                  ? null
                  : () {
                      setState(() => prefs.strokes.clear());
                      s.saveDesignPrefs();
                    },
              icon: const Icon(Icons.delete_outline, size: 17),
              label: const Text('Clear'),
            ),
          ]),
          const SizedBox(height: 12),

          // Turn Sketch into Real Couture Gown (AI)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: const Color(0xFF14121A),
              foregroundColor: goldLight,
            ),
            onPressed: _renderingAi ? null : () => _turnSketchIntoCouture(s),
            icon: _renderingAi
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: goldLight))
                : const Icon(Icons.auto_awesome, size: 19),
            label: Text(_renderingAi ? 'AI Converting Sketch to Couture Gown...' : 'Turn Sketch into Real Gown (AI)'),
          ),
        ]),
      ),

      // AI Rendered Couture Result Preview
      if (_aiResult != null) ...[
        const SizedBox(height: 14),
        card(
          padding: EdgeInsets.zero,
          color: const Color(0xFF14121A),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: Image.memory(_aiResult!.imageBytes, fit: BoxFit.cover, alignment: Alignment.topCenter),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0xDD14121A), borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withValues(alpha: 0.5))),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.auto_awesome, size: 13, color: gold),
                    SizedBox(width: 5),
                    Text('AI SKETCH-TO-COUTURE', style: TextStyle(color: goldLight, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                  ]),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: const Color(0xCC14121A),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Discard AI render',
                    onPressed: () {
                      setState(() => _aiResult = null);
                      s.notify('AI sketch render discarded.');
                    },
                    icon: const Icon(Icons.delete_outline, color: Colors.white, size: 19),
                  ),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_aiResult!.gownTitle, style: display(19, color: Colors.white)),
                const SizedBox(height: 4),
                Text('Suggested fabric: ${_aiResult!.suggestedFabric}', style: const TextStyle(color: goldLight, fontSize: 12, fontWeight: FontWeight.w700)),
                if (_aiResult!.tailorBrief.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_aiResult!.tailorBrief, style: TextStyle(color: Colors.white.withValues(alpha: 0.82), fontSize: 12.5, height: 1.45)),
                ],
                if (_aiResult!.suggestedTags.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final tag in _aiResult!.suggestedTags)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(color: gold.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(14)),
                        child: Text(tag, style: const TextStyle(color: goldLight, fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                  ]),
                ],
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    backgroundColor: gold,
                    foregroundColor: const Color(0xFF14121A),
                  ),
                  onPressed: () {
                    final res = _aiResult!;
                    _applyAiBriefToPrefs(s, res);
                    s.orderGalleryDesign(GalleryItem(
                      id: 'sketch-${DateTime.now().millisecondsSinceEpoch}',
                      prompt: '${res.gownTitle} — ${res.tailorBrief}',
                      imageBytes: res.imageBytes,
                      timestamp: 'AI Sketch-to-Couture',
                    ));
                  },
                  icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                  label: const Text('Order This Gown'),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: gold.withValues(alpha: 0.45)),
                      ),
                      onPressed: () {
                        final res = _aiResult!;
                        s.saveAiDesignToProfile(GalleryItem(
                          id: 'gen-${DateTime.now().millisecondsSinceEpoch}',
                          prompt: res.gownTitle,
                          imageBytes: res.imageBytes,
                          timestamp: 'Saved from AI Sketchpad',
                          saved: true,
                        ));
                      },
                      icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                      label: const Text('Save to Profile'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF8A9B),
                      side: const BorderSide(color: Color(0x66E11D48)),
                    ),
                    onPressed: () {
                      setState(() => _aiResult = null);
                      s.notify('AI sketch render discarded.');
                    },
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Discard'),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      ],
    ]);
  }

  Widget _buildPreferences(AppState s, DesignPreferences prefs) {
    final allLikes = {..._popularLikes, ...prefs.likes}.toList();
    final allDislikes = {..._popularDislikes, ...prefs.dislikes}.toList();

    return Column(children: [
      card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.favorite, color: Color(0xFF15803D), size: 18),
            SizedBox(width: 6),
            Text('I love', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: dark)),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final tag in allLikes)
              FilterChip(
                label: Text(tag),
                selected: prefs.likes.contains(tag),
                selectedColor: const Color(0xFF15803D),
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: prefs.likes.contains(tag) ? Colors.white : dark,
                ),
                backgroundColor: const Color(0xFFF4F7F4),
                side: BorderSide(color: prefs.likes.contains(tag) ? const Color(0xFF15803D) : line),
                onSelected: (v) {
                  setState(() => v ? prefs.likes.add(tag) : prefs.likes.remove(tag));
                  s.saveDesignPrefs();
                },
              ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _likeInput,
                onSubmitted: (_) => _addCustomTag(s, true),
                decoration: const InputDecoration(isDense: true, hintText: 'Add your own "I love" tag...'),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF15803D)),
              onPressed: () => _addCustomTag(s, true),
              child: const Text('Add'),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.block, color: rose, size: 18),
            SizedBox(width: 6),
            Text('Please avoid', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: dark)),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final tag in allDislikes)
              FilterChip(
                label: Text(tag),
                selected: prefs.dislikes.contains(tag),
                selectedColor: rose,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: prefs.dislikes.contains(tag) ? Colors.white : dark,
                ),
                backgroundColor: const Color(0xFFFFF5F7),
                side: BorderSide(color: prefs.dislikes.contains(tag) ? rose : line),
                onSelected: (v) {
                  setState(() => v ? prefs.dislikes.add(tag) : prefs.dislikes.remove(tag));
                  s.saveDesignPrefs();
                },
              ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _dislikeInput,
                onSubmitted: (_) => _addCustomTag(s, false),
                decoration: const InputDecoration(isDense: true, hintText: 'Add your own "Please avoid" tag...'),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: rose),
              onPressed: () => _addCustomTag(s, false),
              child: const Text('Add'),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Extra Notes for Your Master Tailor', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: dark)),
          const SizedBox(height: 8),
          TextField(
            controller: _notesCtrl,
            maxLines: 4,
            onChanged: (v) {
              prefs.notes = v;
              s.saveDesignPrefs();
            },
            decoration: const InputDecoration(
              hintText: 'Share comfort notes, neckline depth, slit height, lining preferences, or prom colour theme...',
            ),
          ),
        ]),
      ),
    ]);
  }

  Widget _buildMoodboard(AppState s, DesignPreferences prefs) {
    return Column(children: [
      Material(
        color: lavender.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _addMoodPhoto(s),
          child: const Padding(
            padding: EdgeInsets.all(20),
            child: Column(children: [
              Icon(Icons.add_photo_alternate_outlined, color: purple, size: 34),
              SizedBox(height: 8),
              Text('Upload Inspiration Photo to Moodboard', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: dark)),
              SizedBox(height: 4),
              Text('Add Pinterest looks, fabric swatches, beading details, or neckline ideas with a note for each.',
                  textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12.5)),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (prefs.moodboard.isEmpty)
        card(
          padding: const EdgeInsets.all(24),
          child: const Center(
            child: Text('No moodboard photos yet. Upload photos above and add notes for your tailor.',
                textAlign: TextAlign.center, style: TextStyle(color: muted)),
          ),
        )
      else
        for (final photo in prefs.moodboard)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: card(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Stack(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(photo.bytes, height: 200, width: double.infinity, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          setState(() => prefs.moodboard.removeWhere((p) => p.id == photo.id));
                          s.saveDesignPrefs();
                        },
                        icon: const Icon(Icons.delete_outline, color: rose, size: 20),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                TextFormField(
                  key: ValueKey('cap-${photo.id}'),
                  initialValue: photo.caption,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Note for tailor',
                    hintText: 'e.g. Love this sweetheart neckline and crystal waist...',
                  ),
                  onChanged: (v) {
                    photo.caption = v;
                    s.saveDesignPrefs();
                  },
                ),
              ]),
            ),
          ),
    ]);
  }
}

class _SketchPainter extends CustomPainter {
  final String guide;
  final bool showSymmetryAxis;
  final List<SketchStroke> strokes;
  _SketchPainter({required this.guide, required this.showSymmetryAxis, required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    // Faint couture drafting grid
    final gridPaint = Paint()..color = const Color(0x0D211D2B)..strokeWidth = 1;
    for (double x = 24; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 24; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final cx = size.width / 2;

    // Subtle vertical symmetry guide when Mirror Mode is enabled
    if (showSymmetryAxis) {
      final axisPaint = Paint()
        ..color = const Color(0x387654E8)
        ..strokeWidth = 1.2;
      for (double y = 10; y < size.height - 10; y += 10) {
        canvas.drawLine(Offset(cx, y), Offset(cx, (y + 5).clamp(0, size.height)), axisPaint);
      }
    }

    // Mannequin silhouette guide
    if (guide != 'blank') {
      final gp = Paint()
        ..color = const Color(0x45C1A765)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, 32), width: 24, height: 30), gp);
      canvas.drawLine(Offset(cx - 5, 47), Offset(cx - 5, 58), gp);
      canvas.drawLine(Offset(cx + 5, 47), Offset(cx + 5, 58), gp);

      final path = Path()
        ..moveTo(cx - 34, 66)
        ..quadraticBezierTo(cx, 54, cx + 34, 66)
        ..lineTo(cx + 26, 118)
        ..quadraticBezierTo(cx + 18, 134, cx + 22, 148);
      if (guide == 'mermaid') {
        path
          ..quadraticBezierTo(cx + 38, 182, cx + 24, 224)
          ..quadraticBezierTo(cx + 56, 272, cx + 68, 308)
          ..lineTo(cx - 68, 308)
          ..quadraticBezierTo(cx - 56, 272, cx - 24, 224)
          ..quadraticBezierTo(cx - 38, 182, cx - 22, 148);
      } else {
        path
          ..quadraticBezierTo(cx + 76, 200, cx + 92, 308)
          ..lineTo(cx - 92, 308)
          ..quadraticBezierTo(cx - 76, 200, cx - 22, 148);
      }
      path
        ..quadraticBezierTo(cx - 18, 134, cx - 26, 118)
        ..close();
      canvas.drawPath(path, gp);
    }

    // User strokes with midpoint quadratic Bezier smoothing
    for (final s in strokes) {
      if (s.points.isEmpty) continue;
      final p = Paint()
        ..color = Color(s.colorValue)
        ..strokeWidth = s.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (s.points.length == 1) {
        canvas.drawCircle(s.points.first, s.width / 2, p..style = PaintingStyle.fill);
      } else if (s.points.length == 2) {
        canvas.drawLine(s.points.first, s.points.last, p);
      } else {
        final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
        for (var i = 1; i < s.points.length - 1; i++) {
          final mid = Offset(
            (s.points[i].dx + s.points[i + 1].dx) / 2,
            (s.points[i].dy + s.points[i + 1].dy) / 2,
          );
          path.quadraticBezierTo(s.points[i].dx, s.points[i].dy, mid.dx, mid.dy);
        }
        path.lineTo(s.points.last.dx, s.points.last.dy);
        canvas.drawPath(path, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SketchPainter old) => true;
}

// Sketchpad, style preferences ("I love" / "Please avoid" tags + notes) and photo moodboard.
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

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
  SketchStroke? _activeStroke;

  final _likeInput = TextEditingController();
  final _dislikeInput = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _notesLoaded = false;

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
    _likeInput.dispose();
    _dislikeInput.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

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
              child: const Icon(Icons.brush, color: gold, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Sketchpad & Moodboard', style: display(20, color: Colors.white)),
                Text('Saved on this device & sent to your tailor with your next order.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          // 3-section switcher with strong contrast
          Row(children: [
            _tabBtn(0, Icons.draw, 'Sketchpad'),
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
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: active ? Colors.white : dark),
              ),
            ),
          ),
        ),
      );
    }

    return card(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Mannequin Guide', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: dark)),
        const SizedBox(height: 8),
        Row(children: [
          guideBtn('gown', 'Gown Guide'),
          const SizedBox(width: 8),
          guideBtn('mermaid', 'Mermaid Guide'),
          const SizedBox(width: 8),
          guideBtn('blank', 'Blank Canvas'),
        ]),
        const SizedBox(height: 12),

        // Interactive canvas
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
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
                setState(() {
                  _activeStroke = SketchStroke(
                    points: [d.localPosition],
                    colorValue: _eraser ? 0xFFFFFFFF : _color.toARGB32(),
                    width: _eraser ? _brush * 2.2 : _brush,
                    isEraser: _eraser,
                  );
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
                });
              },
              onPanEnd: (_) {
                if (_activeStroke == null) return;
                setState(() {
                  prefs.strokes.add(_activeStroke!);
                  _activeStroke = null;
                });
                s.saveDesignPrefs();
              },
              child: CustomPaint(
                painter: _SketchPainter(
                  guide: prefs.mannequinGuide,
                  strokes: [...prefs.strokes, ?_activeStroke],
                ),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 8 Colours
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (final c in _palette)
            GestureDetector(
              onTap: () => setState(() { _color = c; _eraser = false; }),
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
        const SizedBox(height: 12),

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
      ]),
    );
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
  final List<SketchStroke> strokes;
  _SketchPainter({required this.guide, required this.strokes});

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

    // Mannequin silhouette guide
    if (guide != 'blank') {
      final gp = Paint()
        ..color = const Color(0x40C1A765)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      final cx = size.width / 2;
      // Head & neck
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
        // Ballgown / A-line prom gown guide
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

    // User strokes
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
      } else {
        final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
        for (var i = 1; i < s.points.length; i++) {
          path.lineTo(s.points[i].dx, s.points[i].dy);
        }
        canvas.drawPath(path, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SketchPainter old) => true;
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// The objects that stand for what the money is used for.
enum Art {
  food(Color(0xFFF6A98F), Color(0xFF8E4632)),
  transport(Color(0xFF9DBDF6), Color(0xFF2D4F92)),
  rent(Color(0xFFF3CF78), Color(0xFF836419)),
  health(Color(0xFF8FD6B5), Color(0xFF1F6B4C)),
  phone(Color(0xFFBDB1F5), Color(0xFF54479B)),
  family(Color(0xFFF4A9BC), Color(0xFF8A3F55)),
  fun(Color(0xFFBEDB86), Color(0xFF55722A)),
  other(Color(0xFFD3B48C), Color(0xFF6E5535)),
  reserve(Color(0xFFF6A98F), Color(0xFF8E4632));

  const Art(this._lining, this._darkLining);

  final Color _lining;
  final Color _darkLining;

  /// The inside of its envelope. Only decorative: the name is always written.
  Color lining({required bool isDark}) => isDark ? _darkLining : _lining;
}

const _words = {
  Art.food: ['aliment', 'nourriture', 'repas', 'manger', 'marche'],
  Art.transport: ['transport', 'zem', 'moto', 'taxi', 'essence', 'carburant'],
  Art.rent: ['loyer', 'maison', 'logement'],
  Art.health: ['sante', 'pharmacie', 'medicament', 'hopital'],
  Art.phone: ['communication', 'telephone', 'internet', 'forfait'],
  Art.family: ['famille', 'enfant', 'parent'],
  Art.fun: ['loisir', 'sortie', 'sport', 'foot'],
};

const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'î': 'i', 'ï': 'i', 'í': 'i',
  'ô': 'o', 'ö': 'o', 'ó': 'o', 'õ': 'o',
  'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u',
  'ç': 'c', 'ñ': 'n',
};

/// The object of an envelope, from the start of one of the words of its name.
Art artOf(String name) {
  final plain = name
      .toLowerCase()
      .split('')
      .map((c) => _accents[c] ?? c)
      .join();
  final words = plain.split(RegExp('[^a-z0-9]+'));
  for (final MapEntry(key: art, value: starts) in _words.entries) {
    if (words.any((w) => starts.any(w.startsWith))) return art;
  }
  return Art.other;
}

/// The drawings, read once then painted like any other shape: an object never
/// appears after its envelope.
final class ArtStore extends ChangeNotifier {
  ArtStore._();
  static final instance = ArtStore._();

  final _drawings = <Art, PictureInfo>{};
  Future<void>? _loading;

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    for (final art in Art.values) {
      try {
        _drawings[art] = await vg.loadPicture(
          AssetBytesLoader('assets/art/${art.name}.svg'),
          null,
        );
      } catch (e, stack) {
        // Only an ornament: the name next to it says everything.
        FlutterError.reportError(
          FlutterErrorDetails(exception: e, stack: stack, library: 'milego'),
        );
      }
    }
    notifyListeners();
  }

  /// Draws [art] in [box]. Nothing until it is loaded.
  void paint(Canvas canvas, Art art, Rect box) {
    final drawing = _drawings[art];
    if (drawing == null) return;
    canvas
      ..save()
      ..translate(box.left, box.top)
      ..scale(box.width / drawing.size.width, box.height / drawing.size.height)
      ..drawPicture(drawing.picture)
      ..restore();
  }
}

/// One object, in a square. Never read aloud.
class ArtImage extends StatelessWidget {
  const ArtImage(this.art, {required this.size, super.key});

  final Art art;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ArtPainter(art));
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art) : super(repaint: ArtStore.instance);

  final Art art;

  @override
  void paint(Canvas canvas, Size size) =>
      ArtStore.instance.paint(canvas, art, Offset.zero & size);

  @override
  bool shouldRepaint(_ArtPainter old) => old.art != art;
}

/// Adds the licences of what the app ships to Flutter's own list.
void registerLicences() => LicenseRegistry.addLicense(() async* {
  for (final (package, file) in const [
    ('Outfit', 'Outfit-OFL.txt'),
    ('Lucide', 'Lucide-LICENSE.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      package,
    ], await rootBundle.loadString('assets/licenses/$file'));
  }
});

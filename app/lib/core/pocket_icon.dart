import 'package:budget_engine/budget_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'mark.dart';
import 'milego_colors.dart';

/// What stands for a pocket in a list: the object of an envelope, the clasp
/// of the project, the satchel for what has no use yet.
class PocketIcon extends StatelessWidget {
  const PocketIcon(this.pocket, {required this.name, super.key});

  final Pocket pocket;
  final String name;

  static const _size = 40.0;

  @override
  Widget build(BuildContext context) => switch (pocket.kind) {
    PocketKind.envelope => ArtImage(artOf(name), size: _size),
    PocketKind.reserve => const ArtImage(Art.reserve, size: _size),
    PocketKind.project => const ClaspDot(),
    PocketKind.unallocated => const SizedBox.square(
      dimension: _size,
      child: Center(child: MilegoMark(size: 34)),
    ),
  };
}

/// The project, in a list.
class ClaspDot extends StatelessWidget {
  const ClaspDot({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 40,
    child: Center(
      child: SizedBox.square(
        dimension: 22,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.clasp,
            shape: BoxShape.circle,
          ),
        ),
      ),
    ),
  );
}

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/motion.dart';

/// The project whose card was chosen. Null for the first one.
final selectedProjectProvider = NotifierProvider<SelectedProject, String?>(
  SelectedProject.new,
);

class SelectedProject extends Notifier<String?> {
  @override
  String? build() => null;

  void choose(String? id) => state = id;
}

const _gap = 12.0;

/// How much of the next card shows.
const _peek = 24.0;

/// Cards side by side, as tall as the tallest one. A page view would need a
/// fixed height, whatever the size of the text.
class ProjectCarousel extends StatefulWidget {
  const ProjectCarousel({
    required this.cards,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<Widget> cards;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  State<ProjectCarousel> createState() => _ProjectCarouselState();
}

class _ProjectCarouselState extends State<ProjectCarousel> {
  ScrollController? _controller;
  double _extent = 0;

  /// The card nearest to the margin, already told to [widget.onSelected].
  late int _nearest = widget.selected;

  /// While it goes to a card by itself, those it passes are not chosen.
  bool _isGoing = false;

  /// Which way it went last: a new one ends the one before.
  int _way = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extent =
        MediaQuery.sizeOf(context).width -
        2 * pageMargin(context) -
        _peek +
        _gap;
    if (extent == _extent) return;
    _extent = extent;
    _controller?.dispose();
    _controller = ScrollController(
      initialScrollOffset: widget.selected * extent,
    );
  }

  @override
  void didUpdateWidget(ProjectCarousel old) {
    super.didUpdateWidget(old);
    if (widget.selected == _nearest) return;
    _nearest = widget.selected;
    // Once a new card is laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _goTo(_nearest);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _goTo(int index) async {
    final controller = _controller!;
    if (!controller.hasClients) return;
    final offset = index * _extent;
    if (Motion.isReduced(context)) {
      controller.jumpTo(offset);
      return;
    }
    _isGoing = true;
    final way = ++_way;
    await controller.animateTo(
      offset,
      duration: Motion.medium,
      curve: Motion.arrive,
    );
    if (way == _way) _isGoing = false;
  }

  void _choose(int index) {
    if (index == _nearest) return;
    _nearest = index;
    Touch.select();
    widget.onSelected(index);
  }

  bool _onScroll(ScrollUpdateNotification n) {
    if (n.dragDetails != null) _isGoing = false;
    if (!_isGoing) {
      _choose(
        (n.metrics.pixels / _extent).round().clamp(0, widget.cards.length - 1),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final margin = pageMargin(context);
    final count = widget.cards.length;
    return Column(
      children: [
        NotificationListener<ScrollUpdateNotification>(
          onNotification: _onScroll,
          child: SingleChildScrollView(
            key: ValueKey(_extent),
            controller: _controller,
            scrollDirection: Axis.horizontal,
            dragStartBehavior: DragStartBehavior.down,
            physics: _CardPhysics(_extent),
            // The last card also comes to the margin.
            padding: EdgeInsets.fromLTRB(margin, 0, margin + _peek, 0),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, card) in widget.cards.indexed) ...[
                    if (i > 0) const SizedBox(width: _gap),
                    SizedBox(
                      width: _extent - _gap,
                      child: Semantics(
                        container: true,
                        label: 'Projet ${i + 1} sur $count',
                        selected: i == widget.selected,
                        onTap: () => _tap(i),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          onTap: () => _tap(i),
                          child: card,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < count; i++)
                AnimatedContainer(
                  duration: Motion.of(context, Motion.short),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == widget.selected ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == widget.selected
                        ? MilegoColors.onPalm
                        : MilegoColors.futureOnPalm,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _tap(int index) {
    if (index == _nearest) return;
    _choose(index);
    _goTo(index);
  }
}

/// Stops on a card, one at a time.
class _CardPhysics extends ScrollPhysics {
  const _CardPhysics(this.extent, {super.parent});

  final double extent;

  @override
  _CardPhysics applyTo(ScrollPhysics? ancestor) =>
      _CardPhysics(extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (velocity <= 0 && position.pixels <= position.minScrollExtent ||
        velocity >= 0 && position.pixels >= position.maxScrollExtent) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final page =
        position.pixels / extent +
        (velocity > tolerance.velocity
            ? .5
            : velocity < -tolerance.velocity
            ? -.5
            : 0);
    final target = (page.roundToDouble() * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    return target == position.pixels
        ? null
        : ScrollSpringSimulation(
            spring,
            position.pixels,
            target,
            velocity,
            tolerance: tolerance,
          );
  }

  @override
  bool get allowImplicitScrolling => false;
}

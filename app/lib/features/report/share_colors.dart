import 'package:budget_engine/budget_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/milego_colors.dart';
import 'report_view.dart';

/// Any two of them can be told apart on the cards of each theme. For
/// colour-blind people the closest pairs also need the object drawn on them.
/// In the order of [Art], without the reserve.
const _light = [
  Color(0xFFD15134),
  Color(0xFF194EA7),
  Color(0xFFB2900D),
  Color(0xFF019357),
  Color(0xFF9567F1),
  Color(0xFFE45FAE),
  Color(0xFF475C03),
  Color(0xFF2A9FC4),
];
const _dark = [
  Color(0xFFDF400A),
  Color(0xFF3165D1),
  Color(0xFFC3920B),
  Color(0xFF0FB86E),
  Color(0xFFAA79F2),
  Color(0xFFB8488D),
  Color(0xFF667E19),
  Color(0xFF029FC2),
];

/// The object of a share, when it has one.
Art? artOfShare(Share share) => switch (share.pocket?.kind) {
  PocketKind.envelope => artOf(share.name),
  PocketKind.reserve => Art.reserve,
  _ => null,
};

/// The colour of its object for each of [shares], or the next free one when
/// two share an object. An envelope keeps its colour from one period to the
/// next.
Map<Pocket?, Color> colorsOf(List<Share> shares, MilegoColors c) {
  final palette = c.isDark ? _dark : _light;
  final free = [for (var i = 0; i < palette.length; i++) i];
  final colors = <Pocket?, Color>{};
  final waiting = <Share>[];
  // Not by amount: it changes with each expense.
  final ordered = [...shares]..sort((a, b) => a.name.compareTo(b.name));
  for (final share in ordered) {
    final pocket = share.pocket;
    if (pocket == null) {
      colors[null] = c.control;
    } else if (pocket.kind == PocketKind.project) {
      colors[pocket] = c.clasp;
    } else if (artOfShare(share) case final art?
        when art != Art.reserve && free.remove(art.index)) {
      colors[pocket] = palette[art.index];
    } else {
      waiting.add(share);
    }
  }
  for (final share in waiting) {
    colors[share.pocket] = free.isEmpty
        ? c.control
        : palette[free.removeLast()];
  }
  return colors;
}

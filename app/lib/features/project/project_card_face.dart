import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/milego_colors.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/media_files.dart';
import 'project_tile.dart';
import 'project_view.dart';

/// One project over the green flood: its first photo, then where it stands.
class ProjectCardFace extends ConsumerWidget {
  const ProjectCardFace(
    this.card, {
    required this.media,
    this.isAlone = false,
    this.isMain = false,
    super.key,
  });

  final ProjectCard card;
  final List<ProjectMedia> media;

  /// The only project fills the flood, without a card of its own.
  final bool isAlone;

  /// The main one among several.
  final bool isMain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final cover = media.where((m) => m.kind == MediaKind.photo).firstOrNull;
    final face = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cover != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.button),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(
                color: MilegoColors.shade,
                child: Image(
                  image: ResizeImage(
                    ref.watch(mediaFilesProvider).image(cover.id),
                    width:
                        (MediaQuery.sizeOf(context).width *
                                MediaQuery.devicePixelRatioOf(context))
                            .round(),
                    policy: ResizeImagePolicy.fit,
                  ),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (isMain)
          Text(
            'Projet principal',
            style: context.text.bodySmall!.copyWith(
              color: MilegoColors.softOnPalm,
            ),
          ),
        ProjectStanding(card, today, isLarge: isAlone),
      ],
    );
    return isAlone
        ? face
        : DecoratedBox(
            decoration: BoxDecoration(
              color: MilegoColors.shade.withValues(alpha: .28),
              borderRadius: BorderRadius.circular(Radii.panel),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: face,
            ),
          );
  }
}

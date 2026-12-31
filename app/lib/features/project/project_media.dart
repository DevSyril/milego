import 'dart:async';
import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/undo.dart';
import '../../data/media_files.dart';
import '../../data/providers.dart';

const _maxVideoMegabytes = 100;

/// Said before a project with photos is closed: they go at the next launch.
const mediaErasedText =
    'Ses photos et vidéos seront effacées de Milego. Celles de ta galerie '
    'restent.';

/// The photos and videos of a project, and how to add some.
class ProjectMediaSection extends ConsumerStatefulWidget {
  const ProjectMediaSection(this.project, {super.key});

  final Project project;

  @override
  ConsumerState<ProjectMediaSection> createState() =>
      _ProjectMediaSectionState();
}

class _ProjectMediaSectionState extends ConsumerState<ProjectMediaSection> {
  bool _isAdding = false;

  Future<void> _add(int room) async {
    if (_isAdding) return;
    setState(() => _isAdding = true);
    // Copying a video takes a while: the screen may be gone by then.
    final messenger = ScaffoldMessenger.of(context);
    final files = ref.read(mediaFilesProvider);
    final repository = ref.read(repositoryProvider);
    final newId = ref.read(newIdProvider);
    final picker = ref.read(mediaPickerProvider);
    try {
      var tooHeavy = 0;
      final isSaved = await trySavingWith(messenger, () async {
        final added = <(String, MediaKind)>[];
        for (final picked in await picker.pick(limit: room)) {
          if (picked.kind == MediaKind.video &&
              picked.file.statSync().size > _maxVideoMegabytes * 1024 * 1024) {
            tooHeavy++;
            _drop(picked.file);
            continue;
          }
          final id = newId();
          // The file first: a record always has its photo.
          await files.keep(id, picked.file);
          added.add((id, picked.kind));
        }
        if (added.isNotEmpty) {
          await repository.addMedia(widget.project.id, added);
        }
      });
      if (isSaved && tooHeavy > 0 && messenger.mounted) {
        messenger
          ..removeCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                tooHeavy == 1
                    ? 'Cette vidéo est trop lourde : $_maxVideoMegabytes Mo '
                          'au plus.'
                    : '$tooHeavy vidéos sont trop lourdes : '
                          '$_maxVideoMegabytes Mo au plus.',
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  /// The copy that the picker made.
  static void _drop(File copy) {
    try {
      copy.deleteSync();
    } on FileSystemException {
      // Android clears what is left of the cache.
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final media = s.mediaOf(widget.project.id);
    final room = maxProjectMedia - media.length;
    final columns = MediaQuery.textScalerOf(context).scale(10) >= 15 ? 2 : 3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Photos et vidéos'),
        for (var row = 0; row < media.length; row += columns)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (var i = row; i < row + columns; i++) ...[
                  if (i > row) const SizedBox(width: 8),
                  Expanded(
                    child: i < media.length
                        ? MediaTile(
                            media[i],
                            place: '${i + 1} sur ${media.length}',
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        if (media.isNotEmpty) ...[
          Text(
            '${media.length} sur $maxProjectMedia',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 10),
        ],
        if (room > 0)
          OutlinedButton(
            onPressed: _isAdding ? null : () => _add(room),
            child: const Text(
              'Ajouter des photos ou des vidéos',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

/// A square that opens the photo or the video.
class MediaTile extends ConsumerWidget {
  const MediaTile(this.media, {required this.place, super.key});

  final ProjectMedia media;
  final String place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final isPhoto = media.kind == MediaKind.photo;
    final radius = BorderRadius.circular(Radii.innerField);
    return Semantics(
      container: true,
      button: true,
      label: '${isPhoto ? 'Photo' : 'Vidéo'} $place',
      onTap: () => openScreen(context, MediaScreen(media)),
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: Material(
          color: c.sunken,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => openScreen(context, MediaScreen(media)),
            child: isPhoto
                ? LayoutBuilder(
                    builder: (context, box) {
                      // Twice the square: a wide photo is cut on its sides.
                      final side =
                          (2 *
                                  box.maxWidth *
                                  MediaQuery.devicePixelRatioOf(context))
                              .round();
                      return Image(
                        image: ResizeImage(
                          ref.watch(mediaFilesProvider).image(media.id),
                          width: side,
                          height: side,
                          policy: ResizeImagePolicy.fit,
                        ),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _MissingPhoto(),
                      );
                    },
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(MilegoIcons.play, size: 28, color: c.action),
                      const SizedBox(height: 4),
                      LimitedTextScale(
                        child: Text('Vidéo', style: context.text.bodySmall),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _MissingPhoto extends StatelessWidget {
  const _MissingPhoto({this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => Center(
    child: LimitedTextScale(
      child: Text(
        'Photo introuvable',
        style: context.text.bodySmall!.copyWith(color: color),
        textAlign: TextAlign.center,
      ),
    ),
  );
}

/// One photo or one video over the whole screen.
class MediaScreen extends ConsumerWidget {
  const MediaScreen(this.media, {super.key});

  final ProjectMedia media;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(repositoryProvider);
    final isRemoved = await trySaving(
      context,
      () => repository.removeMedia(media.id),
    );
    if (!isRemoved || !context.mounted) return;
    showUndo(
      context,
      media.kind == MediaKind.photo ? 'Photo retirée.' : 'Vidéo retirée.',
      () => repository.restoreMedia(media),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = ref.watch(mediaFilesProvider);
    return PlainBars(
      isTopDark: true,
      child: Scaffold(
        backgroundColor: MilegoColors.shade,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RoundIconButton(
                      icon: MilegoIcons.arrowLeft,
                      tooltip: 'Retour',
                      onPressed: () => Navigator.pop(context),
                    ),
                    RoundIconButton(
                      icon: MilegoIcons.trash2,
                      tooltip: 'Retirer',
                      onPressed: () => _remove(context, ref),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: media.kind == MediaKind.photo
                    ? InteractiveViewer(
                        maxScale: 5,
                        child: SizedBox.expand(
                          child: Image(
                            image: files.image(media.id),
                            fit: BoxFit.contain,
                            semanticLabel: 'Photo',
                            errorBuilder: (_, _, _) =>
                                const _MissingPhoto(color: MilegoColors.onPalm),
                          ),
                        ),
                      )
                    : _Player(files.file(media.id)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Waits for a tap to start. The plugin stops it when the app is left.
class _Player extends StatefulWidget {
  const _Player(this.file);

  final File file;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  late final VideoPlayerController _video = VideoPlayerController.file(
    widget.file,
  );
  bool _isUnreadable = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      await _video.initialize();
    } catch (_) {
      // Whatever the reason, there is nothing to show.
      if (mounted) setState(() => _isUnreadable = true);
    }
  }

  @override
  void dispose() {
    unawaited(_video.dispose());
    super.dispose();
  }

  void _toggle(VideoPlayerValue value) {
    if (value.isPlaying) {
      _video.pause();
    } else {
      // Pressing play at the end starts again.
      if (value.position >= value.duration) _video.seekTo(Duration.zero);
      _video.play();
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _video,
    builder: (context, value, _) {
      if (_isUnreadable || value.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Cette vidéo ne peut pas être lue.',
              style: context.text.bodyLarge!.copyWith(
                color: MilegoColors.onPalm,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      if (!value.isInitialized) return const SizedBox.expand();
      return Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: value.aspectRatio,
                child: VideoPlayer(_video),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                RoundIconButton(
                  icon: value.isPlaying ? MilegoIcons.pause : MilegoIcons.play,
                  tooltip: value.isPlaying ? 'Arrêter' : 'Lire',
                  onPressed: () => _toggle(value),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: VideoProgressIndicator(
                    _video,
                    allowScrubbing: true,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    colors: const VideoProgressColors(
                      playedColor: MilegoColors.onPalm,
                      bufferedColor: MilegoColors.futureOnPalm,
                      backgroundColor: MilegoColors.futureOnPalm,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

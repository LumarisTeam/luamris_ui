import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_animated_button.dart';
import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_spacing.dart';
import '../theme/mc_text_styles.dart';
import 'mc_network_image.dart';

/// Thumbnails of picked images, each with a remove button, followed by an add
/// tile while there are fewer than [maxCount].
///
/// Picking, permissions and uploading stay in the app. Images are decoded at
/// the size of a tile. They are told apart by `==`, so a provider that is
/// recreated on every build must compare equal, as those of Flutter do.
///
/// ```dart
/// McImagePickerGrid(
///   images: [for (final photo in _photos) MemoryImage(photo.bytes)],
///   maxCount: 4,
///   onAdd: _pickPhotos,
///   onRemove: (index) => setState(() => _photos.removeAt(index)),
///   addLabel: '添加图片',
///   addSemanticLabel: '添加图片',
///   removeSemanticLabel: '移除图片',
///   enabled: !_uploading,
/// )
/// ```
class McImagePickerGrid extends StatelessWidget {
  const McImagePickerGrid({
    super.key,
    required this.images,
    required this.maxCount,
    required this.onAdd,
    required this.onRemove,
    this.onTap,
    this.tileSize = 88,
    this.addLabel,
    required this.addSemanticLabel,
    required this.removeSemanticLabel,
    this.enabled = true,
  }) : assert(maxCount >= 0),
       assert(tileSize >= McSpacing.minTouchTarget);

  /// A [ResizeImage] is shown as it is; anything else is decoded at tile size.
  final List<ImageProvider> images;

  final int maxCount;
  final VoidCallback onAdd;

  /// Called with the index of the image to remove.
  final ValueChanged<int> onRemove;

  /// Called with the index of a tapped thumbnail, for example to preview it.
  /// Works while [enabled] is false too.
  final ValueChanged<int>? onTap;

  /// Side of a tile, at least 44 to hold the touch target of its button.
  final double tileSize;

  /// Text below the plus sign. It shrinks to fit the tile.
  final String? addLabel;

  final String addSemanticLabel;

  /// Followed by the 1-based position of the image.
  final String removeSemanticLabel;

  /// When false, the remove buttons are hidden and the add tile is dimmed, for
  /// example during an upload.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final side = (tileSize * MediaQuery.devicePixelRatioOf(context)).ceil();
    final seen = <ImageProvider, int>{};
    return Wrap(
      spacing: McSpacing.xs,
      runSpacing: McSpacing.xs,
      children: [
        for (final (index, image) in images.indexed)
          SizedBox.square(
            // The same image may have been picked twice.
            key: ValueKey((
              image,
              seen.update(image, (count) => count + 1, ifAbsent: () => 0),
            )),
            dimension: tileSize,
            child: _buildThumbnail(context, index, image, side),
          ),
        if (images.length < maxCount)
          SizedBox.square(
            key: const ValueKey('add'),
            dimension: tileSize,
            child: _buildAddTile(context),
          ),
      ],
    );
  }

  Widget _buildThumbnail(
    BuildContext context,
    int index,
    ImageProvider image,
    int side,
  ) {
    final onTap = this.onTap;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          container: true,
          image: true,
          label: '${index + 1}',
          child: McAnimatedButton(
            onTap: onTap == null ? null : () => onTap(index),
            child: DecoratedBox(
              // Visible until the image is decoded.
              decoration: context.mc.mutedDecoration(radius: McRadii.md),
              child: ExcludeSemantics(
                child: McNetworkImage(
                  image: image is ResizeImage
                      ? image
                      : _CoverImage(image, side),
                  width: tileSize,
                  height: tileSize,
                  borderRadius: McRadii.md,
                ),
              ),
            ),
          ),
        ),
        if (enabled)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Semantics(
              container: true,
              label: '$removeSemanticLabel ${index + 1}',
              child: McAnimatedButton(
                onTap: () => onRemove(index),
                child: const SizedBox.square(
                  dimension: McSpacing.minTouchTarget,
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Padding(
                      padding: EdgeInsets.all(McSpacing.xxs),
                      child: _RemoveBadge(),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAddTile(BuildContext context) {
    final addLabel = this.addLabel;
    // Merged, because the button drops its role while it is disabled.
    return MergeSemantics(
      child: Semantics(
        button: true,
        label: addSemanticLabel,
        child: McAnimatedButton(
          enabled: enabled,
          onTap: onAdd,
          child: Container(
            padding: const EdgeInsets.all(McSpacing.xxs),
            decoration: context.mc.mutedDecoration(radius: McRadii.md),
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    CupertinoIcons.plus,
                    size: 24,
                    color: context.mc.primary,
                  ),
                  if (addLabel != null) ...[
                    const SizedBox(height: McSpacing.xxs),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: tileSize - 2 * McSpacing.xxs,
                          ),
                          child: Text(
                            addLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: McTextStyles.label(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Readable on any photo, so it looks the same in light and dark mode.
class _RemoveBadge extends StatelessWidget {
  const _RemoveBadge();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle),
    child: Padding(
      padding: EdgeInsets.all(5),
      child: Icon(CupertinoIcons.xmark, size: 12, color: CupertinoColors.white),
    ),
  );
}

/// Decodes an image so that its short side has [side] pixels, which is what a
/// square [BoxFit.cover] crop shows. Neither [ResizeImagePolicy] does that:
/// `exact` distorts the image and `fit` limits its long side.
class _CoverImage extends ResizeImage {
  /// [width], [height], [policy] and [allowUpscaling] only make up the cache
  /// key here. This combination, pointless for a plain [ResizeImage], keeps the
  /// entry apart from one the app may have cached for the same image.
  const _CoverImage(super.imageProvider, this.side)
    : super(
        width: side,
        height: side,
        policy: ResizeImagePolicy.fit,
        allowUpscaling: true,
      );

  final int side;

  @override
  ImageStreamCompleter loadImage(
    ResizeImageKey key,
    ImageDecoderCallback decode,
  ) => super.loadImage(
    key,
    (buffer, {getTargetSize}) => decode(buffer, getTargetSize: _targetSize),
  );

  ui.TargetImageSize _targetSize(int width, int height) {
    final scale = side / math.min(width, height);
    if (scale >= 1) return ui.TargetImageSize(width: width, height: height);
    return ui.TargetImageSize(
      width: (width * scale).round(),
      height: (height * scale).round(),
    );
  }
}

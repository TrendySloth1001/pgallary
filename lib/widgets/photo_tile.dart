import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

import '../theme/app_theme.dart';

/// Renders a single gallery image at its natural aspect ratio, so the
/// masonry grid produces the Pinterest-style staggered heights.
class PhotoTile extends StatelessWidget {
  const PhotoTile({super.key, required this.asset});

  final AssetEntity asset;

  @override
  Widget build(BuildContext context) {
    // Guard against zero to avoid a divide-by-zero in AspectRatio.
    final ratio = asset.width == 0 || asset.height == 0
        ? 1.0
        : asset.width / asset.height;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: ratio,
        child: Image(
          image: AssetEntityImageProvider(
            asset,
            isOriginal: false,
            thumbnailSize: const ThumbnailSize.square(500),
          ),
          fit: BoxFit.cover,
          frameBuilder: (context, child, frame, wasSync) {
            if (wasSync || frame != null) return child;
            return const ColoredBox(color: AppColors.surface);
          },
        ),
      ),
    );
  }
}

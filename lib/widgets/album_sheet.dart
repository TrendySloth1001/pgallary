import 'package:flutter/material.dart';

import '../models/photo_album.dart';
import '../theme/app_theme.dart';

/// Bottom sheet listing every album/category with its count, opened from
/// the filters button. Returns the chosen [PhotoAlbum] (or null if dismissed).
Future<PhotoAlbum?> showAlbumSheet(
  BuildContext context, {
  required List<PhotoAlbum> albums,
  required String? selectedId,
}) {
  return showModalBottomSheet<PhotoAlbum>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _AlbumSheet(albums: albums, selectedId: selectedId),
  );
}

class _AlbumSheet extends StatelessWidget {
  const _AlbumSheet({required this.albums, required this.selectedId});

  final List<PhotoAlbum> albums;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.heading.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Categories',
                style: TextStyle(
                  color: AppColors.heading,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                final selected = album.id == selectedId;
                return ListTile(
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? AppColors.accent : AppColors.border,
                  ),
                  title: Text(
                    album.label,
                    style: const TextStyle(color: AppColors.heading),
                  ),
                  trailing: Text(
                    '${album.count}',
                    style: TextStyle(
                      color: AppColors.heading.withValues(alpha: 0.5),
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop(album),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

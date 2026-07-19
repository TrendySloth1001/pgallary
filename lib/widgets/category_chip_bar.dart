import 'package:flutter/material.dart';

import '../models/photo_album.dart';
import '../theme/app_theme.dart';

/// Horizontal, scrollable row of category chips (one per album/smart album).
class CategoryChipBar extends StatelessWidget {
  const CategoryChipBar({
    super.key,
    required this.albums,
    required this.selectedId,
    required this.onSelected,
  });

  final List<PhotoAlbum> albums;
  final String? selectedId;
  final ValueChanged<PhotoAlbum> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: albums.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final album = albums[index];
          final selected = album.id == selectedId;
          return _Chip(
            label: album.label,
            count: album.count,
            selected: selected,
            onTap: () => onSelected(album),
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
            width: 1.2,
          ),
        ),
        child: Text(
          '$label · $count',
          style: TextStyle(
            color: selected ? Colors.white : AppColors.heading,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

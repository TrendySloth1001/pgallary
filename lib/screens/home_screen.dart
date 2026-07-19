import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:photo_manager/photo_manager.dart';

import '../models/photo_album.dart';
import '../services/gallery_service.dart';
import '../theme/app_theme.dart';
import '../widgets/album_sheet.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/photo_tile.dart';

/// The stages of the gallery-import flow.
enum _Stage { initial, loading, granted, denied }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String routeName = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _pageSize = 60;

  final GalleryService _gallery = const GalleryService();
  final ScrollController _scrollController = ScrollController();

  _Stage _stage = _Stage.initial;
  List<PhotoAlbum> _albums = const [];
  PhotoAlbum? _selected;
  List<AssetEntity> _images = const [];

  int _page = 0;
  bool _hasMore = true;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 600) {
      _loadMore();
    }
  }

  Future<void> _import() async {
    setState(() => _stage = _Stage.loading);

    final state = await _gallery.requestPermission();
    if (!mounted) return;

    if (!_gallery.isGranted(state)) {
      setState(() => _stage = _Stage.denied);
      return;
    }

    final albums = await _gallery.loadAlbums();
    if (!mounted) return;

    if (albums.isEmpty) {
      setState(() {
        _albums = const [];
        _images = const [];
        _stage = _Stage.granted;
      });
      return;
    }

    _albums = albums;
    await _selectAlbum(albums.first, updateStage: true);
  }

  Future<void> _selectAlbum(PhotoAlbum album, {bool updateStage = false}) async {
    setState(() {
      _selected = album;
      _images = const [];
      _page = 0;
      _hasMore = true;
      if (updateStage) _stage = _Stage.granted;
    });

    final images = await _gallery.loadImages(album, page: 0, size: _pageSize);
    if (!mounted) return;

    setState(() {
      _images = images;
      _hasMore = images.length == _pageSize;
    });
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _selected == null) return;
    _loadingMore = true;

    final next = _page + 1;
    final more =
        await _gallery.loadImages(_selected!, page: next, size: _pageSize);
    if (!mounted) return;

    setState(() {
      _page = next;
      _images = [..._images, ...more];
      _hasMore = more.length == _pageSize;
      _loadingMore = false;
    });
  }

  Future<void> _openFilters() async {
    if (_albums.isEmpty) return;
    final chosen = await showAlbumSheet(
      context,
      albums: _albums,
      selectedId: _selected?.id,
    );
    if (chosen != null && chosen.id != _selected?.id) {
      await _selectAlbum(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final granted = _stage == _Stage.granted;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              _TopBar(onFilters: granted ? _openFilters : null),
              const SizedBox(height: 16),
              if (granted && _albums.isNotEmpty) ...[
                CategoryChipBar(
                  albums: _albums,
                  selectedId: _selected?.id,
                  onSelected: _selectAlbum,
                ),
                const SizedBox(height: 16),
              ],
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_stage) {
      case _Stage.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        );
      case _Stage.granted:
        return _GalleryGrid(
          images: _images,
          controller: _scrollController,
          loadingMore: _loadingMore,
        );
      case _Stage.denied:
        return _Prompt(
          icon: Icons.lock_outline_rounded,
          title: 'Access denied',
          message:
              'PGallary needs permission to read your photos. Enable it in Settings.',
          buttonLabel: 'Open settings',
          onPressed: _gallery.openSettings,
        );
      case _Stage.initial:
        return _Prompt(
          icon: Icons.photo_library_outlined,
          title: 'Import your gallery',
          message:
              'Grant access to your photos and PGallary will lay them out beautifully.',
          buttonLabel: 'Import gallery',
          onPressed: _import,
        );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({this.onFilters});

  final VoidCallback? onFilters;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Heading pill.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: const Text(
            'PGallary',
            style: TextStyle(
              color: AppColors.heading,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        // Notification + filters.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notifications',
                onTap: () {},
              ),
              const SizedBox(width: 8),
              CircleIconButton(
                icon: Icons.tune_rounded,
                tooltip: 'Filters',
                onTap: onFilters,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Two-column masonry grid rendering images at their natural heights.
class _GalleryGrid extends StatelessWidget {
  const _GalleryGrid({
    required this.images,
    required this.controller,
    required this.loadingMore,
  });

  final List<AssetEntity> images;
  final ScrollController controller;
  final bool loadingMore;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return const Center(
        child: Text(
          'No photos found.',
          style: TextStyle(color: AppColors.heading),
        ),
      );
    }

    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverMasonryGrid.count(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childCount: images.length,
          itemBuilder: (context, index) => PhotoTile(asset: images[index]),
        ),
        if (loadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              ),
            ),
          ),
      ],
    );
  }
}

/// Centered call-to-action used for the permission prompt states.
class _Prompt extends StatelessWidget {
  const _Prompt({
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppColors.accent),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.heading,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.heading.withValues(alpha: 0.6),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 28),
          OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accent,
              side: const BorderSide(color: AppColors.border, width: 1.4),
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: Text(
              buttonLabel,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

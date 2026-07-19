import 'package:photo_manager/photo_manager.dart';

import '../models/photo_album.dart';

/// Thin wrapper around [PhotoManager] for requesting permission and
/// loading images/albums from the device gallery.
class GalleryService {
  const GalleryService();

  /// Ask the OS for photo-library access.
  ///
  /// Returns the resulting [PermissionState]. `authorized` and `limited`
  /// both mean we can read at least some images.
  Future<PermissionState> requestPermission() {
    return PhotoManager.requestPermissionExtend();
  }

  /// Whether the given state grants (full or limited) read access.
  bool isGranted(PermissionState state) => state.hasAccess;

  /// Open the system settings page so the user can change access.
  Future<void> openSettings() => PhotoManager.openSetting();

  FilterOptionGroup get _newestFirst => FilterOptionGroup(
        orders: [
          const OrderOption(type: OrderOptionType.createDate, asc: false),
        ],
      );

  /// Load the device albums (including OS smart albums such as Recents,
  /// Favorites, Screenshots, Selfies, Videos…) as filterable categories.
  ///
  /// Empty albums are dropped and the list is sorted with the "All" album
  /// first, then by descending photo count.
  Future<List<PhotoAlbum>> loadAlbums() async {
    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      filterOption: _newestFirst,
    );

    final albums = <PhotoAlbum>[];
    for (final path in paths) {
      final count = await path.assetCountAsync;
      if (count == 0) continue;
      albums.add(PhotoAlbum(path: path, count: count));
    }

    albums.sort((a, b) {
      if (a.path.isAll != b.path.isAll) return a.path.isAll ? -1 : 1;
      return b.count.compareTo(a.count);
    });

    return albums;
  }

  /// Load a page of images from a given album, newest first.
  Future<List<AssetEntity>> loadImages(
    PhotoAlbum album, {
    int page = 0,
    int size = 60,
  }) {
    return album.path.getAssetListPaged(page: page, size: size);
  }
}

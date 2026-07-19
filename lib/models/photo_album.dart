import 'package:photo_manager/photo_manager.dart';

/// An album/category exposed by the OS (a user album or an OS smart album
/// such as Recents, Favorites, Screenshots, Selfies, Videos…), paired with
/// its image count.
class PhotoAlbum {
  const PhotoAlbum({required this.path, required this.count});

  final AssetPathEntity path;
  final int count;

  /// Human-friendly label for the category chip.
  /// The "All" smart album is often named "Recent(s)"; show "All" instead.
  String get label => path.isAll ? 'All' : path.name;

  String get id => path.id;
}

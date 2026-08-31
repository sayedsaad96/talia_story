/// Resolves the on-disk path for a story's generated illustrations.
///
/// Real art lives flat under `assets/images/stories/`, named per
/// `ASSET_NAMING_GUIDE.md` (`story_<slug>_cover.webp`,
/// `story_<slug>_scene_NN.webp`). [Story.coverAsset] and
/// [StoryPage.imageAsset] already store that exact filename stem, so
/// resolving a path is just appending the file extension -- until an
/// image is generated, the path simply won't exist in the asset bundle
/// yet, and [PlaceholderArt] (see `lib/core/widgets/placeholder_art.dart`)
/// silently falls back to its gradient placeholder. Callers never need to
/// check existence themselves.
class ImageAssetResolver {
  const ImageAssetResolver._();

  static const basePath = 'assets/images/stories';
  static const extension = 'webp';

  /// [assetKey] is a [Story.coverAsset] or [StoryPage.imageAsset] value.
  static String resolve(String assetKey) => '$basePath/$assetKey.$extension';
}

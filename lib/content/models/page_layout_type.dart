/// Page composition templates supported by the reader (`07_UX_UI_BRIEF.md` §10).
enum PageLayoutType {
  fullIllustrationText,
  topIllustrationBottomText,
  textOverImage,
  comicTwoScene;

  static PageLayoutType fromId(String id) {
    switch (id) {
      case 'full_illustration_text':
        return PageLayoutType.fullIllustrationText;
      case 'top_illustration_bottom_text':
        return PageLayoutType.topIllustrationBottomText;
      case 'text_over_image':
        return PageLayoutType.textOverImage;
      case 'comic_two_scene':
        return PageLayoutType.comicTwoScene;
      default:
        throw ArgumentError('Unknown page layout type id: $id');
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'حكاية طاليا'**
  String get appTitle;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كل ليلة… حكاية تقرّبكم من بعض.'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeCta.
  ///
  /// In ar, this message translates to:
  /// **'نبدأ'**
  String get onboardingWelcomeCta;

  /// No description provided for @onboardingAgeTitle.
  ///
  /// In ar, this message translates to:
  /// **'سن طفلك كام؟'**
  String get onboardingAgeTitle;

  /// No description provided for @onboardingAgeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ده بيساعدنا نرشح لكم الحكاية المناسبة.'**
  String get onboardingAgeSubtitle;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In ar, this message translates to:
  /// **'عايزين الحكايات بإيه؟'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingLanguageSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ممكن تغيروا اختياركم في أي وقت من إعدادات الأهل.'**
  String get onboardingLanguageSubtitle;

  /// No description provided for @onboardingLanguageEgyptianTitle.
  ///
  /// In ar, this message translates to:
  /// **'عامية مصرية'**
  String get onboardingLanguageEgyptianTitle;

  /// No description provided for @onboardingLanguageEgyptianSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'قصص بتحسّها زي الحكاية في البيت.'**
  String get onboardingLanguageEgyptianSubtitle;

  /// No description provided for @onboardingLanguageMsaTitle.
  ///
  /// In ar, this message translates to:
  /// **'عربية فصحى'**
  String get onboardingLanguageMsaTitle;

  /// No description provided for @onboardingLanguageMsaSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'قصص بفصحى سهلة ومناسبة للأطفال.'**
  String get onboardingLanguageMsaSubtitle;

  /// No description provided for @onboardingLanguageBothTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاتنين'**
  String get onboardingLanguageBothTitle;

  /// No description provided for @onboardingLanguageBothSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'استمتعوا بالعامية والفصحى معًا.'**
  String get onboardingLanguageBothSubtitle;

  /// No description provided for @onboardingReadyTitle.
  ///
  /// In ar, this message translates to:
  /// **'جاهزين لأول حكاية!'**
  String get onboardingReadyTitle;

  /// No description provided for @onboardingReadyCta.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ أول حكاية'**
  String get onboardingReadyCta;

  /// No description provided for @onboardingContinue.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get onboardingContinue;

  /// No description provided for @onboardingSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get onboardingSkip;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In ar, this message translates to:
  /// **'استكشف'**
  String get navExplore;

  /// No description provided for @navFavorites.
  ///
  /// In ar, this message translates to:
  /// **'المفضلة'**
  String get navFavorites;

  /// No description provided for @navParent.
  ///
  /// In ar, this message translates to:
  /// **'للأهل'**
  String get navParent;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير!'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In ar, this message translates to:
  /// **'مساء الفل!'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير!'**
  String get homeGreetingEvening;

  /// No description provided for @homeGreetingNight.
  ///
  /// In ar, this message translates to:
  /// **'تصبحوا على خير!'**
  String get homeGreetingNight;

  /// No description provided for @homeStoryOfTheDay.
  ///
  /// In ar, this message translates to:
  /// **'حكاية النهارده'**
  String get homeStoryOfTheDay;

  /// No description provided for @homeContinueReading.
  ///
  /// In ar, this message translates to:
  /// **'كمّلوا الحكاية'**
  String get homeContinueReading;

  /// No description provided for @homeFeaturedSeries.
  ///
  /// In ar, this message translates to:
  /// **'السلاسل المميزة'**
  String get homeFeaturedSeries;

  /// No description provided for @homeShortBeforeBed.
  ///
  /// In ar, this message translates to:
  /// **'قصص قصيرة قبل النوم'**
  String get homeShortBeforeBed;

  /// No description provided for @homeNewIssue.
  ///
  /// In ar, this message translates to:
  /// **'العدد الجديد'**
  String get homeNewIssue;

  /// No description provided for @homeSeeAll.
  ///
  /// In ar, this message translates to:
  /// **'شوف الكل'**
  String get homeSeeAll;

  /// No description provided for @libraryTitle.
  ///
  /// In ar, this message translates to:
  /// **'استكشف'**
  String get libraryTitle;

  /// No description provided for @libraryFilterLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get libraryFilterLanguage;

  /// No description provided for @libraryFilterAge.
  ///
  /// In ar, this message translates to:
  /// **'السن'**
  String get libraryFilterAge;

  /// No description provided for @libraryFilterDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة'**
  String get libraryFilterDuration;

  /// No description provided for @libraryFilterSeries.
  ///
  /// In ar, this message translates to:
  /// **'السلسلة'**
  String get libraryFilterSeries;

  /// No description provided for @libraryClearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح الفلاتر'**
  String get libraryClearFilters;

  /// No description provided for @libraryNoResults.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حكايات بهذه الفلاتر… جربوا تشيلوا فلتر.'**
  String get libraryNoResults;

  /// No description provided for @libraryComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get libraryComingSoon;

  /// No description provided for @seriesPageStories.
  ///
  /// In ar, this message translates to:
  /// **'الحكايات'**
  String get seriesPageStories;

  /// No description provided for @storyDetailsStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الحكاية'**
  String get storyDetailsStart;

  /// No description provided for @storyDetailsContinue.
  ///
  /// In ar, this message translates to:
  /// **'كمّل الحكاية'**
  String get storyDetailsContinue;

  /// No description provided for @storyDetailsCharacters.
  ///
  /// In ar, this message translates to:
  /// **'الشخصيات'**
  String get storyDetailsCharacters;

  /// No description provided for @storyDetailsComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'الحكاية دي جاية قريباً'**
  String get storyDetailsComingSoon;

  /// No description provided for @storyDetailsSwitchEdition.
  ///
  /// In ar, this message translates to:
  /// **'غيّر النسخة'**
  String get storyDetailsSwitchEdition;

  /// No description provided for @readerExit.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get readerExit;

  /// No description provided for @readerExitConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تخرج من الحكاية؟'**
  String get readerExitConfirmTitle;

  /// No description provided for @readerExitConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'هنحفظ مكانكم وترجعوا تكملوا لما تحبوا.'**
  String get readerExitConfirmBody;

  /// No description provided for @readerExitConfirmCancel.
  ///
  /// In ar, this message translates to:
  /// **'لسه بدري'**
  String get readerExitConfirmCancel;

  /// No description provided for @readerExitConfirmOk.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get readerExitConfirmOk;

  /// No description provided for @storyCompleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلصت الحكاية ❤️'**
  String get storyCompleteTitle;

  /// No description provided for @storyCompleteQuestionTitle.
  ///
  /// In ar, this message translates to:
  /// **'سؤال للحكاية'**
  String get storyCompleteQuestionTitle;

  /// No description provided for @storyCompleteFeedbackTitle.
  ///
  /// In ar, this message translates to:
  /// **'حبوها؟'**
  String get storyCompleteFeedbackTitle;

  /// No description provided for @storyCompleteFeedbackLoved.
  ///
  /// In ar, this message translates to:
  /// **'حبيناها'**
  String get storyCompleteFeedbackLoved;

  /// No description provided for @storyCompleteFeedbackOkay.
  ///
  /// In ar, this message translates to:
  /// **'كويسة'**
  String get storyCompleteFeedbackOkay;

  /// No description provided for @storyCompleteFeedbackNotForUs.
  ///
  /// In ar, this message translates to:
  /// **'مش لينا'**
  String get storyCompleteFeedbackNotForUs;

  /// No description provided for @storyCompleteReplay.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ تاني'**
  String get storyCompleteReplay;

  /// No description provided for @storyCompleteRelated.
  ///
  /// In ar, this message translates to:
  /// **'حكاية تانية من نفس السلسلة'**
  String get storyCompleteRelated;

  /// No description provided for @storyCompleteBackHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get storyCompleteBackHome;

  /// No description provided for @favoritesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المفضلة'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش حكايات مفضّلة'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'دوسوا على القلب في أي حكاية عشان تضيفوها هنا.'**
  String get favoritesEmptySubtitle;

  /// No description provided for @parentSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'للأهل'**
  String get parentSettingsTitle;

  /// No description provided for @parentSettingsAge.
  ///
  /// In ar, this message translates to:
  /// **'سن الطفل'**
  String get parentSettingsAge;

  /// No description provided for @parentSettingsLanguage.
  ///
  /// In ar, this message translates to:
  /// **'لغة الحكايات'**
  String get parentSettingsLanguage;

  /// No description provided for @parentSettingsAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get parentSettingsAbout;

  /// No description provided for @parentSettingsPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get parentSettingsPrivacy;

  /// No description provided for @parentGateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد ولي الأمر'**
  String get parentGateTitle;

  /// No description provided for @parentGateBody.
  ///
  /// In ar, this message translates to:
  /// **'من فضلك احسب الناتج للمتابعة.'**
  String get parentGateBody;

  /// No description provided for @parentGateWrong.
  ///
  /// In ar, this message translates to:
  /// **'الإجابة غلط، حاولوا تاني.'**
  String get parentGateWrong;

  /// No description provided for @parentGateCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get parentGateCancel;

  /// No description provided for @parentGateConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get parentGateConfirm;

  /// No description provided for @ageBand4to5.
  ///
  /// In ar, this message translates to:
  /// **'٤-٥ سنين'**
  String get ageBand4to5;

  /// No description provided for @ageBand6to7.
  ///
  /// In ar, this message translates to:
  /// **'٦-٧ سنين'**
  String get ageBand6to7;

  /// No description provided for @ageBand8plus.
  ///
  /// In ar, this message translates to:
  /// **'٨ سنين وأكبر'**
  String get ageBand8plus;

  /// No description provided for @languageEgyptian.
  ///
  /// In ar, this message translates to:
  /// **'عامية مصرية'**
  String get languageEgyptian;

  /// No description provided for @languageMsa.
  ///
  /// In ar, this message translates to:
  /// **'فصحى'**
  String get languageMsa;

  /// No description provided for @languageDual.
  ///
  /// In ar, this message translates to:
  /// **'نسختين'**
  String get languageDual;

  /// No description provided for @common_minutesShort.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} د'**
  String common_minutesShort(int minutes);

  /// No description provided for @commonRetry.
  ///
  /// In ar, this message translates to:
  /// **'حاول تاني'**
  String get commonRetry;

  /// No description provided for @commonSeeAll.
  ///
  /// In ar, this message translates to:
  /// **'شوف الكل'**
  String get commonSeeAll;

  /// No description provided for @commonOk.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get commonOk;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حصل خطأ غير متوقع. حاولوا تاني.'**
  String get errorGeneric;

  /// No description provided for @errorAssetMissing.
  ///
  /// In ar, this message translates to:
  /// **'الصورة دي غير متوفرة دلوقتي.'**
  String get errorAssetMissing;

  /// No description provided for @errorContentInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الحكاية دي فيها مشكلة، هنعرضها لاحقًا.'**
  String get errorContentInvalid;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

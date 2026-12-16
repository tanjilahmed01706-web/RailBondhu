import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('bn'),
  ];

  /// Product name in Bengali
  ///
  /// In en, this message translates to:
  /// **'রেলবন্ধু'**
  String get appTitleBn;

  /// Bengali tagline
  ///
  /// In en, this message translates to:
  /// **'আপনার ট্রেন। আপনার যাত্রা। লাইভ।'**
  String get taglineBn;

  /// No description provided for @homeBn.
  ///
  /// In en, this message translates to:
  /// **'হোম'**
  String get homeBn;

  /// No description provided for @mapBn.
  ///
  /// In en, this message translates to:
  /// **'ম্যাপ'**
  String get mapBn;

  /// No description provided for @savedBn.
  ///
  /// In en, this message translates to:
  /// **'সংরক্ষিত'**
  String get savedBn;

  /// No description provided for @settingsBn.
  ///
  /// In en, this message translates to:
  /// **'সেটিংস'**
  String get settingsBn;

  /// No description provided for @adminBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাডমিন'**
  String get adminBn;

  /// No description provided for @searchPlaceholderBn.
  ///
  /// In en, this message translates to:
  /// **'ট্রেন, স্টেশন খুঁজুন…'**
  String get searchPlaceholderBn;

  /// No description provided for @fromBn.
  ///
  /// In en, this message translates to:
  /// **'থেকে'**
  String get fromBn;

  /// No description provided for @toBn.
  ///
  /// In en, this message translates to:
  /// **'যেখানে'**
  String get toBn;

  /// No description provided for @dateBn.
  ///
  /// In en, this message translates to:
  /// **'তারিখ'**
  String get dateBn;

  /// No description provided for @searchTrainsBn.
  ///
  /// In en, this message translates to:
  /// **'ট্রেন খুঁজুন'**
  String get searchTrainsBn;

  /// No description provided for @onTimeBn.
  ///
  /// In en, this message translates to:
  /// **'সময়মতো'**
  String get onTimeBn;

  /// No description provided for @delayedBn.
  ///
  /// In en, this message translates to:
  /// **'বিলম্বিত'**
  String get delayedBn;

  /// No description provided for @earlyBn.
  ///
  /// In en, this message translates to:
  /// **'আগে'**
  String get earlyBn;

  /// No description provided for @statusUnknownBn.
  ///
  /// In en, this message translates to:
  /// **'অজানা অবস্থা'**
  String get statusUnknownBn;

  /// No description provided for @liveBn.
  ///
  /// In en, this message translates to:
  /// **'লাইভ'**
  String get liveBn;

  /// No description provided for @staleBn.
  ///
  /// In en, this message translates to:
  /// **'পুরনো'**
  String get staleBn;

  /// No description provided for @confidenceBn.
  ///
  /// In en, this message translates to:
  /// **'তথ্যের উৎস'**
  String get confidenceBn;

  /// No description provided for @confOperatorBn.
  ///
  /// In en, this message translates to:
  /// **'অপারেটর প্রদত্ত'**
  String get confOperatorBn;

  /// No description provided for @confPassengerBn.
  ///
  /// In en, this message translates to:
  /// **'যাত্রী রিপোর্ট'**
  String get confPassengerBn;

  /// No description provided for @confEstimatedBn.
  ///
  /// In en, this message translates to:
  /// **'আনুমানিক'**
  String get confEstimatedBn;

  /// No description provided for @nextStationBn.
  ///
  /// In en, this message translates to:
  /// **'পরবর্তী স্টেশন'**
  String get nextStationBn;

  /// No description provided for @etaBn.
  ///
  /// In en, this message translates to:
  /// **'আনুমানিক পৌঁছানো'**
  String get etaBn;

  /// No description provided for @speedBn.
  ///
  /// In en, this message translates to:
  /// **'গতি'**
  String get speedBn;

  /// No description provided for @lastUpdatedBn.
  ///
  /// In en, this message translates to:
  /// **'আপডেট'**
  String get lastUpdatedBn;

  /// No description provided for @justNowBn.
  ///
  /// In en, this message translates to:
  /// **'এইমাত্র'**
  String get justNowBn;

  /// No description provided for @minAgoBn.
  ///
  /// In en, this message translates to:
  /// **'মিনিট আগে'**
  String get minAgoBn;

  /// No description provided for @kmphBn.
  ///
  /// In en, this message translates to:
  /// **'কিমি/ঘণ্টা'**
  String get kmphBn;

  /// No description provided for @demoDataBn.
  ///
  /// In en, this message translates to:
  /// **'ডেমো ডেটা — লাইভ নয়'**
  String get demoDataBn;

  /// No description provided for @demoNoteBn.
  ///
  /// In en, this message translates to:
  /// **'নকশা প্রিভিউয়ের জন্য নমুনা সময়সূচি। যাচাইকৃত রেলওয়ে ডেটা নয়।'**
  String get demoNoteBn;

  /// No description provided for @trackLiveBn.
  ///
  /// In en, this message translates to:
  /// **'লাইভ ট্র্যাক করুন'**
  String get trackLiveBn;

  /// No description provided for @viewOnMapBn.
  ///
  /// In en, this message translates to:
  /// **'ম্যাপে দেখুন'**
  String get viewOnMapBn;

  /// No description provided for @scheduleBn.
  ///
  /// In en, this message translates to:
  /// **'সময়সূচি'**
  String get scheduleBn;

  /// No description provided for @routeBn.
  ///
  /// In en, this message translates to:
  /// **'রুট'**
  String get routeBn;

  /// No description provided for @aboutBn.
  ///
  /// In en, this message translates to:
  /// **'সম্পর্কে'**
  String get aboutBn;

  /// No description provided for @trainNoBn.
  ///
  /// In en, this message translates to:
  /// **'ট্রেন নং'**
  String get trainNoBn;

  /// No description provided for @categoryBn.
  ///
  /// In en, this message translates to:
  /// **'ধরন'**
  String get categoryBn;

  /// No description provided for @directionBn.
  ///
  /// In en, this message translates to:
  /// **'দিক'**
  String get directionBn;

  /// No description provided for @upBn.
  ///
  /// In en, this message translates to:
  /// **'আপ'**
  String get upBn;

  /// No description provided for @downBn.
  ///
  /// In en, this message translates to:
  /// **'ডাউন'**
  String get downBn;

  /// No description provided for @operatingDaysBn.
  ///
  /// In en, this message translates to:
  /// **'চলাচলের দিন'**
  String get operatingDaysBn;

  /// No description provided for @platformBn.
  ///
  /// In en, this message translates to:
  /// **'প্ল্যাটফর্ম'**
  String get platformBn;

  /// No description provided for @scheduledBn.
  ///
  /// In en, this message translates to:
  /// **'নির্ধারিত'**
  String get scheduledBn;

  /// No description provided for @estimatedBn.
  ///
  /// In en, this message translates to:
  /// **'আনুমানিক'**
  String get estimatedBn;

  /// No description provided for @actualBn.
  ///
  /// In en, this message translates to:
  /// **'প্রকৃত'**
  String get actualBn;

  /// No description provided for @delayBn.
  ///
  /// In en, this message translates to:
  /// **'বিলম্ব'**
  String get delayBn;

  /// No description provided for @passedBn.
  ///
  /// In en, this message translates to:
  /// **'অতিক্রান্ত'**
  String get passedBn;

  /// No description provided for @currentBn.
  ///
  /// In en, this message translates to:
  /// **'বর্তমান'**
  String get currentBn;

  /// No description provided for @upcomingBn.
  ///
  /// In en, this message translates to:
  /// **'আসন্ন'**
  String get upcomingBn;

  /// No description provided for @savedJourneysBn.
  ///
  /// In en, this message translates to:
  /// **'সংরক্ষিত যাত্রা'**
  String get savedJourneysBn;

  /// No description provided for @savedTrainsBn.
  ///
  /// In en, this message translates to:
  /// **'সংরক্ষিত ট্রেন'**
  String get savedTrainsBn;

  /// No description provided for @recentSearchesBn.
  ///
  /// In en, this message translates to:
  /// **'সাম্প্রতিক অনুসন্ধান'**
  String get recentSearchesBn;

  /// No description provided for @clearAllBn.
  ///
  /// In en, this message translates to:
  /// **'সব মুছুন'**
  String get clearAllBn;

  /// No description provided for @trackAlertsBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যালার্ট চালু করুন'**
  String get trackAlertsBn;

  /// No description provided for @removeSavedBn.
  ///
  /// In en, this message translates to:
  /// **'সরান'**
  String get removeSavedBn;

  /// No description provided for @addSavedBn.
  ///
  /// In en, this message translates to:
  /// **'যাত্রা সংরক্ষণ করুন'**
  String get addSavedBn;

  /// No description provided for @emptySavedBn.
  ///
  /// In en, this message translates to:
  /// **'এখনো কোনো যাত্রা সংরক্ষিত নেই'**
  String get emptySavedBn;

  /// No description provided for @emptySavedSubBn.
  ///
  /// In en, this message translates to:
  /// **'যেকোনো ট্রেনে বুকমার্কে ট্যাপ করে এখানে সংরক্ষণ করুন।'**
  String get emptySavedSubBn;

  /// No description provided for @languageBn.
  ///
  /// In en, this message translates to:
  /// **'ভাষা'**
  String get languageBn;

  /// No description provided for @themeBn.
  ///
  /// In en, this message translates to:
  /// **'থিম'**
  String get themeBn;

  /// No description provided for @notificationsBn.
  ///
  /// In en, this message translates to:
  /// **'বিজ্ঞপ্তি'**
  String get notificationsBn;

  /// No description provided for @locationAccessBn.
  ///
  /// In en, this message translates to:
  /// **'অবস্থান অনুমতি'**
  String get locationAccessBn;

  /// No description provided for @privacyBn.
  ///
  /// In en, this message translates to:
  /// **'গোপনীয়তা ও নিরাপত্তা'**
  String get privacyBn;

  /// No description provided for @helpBn.
  ///
  /// In en, this message translates to:
  /// **'সাহায্য ও সহায়তা'**
  String get helpBn;

  /// No description provided for @aboutAppBn.
  ///
  /// In en, this message translates to:
  /// **'রেলবন্ধু সম্পর্কে'**
  String get aboutAppBn;

  /// No description provided for @logoutBn.
  ///
  /// In en, this message translates to:
  /// **'লগ আউট'**
  String get logoutBn;

  /// No description provided for @alwaysAllowBn.
  ///
  /// In en, this message translates to:
  /// **'সবসময় অনুমোদিত'**
  String get alwaysAllowBn;

  /// No description provided for @deniedBn.
  ///
  /// In en, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get deniedBn;

  /// No description provided for @notAskedBn.
  ///
  /// In en, this message translates to:
  /// **'জিজ্ঞাসা করা হয়নি'**
  String get notAskedBn;

  /// No description provided for @lightBn.
  ///
  /// In en, this message translates to:
  /// **'লাইট'**
  String get lightBn;

  /// No description provided for @darkBn.
  ///
  /// In en, this message translates to:
  /// **'ডার্ক'**
  String get darkBn;

  /// No description provided for @systemBn.
  ///
  /// In en, this message translates to:
  /// **'সিস্টেম'**
  String get systemBn;

  /// No description provided for @loginBn.
  ///
  /// In en, this message translates to:
  /// **'সাইন ইন'**
  String get loginBn;

  /// No description provided for @signupBn.
  ///
  /// In en, this message translates to:
  /// **'সাইন আপ'**
  String get signupBn;

  /// No description provided for @continueGoogleBn.
  ///
  /// In en, this message translates to:
  /// **'গুগল দিয়ে চালু করুন'**
  String get continueGoogleBn;

  /// No description provided for @welcomeBackBn.
  ///
  /// In en, this message translates to:
  /// **'ফিরে আসার জন্য স্বাগতম!'**
  String get welcomeBackBn;

  /// No description provided for @signInSubtitleBn.
  ///
  /// In en, this message translates to:
  /// **'আপনার যাত্রা চালু করতে সাইন ইন করুন।'**
  String get signInSubtitleBn;

  /// No description provided for @emailBn.
  ///
  /// In en, this message translates to:
  /// **'ইমেইল'**
  String get emailBn;

  /// No description provided for @passwordBn.
  ///
  /// In en, this message translates to:
  /// **'পাসওয়ার্ড'**
  String get passwordBn;

  /// No description provided for @signInButtonBn.
  ///
  /// In en, this message translates to:
  /// **'সাইন ইন'**
  String get signInButtonBn;

  /// No description provided for @createAccountBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট তৈরি করুন'**
  String get createAccountBn;

  /// No description provided for @noAccountBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট নেই?'**
  String get noAccountBn;

  /// No description provided for @haveAccountBn.
  ///
  /// In en, this message translates to:
  /// **'পূর্বে অ্যাকাউন্ট আছে?'**
  String get haveAccountBn;

  /// No description provided for @signInLinkBn.
  ///
  /// In en, this message translates to:
  /// **'সাইন ইন করুন'**
  String get signInLinkBn;

  /// No description provided for @createAccountLinkBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট তৈরি করুন'**
  String get createAccountLinkBn;

  /// No description provided for @invalidCredentialsBn.
  ///
  /// In en, this message translates to:
  /// **'অবৈধ ইমেইল বা পাসওয়ার্ড।'**
  String get invalidCredentialsBn;

  /// No description provided for @emailRequiredBn.
  ///
  /// In en, this message translates to:
  /// **'ইমেইল প্রয়োজন।'**
  String get emailRequiredBn;

  /// No description provided for @invalidEmailBn.
  ///
  /// In en, this message translates to:
  /// **'অনুগ্রহ করে একটি বৈধ ইমেইল ঠিকানা দিন।'**
  String get invalidEmailBn;

  /// No description provided for @passwordRequiredBn.
  ///
  /// In en, this message translates to:
  /// **'পাসওয়ার্ড প্রয়োজন।'**
  String get passwordRequiredBn;

  /// No description provided for @passwordTooShortBn.
  ///
  /// In en, this message translates to:
  /// **'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।'**
  String get passwordTooShortBn;

  /// No description provided for @passwordsMustMatchBn.
  ///
  /// In en, this message translates to:
  /// **'পাসওয়ার্ড মিলছে না'**
  String get passwordsMustMatchBn;

  /// No description provided for @getStartedBn.
  ///
  /// In en, this message translates to:
  /// **'শুরু করুন'**
  String get getStartedBn;

  /// No description provided for @skipBn.
  ///
  /// In en, this message translates to:
  /// **'এড়িয়ে যান'**
  String get skipBn;

  /// No description provided for @nextBn.
  ///
  /// In en, this message translates to:
  /// **'পরবর্তী'**
  String get nextBn;

  /// No description provided for @cancelBn.
  ///
  /// In en, this message translates to:
  /// **'বাতিল'**
  String get cancelBn;

  /// No description provided for @clearBn.
  ///
  /// In en, this message translates to:
  /// **'মুছুন'**
  String get clearBn;

  /// No description provided for @saveChangesBn.
  ///
  /// In en, this message translates to:
  /// **'পরিবর্তন সংরক্ষণ করুন'**
  String get saveChangesBn;

  /// No description provided for @confirmDeleteBn.
  ///
  /// In en, this message translates to:
  /// **'মুছে ফেলার নিশ্চিত করুন'**
  String get confirmDeleteBn;

  /// No description provided for @retryBn.
  ///
  /// In en, this message translates to:
  /// **'আবার চেষ্টা করুন'**
  String get retryBn;

  /// No description provided for @loadingBn.
  ///
  /// In en, this message translates to:
  /// **'লোড হচ্ছে…'**
  String get loadingBn;

  /// No description provided for @offlineBn.
  ///
  /// In en, this message translates to:
  /// **'আপনি অফলাইনে আছেন'**
  String get offlineBn;

  /// No description provided for @offlineSubBn.
  ///
  /// In en, this message translates to:
  /// **'সংরক্ষিত তথ্য দেখানো হচ্ছে। লাইভ আপডেট বন্ধ।'**
  String get offlineSubBn;

  /// No description provided for @noResultsBn.
  ///
  /// In en, this message translates to:
  /// **'কোনো ট্রেন পাওয়া যায়নি'**
  String get noResultsBn;

  /// No description provided for @noResultsSubBn.
  ///
  /// In en, this message translates to:
  /// **'অন্য রুট বা তারিখ চেষ্টা করুন।'**
  String get noResultsSubBn;

  /// No description provided for @serviceUnavailableBn.
  ///
  /// In en, this message translates to:
  /// **'সেবা অনুপলব্দ'**
  String get serviceUnavailableBn;

  /// No description provided for @trackingUnavailableBn.
  ///
  /// In en, this message translates to:
  /// **'এই ট্রেনের লাইভ ট্র্যাকিং এখনো উপলব্ধ নয়।'**
  String get trackingUnavailableBn;

  /// No description provided for @trackingUnavailableSubBn.
  ///
  /// In en, this message translates to:
  /// **'যাচাইকৃত অবস্থান ফিড সংযুক্ত হলেই এখানে বোতামটি দেখানো হবে।'**
  String get trackingUnavailableSubBn;

  /// No description provided for @zoomInBn.
  ///
  /// In en, this message translates to:
  /// **'জুম ইন'**
  String get zoomInBn;

  /// No description provided for @zoomOutBn.
  ///
  /// In en, this message translates to:
  /// **'জুম আউট'**
  String get zoomOutBn;

  /// No description provided for @recenterBn.
  ///
  /// In en, this message translates to:
  /// **'ট্রেনে ফিরুন'**
  String get recenterBn;

  /// No description provided for @pauseLiveBn.
  ///
  /// In en, this message translates to:
  /// **'লাইভ বন্ধ করুন'**
  String get pauseLiveBn;

  /// No description provided for @resumeLiveBn.
  ///
  /// In en, this message translates to:
  /// **'লাইভ চালু করুন'**
  String get resumeLiveBn;

  /// No description provided for @notificationsOnBn.
  ///
  /// In en, this message translates to:
  /// **'চালু'**
  String get notificationsOnBn;

  /// No description provided for @notificationsOffBn.
  ///
  /// In en, this message translates to:
  /// **'বন্ধ'**
  String get notificationsOffBn;

  /// No description provided for @dashboardBn.
  ///
  /// In en, this message translates to:
  /// **'ড্যাশবোর্ড'**
  String get dashboardBn;

  /// No description provided for @auditBn.
  ///
  /// In en, this message translates to:
  /// **'অডিট লগ'**
  String get auditBn;

  /// No description provided for @stationsBn.
  ///
  /// In en, this message translates to:
  /// **'স্টেশন'**
  String get stationsBn;

  /// No description provided for @trainsBn.
  ///
  /// In en, this message translates to:
  /// **'ট্রেন'**
  String get trainsBn;

  /// No description provided for @liveTrainsBn.
  ///
  /// In en, this message translates to:
  /// **'লাইভ ট্রেন'**
  String get liveTrainsBn;

  /// No description provided for @welcomeBn.
  ///
  /// In en, this message translates to:
  /// **'স্বাগতম'**
  String get welcomeBn;

  /// No description provided for @journeyStartsBn.
  ///
  /// In en, this message translates to:
  /// **'আপনার যাত্রা শুরু হচ্ছে'**
  String get journeyStartsBn;

  /// No description provided for @discoverTrainsBn.
  ///
  /// In en, this message translates to:
  /// **'ট্রেন খুঁজুন, রুট অন্বেষণ করুন এবং আপনার যাত্রার সময় সংযুক্ত থাকুন।'**
  String get discoverTrainsBn;

  /// No description provided for @continueGuestBn.
  ///
  /// In en, this message translates to:
  /// **'অতিথি হিসাবে চালু করুন'**
  String get continueGuestBn;

  /// No description provided for @termsBn.
  ///
  /// In en, this message translates to:
  /// **'শর্তাবলী'**
  String get termsBn;

  /// No description provided for @rememberMeBn.
  ///
  /// In en, this message translates to:
  /// **'আমাকে মনে রাখুন'**
  String get rememberMeBn;

  /// No description provided for @forgotPasswordBn.
  ///
  /// In en, this message translates to:
  /// **'পাসওয়ার্ড ভুলে গেছেন?'**
  String get forgotPasswordBn;

  /// No description provided for @orContinueWithBn.
  ///
  /// In en, this message translates to:
  /// **'অথবা চালু করুন'**
  String get orContinueWithBn;

  /// No description provided for @fullNameBn.
  ///
  /// In en, this message translates to:
  /// **'পুরো নাম'**
  String get fullNameBn;

  /// No description provided for @emailAddressBn.
  ///
  /// In en, this message translates to:
  /// **'ইমেইল ঠিকানা'**
  String get emailAddressBn;

  /// No description provided for @phoneNumberBn.
  ///
  /// In en, this message translates to:
  /// **'ফোন নম্বর'**
  String get phoneNumberBn;

  /// No description provided for @createAccountButtonBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট তৈরি করুন'**
  String get createAccountButtonBn;

  /// No description provided for @termsConsentBn.
  ///
  /// In en, this message translates to:
  /// **'আমি শর্তাবলী ও গোপনীয়তা নীতিতে সম্মত'**
  String get termsConsentBn;

  /// No description provided for @verifiedBn.
  ///
  /// In en, this message translates to:
  /// **'যাচাইকৃত'**
  String get verifiedBn;

  /// No description provided for @myJourneysBn.
  ///
  /// In en, this message translates to:
  /// **'আমার যাত্রা'**
  String get myJourneysBn;

  /// No description provided for @appearanceBn.
  ///
  /// In en, this message translates to:
  /// **'চেহারা'**
  String get appearanceBn;

  /// No description provided for @profileUpdatedBn.
  ///
  /// In en, this message translates to:
  /// **'প্রোফাইল সফলভাবে আপডেট করা হয়েছে।'**
  String get profileUpdatedBn;

  /// No description provided for @accountDeletedBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট সফলভাবে মুছে ফেলা হয়েছে।'**
  String get accountDeletedBn;

  /// No description provided for @accountCreatedSuccessBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট সফলভাবে তৈরি করা হয়েছে।'**
  String get accountCreatedSuccessBn;

  /// No description provided for @emailVerifiedBn.
  ///
  /// In en, this message translates to:
  /// **'ইমেইল সফলভাবে যাচাই করা হয়েছে।'**
  String get emailVerifiedBn;

  /// No description provided for @networkErrorBn.
  ///
  /// In en, this message translates to:
  /// **'নেটওয়ার্ক ত্রুটি। অনুগ্রহ করে আবার চেষ্টা করুন।'**
  String get networkErrorBn;

  /// No description provided for @expiredSessionBn.
  ///
  /// In en, this message translates to:
  /// **'আপনার সেশন মেয়াদ শেষ হয়েছে। অনুগ্রহ করে সাইন ইন করুন।'**
  String get expiredSessionBn;

  /// No description provided for @stationInfoBn.
  ///
  /// In en, this message translates to:
  /// **'স্টেশনের তথ্য'**
  String get stationInfoBn;

  /// No description provided for @codeBn.
  ///
  /// In en, this message translates to:
  /// **'কোড'**
  String get codeBn;

  /// No description provided for @locationBn.
  ///
  /// In en, this message translates to:
  /// **'অবস্থান'**
  String get locationBn;

  /// No description provided for @facilitiesBn.
  ///
  /// In en, this message translates to:
  /// **'সুবিধা'**
  String get facilitiesBn;

  /// No description provided for @noStationTrainsBn.
  ///
  /// In en, this message translates to:
  /// **'এখন এখানে কোনো ট্রেন নির্ধারিত নেই।'**
  String get noStationTrainsBn;

  /// No description provided for @routeToStationBn.
  ///
  /// In en, this message translates to:
  /// **'স্টেশনে রুট'**
  String get routeToStationBn;

  /// No description provided for @popularTrainsBn.
  ///
  /// In en, this message translates to:
  /// **'জনপ্রিয় ট্রেন'**
  String get popularTrainsBn;

  /// No description provided for @popularRoutesBn.
  ///
  /// In en, this message translates to:
  /// **'জনপ্রিয় রুট'**
  String get popularRoutesBn;

  /// No description provided for @seeAllBn.
  ///
  /// In en, this message translates to:
  /// **'সব দেখুন'**
  String get seeAllBn;

  /// No description provided for @planJourneyBn.
  ///
  /// In en, this message translates to:
  /// **'আপনার যাত্রা পরিকল্পনা করুন'**
  String get planJourneyBn;

  /// No description provided for @goodMorningBn.
  ///
  /// In en, this message translates to:
  /// **'সুপ্রভাত!'**
  String get goodMorningBn;

  /// No description provided for @sameStationBn.
  ///
  /// In en, this message translates to:
  /// **'থেকে ও যেখানে স্টেশন এক হতে পারে না।'**
  String get sameStationBn;

  /// No description provided for @pickStationsBn.
  ///
  /// In en, this message translates to:
  /// **'অনুগ্রহ করে দুটি স্টেশনই নির্বাচন করুন।'**
  String get pickStationsBn;

  /// No description provided for @upcomingTrainsBn.
  ///
  /// In en, this message translates to:
  /// **'আসন্ন ট্রেন'**
  String get upcomingTrainsBn;

  /// No description provided for @guestUserBn.
  ///
  /// In en, this message translates to:
  /// **'রেলবন্ধু ব্যবহারকারী'**
  String get guestUserBn;

  /// No description provided for @guestSubBn.
  ///
  /// In en, this message translates to:
  /// **'guest@railbondhu.app'**
  String get guestSubBn;

  /// No description provided for @searchTrainsHintBn.
  ///
  /// In en, this message translates to:
  /// **'ট্রেনের নাম বা নম্বর দিয়ে খুঁজুন'**
  String get searchTrainsHintBn;

  /// No description provided for @noMatchBn.
  ///
  /// In en, this message translates to:
  /// **'আপনার অনুসন্ধানের সাথে কোনো ট্রেন মিলছে না।'**
  String get noMatchBn;

  /// No description provided for @passedStationBn.
  ///
  /// In en, this message translates to:
  /// **'অতিক্রান্ত'**
  String get passedStationBn;

  /// No description provided for @enRouteBn.
  ///
  /// In en, this message translates to:
  /// **'চলমান'**
  String get enRouteBn;

  /// No description provided for @notStartedBn.
  ///
  /// In en, this message translates to:
  /// **'শুরু হয়নি'**
  String get notStartedBn;

  /// No description provided for @searchTitleBn.
  ///
  /// In en, this message translates to:
  /// **'ট্রেন খুঁজুন'**
  String get searchTitleBn;

  /// No description provided for @filtersBn.
  ///
  /// In en, this message translates to:
  /// **'ফিল্টার'**
  String get filtersBn;

  /// No description provided for @resetBn.
  ///
  /// In en, this message translates to:
  /// **'রিসেট'**
  String get resetBn;

  /// No description provided for @allBn.
  ///
  /// In en, this message translates to:
  /// **'সব'**
  String get allBn;

  /// No description provided for @sendResetLinkBn.
  ///
  /// In en, this message translates to:
  /// **'রিসেট লিঙ্ক পাঠান'**
  String get sendResetLinkBn;

  /// No description provided for @backToLoginBn.
  ///
  /// In en, this message translates to:
  /// **'লগইন স্ক্রিনে ফিরে যান'**
  String get backToLoginBn;

  /// No description provided for @verifyEmailBn.
  ///
  /// In en, this message translates to:
  /// **'আপনার ইমেইল যাচাই করুন'**
  String get verifyEmailBn;

  /// No description provided for @verifyEmailSubBn.
  ///
  /// In en, this message translates to:
  /// **'একটি যাচাইকরণ লিঙ্ক পাঠানো হয়েছে'**
  String get verifyEmailSubBn;

  /// No description provided for @resendVerificationBn.
  ///
  /// In en, this message translates to:
  /// **'যাচাইকরণ ইমেইল আবার পাঠান'**
  String get resendVerificationBn;

  /// No description provided for @changeEmailBn.
  ///
  /// In en, this message translates to:
  /// **'ইমেইল পরিবর্তন করুন'**
  String get changeEmailBn;

  /// No description provided for @userProfileBn.
  ///
  /// In en, this message translates to:
  /// **'ব্যবহারকারী প্রোফাইল'**
  String get userProfileBn;

  /// No description provided for @editProfileBn.
  ///
  /// In en, this message translates to:
  /// **'প্রোফাইল সম্পাদনা করুন'**
  String get editProfileBn;

  /// No description provided for @myTravelActivityBn.
  ///
  /// In en, this message translates to:
  /// **'আমার ভ্রমণ কার্যক্রম'**
  String get myTravelActivityBn;

  /// No description provided for @savedRoutesBn.
  ///
  /// In en, this message translates to:
  /// **'সংরক্ষিত রুট'**
  String get savedRoutesBn;

  /// No description provided for @activeJourneyBn.
  ///
  /// In en, this message translates to:
  /// **'সক্রিয় যাত্রা'**
  String get activeJourneyBn;

  /// No description provided for @journeyAlertsBn.
  ///
  /// In en, this message translates to:
  /// **'যাত্রার অ্যালার্ট'**
  String get journeyAlertsBn;

  /// No description provided for @quickActionsBn.
  ///
  /// In en, this message translates to:
  /// **'দ্রুত কাজ'**
  String get quickActionsBn;

  /// No description provided for @accountInformationBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট তথ্য'**
  String get accountInformationBn;

  /// No description provided for @emailReadOnlyBn.
  ///
  /// In en, this message translates to:
  /// **'ইমেইল (শুধুমাত্র পাঠযোগ্য)'**
  String get emailReadOnlyBn;

  /// No description provided for @phoneVerificationBn.
  ///
  /// In en, this message translates to:
  /// **'ফোন যাচাইকরণ'**
  String get phoneVerificationBn;

  /// No description provided for @preferredLanguageBn.
  ///
  /// In en, this message translates to:
  /// **'পছন্দের ভাষা'**
  String get preferredLanguageBn;

  /// No description provided for @optionalPreferencesBn.
  ///
  /// In en, this message translates to:
  /// **'ঐচ্ছিক পছন্দ'**
  String get optionalPreferencesBn;

  /// No description provided for @removePhotoBn.
  ///
  /// In en, this message translates to:
  /// **'ছবি সরান'**
  String get removePhotoBn;

  /// No description provided for @uploadProgressBn.
  ///
  /// In en, this message translates to:
  /// **'আপলোড হচ্ছে…'**
  String get uploadProgressBn;

  /// No description provided for @accountSecurityBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট নিরাপত্তা'**
  String get accountSecurityBn;

  /// No description provided for @changePasswordBn.
  ///
  /// In en, this message translates to:
  /// **'পাসওয়ার্ড পরিবর্তন করুন'**
  String get changePasswordBn;

  /// No description provided for @verifiedEmailBn.
  ///
  /// In en, this message translates to:
  /// **'যাচাইকৃত ইমেইল'**
  String get verifiedEmailBn;

  /// No description provided for @verifiedPhoneBn.
  ///
  /// In en, this message translates to:
  /// **'যাচাইকৃত ফোন'**
  String get verifiedPhoneBn;

  /// No description provided for @activeSessionsBn.
  ///
  /// In en, this message translates to:
  /// **'সক্রিয় সেশন'**
  String get activeSessionsBn;

  /// No description provided for @privacySecurityBn.
  ///
  /// In en, this message translates to:
  /// **'গোপনীয়তা ও নিরাপত্তা'**
  String get privacySecurityBn;

  /// No description provided for @deleteAccountBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট মুছুন'**
  String get deleteAccountBn;

  /// No description provided for @currentPasswordBn.
  ///
  /// In en, this message translates to:
  /// **'বর্তমান পাসওয়ার্ড'**
  String get currentPasswordBn;

  /// No description provided for @newPasswordBn.
  ///
  /// In en, this message translates to:
  /// **'নতুন পাসওয়ার্ড'**
  String get newPasswordBn;

  /// No description provided for @confirmNewPasswordBn.
  ///
  /// In en, this message translates to:
  /// **'নতুন পাসওয়ার্ড নিশ্চিত করুন'**
  String get confirmNewPasswordBn;

  /// No description provided for @updatePasswordBn.
  ///
  /// In en, this message translates to:
  /// **'পাসওয়ার্ড আপডেট করুন'**
  String get updatePasswordBn;

  /// No description provided for @deleteAccountTitleBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট মুছুন'**
  String get deleteAccountTitleBn;

  /// No description provided for @deleteAccountSubBn.
  ///
  /// In en, this message translates to:
  /// **'এটি আপনার অ্যাকাউন্ট এবং সব সংশ্লিষ্ট ডেটা স্থায়ীভাবে মুছে ফেলবে। এটি পূর্বাবস্থায় ফেরানো যাবে না।'**
  String get deleteAccountSubBn;

  /// No description provided for @accountCreatedBn.
  ///
  /// In en, this message translates to:
  /// **'অ্যাকাউন্ট তৈরি করা হয়েছে'**
  String get accountCreatedBn;

  /// No description provided for @savedStationsBn.
  ///
  /// In en, this message translates to:
  /// **'সংরক্ষিত স্টেশন'**
  String get savedStationsBn;

  /// No description provided for @nameBn.
  ///
  /// In en, this message translates to:
  /// **'নাম'**
  String get nameBn;

  /// No description provided for @phoneLabelBn.
  ///
  /// In en, this message translates to:
  /// **'ফোন'**
  String get phoneLabelBn;

  /// No description provided for @editProfileTitleBn.
  ///
  /// In en, this message translates to:
  /// **'প্রোফাইল সম্পাদনা করুন'**
  String get editProfileTitleBn;

  /// No description provided for @loggedOutTitleBn.
  ///
  /// In en, this message translates to:
  /// **'সাইন আউট হয়েছে'**
  String get loggedOutTitleBn;

  /// No description provided for @loggedOutSubBn.
  ///
  /// In en, this message translates to:
  /// **'আপনি সফলভাবে সাইন আউট করেছেন।'**
  String get loggedOutSubBn;

  /// No description provided for @backToHomeBn.
  ///
  /// In en, this message translates to:
  /// **'হোমে ফিরে যান'**
  String get backToHomeBn;

  /// No description provided for @helpSupportBn.
  ///
  /// In en, this message translates to:
  /// **'সাহায্য ও সহায়তা'**
  String get helpSupportBn;

  /// No description provided for @aboutRailBondhuBn.
  ///
  /// In en, this message translates to:
  /// **'রেলবন্ধু সম্পর্কে'**
  String get aboutRailBondhuBn;

  /// No description provided for @logoutConfirmBn.
  ///
  /// In en, this message translates to:
  /// **'আপনি কি সাইন আউট করতে চান?'**
  String get logoutConfirmBn;

  /// No description provided for @logoutConfirmSubBn.
  ///
  /// In en, this message translates to:
  /// **'আপনার অ্যাকাউন্ট এবং সংরক্ষিত ডেটা অক্ষুণ্ন থাকবে।'**
  String get logoutConfirmSubBn;

  /// No description provided for @settingsTitleBn.
  ///
  /// In en, this message translates to:
  /// **'সেটিংস'**
  String get settingsTitleBn;

  /// No description provided for @themeSystemBn.
  ///
  /// In en, this message translates to:
  /// **'সিস্টেম'**
  String get themeSystemBn;

  /// No description provided for @themeLightBn.
  ///
  /// In en, this message translates to:
  /// **'লাইট'**
  String get themeLightBn;

  /// No description provided for @themeDarkBn.
  ///
  /// In en, this message translates to:
  /// **'ডার্ক'**
  String get themeDarkBn;

  /// No description provided for @notificationsLabelBn.
  ///
  /// In en, this message translates to:
  /// **'বিজ্ঞপ্তি'**
  String get notificationsLabelBn;

  /// No description provided for @locationPermissionBn.
  ///
  /// In en, this message translates to:
  /// **'অবস্থান অনুমতি'**
  String get locationPermissionBn;

  /// No description provided for @trackingTitleBn.
  ///
  /// In en, this message translates to:
  /// **'লাইভ অবস্থান শেয়ার করুন'**
  String get trackingTitleBn;

  /// No description provided for @trackingSubtitleBn.
  String get trackingSubtitleBn;

  /// No description provided for @consentWhatBn.
  String get consentWhatBn;

  /// No description provided for @consentWhenBn.
  String get consentWhenBn;

  /// No description provided for @consentWhyBn.
  String get consentWhyBn;

  /// No description provided for @consentHowLongBn.
  String get consentHowLongBn;

  /// No description provided for @startSharingBn.
  String get startSharingBn;

  /// No description provided for @stopSharingBn.
  String get stopSharingBn;

  /// No description provided for @sharingActiveBn.
  String get sharingActiveBn;

  /// No description provided for @sharingStoppedBn.
  String get sharingStoppedBn;

  /// No description provided for @gpsReportSubmittedBn.
  String get gpsReportSubmittedBn;

  /// No description provided for @reportSubmissionFailedBn.
  String get reportSubmissionFailedBn;

  /// No description provided for @rateLimitBn.
  String get rateLimitBn;

  /// No description provided for @locationGrantedBn.
  String get locationGrantedBn;

  /// No description provided for @locationDeniedBn.
  String get locationDeniedBn;

  /// No description provided for @locationPermanentlyDeniedBn.
  String get locationPermanentlyDeniedBn;

  /// No description provided for @noBackgroundLocationBn.
  String get noBackgroundLocationBn;

  /// No description provided for @preciseLocationNotSharedBn.
  String get preciseLocationNotSharedBn;

  /// No description provided for @privacyAndSecurityBn.
  ///
  /// In en, this message translates to:
  /// **'গোপনীয়তা ও নিরাপত্তা'**
  String get privacyAndSecurityBn;

  /// No description provided for @helpAndSupportBn.
  ///
  /// In en, this message translates to:
  /// **'সাহায্য ও সহায়তা'**
  String get helpAndSupportBn;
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

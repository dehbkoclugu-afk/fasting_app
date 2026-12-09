import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_no.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('es', '419'),
    Locale('es', 'ES'),
    Locale('fi'),
    Locale('fr'),
    Locale('he'),
    Locale('hi'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('no'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sv'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'CN'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Lumi'**
  String get appTitle;

  /// No description provided for @greeting_morning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greeting_morning;

  /// No description provided for @greeting_afternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greeting_afternoon;

  /// No description provided for @greeting_evening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greeting_evening;

  /// No description provided for @tab_timer.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tab_timer;

  /// No description provided for @tab_explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tab_explore;

  /// No description provided for @tab_stats.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get tab_stats;

  /// No description provided for @tab_meals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get tab_meals;

  /// No description provided for @tab_achievements.
  ///
  /// In en, this message translates to:
  /// **'Awards'**
  String get tab_achievements;

  /// No description provided for @tab_profile.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tab_profile;

  /// No description provided for @timer_fasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting Time'**
  String get timer_fasting;

  /// No description provided for @timer_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get timer_remaining;

  /// No description provided for @timer_elapsed.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get timer_elapsed;

  /// No description provided for @timer_start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get timer_start;

  /// No description provided for @timer_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get timer_stop;

  /// No description provided for @timer_completed.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get timer_completed;

  /// No description provided for @timer_completedMessage.
  ///
  /// In en, this message translates to:
  /// **'You completed your fast successfully!'**
  String get timer_completedMessage;

  /// No description provided for @timer_selectPlan.
  ///
  /// In en, this message translates to:
  /// **'Select Fasting Plan'**
  String get timer_selectPlan;

  /// No description provided for @timer_stopConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to end the fast early?'**
  String get timer_stopConfirm;

  /// No description provided for @timer_stopTitle.
  ///
  /// In en, this message translates to:
  /// **'End Fast'**
  String get timer_stopTitle;

  /// No description provided for @timer_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get timer_cancel;

  /// No description provided for @timer_confirmStop.
  ///
  /// In en, this message translates to:
  /// **'Yes, End'**
  String get timer_confirmStop;

  /// No description provided for @phase_anabolic.
  ///
  /// In en, this message translates to:
  /// **'Anabolic'**
  String get phase_anabolic;

  /// No description provided for @phase_anabolicDesc.
  ///
  /// In en, this message translates to:
  /// **'Digestion in progress'**
  String get phase_anabolicDesc;

  /// No description provided for @phase_catabolic.
  ///
  /// In en, this message translates to:
  /// **'Catabolic'**
  String get phase_catabolic;

  /// No description provided for @phase_catabolicDesc.
  ///
  /// In en, this message translates to:
  /// **'Energy transition'**
  String get phase_catabolicDesc;

  /// No description provided for @phase_fatBurning.
  ///
  /// In en, this message translates to:
  /// **'Fat Burning'**
  String get phase_fatBurning;

  /// No description provided for @phase_fatBurningDesc.
  ///
  /// In en, this message translates to:
  /// **'Fat burning started'**
  String get phase_fatBurningDesc;

  /// No description provided for @phase_ketosis.
  ///
  /// In en, this message translates to:
  /// **'Ketosis'**
  String get phase_ketosis;

  /// No description provided for @phase_ketosisDesc.
  ///
  /// In en, this message translates to:
  /// **'Ketone production active'**
  String get phase_ketosisDesc;

  /// No description provided for @phase_autophagy.
  ///
  /// In en, this message translates to:
  /// **'Autophagy'**
  String get phase_autophagy;

  /// No description provided for @phase_autophagyDesc.
  ///
  /// In en, this message translates to:
  /// **'Cell renewal'**
  String get phase_autophagyDesc;

  /// No description provided for @stats_title.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get stats_title;

  /// No description provided for @stats_week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get stats_week;

  /// No description provided for @stats_month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get stats_month;

  /// No description provided for @stats_year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get stats_year;

  /// No description provided for @stats_totalFasts.
  ///
  /// In en, this message translates to:
  /// **'Total Fasts'**
  String get stats_totalFasts;

  /// No description provided for @stats_average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get stats_average;

  /// No description provided for @stats_fastDuration.
  ///
  /// In en, this message translates to:
  /// **'fast duration'**
  String get stats_fastDuration;

  /// No description provided for @stats_streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get stats_streak;

  /// No description provided for @stats_daysConsecutive.
  ///
  /// In en, this message translates to:
  /// **'consecutive days'**
  String get stats_daysConsecutive;

  /// No description provided for @stats_success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get stats_success;

  /// No description provided for @stats_completion.
  ///
  /// In en, this message translates to:
  /// **'completion'**
  String get stats_completion;

  /// No description provided for @stats_weeklyFasting.
  ///
  /// In en, this message translates to:
  /// **'Weekly Fasting'**
  String get stats_weeklyFasting;

  /// No description provided for @stats_monthlyView.
  ///
  /// In en, this message translates to:
  /// **'Monthly View'**
  String get stats_monthlyView;

  /// No description provided for @stats_weightChange.
  ///
  /// In en, this message translates to:
  /// **'Weight Change'**
  String get stats_weightChange;

  /// No description provided for @heatmap_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get heatmap_none;

  /// No description provided for @heatmap_low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get heatmap_low;

  /// No description provided for @heatmap_good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get heatmap_good;

  /// No description provided for @heatmap_full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get heatmap_full;

  /// No description provided for @meals_title.
  ///
  /// In en, this message translates to:
  /// **'Meals & Nutrition'**
  String get meals_title;

  /// No description provided for @meals_eatingWindow.
  ///
  /// In en, this message translates to:
  /// **'Eating Window'**
  String get meals_eatingWindow;

  /// No description provided for @meals_windowOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get meals_windowOpen;

  /// No description provided for @meals_windowFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get meals_windowFasting;

  /// No description provided for @meals_calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get meals_calories;

  /// No description provided for @meals_protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get meals_protein;

  /// No description provided for @meals_carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get meals_carbs;

  /// No description provided for @meals_fat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get meals_fat;

  /// No description provided for @meals_todayMeals.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Meals'**
  String get meals_todayMeals;

  /// No description provided for @meals_noMeals.
  ///
  /// In en, this message translates to:
  /// **'No meals added yet'**
  String get meals_noMeals;

  /// No description provided for @meals_breakfastSuggestions.
  ///
  /// In en, this message translates to:
  /// **'High-Protein GLP-1 Ideas'**
  String get meals_breakfastSuggestions;

  /// No description provided for @meals_addMeal.
  ///
  /// In en, this message translates to:
  /// **'Add Meal'**
  String get meals_addMeal;

  /// No description provided for @profile_title.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile_title;

  /// No description provided for @profile_user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get profile_user;

  /// No description provided for @profile_planActive.
  ///
  /// In en, this message translates to:
  /// **'{plan} Plan active'**
  String profile_planActive(String plan);

  /// No description provided for @profile_upgradePremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get profile_upgradePremium;

  /// No description provided for @profile_premiumDesc.
  ///
  /// In en, this message translates to:
  /// **'All GLP-1 insights, AI protein scanner & doctor summary'**
  String get profile_premiumDesc;

  /// No description provided for @profile_bodyMetrics.
  ///
  /// In en, this message translates to:
  /// **'Body Metrics'**
  String get profile_bodyMetrics;

  /// No description provided for @profile_height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get profile_height;

  /// No description provided for @profile_weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get profile_weight;

  /// No description provided for @profile_targetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target Weight'**
  String get profile_targetWeight;

  /// No description provided for @profile_bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get profile_bmi;

  /// No description provided for @profile_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profile_settings;

  /// No description provided for @profile_notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profile_notifications;

  /// No description provided for @profile_darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get profile_darkTheme;

  /// No description provided for @profile_waterReminder.
  ///
  /// In en, this message translates to:
  /// **'Water Reminder'**
  String get profile_waterReminder;

  /// No description provided for @profile_phaseNotifications.
  ///
  /// In en, this message translates to:
  /// **'Phase Notifications'**
  String get profile_phaseNotifications;

  /// No description provided for @profile_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profile_language;

  /// No description provided for @profile_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profile_about;

  /// No description provided for @profile_rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get profile_rateApp;

  /// No description provided for @profile_share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get profile_share;

  /// No description provided for @profile_privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get profile_privacyPolicy;

  /// No description provided for @profile_version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get profile_version;

  /// No description provided for @onboarding_welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get onboarding_welcome;

  /// No description provided for @onboarding_welcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Take control of your\nintermittent fasting journey'**
  String get onboarding_welcomeDesc;

  /// No description provided for @onboarding_featureTimer.
  ///
  /// In en, this message translates to:
  /// **'Smart fasting timer'**
  String get onboarding_featureTimer;

  /// No description provided for @onboarding_featureStats.
  ///
  /// In en, this message translates to:
  /// **'Detailed statistics and charts'**
  String get onboarding_featureStats;

  /// No description provided for @onboarding_featureMeals.
  ///
  /// In en, this message translates to:
  /// **'Meal planner and recipe suggestions'**
  String get onboarding_featureMeals;

  /// No description provided for @onboarding_getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboarding_getStarted;

  /// No description provided for @onboarding_selectGoal.
  ///
  /// In en, this message translates to:
  /// **'What\'s your goal?'**
  String get onboarding_selectGoal;

  /// No description provided for @onboarding_selectGoalDesc.
  ///
  /// In en, this message translates to:
  /// **'You can select multiple'**
  String get onboarding_selectGoalDesc;

  /// No description provided for @onboarding_goalWeight.
  ///
  /// In en, this message translates to:
  /// **'Lose Weight'**
  String get onboarding_goalWeight;

  /// No description provided for @onboarding_goalWeightDesc.
  ///
  /// In en, this message translates to:
  /// **'Healthy weight loss'**
  String get onboarding_goalWeightDesc;

  /// No description provided for @onboarding_goalHealth.
  ///
  /// In en, this message translates to:
  /// **'Improve Health'**
  String get onboarding_goalHealth;

  /// No description provided for @onboarding_goalHealthDesc.
  ///
  /// In en, this message translates to:
  /// **'General health and immunity'**
  String get onboarding_goalHealthDesc;

  /// No description provided for @onboarding_goalEnergy.
  ///
  /// In en, this message translates to:
  /// **'More Energy'**
  String get onboarding_goalEnergy;

  /// No description provided for @onboarding_goalEnergyDesc.
  ///
  /// In en, this message translates to:
  /// **'Energy throughout the day'**
  String get onboarding_goalEnergyDesc;

  /// No description provided for @onboarding_goalMental.
  ///
  /// In en, this message translates to:
  /// **'Mental Clarity'**
  String get onboarding_goalMental;

  /// No description provided for @onboarding_goalMentalDesc.
  ///
  /// In en, this message translates to:
  /// **'Focus and clarity'**
  String get onboarding_goalMentalDesc;

  /// No description provided for @onboarding_goalLongevity.
  ///
  /// In en, this message translates to:
  /// **'Longevity'**
  String get onboarding_goalLongevity;

  /// No description provided for @onboarding_goalLongevityDesc.
  ///
  /// In en, this message translates to:
  /// **'Cell renewal and anti-aging'**
  String get onboarding_goalLongevityDesc;

  /// No description provided for @onboarding_goalDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get onboarding_goalDiscipline;

  /// No description provided for @onboarding_goalDisciplineDesc.
  ///
  /// In en, this message translates to:
  /// **'Build self-discipline'**
  String get onboarding_goalDisciplineDesc;

  /// No description provided for @onboarding_selectPlan.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Plan'**
  String get onboarding_selectPlan;

  /// No description provided for @onboarding_selectPlanDesc.
  ///
  /// In en, this message translates to:
  /// **'Select the best fasting plan for you'**
  String get onboarding_selectPlanDesc;

  /// No description provided for @onboarding_bodyInfo.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Info'**
  String get onboarding_bodyInfo;

  /// No description provided for @onboarding_bodyInfoDesc.
  ///
  /// In en, this message translates to:
  /// **'For personalized recommendations'**
  String get onboarding_bodyInfoDesc;

  /// No description provided for @onboarding_gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get onboarding_gender;

  /// No description provided for @onboarding_male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get onboarding_male;

  /// No description provided for @onboarding_female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get onboarding_female;

  /// No description provided for @onboarding_age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get onboarding_age;

  /// No description provided for @onboarding_bodyInfoDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This information is stored only on your device and used for calorie calculations.'**
  String get onboarding_bodyInfoDisclaimer;

  /// No description provided for @onboarding_permissions.
  ///
  /// In en, this message translates to:
  /// **'Final Step'**
  String get onboarding_permissions;

  /// No description provided for @onboarding_permissionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable permissions for the best experience'**
  String get onboarding_permissionsDesc;

  /// No description provided for @onboarding_next.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboarding_next;

  /// No description provided for @onboarding_start.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Go!'**
  String get onboarding_start;

  /// No description provided for @onboarding_skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get onboarding_skipForNow;

  /// No description provided for @waterAdded.
  ///
  /// In en, this message translates to:
  /// **'+250ml water added'**
  String get waterAdded;

  /// No description provided for @languageSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get languageSelect;

  /// No description provided for @languageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @paywall_title.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get paywall_title;

  /// No description provided for @paywall_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock 30/90d curves, AI protein scanner & doctor report'**
  String get paywall_subtitle;

  /// No description provided for @paywall_allPlans.
  ///
  /// In en, this message translates to:
  /// **'All fasting plans'**
  String get paywall_allPlans;

  /// No description provided for @paywall_advancedStats.
  ///
  /// In en, this message translates to:
  /// **'Advanced statistics'**
  String get paywall_advancedStats;

  /// No description provided for @paywall_mealPlanner.
  ///
  /// In en, this message translates to:
  /// **'Meal planner'**
  String get paywall_mealPlanner;

  /// No description provided for @paywall_themes.
  ///
  /// In en, this message translates to:
  /// **'Theme customization'**
  String get paywall_themes;

  /// No description provided for @paywall_noAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywall_noAds;

  /// No description provided for @paywall_weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get paywall_weekly;

  /// No description provided for @paywall_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywall_monthly;

  /// No description provided for @paywall_yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get paywall_yearly;

  /// No description provided for @paywall_bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get paywall_bestValue;

  /// No description provided for @paywall_freeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free Trial (3 Days)'**
  String get paywall_freeTrial;

  /// No description provided for @paywall_restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get paywall_restore;

  /// No description provided for @paywall_premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium Active!'**
  String get paywall_premiumActive;

  /// No description provided for @paywall_premiumActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'All GLP-1 charts, AI protein scanner & reports are unlocked'**
  String get paywall_premiumActiveDesc;

  /// No description provided for @water_title.
  ///
  /// In en, this message translates to:
  /// **'Water Intake'**
  String get water_title;

  /// No description provided for @water_addWater.
  ///
  /// In en, this message translates to:
  /// **'Add Water'**
  String get water_addWater;

  /// No description provided for @water_goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get water_goal;

  /// No description provided for @water_ml.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get water_ml;

  /// No description provided for @common_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get common_hours;

  /// No description provided for @common_minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get common_minutes;

  /// No description provided for @common_days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get common_days;

  /// No description provided for @common_enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get common_enable;

  /// No description provided for @streakCard_currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current Streak'**
  String get streakCard_currentStreak;

  /// No description provided for @streakCard_longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest Streak'**
  String get streakCard_longestStreak;

  /// No description provided for @streakCard_totalSessions.
  ///
  /// In en, this message translates to:
  /// **'Total Fasts'**
  String get streakCard_totalSessions;

  /// No description provided for @meals_mealType.
  ///
  /// In en, this message translates to:
  /// **'Meal Type'**
  String get meals_mealType;

  /// No description provided for @meals_breakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get meals_breakfast;

  /// No description provided for @meals_lunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get meals_lunch;

  /// No description provided for @meals_dinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get meals_dinner;

  /// No description provided for @meals_snack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get meals_snack;

  /// No description provided for @meals_carbohydrate.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrate'**
  String get meals_carbohydrate;

  /// No description provided for @meals_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get meals_add;

  /// No description provided for @meals_mealName.
  ///
  /// In en, this message translates to:
  /// **'Meal name'**
  String get meals_mealName;

  /// No description provided for @bodyMetrics_title.
  ///
  /// In en, this message translates to:
  /// **'Body Metrics'**
  String get bodyMetrics_title;

  /// No description provided for @bodyMetrics_weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get bodyMetrics_weight;

  /// No description provided for @bodyMetrics_target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get bodyMetrics_target;

  /// No description provided for @bodyMetrics_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get bodyMetrics_save;

  /// No description provided for @bodyMetrics_history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get bodyMetrics_history;

  /// No description provided for @bodyMetrics_bmiValue.
  ///
  /// In en, this message translates to:
  /// **'BMI: {value}'**
  String bodyMetrics_bmiValue(String value);

  /// No description provided for @bodyMetrics_noData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get bodyMetrics_noData;

  /// No description provided for @meals_quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get meals_quickAdd;

  /// No description provided for @meals_manualEntry.
  ///
  /// In en, this message translates to:
  /// **'Manual Entry'**
  String get meals_manualEntry;

  /// No description provided for @meals_added.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String meals_added(String name);

  /// No description provided for @meals_nameCalorieRequired.
  ///
  /// In en, this message translates to:
  /// **'Name and calories are required'**
  String get meals_nameCalorieRequired;

  /// No description provided for @bodyMetrics_addWeight.
  ///
  /// In en, this message translates to:
  /// **'Add Weight'**
  String get bodyMetrics_addWeight;

  /// No description provided for @bodyMetrics_hintWeight.
  ///
  /// In en, this message translates to:
  /// **'e.g. 74.5'**
  String get bodyMetrics_hintWeight;

  /// No description provided for @bodyMetrics_invalidWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight'**
  String get bodyMetrics_invalidWeight;

  /// No description provided for @bodyMetrics_weightSaved.
  ///
  /// In en, this message translates to:
  /// **'{value} kg saved'**
  String bodyMetrics_weightSaved(String value);

  /// No description provided for @completion_duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get completion_duration;

  /// No description provided for @completion_plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get completion_plan;

  /// No description provided for @completion_lastPhase.
  ///
  /// In en, this message translates to:
  /// **'Last Phase'**
  String get completion_lastPhase;

  /// No description provided for @completion_earlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Fast ended'**
  String get completion_earlyTitle;

  /// No description provided for @completion_earlyMessage.
  ///
  /// In en, this message translates to:
  /// **'Today\'s time was saved. Streak and achievement progress did not change because the target was not completed.'**
  String get completion_earlyMessage;

  /// No description provided for @timer_remainingTime.
  ///
  /// In en, this message translates to:
  /// **'Remaining Time'**
  String get timer_remainingTime;

  /// No description provided for @timer_ready.
  ///
  /// In en, this message translates to:
  /// **'Ready to Start'**
  String get timer_ready;

  /// No description provided for @streak_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get streak_status;

  /// No description provided for @streak_startToday.
  ///
  /// In en, this message translates to:
  /// **'Start today!'**
  String get streak_startToday;

  /// No description provided for @streak_goodStart.
  ///
  /// In en, this message translates to:
  /// **'Good start!'**
  String get streak_goodStart;

  /// No description provided for @streak_goingGreat.
  ///
  /// In en, this message translates to:
  /// **'Going great!'**
  String get streak_goingGreat;

  /// No description provided for @streak_superb.
  ///
  /// In en, this message translates to:
  /// **'Superb!'**
  String get streak_superb;

  /// No description provided for @streak_legendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary!'**
  String get streak_legendary;

  /// No description provided for @streak_incredible.
  ///
  /// In en, this message translates to:
  /// **'Incredible!'**
  String get streak_incredible;

  /// No description provided for @weight_noRecord.
  ///
  /// In en, this message translates to:
  /// **'No weight records yet\nAdd from Profile > Body Metrics'**
  String get weight_noRecord;

  /// No description provided for @day_mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get day_mon;

  /// No description provided for @day_tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get day_tue;

  /// No description provided for @day_wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get day_wed;

  /// No description provided for @day_thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get day_thu;

  /// No description provided for @day_fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get day_fri;

  /// No description provided for @day_sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get day_sat;

  /// No description provided for @day_sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get day_sun;

  /// No description provided for @day_short_mon.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get day_short_mon;

  /// No description provided for @day_short_tue.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get day_short_tue;

  /// No description provided for @day_short_wed.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get day_short_wed;

  /// No description provided for @day_short_thu.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get day_short_thu;

  /// No description provided for @day_short_fri.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get day_short_fri;

  /// No description provided for @day_short_sat.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get day_short_sat;

  /// No description provided for @day_short_sun.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get day_short_sun;

  /// No description provided for @month_jan.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get month_jan;

  /// No description provided for @month_feb.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get month_feb;

  /// No description provided for @month_mar.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get month_mar;

  /// No description provided for @month_apr.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get month_apr;

  /// No description provided for @month_may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get month_may;

  /// No description provided for @month_jun.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get month_jun;

  /// No description provided for @month_jul.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get month_jul;

  /// No description provided for @month_aug.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get month_aug;

  /// No description provided for @month_sep.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get month_sep;

  /// No description provided for @month_oct.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get month_oct;

  /// No description provided for @month_nov.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get month_nov;

  /// No description provided for @month_dec.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get month_dec;

  /// No description provided for @meals_fastingWindow.
  ///
  /// In en, this message translates to:
  /// **'Fasting ({hours}h)'**
  String meals_fastingWindow(String hours);

  /// No description provided for @meals_eatingWindowHours.
  ///
  /// In en, this message translates to:
  /// **'Eating ({hours}h)'**
  String meals_eatingWindowHours(String hours);

  /// No description provided for @recipe_oatSmoothie.
  ///
  /// In en, this message translates to:
  /// **'Oat Smoothie'**
  String get recipe_oatSmoothie;

  /// No description provided for @recipe_avocadoToast.
  ///
  /// In en, this message translates to:
  /// **'Avocado Toast'**
  String get recipe_avocadoToast;

  /// No description provided for @recipe_yogurtBowl.
  ///
  /// In en, this message translates to:
  /// **'Yogurt Bowl'**
  String get recipe_yogurtBowl;

  /// No description provided for @elapsed_time.
  ///
  /// In en, this message translates to:
  /// **'Elapsed Time'**
  String get elapsed_time;

  /// No description provided for @fast_ends_on.
  ///
  /// In en, this message translates to:
  /// **'Your fast ends at'**
  String get fast_ends_on;

  /// No description provided for @end_fasting.
  ///
  /// In en, this message translates to:
  /// **'End Fasting'**
  String get end_fasting;

  /// No description provided for @start_fasting.
  ///
  /// In en, this message translates to:
  /// **'Start Fasting'**
  String get start_fasting;

  /// No description provided for @water_tracker.
  ///
  /// In en, this message translates to:
  /// **'Water Tracker'**
  String get water_tracker;

  /// No description provided for @weight_tracker.
  ///
  /// In en, this message translates to:
  /// **'Weight Tracker'**
  String get weight_tracker;

  /// No description provided for @drink.
  ///
  /// In en, this message translates to:
  /// **'Drink'**
  String get drink;

  /// No description provided for @log_weight.
  ///
  /// In en, this message translates to:
  /// **'Log Weight'**
  String get log_weight;

  /// No description provided for @bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get bmi;

  /// No description provided for @weight_lost.
  ///
  /// In en, this message translates to:
  /// **'Weight Lost'**
  String get weight_lost;

  /// No description provided for @current_weight.
  ///
  /// In en, this message translates to:
  /// **'Current Weight'**
  String get current_weight;

  /// No description provided for @goal_weight.
  ///
  /// In en, this message translates to:
  /// **'Goal Weight'**
  String get goal_weight;

  /// No description provided for @daily_goal.
  ///
  /// In en, this message translates to:
  /// **'Daily Goal'**
  String get daily_goal;

  /// No description provided for @completed_percent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Completed'**
  String completed_percent(String percent);

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @profile_theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profile_theme;

  /// No description provided for @theme_select.
  ///
  /// In en, this message translates to:
  /// **'Choose appearance'**
  String get theme_select;

  /// No description provided for @theme_system.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get theme_system;

  /// No description provided for @theme_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get theme_light;

  /// No description provided for @theme_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get theme_dark;

  /// No description provided for @language_system.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get language_system;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languagePortugueseBrazil.
  ///
  /// In en, this message translates to:
  /// **'Português (Brasil)'**
  String get languagePortugueseBrazil;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @profile_completionSound.
  ///
  /// In en, this message translates to:
  /// **'Completion sound'**
  String get profile_completionSound;

  /// No description provided for @profile_calmGamification.
  ///
  /// In en, this message translates to:
  /// **'Calm gamification'**
  String get profile_calmGamification;

  /// No description provided for @profile_calmGamificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Reduces league and season pressure'**
  String get profile_calmGamificationDesc;

  /// No description provided for @profile_editName.
  ///
  /// In en, this message translates to:
  /// **'Edit your name'**
  String get profile_editName;

  /// No description provided for @profile_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profile_name;

  /// No description provided for @circle_title.
  ///
  /// In en, this message translates to:
  /// **'Fasting Circle'**
  String get circle_title;

  /// No description provided for @circle_you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get circle_you;

  /// No description provided for @circle_tagline.
  ///
  /// In en, this message translates to:
  /// **'Together, without pressure.'**
  String get circle_tagline;

  /// No description provided for @circle_privacy.
  ///
  /// In en, this message translates to:
  /// **'Weight and private metrics stay hidden. Only progress and support are visible.'**
  String get circle_privacy;

  /// No description provided for @circle_sendSupport.
  ///
  /// In en, this message translates to:
  /// **'Send support · {count}'**
  String circle_sendSupport(int count);

  /// No description provided for @circle_inviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied'**
  String get circle_inviteCopied;

  /// No description provided for @circle_createInvite.
  ///
  /// In en, this message translates to:
  /// **'Create private invite'**
  String get circle_createInvite;

  /// No description provided for @crisis_nameTitle.
  ///
  /// In en, this message translates to:
  /// **'First, name what is happening'**
  String get crisis_nameTitle;

  /// No description provided for @crisis_nameDesc.
  ///
  /// In en, this message translates to:
  /// **'It may be hunger, habit, or emotion.'**
  String get crisis_nameDesc;

  /// No description provided for @crisis_waterTitle.
  ///
  /// In en, this message translates to:
  /// **'Drink a glass of water'**
  String get crisis_waterTitle;

  /// No description provided for @crisis_waterDesc.
  ///
  /// In en, this message translates to:
  /// **'Then take three slow breaths.'**
  String get crisis_waterDesc;

  /// No description provided for @crisis_delayTitle.
  ///
  /// In en, this message translates to:
  /// **'Delay the decision for 10 minutes'**
  String get crisis_delayTitle;

  /// No description provided for @crisis_delayDesc.
  ///
  /// In en, this message translates to:
  /// **'If you feel unwell, ending the fast is not failure.'**
  String get crisis_delayDesc;

  /// No description provided for @crisis_hunger.
  ///
  /// In en, this message translates to:
  /// **'Hunger'**
  String get crisis_hunger;

  /// No description provided for @crisis_habit.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get crisis_habit;

  /// No description provided for @crisis_stress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get crisis_stress;

  /// No description provided for @crisis_tenMore.
  ///
  /// In en, this message translates to:
  /// **'Give it 10 minutes'**
  String get crisis_tenMore;

  /// No description provided for @stats_storyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your first fast will begin your personal story.'**
  String get stats_storyEmpty;

  /// No description provided for @stats_story.
  ///
  /// In en, this message translates to:
  /// **'You fasted {sessions} times this period, kept your rhythm for {hours} hours, and reached a {rate}% completion rate.'**
  String stats_story(int sessions, int hours, int rate);

  /// No description provided for @stats_storyTitle.
  ///
  /// In en, this message translates to:
  /// **'The story of your rhythm'**
  String get stats_storyTitle;

  /// No description provided for @home_todayRhythm.
  ///
  /// In en, this message translates to:
  /// **'Today’s rhythm'**
  String get home_todayRhythm;

  /// No description provided for @home_finalHourSupport.
  ///
  /// In en, this message translates to:
  /// **'Final-hour support'**
  String get home_finalHourSupport;

  /// No description provided for @home_needSupport.
  ///
  /// In en, this message translates to:
  /// **'I need a little support'**
  String get home_needSupport;

  /// No description provided for @home_todaySummary.
  ///
  /// In en, this message translates to:
  /// **'Today at a glance'**
  String get home_todaySummary;

  /// No description provided for @home_dayStreak.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get home_dayStreak;

  /// No description provided for @home_weightGoal.
  ///
  /// In en, this message translates to:
  /// **'goal {weight} kg'**
  String home_weightGoal(String weight);

  /// No description provided for @weather_steady.
  ///
  /// In en, this message translates to:
  /// **'Your rhythm is steady'**
  String get weather_steady;

  /// No description provided for @weather_gentle.
  ///
  /// In en, this message translates to:
  /// **'A gentle day'**
  String get weather_gentle;

  /// No description provided for @weather_water.
  ///
  /// In en, this message translates to:
  /// **'A glass of water may help.'**
  String get weather_water;

  /// No description provided for @weather_listen.
  ///
  /// In en, this message translates to:
  /// **'You have come far; listen to your body.'**
  String get weather_listen;

  /// No description provided for @weather_onPlan.
  ///
  /// In en, this message translates to:
  /// **'Today’s pace matches your plan.'**
  String get weather_onPlan;

  /// No description provided for @weather_challenging.
  ///
  /// In en, this message translates to:
  /// **'This hour was challenging before; support mode is ready.'**
  String get weather_challenging;

  /// No description provided for @replay_copied.
  ///
  /// In en, this message translates to:
  /// **'Fasting Replay copied'**
  String get replay_copied;

  /// No description provided for @replay_button.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay_button;

  /// No description provided for @replay_text.
  ///
  /// In en, this message translates to:
  /// **'I completed my {plan} fast in {hours}h {minutes}m · {phase}'**
  String replay_text(String plan, int hours, int minutes, String phase);

  /// No description provided for @journey_label.
  ///
  /// In en, this message translates to:
  /// **'Metabolic journey'**
  String get journey_label;

  /// No description provided for @journey_now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get journey_now;

  /// No description provided for @journey_next.
  ///
  /// In en, this message translates to:
  /// **'{time} until {phase}'**
  String journey_next(String time, String phase);

  /// No description provided for @phase_estimateShort.
  ///
  /// In en, this message translates to:
  /// **'Phase timing is a general estimate, not a medical measurement.'**
  String get phase_estimateShort;

  /// No description provided for @phase_hours.
  ///
  /// In en, this message translates to:
  /// **'Hours {start}–{end}'**
  String phase_hours(int start, int end);

  /// No description provided for @phase_estimateLong.
  ///
  /// In en, this message translates to:
  /// **'This timing is a general estimate. Metabolic responses can vary between people.'**
  String get phase_estimateLong;

  /// No description provided for @bmi_underweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get bmi_underweight;

  /// No description provided for @bmi_normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get bmi_normal;

  /// No description provided for @bmi_overweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get bmi_overweight;

  /// No description provided for @bmi_obese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get bmi_obese;

  /// No description provided for @notification_halfwayTitle.
  ///
  /// In en, this message translates to:
  /// **'Halfway There! 💪'**
  String get notification_halfwayTitle;

  /// No description provided for @notification_halfwayBody.
  ///
  /// In en, this message translates to:
  /// **'You completed half of your {plan} fast. Keep going!'**
  String notification_halfwayBody(String plan);

  /// No description provided for @notification_phaseCatabolic.
  ///
  /// In en, this message translates to:
  /// **'Entered Catabolic phase 📉'**
  String get notification_phaseCatabolic;

  /// No description provided for @notification_phaseFatBurning.
  ///
  /// In en, this message translates to:
  /// **'Fat Burning started! 🔥'**
  String get notification_phaseFatBurning;

  /// No description provided for @notification_phaseKetosis.
  ///
  /// In en, this message translates to:
  /// **'You’re in Ketosis ⚡'**
  String get notification_phaseKetosis;

  /// No description provided for @notification_phaseAutophagy.
  ///
  /// In en, this message translates to:
  /// **'Autophagy active! 🔄'**
  String get notification_phaseAutophagy;

  /// No description provided for @notification_completedBody.
  ///
  /// In en, this message translates to:
  /// **'You completed your {plan} fast! Your eating window is open.'**
  String notification_completedBody(String plan);

  /// No description provided for @notification_waterTitle.
  ///
  /// In en, this message translates to:
  /// **'Drink Water 💧'**
  String get notification_waterTitle;

  /// No description provided for @notification_waterBody.
  ///
  /// In en, this message translates to:
  /// **'Stay hydrated to support digestion and daily comfort!'**
  String get notification_waterBody;

  /// No description provided for @notification_windowTitle.
  ///
  /// In en, this message translates to:
  /// **'Eating Window Closing ⏰'**
  String get notification_windowTitle;

  /// No description provided for @notification_windowBody.
  ///
  /// In en, this message translates to:
  /// **'Your eating window will close in 30 minutes.'**
  String get notification_windowBody;

  /// No description provided for @notification_streakTitle.
  ///
  /// In en, this message translates to:
  /// **'{days} Day Streak! 🔥'**
  String notification_streakTitle(int days);

  /// No description provided for @notification_streakBody.
  ///
  /// In en, this message translates to:
  /// **'You’re doing great! Keep it up today.'**
  String get notification_streakBody;

  /// No description provided for @notification_ongoingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting In Progress - {phase}'**
  String notification_ongoingTitle(String phase);

  /// No description provided for @notification_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {time}'**
  String notification_remaining(String time);

  /// No description provided for @notification_started.
  ///
  /// In en, this message translates to:
  /// **'Fasting Started - {plan}'**
  String notification_started(String plan);

  /// No description provided for @notification_target.
  ///
  /// In en, this message translates to:
  /// **'Target: {hours} hours'**
  String notification_target(int hours);

  /// No description provided for @notification_time.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String notification_time(int hours, int minutes);

  /// No description provided for @explore_guide.
  ///
  /// In en, this message translates to:
  /// **'Fasting Guide'**
  String get explore_guide;

  /// No description provided for @explore_guideDesc.
  ///
  /// In en, this message translates to:
  /// **'Everything you need to know about intermittent fasting'**
  String get explore_guideDesc;

  /// No description provided for @explore_circleDesc.
  ///
  /// In en, this message translates to:
  /// **'Share quiet support with your private group.'**
  String get explore_circleDesc;

  /// No description provided for @explore_faq.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get explore_faq;

  /// No description provided for @explore_education.
  ///
  /// In en, this message translates to:
  /// **'This content is for general education only and is not medical diagnosis or treatment advice.'**
  String get explore_education;

  /// No description provided for @explore_safety.
  ///
  /// In en, this message translates to:
  /// **'Health and safety'**
  String get explore_safety;

  /// No description provided for @explore_safetyDesc.
  ///
  /// In en, this message translates to:
  /// **'If you have a medical condition, take regular medication, have concerning symptoms, are pregnant, or are breastfeeding, consult a qualified health professional before fasting. Stop if you feel unwell.'**
  String get explore_safetyDesc;

  /// No description provided for @explore_sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get explore_sources;

  /// No description provided for @explore_sourcesDesc.
  ///
  /// In en, this message translates to:
  /// **'Content is simplified from the public-health references below.'**
  String get explore_sourcesDesc;

  /// No description provided for @explore_sourceError.
  ///
  /// In en, this message translates to:
  /// **'The source could not be opened'**
  String get explore_sourceError;

  /// No description provided for @explore_rules.
  ///
  /// In en, this message translates to:
  /// **'Important Rules'**
  String get explore_rules;

  /// No description provided for @explore_rule1.
  ///
  /// In en, this message translates to:
  /// **'Don’t consume caloric foods during fasting'**
  String get explore_rule1;

  /// No description provided for @explore_rule2.
  ///
  /// In en, this message translates to:
  /// **'Drink plenty of water and fluids'**
  String get explore_rule2;

  /// No description provided for @explore_rule3.
  ///
  /// In en, this message translates to:
  /// **'Eat balanced during your eating window'**
  String get explore_rule3;

  /// No description provided for @explore_rule4.
  ///
  /// In en, this message translates to:
  /// **'Stop fasting if you feel unwell'**
  String get explore_rule4;

  /// No description provided for @explore_rule5.
  ///
  /// In en, this message translates to:
  /// **'Pregnant or breastfeeding women should not fast'**
  String get explore_rule5;

  /// No description provided for @explore_rule6.
  ///
  /// In en, this message translates to:
  /// **'Consult your doctor if you have chronic conditions'**
  String get explore_rule6;

  /// No description provided for @tip_water.
  ///
  /// In en, this message translates to:
  /// **'Stay Hydrated'**
  String get tip_water;

  /// No description provided for @tip_waterDesc.
  ///
  /// In en, this message translates to:
  /// **'Drink water when thirsty and include fluids with meals. Needs can vary with health, weather, and activity.'**
  String get tip_waterDesc;

  /// No description provided for @tip_food.
  ///
  /// In en, this message translates to:
  /// **'Eat Right'**
  String get tip_food;

  /// No description provided for @tip_foodDesc.
  ///
  /// In en, this message translates to:
  /// **'During eating windows, choose protein-rich foods with fiber and healthy fats. Avoid processed foods.'**
  String get tip_foodDesc;

  /// No description provided for @tip_sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep Well'**
  String get tip_sleep;

  /// No description provided for @tip_sleepDesc.
  ///
  /// In en, this message translates to:
  /// **'Regular, sufficient sleep supports general wellbeing. Schedule fasting so it does not disrupt your sleep.'**
  String get tip_sleepDesc;

  /// No description provided for @tip_exercise.
  ///
  /// In en, this message translates to:
  /// **'Light Exercise'**
  String get tip_exercise;

  /// No description provided for @tip_exerciseDesc.
  ///
  /// In en, this message translates to:
  /// **'You can do light walking or yoga while fasting. Avoid heavy exercise, especially during the first weeks until your body adapts.'**
  String get tip_exerciseDesc;

  /// No description provided for @tip_drinks.
  ///
  /// In en, this message translates to:
  /// **'Allowed Drinks'**
  String get tip_drinks;

  /// No description provided for @tip_drinksDesc.
  ///
  /// In en, this message translates to:
  /// **'During fasting, you can consume water, plain tea, and black coffee (no sugar, no milk). These drinks won’t break your fast.'**
  String get tip_drinksDesc;

  /// No description provided for @faq_drinks.
  ///
  /// In en, this message translates to:
  /// **'What can I drink during fasting?'**
  String get faq_drinks;

  /// No description provided for @faq_drinksAnswer.
  ///
  /// In en, this message translates to:
  /// **'You can drink water, plain tea, and black coffee (no sugar/milk). Caloric drinks break the fast.'**
  String get faq_drinksAnswer;

  /// No description provided for @faq_plan.
  ///
  /// In en, this message translates to:
  /// **'Which fasting plan should I choose?'**
  String get faq_plan;

  /// No description provided for @faq_planAnswer.
  ///
  /// In en, this message translates to:
  /// **'If you’re new, start with 12:12 or 14:10. If experienced, try 16:8 or 18:6. 20:4 and OMAD are for advanced fasters.'**
  String get faq_planAnswer;

  /// No description provided for @faq_exercise.
  ///
  /// In en, this message translates to:
  /// **'Can I exercise while fasting?'**
  String get faq_exercise;

  /// No description provided for @faq_exerciseAnswer.
  ///
  /// In en, this message translates to:
  /// **'Yes, but avoid intense workouts. Light cardio, walking, and yoga are ideal. If lifting weights, schedule near your eating window.'**
  String get faq_exerciseAnswer;

  /// No description provided for @faq_weight.
  ///
  /// In en, this message translates to:
  /// **'Does fasting help with weight loss?'**
  String get faq_weight;

  /// No description provided for @faq_weightAnswer.
  ///
  /// In en, this message translates to:
  /// **'For some people, limiting eating time may reduce total energy intake. Results vary, and long-term effects are still being studied.'**
  String get faq_weightAnswer;

  /// No description provided for @plan_12_desc.
  ///
  /// In en, this message translates to:
  /// **'Beginner level'**
  String get plan_12_desc;

  /// No description provided for @plan_12_detail.
  ///
  /// In en, this message translates to:
  /// **'Ideal for beginners. Fast 12 hours including your sleep time.'**
  String get plan_12_detail;

  /// No description provided for @plan_16_desc.
  ///
  /// In en, this message translates to:
  /// **'Most popular plan'**
  String get plan_16_desc;

  /// No description provided for @plan_16_detail.
  ///
  /// In en, this message translates to:
  /// **'The most common IF plan. 16 hours fasting, 8 hours eating window. Usually lunch to dinner.'**
  String get plan_16_detail;

  /// No description provided for @plan_18_desc.
  ///
  /// In en, this message translates to:
  /// **'Intermediate level'**
  String get plan_18_desc;

  /// No description provided for @plan_18_detail.
  ///
  /// In en, this message translates to:
  /// **'18 hours fasting, 6 hours eating window. Longer fat burning duration.'**
  String get plan_18_detail;

  /// No description provided for @plan_20_desc.
  ///
  /// In en, this message translates to:
  /// **'Advanced level'**
  String get plan_20_desc;

  /// No description provided for @plan_20_detail.
  ///
  /// In en, this message translates to:
  /// **'20 hours fasting, 4 hours eating window. Ideal for reaching ketosis and autophagy.'**
  String get plan_20_detail;

  /// No description provided for @plan_omad_desc.
  ///
  /// In en, this message translates to:
  /// **'One meal a day'**
  String get plan_omad_desc;

  /// No description provided for @plan_omad_detail.
  ///
  /// In en, this message translates to:
  /// **'One Meal A Day. 23 hours fasting, 1 hour eating window. Expert level.'**
  String get plan_omad_detail;

  /// No description provided for @plan_52_desc.
  ///
  /// In en, this message translates to:
  /// **'2 days per week'**
  String get plan_52_desc;

  /// No description provided for @plan_52_detail.
  ///
  /// In en, this message translates to:
  /// **'Eat normally 5 days, only ~500 calories on 2 days. An alternative approach.'**
  String get plan_52_detail;

  /// No description provided for @plan_ese_desc.
  ///
  /// In en, this message translates to:
  /// **'24 hour fast'**
  String get plan_ese_desc;

  /// No description provided for @plan_ese_detail.
  ///
  /// In en, this message translates to:
  /// **'Fast for 24 hours 1–2 times per week. For advanced users.'**
  String get plan_ese_detail;

  /// No description provided for @plan_warrior_desc.
  ///
  /// In en, this message translates to:
  /// **'Warrior diet'**
  String get plan_warrior_desc;

  /// No description provided for @plan_warrior_detail.
  ///
  /// In en, this message translates to:
  /// **'Eat light during the day (fruits, veggies), have your main meal in a 4-hour evening window.'**
  String get plan_warrior_detail;

  /// No description provided for @award_first_title.
  ///
  /// In en, this message translates to:
  /// **'First Step'**
  String get award_first_title;

  /// No description provided for @award_first_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete your first fast'**
  String get award_first_desc;

  /// No description provided for @award_rhythm3_title.
  ///
  /// In en, this message translates to:
  /// **'3-Day Rhythm'**
  String get award_rhythm3_title;

  /// No description provided for @award_rhythm3_desc.
  ///
  /// In en, this message translates to:
  /// **'Keep your rhythm for three days'**
  String get award_rhythm3_desc;

  /// No description provided for @award_hours24_title.
  ///
  /// In en, this message translates to:
  /// **'24 Hours'**
  String get award_hours24_title;

  /// No description provided for @award_hours24_desc.
  ///
  /// In en, this message translates to:
  /// **'Fast for 24 hours in total'**
  String get award_hours24_desc;

  /// No description provided for @award_week_title.
  ///
  /// In en, this message translates to:
  /// **'One-Week Rhythm'**
  String get award_week_title;

  /// No description provided for @award_week_desc.
  ///
  /// In en, this message translates to:
  /// **'Build a seven-day streak'**
  String get award_week_desc;

  /// No description provided for @award_fasts10_title.
  ///
  /// In en, this message translates to:
  /// **'10 Fasts'**
  String get award_fasts10_title;

  /// No description provided for @award_fasts10_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete ten fasts'**
  String get award_fasts10_desc;

  /// No description provided for @award_hours100_title.
  ///
  /// In en, this message translates to:
  /// **'100 Hours'**
  String get award_hours100_title;

  /// No description provided for @award_hours100_desc.
  ///
  /// In en, this message translates to:
  /// **'Reach 100 total hours'**
  String get award_hours100_desc;

  /// No description provided for @award_rhythm30_title.
  ///
  /// In en, this message translates to:
  /// **'30-Day Rhythm'**
  String get award_rhythm30_title;

  /// No description provided for @award_rhythm30_desc.
  ///
  /// In en, this message translates to:
  /// **'Build a thirty-day streak'**
  String get award_rhythm30_desc;

  /// No description provided for @award_fasts50_title.
  ///
  /// In en, this message translates to:
  /// **'50 Fasts'**
  String get award_fasts50_title;

  /// No description provided for @award_fasts50_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete fifty fasts'**
  String get award_fasts50_desc;

  /// No description provided for @award_hours500_title.
  ///
  /// In en, this message translates to:
  /// **'500 Hours'**
  String get award_hours500_title;

  /// No description provided for @award_hours500_desc.
  ///
  /// In en, this message translates to:
  /// **'Reach 500 total hours'**
  String get award_hours500_desc;

  /// No description provided for @award_fasts100_title.
  ///
  /// In en, this message translates to:
  /// **'100 Fasts'**
  String get award_fasts100_title;

  /// No description provided for @award_fasts100_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete one hundred fasts'**
  String get award_fasts100_desc;

  /// No description provided for @award_rhythm90_title.
  ///
  /// In en, this message translates to:
  /// **'90-Day Rhythm'**
  String get award_rhythm90_title;

  /// No description provided for @award_rhythm90_desc.
  ///
  /// In en, this message translates to:
  /// **'Build a ninety-day streak'**
  String get award_rhythm90_desc;

  /// No description provided for @award_year_title.
  ///
  /// In en, this message translates to:
  /// **'One-Year Journey'**
  String get award_year_title;

  /// No description provided for @award_year_desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 365-day rhythm'**
  String get award_year_desc;

  /// No description provided for @awards_loadError.
  ///
  /// In en, this message translates to:
  /// **'Progress could not load'**
  String get awards_loadError;

  /// No description provided for @awards_journeyComplete.
  ///
  /// In en, this message translates to:
  /// **'Journey complete'**
  String get awards_journeyComplete;

  /// No description provided for @awards_nextGoal.
  ///
  /// In en, this message translates to:
  /// **'Next goal'**
  String get awards_nextGoal;

  /// No description provided for @awards_allYours.
  ///
  /// In en, this message translates to:
  /// **'Every achievement is yours'**
  String get awards_allYours;

  /// No description provided for @awards_dayStreak.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get awards_dayStreak;

  /// No description provided for @awards_fasts.
  ///
  /// In en, this message translates to:
  /// **'fasts'**
  String get awards_fasts;

  /// No description provided for @awards_total.
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get awards_total;

  /// No description provided for @awards_stageStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get awards_stageStart;

  /// No description provided for @awards_stageRhythm.
  ///
  /// In en, this message translates to:
  /// **'Rhythm'**
  String get awards_stageRhythm;

  /// No description provided for @awards_stageEndurance.
  ///
  /// In en, this message translates to:
  /// **'Endurance'**
  String get awards_stageEndurance;

  /// No description provided for @awards_stageMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get awards_stageMastery;

  /// No description provided for @awards_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get awards_completed;

  /// No description provided for @awards_fastsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} fasts to go'**
  String awards_fastsRemaining(int count);

  /// No description provided for @awards_daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} days to go'**
  String awards_daysRemaining(int count);

  /// No description provided for @awards_hoursRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} hours to go'**
  String awards_hoursRemaining(int count);

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get common_retry;

  /// No description provided for @game_title.
  ///
  /// In en, this message translates to:
  /// **'Progress Hub'**
  String get game_title;

  /// No description provided for @game_quests.
  ///
  /// In en, this message translates to:
  /// **'Today’s quests'**
  String get game_quests;

  /// No description provided for @game_questsDesc.
  ///
  /// In en, this message translates to:
  /// **'Small steps, sustainable rhythm.'**
  String get game_questsDesc;

  /// No description provided for @game_season.
  ///
  /// In en, this message translates to:
  /// **'30-step season'**
  String get game_season;

  /// No description provided for @game_seasonDesc.
  ///
  /// In en, this message translates to:
  /// **'A collectible seal every fifth step.'**
  String get game_seasonDesc;

  /// No description provided for @game_badges.
  ///
  /// In en, this message translates to:
  /// **'Badge collection'**
  String get game_badges;

  /// No description provided for @game_shields.
  ///
  /// In en, this message translates to:
  /// **'{count} rhythm shields'**
  String game_shields(int count);

  /// No description provided for @game_shieldsDesc.
  ///
  /// In en, this message translates to:
  /// **'Earned every seven completions. A missed day never erases your progress.'**
  String get game_shieldsDesc;

  /// No description provided for @game_league.
  ///
  /// In en, this message translates to:
  /// **'Private weekly league'**
  String get game_league;

  /// No description provided for @game_leagueDesc.
  ///
  /// In en, this message translates to:
  /// **'Your rhythm score is in the {percent}th percentile of a private local model. Weight and extreme fasting are never ranked.'**
  String game_leagueDesc(int percent);

  /// No description provided for @game_levelSemantics.
  ///
  /// In en, this message translates to:
  /// **'Level {level}, {xp} experience points'**
  String game_levelSemantics(int level, int xp);

  /// No description provided for @game_explorer.
  ///
  /// In en, this message translates to:
  /// **'Rhythm Explorer'**
  String get game_explorer;

  /// No description provided for @game_streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get game_streak;

  /// No description provided for @game_targets.
  ///
  /// In en, this message translates to:
  /// **'Targets'**
  String get game_targets;

  /// No description provided for @game_best.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get game_best;

  /// No description provided for @quest_rhythm.
  ///
  /// In en, this message translates to:
  /// **'Build today’s rhythm'**
  String get quest_rhythm;

  /// No description provided for @quest_hydrate.
  ///
  /// In en, this message translates to:
  /// **'Reach half your water goal'**
  String get quest_hydrate;

  /// No description provided for @quest_steady.
  ///
  /// In en, this message translates to:
  /// **'Protect your streak'**
  String get quest_steady;

  /// No description provided for @badge_first_title.
  ///
  /// In en, this message translates to:
  /// **'First Step'**
  String get badge_first_title;

  /// No description provided for @badge_first_desc.
  ///
  /// In en, this message translates to:
  /// **'Log your first fast'**
  String get badge_first_desc;

  /// No description provided for @badge_rhythm7_title.
  ///
  /// In en, this message translates to:
  /// **'Rhythm Keeper'**
  String get badge_rhythm7_title;

  /// No description provided for @badge_rhythm7_desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 7-day streak'**
  String get badge_rhythm7_desc;

  /// No description provided for @badge_rhythm3_title.
  ///
  /// In en, this message translates to:
  /// **'Three-Day Rhythm'**
  String get badge_rhythm3_title;

  /// No description provided for @badge_rhythm3_desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 3-day streak'**
  String get badge_rhythm3_desc;

  /// No description provided for @badge_target1_title.
  ///
  /// In en, this message translates to:
  /// **'First Target'**
  String get badge_target1_title;

  /// No description provided for @badge_target1_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete your first target fast'**
  String get badge_target1_desc;

  /// No description provided for @badge_target3_title.
  ///
  /// In en, this message translates to:
  /// **'Three Steps'**
  String get badge_target3_title;

  /// No description provided for @badge_target3_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 3 targets'**
  String get badge_target3_desc;

  /// No description provided for @badge_water_title.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get badge_water_title;

  /// No description provided for @badge_water_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete the daily water goal'**
  String get badge_water_desc;

  /// No description provided for @badge_support_title.
  ///
  /// In en, this message translates to:
  /// **'Self Aware'**
  String get badge_support_title;

  /// No description provided for @badge_support_desc.
  ///
  /// In en, this message translates to:
  /// **'Use support mode'**
  String get badge_support_desc;

  /// No description provided for @badge_hours10_title.
  ///
  /// In en, this message translates to:
  /// **'10 Hours'**
  String get badge_hours10_title;

  /// No description provided for @badge_hours10_desc.
  ///
  /// In en, this message translates to:
  /// **'Log 10 total hours'**
  String get badge_hours10_desc;

  /// No description provided for @badge_target10_title.
  ///
  /// In en, this message translates to:
  /// **'Ten Strong'**
  String get badge_target10_title;

  /// No description provided for @badge_target10_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 10 targets'**
  String get badge_target10_desc;

  /// No description provided for @badge_target20_title.
  ///
  /// In en, this message translates to:
  /// **'Twenty Targets'**
  String get badge_target20_title;

  /// No description provided for @badge_target20_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 20 targets'**
  String get badge_target20_desc;

  /// No description provided for @badge_fast16_title.
  ///
  /// In en, this message translates to:
  /// **'16 Hours'**
  String get badge_fast16_title;

  /// No description provided for @badge_fast16_desc.
  ///
  /// In en, this message translates to:
  /// **'Reach 16 hours in one fast'**
  String get badge_fast16_desc;

  /// No description provided for @badge_hours50_title.
  ///
  /// In en, this message translates to:
  /// **'50 Hours'**
  String get badge_hours50_title;

  /// No description provided for @badge_hours50_desc.
  ///
  /// In en, this message translates to:
  /// **'Log 50 total hours'**
  String get badge_hours50_desc;

  /// No description provided for @badge_hours100_title.
  ///
  /// In en, this message translates to:
  /// **'Hundred Hours'**
  String get badge_hours100_title;

  /// No description provided for @badge_hours100_desc.
  ///
  /// In en, this message translates to:
  /// **'Log 100 total hours'**
  String get badge_hours100_desc;

  /// No description provided for @badge_target30_title.
  ///
  /// In en, this message translates to:
  /// **'Thirty Targets'**
  String get badge_target30_title;

  /// No description provided for @badge_target30_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 30 targets'**
  String get badge_target30_desc;

  /// No description provided for @badge_rhythm30_title.
  ///
  /// In en, this message translates to:
  /// **'30-Day Rhythm'**
  String get badge_rhythm30_title;

  /// No description provided for @badge_rhythm30_desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 30-day streak'**
  String get badge_rhythm30_desc;

  /// No description provided for @paywall_restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored!'**
  String get paywall_restoreSuccess;

  /// No description provided for @fasting_progressSemantics.
  ///
  /// In en, this message translates to:
  /// **'Fasting progress {percent} percent'**
  String fasting_progressSemantics(int percent);

  /// No description provided for @phase_hourMarker.
  ///
  /// In en, this message translates to:
  /// **'{hour}h'**
  String phase_hourMarker(int hour);

  /// No description provided for @paywall_lifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get paywall_lifetime;

  /// No description provided for @paywall_once.
  ///
  /// In en, this message translates to:
  /// **'one-time'**
  String get paywall_once;

  /// No description provided for @paywall_processing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get paywall_processing;

  /// No description provided for @paywall_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get paywall_continue;

  /// No description provided for @paywall_productsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchases are not available right now. Please try again later.'**
  String get paywall_productsUnavailable;

  /// No description provided for @paywall_purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase could not be completed.'**
  String get paywall_purchaseFailed;

  /// No description provided for @paywall_nothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No previous purchase was found.'**
  String get paywall_nothingToRestore;

  /// No description provided for @paywall_restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchases could not be restored.'**
  String get paywall_restoreFailed;

  /// No description provided for @paywall_terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get paywall_terms;

  /// No description provided for @permission_notificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Fasting reminders, phase updates and completion notifications'**
  String get permission_notificationDesc;

  /// No description provided for @profile_privacyChoices.
  ///
  /// In en, this message translates to:
  /// **'Privacy choices'**
  String get profile_privacyChoices;

  /// No description provided for @paywall_autoRenewInfo.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel anytime in your App Store settings.'**
  String get paywall_autoRenewInfo;

  /// No description provided for @paywall_perMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String paywall_perMonth(String price);

  /// No description provided for @paywall_savePercent.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String paywall_savePercent(int percent);

  /// No description provided for @paywall_freeTrialDays.
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial'**
  String paywall_freeTrialDays(int days);

  /// No description provided for @paywall_startFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Start free trial'**
  String get paywall_startFreeTrial;

  /// No description provided for @paywall_retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get paywall_retry;

  /// No description provided for @paywall_alreadyOwned.
  ///
  /// In en, this message translates to:
  /// **'You already own this subscription. Tap “Restore purchases”.'**
  String get paywall_alreadyOwned;

  /// No description provided for @paywall_storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the store right now. Check your connection and try again.'**
  String get paywall_storeUnavailable;

  /// No description provided for @paywall_secureNote.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime. Payment is charged to your store account.'**
  String get paywall_secureNote;

  /// No description provided for @paywall_autoRenewInfoPlay.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel anytime in Google Play > Subscriptions.'**
  String get paywall_autoRenewInfoPlay;

  /// No description provided for @paywall_allPlansDesc.
  ///
  /// In en, this message translates to:
  /// **'30-day & 90-day curves, AI protein scanner & doctor summary'**
  String get paywall_allPlansDesc;

  /// No description provided for @paywall_noAdsDesc.
  ///
  /// In en, this message translates to:
  /// **'Banner and interstitial ads are turned off completely'**
  String get paywall_noAdsDesc;

  /// No description provided for @foodScan_title.
  ///
  /// In en, this message translates to:
  /// **'AI Food Scan'**
  String get foodScan_title;

  /// No description provided for @foodScan_scanCta.
  ///
  /// In en, this message translates to:
  /// **'Scan meal'**
  String get foodScan_scanCta;

  /// No description provided for @foodScan_scanCtaDesc.
  ///
  /// In en, this message translates to:
  /// **'Photograph your plate, get calories and macros'**
  String get foodScan_scanCtaDesc;

  /// No description provided for @foodScan_introTitle.
  ///
  /// In en, this message translates to:
  /// **'Photograph your plate'**
  String get foodScan_introTitle;

  /// No description provided for @foodScan_introDesc.
  ///
  /// In en, this message translates to:
  /// **'AI reads the photo and estimates calories, protein, carbs and fat.'**
  String get foodScan_introDesc;

  /// No description provided for @foodScan_tipLight.
  ///
  /// In en, this message translates to:
  /// **'Good, even light gives a better estimate'**
  String get foodScan_tipLight;

  /// No description provided for @foodScan_tipFrame.
  ///
  /// In en, this message translates to:
  /// **'Fit the whole plate into the frame'**
  String get foodScan_tipFrame;

  /// No description provided for @foodScan_tipScale.
  ///
  /// In en, this message translates to:
  /// **'Include cutlery or a hand so portions can be scaled'**
  String get foodScan_tipScale;

  /// No description provided for @foodScan_takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get foodScan_takePhoto;

  /// No description provided for @foodScan_chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get foodScan_chooseFromGallery;

  /// No description provided for @foodScan_scansLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} scans left today'**
  String foodScan_scansLeft(int count);

  /// No description provided for @foodScan_quotaReached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s scans. Try again tomorrow.'**
  String get foodScan_quotaReached;

  /// No description provided for @foodScan_privacyNote.
  ///
  /// In en, this message translates to:
  /// **'The photo is sent to Google\'s Gemini API for analysis and is not stored on our servers.'**
  String get foodScan_privacyNote;

  /// No description provided for @foodScan_consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send photos to Google Gemini?'**
  String get foodScan_consentTitle;

  /// No description provided for @foodScan_consentBody.
  ///
  /// In en, this message translates to:
  /// **'To estimate calories and macros, each meal photo you take or choose is sent to Google\'s Gemini AI service. Google may use photos to improve its products, and human reviewers may see them, so keep people, documents and other personal details out of the frame. We don\'t store photos on our servers.'**
  String get foodScan_consentBody;

  /// No description provided for @foodScan_consentAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get foodScan_consentAgree;

  /// No description provided for @foodScan_analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analysing your meal…'**
  String get foodScan_analyzing;

  /// No description provided for @foodScan_analyzingHint.
  ///
  /// In en, this message translates to:
  /// **'This usually takes a few seconds'**
  String get foodScan_analyzingHint;

  /// No description provided for @foodScan_detectedItems.
  ///
  /// In en, this message translates to:
  /// **'Detected items'**
  String get foodScan_detectedItems;

  /// No description provided for @foodScan_disclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI estimates are approximate. Tap an item to correct it.'**
  String get foodScan_disclaimer;

  /// No description provided for @foodScan_lowConfidence.
  ///
  /// In en, this message translates to:
  /// **'The model is unsure about this photo. Check the numbers before saving.'**
  String get foodScan_lowConfidence;

  /// No description provided for @foodScan_save.
  ///
  /// In en, this message translates to:
  /// **'Add to meals'**
  String get foodScan_save;

  /// No description provided for @foodScan_retake.
  ///
  /// In en, this message translates to:
  /// **'New photo'**
  String get foodScan_retake;

  /// No description provided for @foodScan_retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get foodScan_retry;

  /// No description provided for @foodScan_editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get foodScan_editItem;

  /// No description provided for @foodScan_portion.
  ///
  /// In en, this message translates to:
  /// **'Portion'**
  String get foodScan_portion;

  /// No description provided for @foodScan_saveEdit.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get foodScan_saveEdit;

  /// No description provided for @foodScan_premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'A Premium feature'**
  String get foodScan_premiumTitle;

  /// No description provided for @foodScan_premiumDesc.
  ///
  /// In en, this message translates to:
  /// **'Photo calorie analysis is included in Premium.'**
  String get foodScan_premiumDesc;

  /// No description provided for @foodScan_upgrade.
  ///
  /// In en, this message translates to:
  /// **'See Premium'**
  String get foodScan_upgrade;

  /// No description provided for @foodScan_errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get foodScan_errorNetwork;

  /// No description provided for @foodScan_errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many scans right now. Try again in a few minutes.'**
  String get foodScan_errorRateLimited;

  /// No description provided for @foodScan_errorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo analysis is unavailable right now.'**
  String get foodScan_errorUnavailable;

  /// No description provided for @foodScan_errorServer.
  ///
  /// In en, this message translates to:
  /// **'The analysis service is having trouble. Try again shortly.'**
  String get foodScan_errorServer;

  /// No description provided for @foodScan_errorNoFood.
  ///
  /// In en, this message translates to:
  /// **'No food found in this photo. Try a clearer shot of the plate.'**
  String get foodScan_errorNoFood;

  /// No description provided for @foodScan_errorUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This photo couldn\'t be analysed. Try another one.'**
  String get foodScan_errorUnreadable;

  /// No description provided for @paywall_aiFoodScan.
  ///
  /// In en, this message translates to:
  /// **'AI food scan'**
  String get paywall_aiFoodScan;

  /// No description provided for @paywall_aiFoodScanDesc.
  ///
  /// In en, this message translates to:
  /// **'Photograph a meal and log its calories and macros in seconds'**
  String get paywall_aiFoodScanDesc;

  /// No description provided for @glp_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get glp_continue;

  /// No description provided for @glp_weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get glp_weekdayMon;

  /// No description provided for @glp_weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get glp_weekdayTue;

  /// No description provided for @glp_weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get glp_weekdayWed;

  /// No description provided for @glp_weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get glp_weekdayThu;

  /// No description provided for @glp_weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get glp_weekdayFri;

  /// No description provided for @glp_weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get glp_weekdaySat;

  /// No description provided for @glp_weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get glp_weekdaySun;

  /// No description provided for @glp_notifShotDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Dose Day Reminder'**
  String get glp_notifShotDueTitle;

  /// No description provided for @glp_notifShotDueBody.
  ///
  /// In en, this message translates to:
  /// **'Time to log your {medication} ({dose} mg) dose.'**
  String glp_notifShotDueBody(String medication, String dose);

  /// No description provided for @glp_notifShotSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Dose Coming Up Soon'**
  String get glp_notifShotSoonTitle;

  /// No description provided for @glp_notifShotSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Your next {medication} dose is scheduled within 12 hours.'**
  String glp_notifShotSoonBody(String medication);

  /// No description provided for @glp_onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start My Journey'**
  String get glp_onboardingStart;

  /// No description provided for @glp_onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Private GLP-1 Companion'**
  String get glp_onboardingWelcomeTitle;

  /// No description provided for @glp_onboardingWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track weekly shots, estimated active levels, side effects, and daily protein, 100% on your device.'**
  String get glp_onboardingWelcomeSubtitle;

  /// No description provided for @glp_onboardingFeatLevelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated Level Curve'**
  String get glp_onboardingFeatLevelsTitle;

  /// No description provided for @glp_onboardingFeatLevelsDesc.
  ///
  /// In en, this message translates to:
  /// **'Visualize medication peaks and valleys across your weekly cycle.'**
  String get glp_onboardingFeatLevelsDesc;

  /// No description provided for @glp_onboardingFeatProteinTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Protein & Fiber Scanner'**
  String get glp_onboardingFeatProteinTitle;

  /// No description provided for @glp_onboardingFeatProteinDesc.
  ///
  /// In en, this message translates to:
  /// **'Snap any local meal to protect lean muscle and support digestion.'**
  String get glp_onboardingFeatProteinDesc;

  /// No description provided for @glp_onboardingFeatPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'100% Local & Private'**
  String get glp_onboardingFeatPrivacyTitle;

  /// No description provided for @glp_onboardingFeatPrivacyDesc.
  ///
  /// In en, this message translates to:
  /// **'No account required. Your health journal stays on your phone.'**
  String get glp_onboardingFeatPrivacyDesc;

  /// No description provided for @glp_onboardingMedTitle.
  ///
  /// In en, this message translates to:
  /// **'Which GLP-1 do you track?'**
  String get glp_onboardingMedTitle;

  /// No description provided for @glp_onboardingMedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used only to customize your personal schedule and half-life estimate.'**
  String get glp_onboardingMedSubtitle;

  /// No description provided for @glp_currentDoseLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Dose'**
  String get glp_currentDoseLabel;

  /// No description provided for @glp_onboardingScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Dose Schedule'**
  String get glp_onboardingScheduleTitle;

  /// No description provided for @glp_onboardingScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your regular dose day and reminder time.'**
  String get glp_onboardingScheduleSubtitle;

  /// No description provided for @glp_shotDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Shot Day'**
  String get glp_shotDayLabel;

  /// No description provided for @glp_reminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get glp_reminderTimeLabel;

  /// No description provided for @glp_penDosesPerPenLabel.
  ///
  /// In en, this message translates to:
  /// **'Doses per Pen / Vial'**
  String get glp_penDosesPerPenLabel;

  /// No description provided for @glp_onboardingTargetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Body & Daily Targets'**
  String get glp_onboardingTargetsTitle;

  /// No description provided for @glp_onboardingTargetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We calculate starting protein, fiber, and water goals you can edit anytime.'**
  String get glp_onboardingTargetsSubtitle;

  /// No description provided for @glp_dailyTargetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily GLP-1 Targets'**
  String get glp_dailyTargetsTitle;

  /// No description provided for @glp_fiberLabel.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get glp_fiberLabel;

  /// No description provided for @glp_fiberShort.
  ///
  /// In en, this message translates to:
  /// **'Fib'**
  String get glp_fiberShort;

  /// No description provided for @glp_onboardingReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Personal Plan Is Ready'**
  String get glp_onboardingReadyTitle;

  /// No description provided for @glp_medicationLabel.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get glp_medicationLabel;

  /// No description provided for @glp_perDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get glp_perDay;

  /// No description provided for @glp_medicalDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Wellness Journal Notice'**
  String get glp_medicalDisclaimerTitle;

  /// No description provided for @glp_medicalDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'This app is a personal wellness and logging journal for informational purposes only. It does not provide medical advice, diagnosis, treatment, or dosage recommendations. Estimated medication curves are general pharmacokinetic models, not clinical blood tests. Always follow your healthcare provider\'s instructions.'**
  String get glp_medicalDisclaimerBody;

  /// No description provided for @glp_medicalDisclaimerAccept.
  ///
  /// In en, this message translates to:
  /// **'I understand this is a personal wellness journal, not medical advice.'**
  String get glp_medicalDisclaimerAccept;

  /// No description provided for @glp_trademarkNotice.
  ///
  /// In en, this message translates to:
  /// **'Independent application, not affiliated with, endorsed by, or sponsored by Novo Nordisk, Eli Lilly, or any pharmaceutical company.'**
  String get glp_trademarkNotice;

  /// No description provided for @glp_shortDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Personal wellness journal only, not medical advice.'**
  String get glp_shortDisclaimer;

  /// No description provided for @glp_paywallFeatCurveTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-Week Level & Weight Charts'**
  String get glp_paywallFeatCurveTitle;

  /// No description provided for @glp_paywallFeatCurveDesc.
  ///
  /// In en, this message translates to:
  /// **'30-day & 90-day estimated level stacking curves plus dose-colored weight trends.'**
  String get glp_paywallFeatCurveDesc;

  /// No description provided for @glp_paywallFeatInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Insights & Doctor Summary'**
  String get glp_paywallFeatInsightsTitle;

  /// No description provided for @glp_paywallFeatInsightsDesc.
  ///
  /// In en, this message translates to:
  /// **'Track side effects, food noise by cycle day, and export a 1-page visit summary.'**
  String get glp_paywallFeatInsightsDesc;

  /// No description provided for @glp_siteAbdomenLeft.
  ///
  /// In en, this message translates to:
  /// **'Left Abdomen'**
  String get glp_siteAbdomenLeft;

  /// No description provided for @glp_siteAbdomenRight.
  ///
  /// In en, this message translates to:
  /// **'Right Abdomen'**
  String get glp_siteAbdomenRight;

  /// No description provided for @glp_siteThighLeft.
  ///
  /// In en, this message translates to:
  /// **'Left Thigh'**
  String get glp_siteThighLeft;

  /// No description provided for @glp_siteThighRight.
  ///
  /// In en, this message translates to:
  /// **'Right Thigh'**
  String get glp_siteThighRight;

  /// No description provided for @glp_siteArmLeft.
  ///
  /// In en, this message translates to:
  /// **'Left Arm'**
  String get glp_siteArmLeft;

  /// No description provided for @glp_siteArmRight.
  ///
  /// In en, this message translates to:
  /// **'Right Arm'**
  String get glp_siteArmRight;

  /// No description provided for @glp_siteOral.
  ///
  /// In en, this message translates to:
  /// **'Oral Tablet'**
  String get glp_siteOral;

  /// No description provided for @glp_phaseNoShots.
  ///
  /// In en, this message translates to:
  /// **'Ready to Start'**
  String get glp_phaseNoShots;

  /// No description provided for @glp_phaseAbsorption.
  ///
  /// In en, this message translates to:
  /// **'Absorbing'**
  String get glp_phaseAbsorption;

  /// No description provided for @glp_phasePeak.
  ///
  /// In en, this message translates to:
  /// **'Peak Window'**
  String get glp_phasePeak;

  /// No description provided for @glp_phaseSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady Release'**
  String get glp_phaseSteady;

  /// No description provided for @glp_phaseTrough.
  ///
  /// In en, this message translates to:
  /// **'Winding Down'**
  String get glp_phaseTrough;

  /// No description provided for @glp_phaseShotDue.
  ///
  /// In en, this message translates to:
  /// **'Dose Due'**
  String get glp_phaseShotDue;

  /// No description provided for @glp_editShotTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Dose Log'**
  String get glp_editShotTitle;

  /// No description provided for @glp_logShotTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Dose'**
  String get glp_logShotTitle;

  /// No description provided for @glp_doseMgLabel.
  ///
  /// In en, this message translates to:
  /// **'Dose (mg)'**
  String get glp_doseMgLabel;

  /// No description provided for @glp_customDoseHint.
  ///
  /// In en, this message translates to:
  /// **'Custom / split dose'**
  String get glp_customDoseHint;

  /// No description provided for @glp_injectionSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Injection Site'**
  String get glp_injectionSiteLabel;

  /// No description provided for @glp_recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get glp_recommended;

  /// No description provided for @glp_dateTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get glp_dateTimeLabel;

  /// No description provided for @glp_decrementPenLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtract 1 dose from pen supply'**
  String get glp_decrementPenLabel;

  /// No description provided for @glp_notesOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get glp_notesOptionalLabel;

  /// No description provided for @glp_symptomCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Check-In'**
  String get glp_symptomCheckInTitle;

  /// No description provided for @glp_foodNoiseLabel.
  ///
  /// In en, this message translates to:
  /// **'Food Noise'**
  String get glp_foodNoiseLabel;

  /// No description provided for @glp_foodNoiseHint.
  ///
  /// In en, this message translates to:
  /// **'0 = quiet mind · 5 = constant cravings'**
  String get glp_foodNoiseHint;

  /// No description provided for @glp_appetiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Appetite'**
  String get glp_appetiteLabel;

  /// No description provided for @glp_appetiteHint.
  ///
  /// In en, this message translates to:
  /// **'0 = none · 5 = very hungry'**
  String get glp_appetiteHint;

  /// No description provided for @glp_sideEffectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Side Effects'**
  String get glp_sideEffectsTitle;

  /// No description provided for @glp_symptomNausea.
  ///
  /// In en, this message translates to:
  /// **'Nausea'**
  String get glp_symptomNausea;

  /// No description provided for @glp_symptomFatigue.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get glp_symptomFatigue;

  /// No description provided for @glp_symptomConstipation.
  ///
  /// In en, this message translates to:
  /// **'Constipation'**
  String get glp_symptomConstipation;

  /// No description provided for @glp_symptomReflux.
  ///
  /// In en, this message translates to:
  /// **'Reflux'**
  String get glp_symptomReflux;

  /// No description provided for @glp_symptomHeadache.
  ///
  /// In en, this message translates to:
  /// **'Headache'**
  String get glp_symptomHeadache;

  /// No description provided for @glp_sevNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get glp_sevNone;

  /// No description provided for @glp_sevMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get glp_sevMild;

  /// No description provided for @glp_sevModerate.
  ///
  /// In en, this message translates to:
  /// **'Mod'**
  String get glp_sevModerate;

  /// No description provided for @glp_sevSevere.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get glp_sevSevere;

  /// No description provided for @glp_redFlagTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to your prescriber'**
  String get glp_redFlagTitle;

  /// No description provided for @glp_redFlagBody.
  ///
  /// In en, this message translates to:
  /// **'You rated a side effect as high. Contact your doctor or pharmacist about it. Get urgent medical help if you have severe stomach pain that won\'t go away (it may spread to your back), vomiting that stops you keeping fluids down, swelling of the face or throat, or trouble breathing.'**
  String get glp_redFlagBody;

  /// No description provided for @glp_logFirstShot.
  ///
  /// In en, this message translates to:
  /// **'Log First Dose'**
  String get glp_logFirstShot;

  /// No description provided for @glp_shotDueNow.
  ///
  /// In en, this message translates to:
  /// **'Dose Day!'**
  String get glp_shotDueNow;

  /// No description provided for @glp_daysHoursShort.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}h'**
  String glp_daysHoursShort(int days, int hours);

  /// No description provided for @glp_hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String glp_hoursShort(int hours);

  /// No description provided for @glp_proBadge.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get glp_proBadge;

  /// No description provided for @glp_penDosesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} doses left'**
  String glp_penDosesLeft(int count);

  /// No description provided for @glp_nextShotLabel.
  ///
  /// In en, this message translates to:
  /// **'Next Scheduled Dose'**
  String get glp_nextShotLabel;

  /// No description provided for @glp_estLevelShort.
  ///
  /// In en, this message translates to:
  /// **'Est. Level'**
  String get glp_estLevelShort;

  /// No description provided for @glp_nextSiteShort.
  ///
  /// In en, this message translates to:
  /// **'Next site'**
  String get glp_nextSiteShort;

  /// No description provided for @glp_logShotBtn.
  ///
  /// In en, this message translates to:
  /// **'Log Dose'**
  String get glp_logShotBtn;

  /// No description provided for @glp_checkInBtn.
  ///
  /// In en, this message translates to:
  /// **'Check-In'**
  String get glp_checkInBtn;

  /// No description provided for @glp_estLevelCurveTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated Active Level'**
  String get glp_estLevelCurveTitle;

  /// No description provided for @glp_estLevelFootnote.
  ///
  /// In en, this message translates to:
  /// **'Educational half-life estimate, not a clinical measurement.'**
  String get glp_estLevelFootnote;

  /// No description provided for @glp_dailyEssentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily GLP-1 Essentials'**
  String get glp_dailyEssentialsTitle;

  /// No description provided for @glp_scanProteinBtn.
  ///
  /// In en, this message translates to:
  /// **'AI Scan Plate'**
  String get glp_scanProteinBtn;

  /// No description provided for @glp_todayFeelTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Food Noise & Symptoms'**
  String get glp_todayFeelTitle;

  /// No description provided for @glp_todayFeelEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap to log how you feel today'**
  String get glp_todayFeelEmpty;

  /// No description provided for @glp_todayFeelSummary.
  ///
  /// In en, this message translates to:
  /// **'Food Noise: {foodNoise}/5 · Appetite: {appetite}/5'**
  String glp_todayFeelSummary(int foodNoise, int appetite);

  /// No description provided for @glp_shotsTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Shots'**
  String get glp_shotsTabLabel;

  /// No description provided for @glp_shotsTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Doses & Journal'**
  String get glp_shotsTabTitle;

  /// No description provided for @glp_siteRotationTitle.
  ///
  /// In en, this message translates to:
  /// **'Injection Site Rotation'**
  String get glp_siteRotationTitle;

  /// No description provided for @glp_neverUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used yet'**
  String get glp_neverUsed;

  /// No description provided for @glp_penSupplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pen / Supply Tracker'**
  String get glp_penSupplyTitle;

  /// No description provided for @glp_penLowWarning.
  ///
  /// In en, this message translates to:
  /// **'Low supply, consider refilling soon.'**
  String get glp_penLowWarning;

  /// No description provided for @glp_newPenBtn.
  ///
  /// In en, this message translates to:
  /// **'New Pen'**
  String get glp_newPenBtn;

  /// No description provided for @glp_shotHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Dose History'**
  String get glp_shotHistoryTitle;

  /// No description provided for @glp_noShotsYet.
  ///
  /// In en, this message translates to:
  /// **'No doses logged yet. Tap Log Dose to start.'**
  String get glp_noShotsYet;

  /// No description provided for @glp_editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get glp_editAction;

  /// No description provided for @glp_symptomLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-In History'**
  String get glp_symptomLogTitle;

  /// No description provided for @glp_progressTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress & Insights'**
  String get glp_progressTabTitle;

  /// No description provided for @glp_logWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Weight'**
  String get glp_logWeightTitle;

  /// No description provided for @glp_logWeightBtn.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get glp_logWeightBtn;

  /// No description provided for @glp_range7d.
  ///
  /// In en, this message translates to:
  /// **'7D'**
  String get glp_range7d;

  /// No description provided for @glp_range30d.
  ///
  /// In en, this message translates to:
  /// **'30D'**
  String get glp_range30d;

  /// No description provided for @glp_range90d.
  ///
  /// In en, this message translates to:
  /// **'90D'**
  String get glp_range90d;

  /// No description provided for @glp_weightStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get glp_weightStart;

  /// No description provided for @glp_weightCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get glp_weightCurrent;

  /// No description provided for @glp_weightChangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get glp_weightChangeLabel;

  /// No description provided for @glp_weightChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Log at least 2 weigh-ins to view your dose-colored weight curve.'**
  String get glp_weightChartEmpty;

  /// No description provided for @glp_cycleInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shot-Cycle Pattern'**
  String get glp_cycleInsightsTitle;

  /// No description provided for @glp_cycleInsightsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Average food noise and side effects by day after your dose.'**
  String get glp_cycleInsightsSubtitle;

  /// No description provided for @glp_cycleDayN.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String glp_cycleDayN(int day);

  /// No description provided for @glp_doctorSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'1-Page Doctor Summary'**
  String get glp_doctorSummaryTitle;

  /// No description provided for @glp_doctorSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy a clean 30-day summary of doses, weight, protein & symptoms.'**
  String get glp_doctorSummarySubtitle;

  /// No description provided for @glp_copyReportBtn.
  ///
  /// In en, this message translates to:
  /// **'Copy Summary'**
  String get glp_copyReportBtn;

  /// No description provided for @glp_copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get glp_copiedToClipboard;

  /// No description provided for @glp_planSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication & Schedule'**
  String get glp_planSettingsTitle;

  /// No description provided for @glp_proCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock 30/90d curves, AI protein scanner & doctor report'**
  String get glp_proCardSubtitle;

  /// No description provided for @glp_privacyLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'100% On-Device Privacy'**
  String get glp_privacyLocalTitle;

  /// No description provided for @glp_privacyLocalDesc.
  ///
  /// In en, this message translates to:
  /// **'No account or cloud tracking. Export a backup anytime.'**
  String get glp_privacyLocalDesc;

  /// No description provided for @glp_exportBackupBtn.
  ///
  /// In en, this message translates to:
  /// **'Export Local Backup'**
  String get glp_exportBackupBtn;

  /// No description provided for @glp_backupCopied.
  ///
  /// In en, this message translates to:
  /// **'Backup JSON copied to clipboard'**
  String get glp_backupCopied;

  /// No description provided for @glp_restoreBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get glp_restoreBackupTitle;

  /// No description provided for @glp_restoreBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your previously exported JSON backup here'**
  String get glp_restoreBackupHint;

  /// No description provided for @glp_restoreBackupBtn.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get glp_restoreBackupBtn;

  /// No description provided for @glp_restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored {count} records safely'**
  String glp_restoreSuccess(int count);

  /// No description provided for @glp_restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read backup JSON'**
  String get glp_restoreFailed;

  /// No description provided for @glp_showCompanionLabel.
  ///
  /// In en, this message translates to:
  /// **'Show Lumi Companion'**
  String get glp_showCompanionLabel;

  /// No description provided for @glp_companionHappy.
  ///
  /// In en, this message translates to:
  /// **'Looking steady today! Keep sipping water and hitting your protein.'**
  String get glp_companionHappy;

  /// No description provided for @glp_companionCelebrate.
  ///
  /// In en, this message translates to:
  /// **'Amazing work! Your hydration and protein goals are right on track.'**
  String get glp_companionCelebrate;

  /// No description provided for @glp_companionThirsty.
  ///
  /// In en, this message translates to:
  /// **'Time for a glass of water, staying hydrated helps ease GLP-1 side effects.'**
  String get glp_companionThirsty;

  /// No description provided for @glp_companionHungry.
  ///
  /// In en, this message translates to:
  /// **'Let\'s nourish your muscles! Log a high-protein or fiber-rich meal.'**
  String get glp_companionHungry;

  /// No description provided for @glp_companionResting.
  ///
  /// In en, this message translates to:
  /// **'Take it gentle today. Sip warm tea, rest up, and go easy on your stomach.'**
  String get glp_companionResting;

  /// No description provided for @glp_companionShotDay.
  ///
  /// In en, this message translates to:
  /// **'Dose day! You\'ve got this, log your shot whenever you\'re ready.'**
  String get glp_companionShotDay;

  /// No description provided for @glp_shotDayChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Dose Day Checklist'**
  String get glp_shotDayChecklistTitle;

  /// No description provided for @glp_checklistHydrate.
  ///
  /// In en, this message translates to:
  /// **'Hydrate with 500 ml water + electrolytes'**
  String get glp_checklistHydrate;

  /// No description provided for @glp_checklistProtein.
  ///
  /// In en, this message translates to:
  /// **'Have a light, high-protein meal'**
  String get glp_checklistProtein;

  /// No description provided for @glp_checklistSite.
  ///
  /// In en, this message translates to:
  /// **'Prep & rotate your injection site'**
  String get glp_checklistSite;

  /// No description provided for @paywall_trialThen.
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial, then {price} ({plan})'**
  String paywall_trialThen(int days, String price, String plan);

  /// No description provided for @profile_deleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete all my data'**
  String get profile_deleteData;

  /// No description provided for @profile_deleteDataAction.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get profile_deleteDataAction;

  /// No description provided for @glp_deleteDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your shots, symptoms, weight, meals, water and settings from this device. It cannot be undone. Subscriptions are managed in your store account.'**
  String get glp_deleteDataConfirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'cs',
    'da',
    'de',
    'en',
    'es',
    'fi',
    'fr',
    'he',
    'hi',
    'hu',
    'id',
    'it',
    'ja',
    'ko',
    'nl',
    'no',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sv',
    'th',
    'tr',
    'uk',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case '419':
            return AppLocalizationsEs419();
          case 'ES':
            return AppLocalizationsEsEs();
        }
        break;
      }
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'he':
      return AppLocalizationsHe();
    case 'hi':
      return AppLocalizationsHi();
    case 'hu':
      return AppLocalizationsHu();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'no':
      return AppLocalizationsNo();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sv':
      return AppLocalizationsSv();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

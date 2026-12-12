// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Lumi';

  @override
  String get greeting_morning => 'Bună dimineața';

  @override
  String get greeting_afternoon => 'Bună ziua';

  @override
  String get greeting_evening => 'Bună seara';

  @override
  String get tab_timer => 'Acasă';

  @override
  String get tab_explore => 'Explorează';

  @override
  String get tab_stats => 'Raport';

  @override
  String get tab_meals => 'Mese';

  @override
  String get tab_achievements => 'Premii';

  @override
  String get tab_profile => 'Cont';

  @override
  String get timer_fasting => 'Timp de post';

  @override
  String get timer_remaining => 'Rămas';

  @override
  String get timer_elapsed => 'Scurs';

  @override
  String get timer_start => 'Începe';

  @override
  String get timer_stop => 'Oprește';

  @override
  String get timer_completed => 'Felicitări!';

  @override
  String get timer_completedMessage => 'Ai încheiat postul cu succes!';

  @override
  String get timer_selectPlan => 'Alege planul de post';

  @override
  String get timer_stopConfirm => 'Sigur vrei să închei postul mai devreme?';

  @override
  String get timer_stopTitle => 'Încheie postul';

  @override
  String get timer_cancel => 'Anulează';

  @override
  String get timer_confirmStop => 'Da, încheie';

  @override
  String get phase_anabolic => 'Anabolică';

  @override
  String get phase_anabolicDesc => 'Digestie în curs';

  @override
  String get phase_catabolic => 'Catabolică';

  @override
  String get phase_catabolicDesc => 'Tranziție energetică';

  @override
  String get phase_fatBurning => 'Arderea grăsimilor';

  @override
  String get phase_fatBurningDesc => 'Arderea grăsimilor a început';

  @override
  String get phase_ketosis => 'Cetoză';

  @override
  String get phase_ketosisDesc => 'Producția de cetone este activă';

  @override
  String get phase_autophagy => 'Autofagie';

  @override
  String get phase_autophagyDesc => 'Reînnoire celulară';

  @override
  String get stats_title => 'Statistici';

  @override
  String get stats_week => 'Săptămână';

  @override
  String get stats_month => 'Lună';

  @override
  String get stats_year => 'An';

  @override
  String get stats_totalFasts => 'Total posturi';

  @override
  String get stats_average => 'Medie';

  @override
  String get stats_fastDuration => 'durata postului';

  @override
  String get stats_streak => 'Serie';

  @override
  String get stats_daysConsecutive => 'zile consecutive';

  @override
  String get stats_success => 'Succes';

  @override
  String get stats_completion => 'finalizare';

  @override
  String get stats_weeklyFasting => 'Post săptămânal';

  @override
  String get stats_monthlyView => 'Vizualizare lunară';

  @override
  String get stats_weightChange => 'Schimbarea greutății';

  @override
  String get heatmap_none => 'Deloc';

  @override
  String get heatmap_low => 'Scăzut';

  @override
  String get heatmap_good => 'Bun';

  @override
  String get heatmap_full => 'Complet';

  @override
  String get meals_title => 'Planificator de mese';

  @override
  String get meals_eatingWindow => 'Fereastră de alimentație';

  @override
  String get meals_windowOpen => 'Deschisă';

  @override
  String get meals_windowFasting => 'Post';

  @override
  String get meals_calories => 'Calorii';

  @override
  String get meals_protein => 'Proteine';

  @override
  String get meals_carbs => 'Carbohidrați';

  @override
  String get meals_fat => 'Grăsimi';

  @override
  String get meals_todayMeals => 'Mesele de azi';

  @override
  String get meals_noMeals => 'Nu ai adăugat încă nicio masă';

  @override
  String get meals_breakfastSuggestions => 'Idei GLP-1 bogate în proteine';

  @override
  String get meals_addMeal => 'Adaugă masă';

  @override
  String get profile_title => 'Profil';

  @override
  String get profile_user => 'Utilizator';

  @override
  String profile_planActive(String plan) {
    return 'Planul $plan este activ';
  }

  @override
  String get profile_upgradePremium => 'Treci la Premium';

  @override
  String get profile_premiumDesc =>
      'Analize GLP-1, scanner AI proteine și rezumat medic';

  @override
  String get profile_bodyMetrics => 'Măsurători corporale';

  @override
  String get profile_height => 'Înălțime';

  @override
  String get profile_weight => 'Greutate';

  @override
  String get profile_targetWeight => 'Greutate țintă';

  @override
  String get profile_bmi => 'IMC';

  @override
  String get profile_settings => 'Setări';

  @override
  String get profile_notifications => 'Notificări';

  @override
  String get profile_darkTheme => 'Temă întunecată';

  @override
  String get profile_waterReminder => 'Memento pentru apă';

  @override
  String get profile_phaseNotifications => 'Notificări de fază';

  @override
  String get profile_language => 'Limbă';

  @override
  String get profile_about => 'Despre';

  @override
  String get profile_rateApp => 'Evaluează aplicația';

  @override
  String get profile_share => 'Distribuie';

  @override
  String get profile_privacyPolicy => 'Politica de confidențialitate';

  @override
  String get profile_version => 'Versiune';

  @override
  String get onboarding_welcome => 'Bun venit';

  @override
  String get onboarding_welcomeDesc =>
      'Preia controlul asupra călătoriei tale\ncu postul intermitent';

  @override
  String get onboarding_featureTimer => 'Cronometru inteligent pentru post';

  @override
  String get onboarding_featureStats => 'Statistici și grafice detaliate';

  @override
  String get onboarding_featureMeals =>
      'Planificator de mese și sugestii de rețete';

  @override
  String get onboarding_getStarted => 'Începe';

  @override
  String get onboarding_selectGoal => 'Care este obiectivul tău?';

  @override
  String get onboarding_selectGoalDesc => 'Poți selecta mai multe';

  @override
  String get onboarding_goalWeight => 'Slăbește';

  @override
  String get onboarding_goalWeightDesc => 'Slăbire sănătoasă';

  @override
  String get onboarding_goalHealth => 'Îmbunătățește sănătatea';

  @override
  String get onboarding_goalHealthDesc => 'Sănătate generală și imunitate';

  @override
  String get onboarding_goalEnergy => 'Mai multă energie';

  @override
  String get onboarding_goalEnergyDesc => 'Energie pe tot parcursul zilei';

  @override
  String get onboarding_goalMental => 'Claritate mentală';

  @override
  String get onboarding_goalMentalDesc => 'Concentrare și claritate';

  @override
  String get onboarding_goalLongevity => 'Longevitate';

  @override
  String get onboarding_goalLongevityDesc =>
      'Reînnoire celulară și îmbătrânire sănătoasă';

  @override
  String get onboarding_goalDiscipline => 'Disciplină';

  @override
  String get onboarding_goalDisciplineDesc => 'Dezvoltă autodisciplina';

  @override
  String get onboarding_selectPlan => 'Alege-ți planul';

  @override
  String get onboarding_selectPlanDesc =>
      'Alege planul de post potrivit pentru tine';

  @override
  String get onboarding_bodyInfo => 'Introdu datele tale';

  @override
  String get onboarding_bodyInfoDesc => 'Pentru recomandări personalizate';

  @override
  String get onboarding_gender => 'Sex';

  @override
  String get onboarding_male => 'Bărbat';

  @override
  String get onboarding_female => 'Femeie';

  @override
  String get onboarding_age => 'Vârstă';

  @override
  String get onboarding_bodyInfoDisclaimer =>
      'Aceste informații sunt stocate doar pe dispozitivul tău și sunt folosite pentru calcularea caloriilor.';

  @override
  String get onboarding_permissions => 'Ultimul pas';

  @override
  String get onboarding_permissionsDesc =>
      'Activează permisiunile pentru cea mai bună experiență';

  @override
  String get onboarding_next => 'Continuă';

  @override
  String get onboarding_start => 'Să începem!';

  @override
  String get onboarding_skipForNow => 'Configurează mai târziu';

  @override
  String get waterAdded => 'S-au adăugat 250 ml de apă';

  @override
  String get languageSelect => 'Selectează limba';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get paywall_title => 'Treci la Premium';

  @override
  String get paywall_subtitle =>
      'Deblochează curbe 30/90z, scanner AI și raport medic';

  @override
  String get paywall_allPlans => 'Toate planurile de post';

  @override
  String get paywall_advancedStats => 'Statistici avansate';

  @override
  String get paywall_mealPlanner => 'Planificator de mese';

  @override
  String get paywall_themes => 'Personalizarea temei';

  @override
  String get paywall_noAds => 'Fără reclame';

  @override
  String get paywall_weekly => 'Săptămânal';

  @override
  String get paywall_monthly => 'Lunar';

  @override
  String get paywall_yearly => 'Anual';

  @override
  String get paywall_bestValue => 'Cea mai bună ofertă';

  @override
  String get paywall_freeTrial => 'Perioadă de probă gratuită (3 zile)';

  @override
  String get paywall_restore => 'Restaurează achizițiile';

  @override
  String get paywall_premiumActive => 'Premium este activ!';

  @override
  String get paywall_premiumActiveDesc =>
      'Toate graficele GLP-1, scannerul AI și rapoartele sunt active';

  @override
  String get water_title => 'Aport de apă';

  @override
  String get water_addWater => 'Adaugă apă';

  @override
  String get water_goal => 'Obiectiv';

  @override
  String get water_ml => 'ml';

  @override
  String get common_ok => 'OK';

  @override
  String get common_cancel => 'Anulează';

  @override
  String get common_save => 'Salvează';

  @override
  String get common_delete => 'Șterge';

  @override
  String get common_hours => 'ore';

  @override
  String get common_minutes => 'minute';

  @override
  String get common_days => 'zile';

  @override
  String get common_enable => 'Activează';

  @override
  String get streakCard_currentStreak => 'Seria actuală';

  @override
  String get streakCard_longestStreak => 'Cea mai lungă serie';

  @override
  String get streakCard_totalSessions => 'Total posturi';

  @override
  String get meals_mealType => 'Tipul mesei';

  @override
  String get meals_breakfast => 'Mic dejun';

  @override
  String get meals_lunch => 'Prânz';

  @override
  String get meals_dinner => 'Cină';

  @override
  String get meals_snack => 'Gustare';

  @override
  String get meals_carbohydrate => 'Carbohidrați';

  @override
  String get meals_add => 'Adaugă';

  @override
  String get meals_mealName => 'Numele mesei';

  @override
  String get bodyMetrics_title => 'Măsurători corporale';

  @override
  String get bodyMetrics_weight => 'Greutate';

  @override
  String get bodyMetrics_target => 'Țintă';

  @override
  String get bodyMetrics_save => 'Salvează';

  @override
  String get bodyMetrics_history => 'Istoric';

  @override
  String bodyMetrics_bmiValue(String value) {
    return 'IMC: $value';
  }

  @override
  String get bodyMetrics_noData => 'Nu există încă date';

  @override
  String get meals_quickAdd => 'Adăugare rapidă';

  @override
  String get meals_manualEntry => 'Introducere manuală';

  @override
  String meals_added(String name) {
    return '$name a fost adăugat';
  }

  @override
  String get meals_nameCalorieRequired =>
      'Numele și caloriile sunt obligatorii';

  @override
  String get bodyMetrics_addWeight => 'Adaugă greutatea';

  @override
  String get bodyMetrics_hintWeight => 'de ex. 74,5';

  @override
  String get bodyMetrics_invalidWeight => 'Introdu o greutate validă';

  @override
  String bodyMetrics_weightSaved(String value) {
    return '$value kg salvate';
  }

  @override
  String get completion_duration => 'Durată';

  @override
  String get completion_plan => 'Plan';

  @override
  String get completion_lastPhase => 'Ultima fază';

  @override
  String get completion_earlyTitle => 'Post încheiat';

  @override
  String get completion_earlyMessage =>
      'Durata de astăzi a fost salvată. Seria și progresul realizărilor nu s-au schimbat deoarece obiectivul nu a fost atins.';

  @override
  String get timer_remainingTime => 'Timp rămas';

  @override
  String get timer_ready => 'Gata de început';

  @override
  String get streak_status => 'Stare';

  @override
  String get streak_startToday => 'Începe azi!';

  @override
  String get streak_goodStart => 'Un început bun!';

  @override
  String get streak_goingGreat => 'Te descurci excelent!';

  @override
  String get streak_superb => 'Superb!';

  @override
  String get streak_legendary => 'Legendar!';

  @override
  String get streak_incredible => 'Incredibil!';

  @override
  String get weight_noRecord =>
      'Nu există încă înregistrări ale greutății\nAdaugă-le din Profil > Măsurători corporale';

  @override
  String get day_mon => 'Lun';

  @override
  String get day_tue => 'Mar';

  @override
  String get day_wed => 'Mie';

  @override
  String get day_thu => 'Joi';

  @override
  String get day_fri => 'Vin';

  @override
  String get day_sat => 'Sâm';

  @override
  String get day_sun => 'Dum';

  @override
  String get day_short_mon => 'L';

  @override
  String get day_short_tue => 'M';

  @override
  String get day_short_wed => 'M';

  @override
  String get day_short_thu => 'J';

  @override
  String get day_short_fri => 'V';

  @override
  String get day_short_sat => 'S';

  @override
  String get day_short_sun => 'D';

  @override
  String get month_jan => 'Ianuarie';

  @override
  String get month_feb => 'Februarie';

  @override
  String get month_mar => 'Martie';

  @override
  String get month_apr => 'Aprilie';

  @override
  String get month_may => 'Mai';

  @override
  String get month_jun => 'Iunie';

  @override
  String get month_jul => 'Iulie';

  @override
  String get month_aug => 'August';

  @override
  String get month_sep => 'Septembrie';

  @override
  String get month_oct => 'Octombrie';

  @override
  String get month_nov => 'Noiembrie';

  @override
  String get month_dec => 'Decembrie';

  @override
  String meals_fastingWindow(String hours) {
    return 'Post ($hours h)';
  }

  @override
  String meals_eatingWindowHours(String hours) {
    return 'Alimentație ($hours h)';
  }

  @override
  String get recipe_oatSmoothie => 'Smoothie cu ovăz';

  @override
  String get recipe_avocadoToast => 'Pâine prăjită cu avocado';

  @override
  String get recipe_yogurtBowl => 'Bol cu iaurt';

  @override
  String get elapsed_time => 'Timp scurs';

  @override
  String get fast_ends_on => 'Postul tău se încheie la';

  @override
  String get end_fasting => 'Încheie postul';

  @override
  String get start_fasting => 'Începe postul';

  @override
  String get water_tracker => 'Monitor de apă';

  @override
  String get weight_tracker => 'Monitor de greutate';

  @override
  String get drink => 'Bea';

  @override
  String get log_weight => 'Înregistrează greutatea';

  @override
  String get bmi => 'IMC';

  @override
  String get weight_lost => 'Greutate pierdută';

  @override
  String get current_weight => 'Greutate actuală';

  @override
  String get goal_weight => 'Greutate țintă';

  @override
  String get daily_goal => 'Obiectiv zilnic';

  @override
  String completed_percent(String percent) {
    return '$percent% finalizat';
  }

  @override
  String get explore => 'Explorează';

  @override
  String get achievements => 'Realizări';

  @override
  String get profile_theme => 'Aspect';

  @override
  String get theme_select => 'Alege aspectul';

  @override
  String get theme_system => 'Implicit de sistem';

  @override
  String get theme_light => 'Luminos';

  @override
  String get theme_dark => 'Întunecat';

  @override
  String get language_system => 'Limba sistemului';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languagePortugueseBrazil => 'Português (Brasil)';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageFrench => 'Français';

  @override
  String get profile_completionSound => 'Sunet de finalizare';

  @override
  String get profile_calmGamification => 'Gamificare relaxată';

  @override
  String get profile_calmGamificationDesc =>
      'Reduce presiunea ligii și a sezonului';

  @override
  String get profile_editName => 'Editează-ți numele';

  @override
  String get profile_name => 'Nume';

  @override
  String get circle_title => 'Cercul de post';

  @override
  String get circle_you => 'Tu';

  @override
  String get circle_tagline => 'Împreună, fără presiune.';

  @override
  String get circle_privacy =>
      'Greutatea și măsurătorile private rămân ascunse. Sunt vizibile doar progresul și sprijinul.';

  @override
  String circle_sendSupport(int count) {
    return 'Trimite sprijin · $count';
  }

  @override
  String get circle_inviteCopied => 'Codul invitației a fost copiat';

  @override
  String get circle_createInvite => 'Creează invitație privată';

  @override
  String get crisis_nameTitle => 'Mai întâi, numește ceea ce se întâmplă';

  @override
  String get crisis_nameDesc => 'Poate fi foame, obișnuință sau emoție.';

  @override
  String get crisis_waterTitle => 'Bea un pahar cu apă';

  @override
  String get crisis_waterDesc => 'Apoi respiră lent de trei ori.';

  @override
  String get crisis_delayTitle => 'Amână decizia cu 10 minute';

  @override
  String get crisis_delayDesc =>
      'Dacă nu te simți bine, încheierea postului nu este un eșec.';

  @override
  String get crisis_hunger => 'Foame';

  @override
  String get crisis_habit => 'Obișnuință';

  @override
  String get crisis_stress => 'Stres';

  @override
  String get crisis_tenMore => 'Acordă-i 10 minute';

  @override
  String get stats_storyEmpty =>
      'Primul tău post va începe povestea ta personală.';

  @override
  String stats_story(int sessions, int hours, int rate) {
    return 'Ai ținut post de $sessions ori în această perioadă, ți-ai menținut ritmul timp de $hours ore și ai atins o rată de finalizare de $rate%.';
  }

  @override
  String get stats_storyTitle => 'Povestea ritmului tău';

  @override
  String get home_todayRhythm => 'Ritmul de azi';

  @override
  String get home_finalHourSupport => 'Sprijin pentru ultima oră';

  @override
  String get home_needSupport => 'Am nevoie de puțin sprijin';

  @override
  String get home_todaySummary => 'Astăzi dintr-o privire';

  @override
  String get home_dayStreak => 'zile consecutive';

  @override
  String home_weightGoal(String weight) {
    return 'țintă $weight kg';
  }

  @override
  String get weather_steady => 'Ritmul tău este constant';

  @override
  String get weather_gentle => 'O zi liniștită';

  @override
  String get weather_water => 'Un pahar cu apă poate ajuta.';

  @override
  String get weather_listen => 'Ai ajuns departe; ascultă-ți corpul.';

  @override
  String get weather_onPlan => 'Ritmul de azi corespunde planului tău.';

  @override
  String get weather_challenging =>
      'Această oră a fost dificilă înainte; modul de sprijin este pregătit.';

  @override
  String get replay_copied => 'Recapitularea postului a fost copiată';

  @override
  String get replay_button => 'Recapitulare';

  @override
  String replay_text(String plan, int hours, int minutes, String phase) {
    return 'Am finalizat postul $plan în $hours h $minutes min · $phase';
  }

  @override
  String get journey_label => 'Călătorie metabolică';

  @override
  String get journey_now => 'Acum';

  @override
  String journey_next(String time, String phase) {
    return '$time până la $phase';
  }

  @override
  String get phase_estimateShort =>
      'Momentele fazelor sunt estimări generale, nu măsurători medicale.';

  @override
  String phase_hours(int start, int end) {
    return 'Orele $start–$end';
  }

  @override
  String get phase_estimateLong =>
      'Această temporizare este o estimare generală. Răspunsurile metabolice pot varia de la o persoană la alta.';

  @override
  String get bmi_underweight => 'Subponderal';

  @override
  String get bmi_normal => 'Greutate normală';

  @override
  String get bmi_overweight => 'Supraponderal';

  @override
  String get bmi_obese => 'Obezitate';

  @override
  String get notification_halfwayTitle => 'Ai ajuns la jumătate! 💪';

  @override
  String notification_halfwayBody(String plan) {
    return 'Ai finalizat jumătate din postul $plan. Continuă!';
  }

  @override
  String get notification_phaseCatabolic => 'Ai intrat în faza catabolică 📉';

  @override
  String get notification_phaseFatBurning => 'Arderea grăsimilor a început! 🔥';

  @override
  String get notification_phaseKetosis => 'Ești în cetoză ⚡';

  @override
  String get notification_phaseAutophagy => 'Autofagia este activă! 🔄';

  @override
  String notification_completedBody(String plan) {
    return 'Ai finalizat postul $plan! Fereastra ta de alimentație este deschisă.';
  }

  @override
  String get notification_waterTitle => 'Bea apă 💧';

  @override
  String get notification_waterBody =>
      'Nu uita să bei apă pentru o digestie confortabilă!';

  @override
  String get notification_windowTitle =>
      'Fereastra de alimentație se închide ⏰';

  @override
  String get notification_windowBody =>
      'Fereastra ta de alimentație se va închide în 30 de minute.';

  @override
  String notification_streakTitle(int days) {
    return '$days zile consecutive! 🔥';
  }

  @override
  String get notification_streakBody =>
      'Te descurci excelent! Continuă și azi.';

  @override
  String notification_ongoingTitle(String phase) {
    return 'Post în desfășurare – $phase';
  }

  @override
  String notification_remaining(String time) {
    return 'Rămas: $time';
  }

  @override
  String notification_started(String plan) {
    return 'Post început – $plan';
  }

  @override
  String notification_target(int hours) {
    return 'Țintă: $hours ore';
  }

  @override
  String notification_time(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get explore_guide => 'Ghid de post';

  @override
  String get explore_guideDesc =>
      'Tot ce trebuie să știi despre postul intermitent';

  @override
  String get explore_circleDesc =>
      'Împărtășește sprijin discret cu grupul tău privat.';

  @override
  String get explore_faq => 'Întrebări frecvente';

  @override
  String get explore_education =>
      'Acest conținut este doar pentru educație generală și nu reprezintă diagnostic medical sau recomandare de tratament.';

  @override
  String get explore_safety => 'Sănătate și siguranță';

  @override
  String get explore_safetyDesc =>
      'Dacă ai o afecțiune medicală, iei medicamente regulat, ai simptome îngrijorătoare, ești însărcinată sau alăptezi, consultă un cadru medical calificat înainte de a ține post. Oprește-te dacă nu te simți bine.';

  @override
  String get explore_sources => 'Surse';

  @override
  String get explore_sourcesDesc =>
      'Conținutul este simplificat pe baza surselor publice de sănătate de mai jos.';

  @override
  String get explore_sourceError => 'Sursa nu a putut fi deschisă';

  @override
  String get explore_rules => 'Reguli importante';

  @override
  String get explore_rule1 =>
      'Nu consuma alimente cu calorii în timpul postului';

  @override
  String get explore_rule2 => 'Bea suficientă apă și lichide';

  @override
  String get explore_rule3 => 'Mănâncă echilibrat în fereastra de alimentație';

  @override
  String get explore_rule4 => 'Oprește postul dacă nu te simți bine';

  @override
  String get explore_rule5 =>
      'Femeile însărcinate sau care alăptează nu ar trebui să țină post';

  @override
  String get explore_rule6 => 'Consultă medicul dacă ai afecțiuni cronice';

  @override
  String get tip_water => 'Hidratează-te';

  @override
  String get tip_waterDesc =>
      'Bea apă când îți este sete și consumă lichide la mese. Nevoile pot varia în funcție de sănătate, vreme și activitate.';

  @override
  String get tip_food => 'Mănâncă sănătos';

  @override
  String get tip_foodDesc =>
      'În ferestrele de alimentație, alege alimente bogate în proteine și fibre, precum și grăsimi sănătoase. Evită alimentele procesate.';

  @override
  String get tip_sleep => 'Dormi bine';

  @override
  String get tip_sleepDesc =>
      'Somnul regulat și suficient susține starea generală de bine. Programează postul astfel încât să nu-ți perturbe somnul.';

  @override
  String get tip_exercise => 'Mișcare ușoară';

  @override
  String get tip_exerciseDesc =>
      'Poți face plimbări ușoare sau yoga în timpul postului. Evită exercițiile intense, mai ales în primele săptămâni, până când corpul se adaptează.';

  @override
  String get tip_drinks => 'Băuturi permise';

  @override
  String get tip_drinksDesc =>
      'În timpul postului poți bea apă, ceai simplu și cafea neagră fără zahăr sau lapte. Aceste băuturi nu întrerup postul.';

  @override
  String get faq_drinks => 'Ce pot bea în timpul postului?';

  @override
  String get faq_drinksAnswer =>
      'Poți bea apă, ceai simplu și cafea neagră fără zahăr sau lapte. Băuturile cu calorii întrerup postul.';

  @override
  String get faq_plan => 'Ce plan de post ar trebui să aleg?';

  @override
  String get faq_planAnswer =>
      'Dacă ești începător, începe cu 12:12 sau 14:10. Dacă ai experiență, încearcă 16:8 sau 18:6. 20:4 și OMAD sunt pentru avansați.';

  @override
  String get faq_exercise => 'Pot face mișcare în timpul postului?';

  @override
  String get faq_exerciseAnswer =>
      'Da, dar evită antrenamentele intense. Exercițiile cardio ușoare, mersul și yoga sunt ideale. Programează antrenamentul de forță aproape de fereastra de alimentație.';

  @override
  String get faq_weight => 'Postul ajută la slăbit?';

  @override
  String get faq_weightAnswer =>
      'Pentru unele persoane, limitarea intervalului de alimentație poate reduce aportul total de energie. Rezultatele variază, iar efectele pe termen lung sunt încă studiate.';

  @override
  String get plan_12_desc => 'Nivel începător';

  @override
  String get plan_12_detail =>
      'Ideal pentru începători. Ține post 12 ore, inclusiv timpul de somn.';

  @override
  String get plan_16_desc => 'Cel mai popular plan';

  @override
  String get plan_16_detail =>
      'Cel mai obișnuit plan de post intermitent: 16 ore de post și o fereastră de alimentație de 8 ore, de obicei de la prânz până la cină.';

  @override
  String get plan_18_desc => 'Nivel intermediar';

  @override
  String get plan_18_detail =>
      '18 ore de post și o fereastră de alimentație de 6 ore. Arderea grăsimilor durează mai mult.';

  @override
  String get plan_20_desc => 'Nivel avansat';

  @override
  String get plan_20_detail =>
      '20 de ore de post și o fereastră de alimentație de 4 ore. Ideal pentru atingerea cetozei și autofagiei.';

  @override
  String get plan_omad_desc => 'O masă pe zi';

  @override
  String get plan_omad_detail =>
      'O masă pe zi: 23 de ore de post și o fereastră de alimentație de 1 oră. Nivel expert.';

  @override
  String get plan_52_desc => '2 zile pe săptămână';

  @override
  String get plan_52_detail =>
      'Mănâncă normal 5 zile și limitează-te la aproximativ 500 de calorii în 2 zile. O abordare alternativă.';

  @override
  String get plan_ese_desc => 'Post de 24 de ore';

  @override
  String get plan_ese_detail =>
      'Ține post 24 de ore de 1–2 ori pe săptămână. Pentru avansați.';

  @override
  String get plan_warrior_desc => 'Dieta războinicului';

  @override
  String get plan_warrior_detail =>
      'Mănâncă ușor în timpul zilei, iar masa principală într-o fereastră de patru ore seara.';

  @override
  String get award_first_title => 'Primul pas';

  @override
  String get award_first_desc => 'Finalizează primul post';

  @override
  String get award_rhythm3_title => 'Ritm de 3 zile';

  @override
  String get award_rhythm3_desc => 'Menține ritmul timp de trei zile';

  @override
  String get award_hours24_title => '24 de ore';

  @override
  String get award_hours24_desc => 'Ține post în total 24 de ore';

  @override
  String get award_week_title => 'Ritm de o săptămână';

  @override
  String get award_week_desc => 'Construiește o serie de șapte zile';

  @override
  String get award_fasts10_title => '10 posturi';

  @override
  String get award_fasts10_desc => 'Finalizează zece posturi';

  @override
  String get award_hours100_title => '100 de ore';

  @override
  String get award_hours100_desc => 'Atinge 100 de ore în total';

  @override
  String get award_rhythm30_title => 'Ritm de 30 de zile';

  @override
  String get award_rhythm30_desc => 'Construiește o serie de treizeci de zile';

  @override
  String get award_fasts50_title => '50 de posturi';

  @override
  String get award_fasts50_desc => 'Finalizează cincizeci de posturi';

  @override
  String get award_hours500_title => '500 de ore';

  @override
  String get award_hours500_desc => 'Atinge 500 de ore în total';

  @override
  String get award_fasts100_title => '100 de posturi';

  @override
  String get award_fasts100_desc => 'Finalizează o sută de posturi';

  @override
  String get award_rhythm90_title => 'Ritm de 90 de zile';

  @override
  String get award_rhythm90_desc => 'Construiește o serie de nouăzeci de zile';

  @override
  String get award_year_title => 'Călătorie de un an';

  @override
  String get award_year_desc => 'Atinge un ritm de 365 de zile';

  @override
  String get awards_loadError => 'Progresul nu a putut fi încărcat';

  @override
  String get awards_journeyComplete => 'Călătorie finalizată';

  @override
  String get awards_nextGoal => 'Următorul obiectiv';

  @override
  String get awards_allYours => 'Toate realizările sunt ale tale';

  @override
  String get awards_dayStreak => 'zile consecutive';

  @override
  String get awards_fasts => 'posturi';

  @override
  String get awards_total => 'total';

  @override
  String get awards_stageStart => 'Început';

  @override
  String get awards_stageRhythm => 'Ritm';

  @override
  String get awards_stageEndurance => 'Rezistență';

  @override
  String get awards_stageMastery => 'Măiestrie';

  @override
  String get awards_completed => 'Finalizat';

  @override
  String awards_fastsRemaining(int count) {
    return 'Mai sunt $count posturi';
  }

  @override
  String awards_daysRemaining(int count) {
    return 'Mai sunt $count zile';
  }

  @override
  String awards_hoursRemaining(int count) {
    return 'Mai sunt $count ore';
  }

  @override
  String get common_retry => 'Încearcă din nou';

  @override
  String get game_title => 'Centrul progresului';

  @override
  String get game_quests => 'Misiunile de azi';

  @override
  String get game_questsDesc => 'Pași mici, ritm sustenabil.';

  @override
  String get game_season => 'Sezon cu 30 de pași';

  @override
  String get game_seasonDesc =>
      'O insignă de colecție la fiecare al cincilea pas.';

  @override
  String get game_badges => 'Colecție de insigne';

  @override
  String game_shields(int count) {
    return '$count scuturi de ritm';
  }

  @override
  String get game_shieldsDesc =>
      'Primești unul la fiecare șapte finalizări. O zi ratată nu îți șterge niciodată progresul.';

  @override
  String get game_league => 'Ligă săptămânală privată';

  @override
  String game_leagueDesc(int percent) {
    return 'Scorul ritmului tău se află în percentila $percent a unui model local privat. Greutatea și postul extrem nu sunt niciodată clasificate.';
  }

  @override
  String game_levelSemantics(int level, int xp) {
    return 'Nivel $level, $xp puncte de experiență';
  }

  @override
  String get game_explorer => 'Explorator de ritm';

  @override
  String get game_streak => 'Serie';

  @override
  String get game_targets => 'Obiective';

  @override
  String get game_best => 'Cel mai bun';

  @override
  String get quest_rhythm => 'Construiește ritmul de azi';

  @override
  String get quest_hydrate => 'Atinge jumătate din obiectivul de apă';

  @override
  String get quest_steady => 'Protejează-ți seria';

  @override
  String get badge_first_title => 'Primul pas';

  @override
  String get badge_first_desc => 'Înregistrează primul post';

  @override
  String get badge_rhythm7_title => 'Păstrătorul ritmului';

  @override
  String get badge_rhythm7_desc => 'Atinge o serie de 7 zile';

  @override
  String get badge_rhythm3_title => 'Ritm de trei zile';

  @override
  String get badge_rhythm3_desc => 'Atinge o serie de 3 zile';

  @override
  String get badge_target1_title => 'Primul obiectiv';

  @override
  String get badge_target1_desc => 'Finalizează primul post-țintă';

  @override
  String get badge_target3_title => 'Trei pași';

  @override
  String get badge_target3_desc => 'Finalizează 3 obiective';

  @override
  String get badge_water_title => 'Echilibrat';

  @override
  String get badge_water_desc => 'Atinge obiectivul zilnic de apă';

  @override
  String get badge_support_title => 'Conștient de sine';

  @override
  String get badge_support_desc => 'Folosește modul de sprijin';

  @override
  String get badge_hours10_title => '10 ore';

  @override
  String get badge_hours10_desc => 'Înregistrează în total 10 ore';

  @override
  String get badge_target10_title => 'Zece reușite';

  @override
  String get badge_target10_desc => 'Finalizează 10 obiective';

  @override
  String get badge_target20_title => 'Douăzeci de obiective';

  @override
  String get badge_target20_desc => 'Finalizează 20 de obiective';

  @override
  String get badge_fast16_title => '16 ore';

  @override
  String get badge_fast16_desc => 'Atinge 16 ore într-un singur post';

  @override
  String get badge_hours50_title => '50 de ore';

  @override
  String get badge_hours50_desc => 'Înregistrează în total 50 de ore';

  @override
  String get badge_hours100_title => 'O sută de ore';

  @override
  String get badge_hours100_desc => 'Înregistrează în total 100 de ore';

  @override
  String get badge_target30_title => 'Treizeci de obiective';

  @override
  String get badge_target30_desc => 'Finalizează 30 de obiective';

  @override
  String get badge_rhythm30_title => 'Ritm de 30 de zile';

  @override
  String get badge_rhythm30_desc => 'Atinge o serie de 30 de zile';

  @override
  String get paywall_restoreSuccess => 'Achizițiile au fost restaurate!';

  @override
  String fasting_progressSemantics(int percent) {
    return 'Progresul postului: $percent la sută';
  }

  @override
  String phase_hourMarker(int hour) {
    return '$hour h';
  }

  @override
  String get paywall_lifetime => 'Pe viață';

  @override
  String get paywall_once => 'o singură dată';

  @override
  String get paywall_processing => 'Se procesează…';

  @override
  String get paywall_continue => 'Continuă';

  @override
  String get paywall_productsUnavailable =>
      'Achizițiile nu sunt disponibile momentan. Încearcă din nou mai târziu.';

  @override
  String get paywall_purchaseFailed => 'Achiziția nu a putut fi finalizată.';

  @override
  String get paywall_nothingToRestore =>
      'Nu a fost găsită nicio achiziție anterioară.';

  @override
  String get paywall_restoreFailed => 'Achizițiile nu au putut fi restaurate.';

  @override
  String get paywall_terms => 'Condiții de utilizare';

  @override
  String get permission_notificationDesc =>
      'Mementouri de post, actualizări de fază și notificări de finalizare';

  @override
  String get profile_privacyChoices => 'Opțiuni de confidențialitate';

  @override
  String get paywall_autoRenewInfo =>
      'Abonamentele se reînnoiesc automat dacă nu sunt anulate cu cel puțin 24 de ore înainte de sfârșitul perioadei. Gestionează-le sau anulează-le oricând în setările App Store.';

  @override
  String paywall_perMonth(String price) {
    return '$price / lună';
  }

  @override
  String paywall_savePercent(int percent) {
    return 'Economisești $percent%';
  }

  @override
  String paywall_freeTrialDays(int days) {
    return 'Perioadă de probă gratuită de $days zile';
  }

  @override
  String get paywall_startFreeTrial => 'Începe perioada de probă gratuită';

  @override
  String get paywall_retry => 'Încearcă din nou';

  @override
  String get paywall_alreadyOwned =>
      'Deții deja acest abonament. Atinge Restaurează achizițiile.';

  @override
  String get paywall_storeUnavailable =>
      'Magazinul nu poate fi accesat momentan. Verifică conexiunea și încearcă din nou.';

  @override
  String get paywall_secureNote =>
      'Anulează oricând. Plata este debitată din contul magazinului.';

  @override
  String get paywall_autoRenewInfoPlay =>
      'Abonamentele se reînnoiesc automat dacă nu sunt anulate cu cel puțin 24 de ore înainte de sfârșitul perioadei. Gestionează-le sau anulează-le în Google Play > Abonamente.';

  @override
  String get paywall_allPlansDesc =>
      'Curbe 30/90z, scanner AI proteine și rezumat medic';

  @override
  String get paywall_noAdsDesc =>
      'Reclamele banner și pe ecran complet sunt dezactivate complet';

  @override
  String get foodScan_title => 'Scanare alimentară cu IA';

  @override
  String get foodScan_scanCta => 'Scanează masa';

  @override
  String get foodScan_scanCtaDesc =>
      'Fotografiază farfuria și află caloriile și macronutrienții';

  @override
  String get foodScan_introTitle => 'Fotografiază farfuria';

  @override
  String get foodScan_introDesc =>
      'IA citește fotografia și estimează caloriile, proteinele, carbohidrații și grăsimile.';

  @override
  String get foodScan_tipLight =>
      'Lumina bună și uniformă oferă o estimare mai precisă';

  @override
  String get foodScan_tipFrame => 'Încadrează toată farfuria';

  @override
  String get foodScan_tipScale =>
      'Include tacâmuri sau o mână pentru a putea estima porția';

  @override
  String get foodScan_takePhoto => 'Fotografiază';

  @override
  String get foodScan_chooseFromGallery => 'Alege din galerie';

  @override
  String foodScan_scansLeft(int count) {
    return 'Mai ai $count scanări azi';
  }

  @override
  String get foodScan_quotaReached =>
      'Ai folosit scanările de azi. Încearcă din nou mâine.';

  @override
  String get foodScan_privacyNote =>
      'Fotografia este trimisă către Gemini API de la Google pentru analiză și nu este stocată pe serverele noastre.';

  @override
  String get foodScan_consentTitle =>
      'Trimiți fotografiile către Google Gemini?';

  @override
  String get foodScan_consentBody =>
      'Pentru a estima caloriile și macronutrienții, fiecare fotografie a mesei făcută sau aleasă este trimisă către serviciul AI Gemini de la Google. Google poate folosi fotografiile pentru a-și îmbunătăți produsele, iar evaluatori umani le pot vedea, așa că lasă în afara cadrului persoane, documente și alte date personale. Nu stocăm fotografiile pe serverele noastre.';

  @override
  String get foodScan_consentAgree => 'Accept și continui';

  @override
  String get foodScan_analyzing => 'Îți analizăm masa…';

  @override
  String get foodScan_analyzingHint => 'De obicei durează câteva secunde';

  @override
  String get foodScan_detectedItems => 'Alimente detectate';

  @override
  String get foodScan_disclaimer =>
      'Estimările IA sunt aproximative. Atinge un aliment pentru a-l corecta.';

  @override
  String get foodScan_lowConfidence =>
      'Modelul nu este sigur de această fotografie. Verifică valorile înainte de salvare.';

  @override
  String get foodScan_save => 'Adaugă la mese';

  @override
  String get foodScan_retake => 'Fotografie nouă';

  @override
  String get foodScan_retry => 'Încearcă din nou';

  @override
  String get foodScan_editItem => 'Editează alimentul';

  @override
  String get foodScan_portion => 'Porție';

  @override
  String get foodScan_saveEdit => 'Salvează';

  @override
  String get foodScan_premiumTitle => 'O funcție Premium';

  @override
  String get foodScan_premiumDesc =>
      'Analiza caloriilor din fotografie este inclusă în Premium.';

  @override
  String get foodScan_upgrade => 'Vezi Premium';

  @override
  String get foodScan_errorNetwork =>
      'Nu există conexiune. Verifică internetul și încearcă din nou.';

  @override
  String get foodScan_errorRateLimited =>
      'Sunt prea multe scanări acum. Încearcă din nou peste câteva minute.';

  @override
  String get foodScan_errorUnavailable =>
      'Analiza fotografiei nu este disponibilă momentan.';

  @override
  String get foodScan_errorServer =>
      'Serviciul de analiză întâmpină probleme. Încearcă din nou în curând.';

  @override
  String get foodScan_errorNoFood =>
      'Nu s-a găsit mâncare în această fotografie. Încearcă o imagine mai clară a farfuriei.';

  @override
  String get foodScan_errorUnreadable =>
      'Această fotografie nu a putut fi analizată. Încearcă alta.';

  @override
  String get paywall_aiFoodScan => 'Scanare alimentară cu IA';

  @override
  String get paywall_aiFoodScanDesc =>
      'Fotografiază o masă și înregistrează caloriile și macronutrienții în câteva secunde';

  @override
  String get glp_continue => 'Continuă';

  @override
  String get glp_weekdayMon => 'Lun';

  @override
  String get glp_weekdayTue => 'Mar';

  @override
  String get glp_weekdayWed => 'Mie';

  @override
  String get glp_weekdayThu => 'Joi';

  @override
  String get glp_weekdayFri => 'Vin';

  @override
  String get glp_weekdaySat => 'Sâm';

  @override
  String get glp_weekdaySun => 'Dum';

  @override
  String get glp_notifShotDueTitle => 'Memento ziua dozei';

  @override
  String glp_notifShotDueBody(String medication, String dose) {
    return 'Este timpul să înregistrezi doza de $medication ($dose mg).';
  }

  @override
  String get glp_notifShotSoonTitle => 'Următoarea doză se apropie';

  @override
  String glp_notifShotSoonBody(String medication) {
    return 'Următoarea doză de $medication este programată în 12 ore.';
  }

  @override
  String get glp_onboardingStart => 'Începe parcursul';

  @override
  String get glp_onboardingWelcomeTitle => 'Jurnalul tău privat GLP-1';

  @override
  String get glp_onboardingWelcomeSubtitle =>
      'Urmărește dozele săptămânale, nivelul estimat, simptomele și proteina zilnică, 100% pe dispozitiv.';

  @override
  String get glp_onboardingFeatLevelsTitle => 'Curba nivelului estimat';

  @override
  String get glp_onboardingFeatLevelsDesc =>
      'Vizualizează vârfurile și scăderile ciclului săptămânal.';

  @override
  String get glp_onboardingFeatProteinTitle => 'Scanner AI Proteine și Fibre';

  @override
  String get glp_onboardingFeatProteinDesc =>
      'Fotografiază mesele pentru protejarea masei musculare.';

  @override
  String get glp_onboardingFeatPrivacyTitle => '100% local și privat';

  @override
  String get glp_onboardingFeatPrivacyDesc =>
      'Fără cont. Jurnalul tău rămâne pe telefon.';

  @override
  String get glp_onboardingMedTitle => 'Ce GLP-1 urmărești?';

  @override
  String get glp_onboardingMedSubtitle =>
      'Folosit doar pentru programul personal și estimarea timpului de înjumătățire.';

  @override
  String get glp_currentDoseLabel => 'Doza curentă';

  @override
  String get glp_onboardingScheduleTitle => 'Programul tău de doze';

  @override
  String get glp_onboardingScheduleSubtitle =>
      'Alege ziua obișnuită și ora mementoului.';

  @override
  String get glp_shotDayLabel => 'Ziua preferată';

  @override
  String get glp_reminderTimeLabel => 'Ora mementoului';

  @override
  String get glp_penDosesPerPenLabel => 'Doze per stilou / flacon';

  @override
  String get glp_onboardingTargetsTitle => 'Corp și obiective zilnice';

  @override
  String get glp_onboardingTargetsSubtitle =>
      'Calculăm obiective inițiale de proteine, fibre și apă, editabile oricând.';

  @override
  String get glp_dailyTargetsTitle => 'Obiective zilnice GLP-1';

  @override
  String get glp_fiberLabel => 'Fibre';

  @override
  String get glp_fiberShort => 'Fib';

  @override
  String get glp_onboardingReadyTitle => 'Planul tău personal este gata';

  @override
  String get glp_medicationLabel => 'Medicație';

  @override
  String get glp_perDay => 'zi';

  @override
  String get glp_medicalDisclaimerTitle => 'Notificare jurnal wellness';

  @override
  String get glp_medicalDisclaimerBody =>
      'Această aplicație este un jurnal personal în scop informativ. Nu oferă sfaturi medicale, diagnostic, tratament sau recomandări de dozaj. Curbele sunt modele farmacocinetice generale. Urmează întotdeauna medicul.';

  @override
  String get glp_medicalDisclaimerAccept =>
      'Înțeleg că este un jurnal personal și nu un sfat medical.';

  @override
  String get glp_trademarkNotice =>
      'Aplicație independentă, neafiliată cu Novo Nordisk, Eli Lilly sau companii farmaceutice.';

  @override
  String get glp_shortDisclaimer =>
      'Doar jurnal personal wellness, nu este sfat medical.';

  @override
  String get glp_paywallFeatCurveTitle =>
      'Grafice nivel & greutate multi-săptămână';

  @override
  String get glp_paywallFeatCurveDesc =>
      'Curbe de 30 și 90 de zile plus greutate colorată pe doze.';

  @override
  String get glp_paywallFeatInsightsTitle => 'Analize ciclu & rezumat medic';

  @override
  String get glp_paywallFeatInsightsDesc =>
      'Simptome și food noise pe zile + rezumat de 1 pagină.';

  @override
  String get glp_siteAbdomenLeft => 'Abdomen stânga';

  @override
  String get glp_siteAbdomenRight => 'Abdomen dreapta';

  @override
  String get glp_siteThighLeft => 'Coapsă stânga';

  @override
  String get glp_siteThighRight => 'Coapsă dreapta';

  @override
  String get glp_siteArmLeft => 'Braț stânga';

  @override
  String get glp_siteArmRight => 'Braț dreapta';

  @override
  String get glp_siteOral => 'Comprimat';

  @override
  String get glp_phaseNoShots => 'Gata';

  @override
  String get glp_phaseAbsorption => 'Absorbție';

  @override
  String get glp_phasePeak => 'Fază de vârf';

  @override
  String get glp_phaseSteady => 'Eliberare stabilă';

  @override
  String get glp_phaseTrough => 'În scădere';

  @override
  String get glp_phaseShotDue => 'Ziua dozei';

  @override
  String get glp_editShotTitle => 'Editează doza';

  @override
  String get glp_logShotTitle => 'Înregistrează doza';

  @override
  String get glp_doseMgLabel => 'Doză (mg)';

  @override
  String get glp_customDoseHint => 'Doză personalizată / divizată';

  @override
  String get glp_injectionSiteLabel => 'Locul injecției';

  @override
  String get glp_recommended => 'Recomandat';

  @override
  String get glp_dateTimeLabel => 'Data și ora';

  @override
  String get glp_decrementPenLabel => 'Scade 1 doză din stocul stiloului';

  @override
  String get glp_notesOptionalLabel => 'Note (opțional)';

  @override
  String get glp_symptomCheckInTitle => 'Check-in zilnic';

  @override
  String get glp_foodNoiseLabel => 'Gânduri despre mâncare';

  @override
  String get glp_foodNoiseHint => '0 = minte liniștită · 5 = pofte constante';

  @override
  String get glp_appetiteLabel => 'Apetit';

  @override
  String get glp_appetiteHint => '0 = deloc · 5 = foarte flămând';

  @override
  String get glp_sideEffectsTitle => 'Efecte secundare';

  @override
  String get glp_symptomNausea => 'Greață';

  @override
  String get glp_symptomFatigue => 'Oboseală';

  @override
  String get glp_symptomConstipation => 'Constipație';

  @override
  String get glp_symptomReflux => 'Reflux';

  @override
  String get glp_symptomHeadache => 'Durere cap';

  @override
  String get glp_sevNone => 'Deloc';

  @override
  String get glp_sevMild => 'Ușor';

  @override
  String get glp_sevModerate => 'Mod';

  @override
  String get glp_sevSevere => 'Sever';

  @override
  String get glp_redFlagTitle => 'Vorbește cu medicul tău';

  @override
  String get glp_redFlagBody =>
      'Ai marcat un efect secundar ca sever. Discută despre el cu medicul sau farmacistul. Solicită de urgență ajutor medical dacă ai durere abdominală puternică ce nu trece (se poate extinde spre spate), vărsături care te împiedică să reții lichidele, umflarea feței sau a gâtului ori dificultăți de respirație.';

  @override
  String get glp_logFirstShot => 'Înregistrează 1-a doză';

  @override
  String get glp_shotDueNow => 'Ziua dozei!';

  @override
  String glp_daysHoursShort(int days, int hours) {
    return '${days}z ${hours}h';
  }

  @override
  String glp_hoursShort(int hours) {
    return '${hours}h';
  }

  @override
  String get glp_proBadge => 'Pro';

  @override
  String glp_penDosesLeft(int count) {
    return '$count doze rămase';
  }

  @override
  String get glp_nextShotLabel => 'Următoarea doză programată';

  @override
  String get glp_estLevelShort => 'Nivel est.';

  @override
  String get glp_nextSiteShort => 'Următorul loc';

  @override
  String get glp_logShotBtn => 'Adaugă';

  @override
  String get glp_checkInBtn => 'Check-in';

  @override
  String get glp_estLevelCurveTitle => 'Nivel activ estimat';

  @override
  String get glp_estLevelFootnote =>
      'Estimare educativă a timpului de înjumătățire, nu test clinic.';

  @override
  String get glp_dailyEssentialsTitle => 'Esențiale GLP-1 zilnice';

  @override
  String get glp_scanProteinBtn => 'Scanează farfuria AI';

  @override
  String get glp_todayFeelTitle => 'Food Noise și simptome azi';

  @override
  String get glp_todayFeelEmpty => 'Atinge pentru a nota cum te simți azi';

  @override
  String glp_todayFeelSummary(int foodNoise, int appetite) {
    return 'Food Noise: $foodNoise/5 · Apetit: $appetite/5';
  }

  @override
  String get glp_shotsTabLabel => 'Doze';

  @override
  String get glp_shotsTabTitle => 'Doze și Jurnal';

  @override
  String get glp_siteRotationTitle => 'Rotația locurilor de injecție';

  @override
  String get glp_neverUsed => 'Nefolosit încă';

  @override
  String get glp_penSupplyTitle => 'Stoc stilou';

  @override
  String get glp_penLowWarning => 'Stoc redus, planifică reînnoirea.';

  @override
  String get glp_newPenBtn => 'Stilou nou';

  @override
  String get glp_shotHistoryTitle => 'Istoric doze';

  @override
  String get glp_noShotsYet => 'Nicio doză înregistrată încă. Atinge Adaugă.';

  @override
  String get glp_editAction => 'Editează';

  @override
  String get glp_symptomLogTitle => 'Istoric check-in';

  @override
  String get glp_progressTabTitle => 'Progres și Analiză';

  @override
  String get glp_logWeightTitle => 'Înregistrează greutatea';

  @override
  String get glp_logWeightBtn => 'Greutate';

  @override
  String get glp_range7d => '7Z';

  @override
  String get glp_range30d => '30Z';

  @override
  String get glp_range90d => '90Z';

  @override
  String get glp_weightStart => 'Start';

  @override
  String get glp_weightCurrent => 'Actual';

  @override
  String get glp_weightChangeLabel => 'Diferență';

  @override
  String get glp_weightChartEmpty =>
      'Înregistrează cel puțin 2 cântăriri pentru grafic.';

  @override
  String get glp_cycleInsightsTitle => 'Tiparul ciclului';

  @override
  String get glp_cycleInsightsSubtitle =>
      'Intensitatea medie a gândurilor despre mâncare și a simptomelor în fiecare zi după doză.';

  @override
  String glp_cycleDayN(int day) {
    return 'Ziua $day';
  }

  @override
  String get glp_doctorSummaryTitle => 'Rezumat medic (1 pagină)';

  @override
  String get glp_doctorSummarySubtitle =>
      'Copiază rezumatul pe 30 de zile: doze, greutate, proteine și simptome.';

  @override
  String get glp_copyReportBtn => 'Copiază rezumatul';

  @override
  String get glp_copiedToClipboard => 'Copiat în clipboard';

  @override
  String get glp_planSettingsTitle => 'Medicație și program';

  @override
  String get glp_proCardSubtitle =>
      'Deblochează curbe 30/90z, scanner AI și raport medic';

  @override
  String get glp_privacyLocalTitle => 'Confidențialitate 100% locală';

  @override
  String get glp_privacyLocalDesc =>
      'Fără cont sau cloud. Exportă backup oricând.';

  @override
  String get glp_exportBackupBtn => 'Copiază backup JSON local';

  @override
  String get glp_backupCopied => 'Backup JSON copiat';

  @override
  String get glp_restoreBackupTitle => 'Restaurează backup JSON';

  @override
  String get glp_restoreBackupHint => 'Lipește aici backup-ul JSON exportat';

  @override
  String get glp_restoreBackupBtn => 'Restaurează';

  @override
  String glp_restoreSuccess(int count) {
    return '$count înregistrări restaurate';
  }

  @override
  String get glp_restoreFailed => 'Nu s-a putut citi backup-ul JSON';

  @override
  String get glp_showCompanionLabel => 'Afișează companionul wellness';

  @override
  String get glp_companionHappy =>
      'Ritm bun azi! Continuă cu apa și obiectivul de proteine.';

  @override
  String get glp_companionCelebrate =>
      'Super treabă! Obiectivele de apă și proteine sunt în grafic.';

  @override
  String get glp_companionThirsty =>
      'Timpul pentru un pahar de apă, hidratarea reduce efectele GLP-1.';

  @override
  String get glp_companionHungry =>
      'Hrănește-ți mușchii! Adaugă o masă bogată în proteine sau fibre.';

  @override
  String get glp_companionResting =>
      'Ia-o ușor azi. Bea un ceai cald, odihnește-te și menajează stomacul.';

  @override
  String get glp_companionShotDay =>
      'Ziua dozei! Poți reuși, înregistrează doza când ești gata.';

  @override
  String get glp_shotDayChecklistTitle => 'Lista zilei de doză';

  @override
  String get glp_checklistHydrate =>
      'Hidratează-te cu 500 ml apă + electroliți';

  @override
  String get glp_checklistProtein => 'Ia o masă ușoară bogată în proteine';

  @override
  String get glp_checklistSite => 'Pregătește și rotește locul injecției';

  @override
  String paywall_trialThen(int days, String price, String plan) {
    return '$days zile de probă gratuită, apoi $price ($plan)';
  }

  @override
  String get profile_deleteData => 'Șterge toate datele mele';

  @override
  String get profile_deleteDataAction => 'Șterge tot';

  @override
  String get glp_deleteDataConfirm =>
      'Aceasta șterge definitiv injecțiile, simptomele, greutatea, mesele, apa și setările de pe acest dispozitiv. Acțiunea nu poate fi anulată. Abonamentele se gestionează din contul magazinului.';
}

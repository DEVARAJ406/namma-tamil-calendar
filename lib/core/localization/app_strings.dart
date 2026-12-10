class AppStrings {
  final bool isTamil;
  const AppStrings(this.isTamil);

  String t(String ta, String en) => isTamil ? ta : en;

  String get appTitle => t('நம்ம தமிழ் காலண்டர்', 'Namma Tamil Calendar');
  String get tabHome => t('முகப்பு', 'Home');
  String get tabCalendar => t('நாட்காட்டி', 'Calendar');
  String get tabPanchangam => t('பஞ்சாங்கம்', 'Panchangam');
  String get tabFestivals => t('விழாக்கள்', 'Festivals');
  String get tabSettings => t('அமைப்புகள்', 'Settings');

  String get welcomeBannerSub =>
      t('உங்கள் தினசரி தமிழ் நாட்காட்டி & பஞ்சாங்கம்', 'Your daily Tamil calendar & Panchangam');
  String get quickAccess => t('விரைவு அணுகல்', 'Quick Access');
  String get monthlyCalendar => t('மாத நாட்காட்டி', 'Monthly Calendar');
  String get dailyPanchangam => t('தினசரி பஞ்சாங்கம்', 'Daily Panchangam');
  String get festivalsHolidays => t('விழாக்கள் & விடுமுறை', 'Festivals & Holidays');
  String get reminders => t('நினைவூட்டல்கள்', 'Reminders');
  String get moonDays => t('விரத தினங்கள்', 'Special Days');
  String get rasiPalan => t('ராசி பலன்', 'Rasi Palan');
  String get muhurtham => t('சுப முகூர்த்தம்', 'Muhurtham');
  String get search => t('தேடல்', 'Search');

  String get todaySummary => t('இன்றைய பஞ்சாங்க சுருக்கம்', "Today's Panchangam Summary");
  String get upcomingFestivals => t('வரவிருக்கும் விழாக்கள்', 'Upcoming Festivals');
  String get daysLeft => t('நாட்கள் உள்ளன', 'days left');
  String get todayLabel => t('இன்று', 'Today');
  String get tomorrowLabel => t('நாளை', 'Tomorrow');

  String get govtHoliday => t('அரசு விடுமுறை', 'Govt Holiday');
  String get provisionalNotice => t('சந்திர தரிசனத்திற்கு உட்பட்டது', 'Provisional (Moon Sighting)');
  String get viewDetails => t('முழு விவரம்', 'View Details');

  String get sunrise => t('சூரிய உதயம்', 'Sunrise');
  String get sunset => t('சூரிய அஸ்தமனம்', 'Sunset');
  String get tithi => t('திதி', 'Tithi');
  String get nakshatram => t('நட்சத்திரம்', 'Nakshatram');
  String get yogam => t('யோகம்', 'Yogam');
  String get karanam => t('கரணம்', 'Karanam');
  String get rahuKalam => t('இராகு காலம்', 'Rahu Kalam');
  String get yamagandam => t('எமகண்டம்', 'Yamagandam');
  String get kuligai => t('குளிகை', 'Kuligai');
  String get nallaNeram => t('நல்ல நேரம்', 'Nalla Neram');
  String get gowriNallaNeram => t('கௌரி நல்ல நேரம்', 'Gowri Nalla Neram');
  String get chandrashtamam => t('சந்திராஷ்டமம்', 'Chandrashtamam');
  String get soolam => t('சூலம்', 'Soolam');
  String get pariharam => t('பரிகாரம்', 'Pariharam');
  String get morning => t('காலை', 'Morning');
  String get evening => t('மாலை', 'Evening');

  String get addReminder => t('நினைவூட்டல் சேர்', 'Add Reminder');
  String get noReminders => t('நினைவூட்டல்கள் எதுவும் இல்லை', 'No reminders scheduled yet');
  String get save => t('சேமி', 'Save');
  String get cancel => t('ரத்து', 'Cancel');
  String get delete => t('நீக்கு', 'Delete');

  String get language => t('மொழி', 'Language');
  String get theme => t('தோற்றம் (தீம்)', 'Theme');
  String get cityLocation => t('இடம் / நகரம்', 'City / Location');
  String get fontSize => t('எழுத்து அளவு', 'Font Size');
  String get notifications => t('அறிவிப்புகள்', 'Notifications');
  String get privacyPolicy => t('தனியுரிமைக் கொள்கை', 'Privacy Policy');
  String get shareApp => t('பகிர் / PDF ஏற்றுமதி', 'Share / Export PDF');
}

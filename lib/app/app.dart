import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/constants/app_constants.dart';
import '../core/localization/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../features/calendar/monthly_calendar_screen.dart';
import '../features/festivals/festivals_screen.dart';
import '../features/home/home_screen.dart';
import '../features/panchangam/panchangam_screen.dart';
import '../features/reminders/reminders_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../services/ad_service.dart';
import 'app_state.dart';

class NammaTamilCalendarApp extends StatefulWidget {
  final AppState? initialState;
  const NammaTamilCalendarApp({super.key, this.initialState});

  @override
  State<NammaTamilCalendarApp> createState() => _NammaTamilCalendarAppState();
}

class _NammaTamilCalendarAppState extends State<NammaTamilCalendarApp>
    with WidgetsBindingObserver {
  late final AppState _appState;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appState = widget.initialState ?? AppState();
    if (widget.initialState == null) {
      _appState.initialize();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.initialState == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AdService.instance.showAppOpenIfReady();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        final s = AppStrings(_appState.isTamil);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: AppConstants.appNameEn,
          locale: Locale(_appState.isTamil ? 'ta' : 'en'),
          theme: AppTheme.lightTheme(_appState.fontScale),
          darkTheme: AppTheme.darkTheme(_appState.fontScale),
          themeMode: _appState.themeMode,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ta'),
            Locale('en'),
          ],
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(_appState.fontScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Builder(
            builder: (navContext) => Scaffold(
              appBar: AppBar(
                titleSpacing: 12,
                title: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        width: 30,
                        height: 30,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.calendar_month, size: 24),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.appTitle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 17),
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: s.search,
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      Navigator.push(
                        navContext,
                        MaterialPageRoute(
                          builder: (_) => SearchScreen(
                            appState: _appState,
                            onOpenPanchangam: () =>
                                setState(() => _selectedIndex = 2),
                          ),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: s.reminders,
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      Navigator.push(
                        navContext,
                        MaterialPageRoute(
                          builder: (_) => RemindersScreen(appState: _appState),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: _appState.isTamil ? 'தீம் மாற்று' : 'Switch Theme',
                    icon: Icon(
                      _appState.themeMode == ThemeMode.dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                    onPressed: _appState.toggleLightDarkTheme,
                  ),
                  TextButton(
                    onPressed: _appState.toggleLanguage,
                    child: Text(
                      _appState.isTamil ? 'ENG' : 'தமிழ்',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              body: SafeArea(
                child: _buildActiveScreen(),
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (idx) {
                  setState(() => _selectedIndex = idx);
                  // Safe non-intrusive interstitial check only when switching to Festivals
                  if (idx == 3) {
                    AdService.instance.showInterstitialIfReady();
                  }
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: s.tabHome,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.calendar_month_outlined),
                    selectedIcon: const Icon(Icons.calendar_month),
                    label: s.tabCalendar,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.wb_sunny_outlined),
                    selectedIcon: const Icon(Icons.wb_sunny),
                    label: s.tabPanchangam,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.celebration_outlined),
                    selectedIcon: const Icon(Icons.celebration),
                    label: s.tabFestivals,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.settings_outlined),
                    selectedIcon: const Icon(Icons.settings),
                    label: s.tabSettings,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveScreen() {
    switch (_selectedIndex) {
      case 0:
        return HomeScreen(
          appState: _appState,
          onNavigateTab: (idx) => setState(() => _selectedIndex = idx),
        );
      case 1:
        return MonthlyCalendarScreen(
          appState: _appState,
          onOpenPanchangam: () => setState(() => _selectedIndex = 2),
        );
      case 2:
        return PanchangamScreen(appState: _appState);
      case 3:
        return FestivalsScreen(appState: _appState);
      case 4:
        return SettingsScreen(appState: _appState);
      default:
        return HomeScreen(
          appState: _appState,
          onNavigateTab: (idx) => setState(() => _selectedIndex = idx),
        );
    }
  }
}

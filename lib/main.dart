import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ads/domain/ads_repository.dart';
import '/core/config/app_routes.dart';
import '/core/config/dependencies_config.dart';
import '/core/config/firebase_config.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/core/theme/app_theme.dart';
import '/ui/garage/screens/garage_screen.dart';
import '/ui/home/screens/home_screen.dart';
import '/ui/info/screens/info_screen.dart';
import '/ui/ride/screens/ride_screen.dart';
import '/ui/settings/screens/settings_screen.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/shared/state/settings/settings_state.dart';
import '/ui/stats/screens/stats_screen.dart';
import '/ui/suggestions/screens/suggestions_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The game is played in landscape only, full screen.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await configureFirebase();
  await configureDependencies();
  runApp(const TrainSwitcherApp());
  // consent first (UMP), over the home screen; ads load only when it allows them
  getIt<AdsRepository>().initialize();
}

class TrainSwitcherApp extends StatelessWidget {
  const TrainSwitcherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider(create: (_) => getIt<SettingsCubit>())],
      child: BlocSelector<SettingsCubit, SettingsState, String?>(
        selector: (s) => s.languageCode,
        builder: (context, code) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          locale: code == null ? null : Locale(code),
          localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: firebaseNavigatorObservers,
          initialRoute: AppRoutes.home,
          routes: {
            AppRoutes.home: (_) => const HomeScreen(),
            AppRoutes.ride: (_) => const RideScreen(),
            AppRoutes.info: (_) => const InfoScreen(),
            AppRoutes.suggestions: (_) => const SuggestionsScreen(),
            AppRoutes.settings: (_) => const SettingsScreen(),
            AppRoutes.stats: (_) => const StatsScreen(),
            AppRoutes.garage: (_) => const GarageScreen(),
            // The endless mode is hidden for the first release; its code stays in the repo.
            // AppRoutes.endless: (_) => const EndlessScreen(),
          },
        ),
      ),
    );
  }
}

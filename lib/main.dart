import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/logic/log_ad_events.dart';
import '/app/analytics/domain/logic/log_app_opens.dart';
import '/app/reminder/domain/repositories/reminder_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/core/config/app_router.dart';
import '/core/config/dependencies_config.dart';
import '/core/config/firebase_config.dart';
import '/core/config/supported_language.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/core/theme/app_theme.dart';
import '/core/theme/app_typography.dart';
import '/ui/shared/state/settings_cubit.dart';
import '/ui/shared/state/settings_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The menus are portrait, the ride turns the phone to landscape (OrientationLock); full screen.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await configureFirebase();
  await configureDependencies();
  runApp(const TrainSwitcherApp());
  getIt<LogAdEvents>().start();
  getIt<LogAppOpens>().start();
  // consent first (UMP), over the home screen; ads load only when it allows them, and for a new player only after the
  // first game, so that the first ride does not start together with the ads SDK
  getIt<AdsRepository>()
    ..hold(on: !getIt<SettingsRepository>().tutorialDone)
    ..initialize();
  // opened from the daily reminder or not (Analytics app_open_source)
  getIt<ReminderRepository>().checkLaunch();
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
          locale: SupportedLanguage.fromCode(code)?.locale,
          localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: firebaseNavigatorObservers,
          // Text keeps its size whatever the phone's font size setting is: the layouts are drawn for it.
          builder: (context, child) {
            final ThemeData theme = Theme.of(context);
            final bool joined = Localizations.localeOf(context).languageCode == SupportedLanguage.ar.code;
            return MediaQuery.withNoTextScaling(
              child: joined
                  ? Theme(
                      data: theme.copyWith(textTheme: AppTypography.joined(theme.textTheme)),
                      child: child!,
                    )
                  : child!,
            );
          },
          initialRoute: AppRouter.first.name,
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
  }
}

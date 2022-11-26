import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:nika_iptv_player/src/screens/category_channels_list/category_channels_list.dart';

import 'home/home.dart';
import 'models/live_category.dart';
import 'services/settings/settings_controller.dart';
import 'screens/settings/settings.dart';

/// The Widget that configures your application.
class NikaIPTVPlayer extends StatelessWidget {
  const NikaIPTVPlayer({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    // Glue the SettingsController to the MaterialApp.
    //
    // The AnimatedBuilder Widget listens to the SettingsController for changes.
    // Whenever the user updates their settings, the MaterialApp is rebuilt.
    return AnimatedBuilder(
      animation: settingsController,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          restorationScopeId: 'app',
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''), // English, no country code
          ],
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context)!.appTitle,
          theme: ThemeData(),
          darkTheme: ThemeData.dark(),
          themeMode: settingsController.themeMode,
          onGenerateRoute: (RouteSettings routeSettings) {
            return MaterialPageRoute<void>(
              settings: routeSettings,
              builder: (BuildContext context) {
                switch (routeSettings.name) {
                  case SettingsScreen.routeName:
                    return SettingsScreen(controller: settingsController);
                  case CategoryChannelsListScreen.routeName:
                    return CategoryChannelsListScreen(
                        category: routeSettings.arguments as LiveCategory);
                  case HomeScreen.routeName:
                  default:
                    return const HomeScreen();
                }
              },
            );
          },
        );
      },
    );
  }
}

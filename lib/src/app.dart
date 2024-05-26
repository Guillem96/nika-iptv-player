import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/add_provider_form.dart';
import 'package:nika_iptv_player/src/screens/channel_player/channel_player.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/live_categories_list.dart';
import 'package:nika_iptv_player/src/screens/live_category_channels_list/live_category_channels_list.dart';

import 'screens/home/home.dart';
import 'services/settings/settings_controller.dart';
import 'screens/settings/settings.dart';

/// The Widget that configures your application.
class NikaIPTVPlayer extends StatelessWidget {
  const NikaIPTVPlayer({super.key, required this.settingsController});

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
        return Shortcuts(
          shortcuts: <LogicalKeySet, Intent>{
            LogicalKeySet(LogicalKeyboardKey.select): const ActivateIntent(),
          },
          child: MaterialApp(
            restorationScopeId: 'app',
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('es')],
            onGenerateTitle: (BuildContext context) =>
                AppLocalizations.of(context)!.appTitle,
            theme: ThemeData(),
            darkTheme: ThemeData.dark(),
            themeMode: settingsController.themeMode,
            routes: {
              SettingsScreen.routeName: (context) =>
                  SettingsScreen(controller: settingsController),
              AddProviderFormScreen.routeName: (context) =>
                  AddProviderFormScreen(
                      args: ModalRoute.of(context)!.settings.arguments
                          as AddProviderFormEditArguments?),
              LiveCategoriesListScreen.routeName: (context) =>
                  const LiveCategoriesListScreen(),
              LiveCategoryChannelsListScreen.routeName: (context) =>
                  LiveCategoryChannelsListScreen(
                      args: ModalRoute.of(context)!.settings.arguments
                          as LiveCategoryChannelsListArguments),
              ChannelPlayerScreen.routeName: (context) => ChannelPlayerScreen(
                  args: ModalRoute.of(context)!.settings.arguments
                      as ChannelPlayerArguments),
              HomeScreen.routeName: (context) => const HomeScreen(),
            },
          ),
        );
      },
    );
  }
}

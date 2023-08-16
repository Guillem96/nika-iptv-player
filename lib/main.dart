import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/services/ads.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';

import 'src/app.dart';
import 'src/services/settings/settings_controller.dart';
import 'src/services/settings/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AdHelper.isPlatformSupported()) {
    await MobileAds.instance.initialize();
  }

  // Set up the SettingsController, which will glue user settings to multiple
  // Flutter Widgets.
  final settingsController = SettingsController.instance(SettingsService());

  // Load the user's preferred theme while the splash screen is displayed.
  // This prevents a sudden theme change when the app is first displayed.
  await settingsController.loadSettings();

  // Run the app and pass in the SettingsController. The app listens to the
  // SettingsController for changes, then passes it further down to the
  // SettingsView.
  runApp(NikaIPTVPlayer(settingsController: settingsController));
}

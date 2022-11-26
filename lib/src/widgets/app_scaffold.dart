import 'package:flutter/material.dart';

import '../screens/settings/settings.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final String subTitle;
  final bool includeSettings;

  const AppScaffold(
      {super.key,
      required this.body,
      this.subTitle = '',
      this.includeSettings = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_buildTitle(subTitle)),
        actions: [
          if (includeSettings)
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.restorablePushNamed(
                    context, SettingsScreen.routeName);
              },
            ),
        ],
      ),
      body: body,
    );
  }

  String _buildTitle(String subTitle) {
    if (subTitle != '') {
      return 'Nika IPTV Player - $subTitle';
    }
    return 'Nika IPTV Player';
  }
}

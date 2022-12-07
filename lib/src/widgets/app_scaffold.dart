import 'package:flutter/material.dart';

import '../screens/settings/settings.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final String subTitle;
  final bool includeSettings;
  final Widget? floatingActionButton;
  final List<Widget>? extraActions;
  final bool hide;
  const AppScaffold(
      {super.key,
      required this.body,
      this.subTitle = '',
      this.floatingActionButton,
      this.includeSettings = true,
      this.extraActions,
      this.hide = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: hide
          ? null
          : AppBar(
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
                ...extraActions ?? [],
              ],
            ),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }

  String _buildTitle(String subTitle) {
    if (subTitle != '') {
      return 'Nika IPTV Player - $subTitle';
    }
    return 'Nika IPTV Player';
  }
}

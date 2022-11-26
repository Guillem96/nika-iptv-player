import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/home/widgets/live_categories_list.dart';

import '../widgets/app_scaffold.dart';

/// Displays a list of SampleItems.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
  });

  static const routeName = '/';

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(body: LiveCategoriesListScreen());
  }
}

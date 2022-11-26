import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';

import '../../screens/category_channels_list/category_channels_list.dart';

class LiveCategoriesListScreen extends StatefulWidget {
  const LiveCategoriesListScreen({super.key});

  @override
  LiveCategoriesState createState() => LiveCategoriesState();
}

class LiveCategoriesState extends State<LiveCategoriesListScreen> {
  final playerApi = PlayerApiService(
      baseUrl: 'http://line.4k-gold.net',
      username: '<username>',
      password: '<password>');

  List<LiveCategory> categories = [];

  @override
  void initState() {
    getCategories();
    super.initState();
  }

  Future<void> getCategories() async {
    categories = await playerApi.allCategories();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      restorationId: 'categoriesListView',
      itemCount: categories.length,
      scrollDirection: Axis.vertical,
      itemBuilder: (BuildContext context, int index) {
        final item = categories[index];

        return ListTile(
            title: Text('Category ${item.name}'),
            leading: const CircleAvatar(
              // Display the Flutter Logo image asset.
              foregroundImage: AssetImage('assets/images/flutter_logo.png'),
            ),
            onTap: () {
              Navigator.pushNamed(context, CategoryChannelsListScreen.routeName,
                  arguments: item);
            });
      },
    );
  }
}

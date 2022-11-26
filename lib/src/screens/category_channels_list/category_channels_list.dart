import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';
import 'package:nika_iptv_player/src/widgets/app_scaffold.dart';

class CategoryChannelsListScreen extends StatefulWidget {
  final LiveCategory category;
  static const String routeName = '/channel-list';

  const CategoryChannelsListScreen({super.key, required this.category});

  @override
  CategoryChannelsListState createState() => CategoryChannelsListState();
}

class CategoryChannelsListState extends State<CategoryChannelsListScreen> {
  final playerApi = PlayerApiService(
      baseUrl: 'http://line.4k-gold.net',
      username: '<username>',
      password: '<password>');

  List<Channel> channels = [];

  @override
  void initState() {
    getChannels();
    super.initState();
  }

  Future<void> getChannels() async {
    channels = await playerApi.findChannelsByCategory(widget.category);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      subTitle: '${widget.category.name} Channels',
      body: ListView.builder(
        restorationId: 'channelsListView',
        itemCount: channels.length,
        scrollDirection: Axis.vertical,
        itemBuilder: (BuildContext context, int index) {
          final item = channels[index];

          return ListTile(
              title: Text(item.name),
              leading: const CircleAvatar(
                // Display the Flutter Logo image asset.
                foregroundImage: AssetImage('assets/images/flutter_logo.png'),
              ),
              onTap: () {});
        },
      ),
    );
  }
}

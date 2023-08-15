import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/widgets/channel_card.dart';

import '../../models/channel.dart';
import '../../widgets/app_scaffold.dart';
import '../channel_player/channel_player.dart';

class LiveCategoryChannelsListArguments {
  final String categoryName;
  final List<Channel> channels;
  final Color accentColor;

  LiveCategoryChannelsListArguments(
      {required this.categoryName,
      required this.channels,
      required this.accentColor});
}

class LiveCategoryChannelsListScreen extends StatelessWidget {
  static const routeName = '/live-category-channels';
  final LiveCategoryChannelsListArguments args;

  const LiveCategoryChannelsListScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      subTitle: args.categoryName,
      body: GridView.count(
          primary: false,
          padding: const EdgeInsets.all(10),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          crossAxisCount: 3,
          children: args.channels
              .asMap()
              .entries
              .map((entry) => ChannelCard(
                  channel: entry.value,
                  onTap: () {
                    _navigateChannelPlayer(context, entry.key);
                  },
                  accentColor: args.accentColor))
              .toList()),
    );
  }

  _navigateChannelPlayer(BuildContext context, int index) {
    final cpargs = ChannelPlayerArguments(
      activeChannelIdx: index,
      channels: args.channels,
    );
    Navigator.of(context)
        .pushNamed(ChannelPlayerScreen.routeName, arguments: cpargs);
  }
}

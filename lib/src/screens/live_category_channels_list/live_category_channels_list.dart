import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/widgets/channel_card.dart';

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
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: GridView.count(
          primary: false,
          padding: const EdgeInsets.all(5),
          crossAxisCount: 3,
          children: _channelsWidgets(context),
        ),
      ),
    );
  }

  List<Widget> _channelsWidgets(BuildContext context) {
    return args.channels
        .asMap()
        .entries
        .map((entry) => _channelWidget(entry, context))
        .toList();
  }

  Widget _channelWidget(MapEntry<int, Channel> entry, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ChannelCard(
        channel: entry.value,
        onTap: () => _navigateChannelPlayer(context, entry.key),
        accentColor: args.accentColor,
        truncateText: false,
      ),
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

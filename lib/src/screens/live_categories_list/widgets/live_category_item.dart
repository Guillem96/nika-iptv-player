import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/screens/channel_player/channel_player.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/widgets/channel_card.dart';

class LiveCategoryItem extends StatelessWidget {
  final String category;
  final List<Channel> channels;

  const LiveCategoryItem(
      {super.key, required this.category, required this.channels});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          _categoryLiveTitle(context),
          SizedBox(
            height: 130.0,
            child: _categoryChannelsList(),
          ),
        ],
      ),
    );
  }

  _categoryChannelsList() {
    return ListView.builder(
      itemCount: channels.length,
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      itemBuilder: (BuildContext context, int index) {
        return ChannelCard(
          channel: channels[index],
          onTap: () {
            _navigateChannelPlayer(context, index);
          },
        );
      },
    );
  }

  _navigateChannelPlayer(BuildContext context, int index) {
    final args = ChannelPlayerArguments(
      activeChannelIdx: index,
      channels: channels,
    );
    Navigator.of(context)
        .pushNamed(ChannelPlayerScreen.routeName, arguments: args);
  }

  _categoryLiveTitle(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Row(
        children: [
          TextButton(
            onPressed: () {
              _navigateChannelPlayer(context, 0);
            },
            child: Row(
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Icon(
                  Icons.arrow_right_rounded,
                  color: Colors.white,
                ),
              ],
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: () {
                  print('TODO: Redirect to TV Guide');
                },
                icon: const Icon(Icons.list),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

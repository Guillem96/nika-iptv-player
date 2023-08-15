import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/screens/channel_player/channel_player.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/widgets/channel_card.dart';
import 'package:nika_iptv_player/src/screens/live_category_channels_list/live_category_channels_list.dart';

class LiveCategoryItem extends StatefulWidget {
  final String category;
  bool isFav;
  final List<Channel> channels;
  final Function() onFavPressed;
  final Color accentColor;

  LiveCategoryItem(
      {super.key,
      required this.category,
      required this.channels,
      required this.onFavPressed,
      required this.accentColor,
      this.isFav = false});

  @override
  State<LiveCategoryItem> createState() => _LiveCategoryItemState();
}

class _LiveCategoryItemState extends State<LiveCategoryItem> {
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
      itemCount: widget.channels.length,
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      itemBuilder: (BuildContext context, int index) {
        return ChannelCard(
          accentColor: widget.accentColor,
          channel: widget.channels[index],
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
      channels: widget.channels,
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
            style: TextButton.styleFrom(foregroundColor: widget.accentColor),
            onPressed: () {
              final args = LiveCategoryChannelsListArguments(
                channels: widget.channels,
                categoryName: widget.category,
                accentColor: widget.accentColor,
              );

              Navigator.of(context).pushNamed(
                  LiveCategoryChannelsListScreen.routeName,
                  arguments: args);
            },
            child: Row(
              children: [
                Text(
                  widget.category,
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
          Expanded(child: Container()),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  widget.onFavPressed();
                  setState(() {
                    widget.isFav = !widget.isFav;
                  });
                },
                icon: const Icon(Icons.favorite),
                color: widget.isFav ? Colors.pinkAccent : null,
              ),
              IconButton(
                onPressed: () {
                  print('TODO: Redirect to TV Guide');
                },
                icon: const Icon(Icons.list),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

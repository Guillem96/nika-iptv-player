import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/screens/live_category_channels_list/live_category_channels_list.dart';

class LiveCategoryItem extends StatefulWidget {
  final LiveCategory category;
  final Color accentColor;

  const LiveCategoryItem(
      {super.key, required this.category, required this.accentColor});

  @override
  State<LiveCategoryItem> createState() => _LiveCategorySimpleItemState();
}

class _LiveCategorySimpleItemState extends State<LiveCategoryItem> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: _buildContent(),
      onTap: () {
        final args =
            LiveCategoryChannelsListArguments(category: widget.category);

        Navigator.of(context).pushNamed(
            LiveCategoryChannelsListScreen.routeName,
            arguments: args);
      },
    );
  }

  _buildContent() {
    return Row(
      children: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: widget.accentColor,
              borderRadius: const BorderRadius.all(Radius.circular(8))),
          width: 64,
          height: 64,
          child: const Center(
            child: Icon(Icons.tv),
          ),
        ),
        Expanded(
          child: Text(
            widget.category.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Icon(Icons.arrow_right),
      ],
    );
  }
}

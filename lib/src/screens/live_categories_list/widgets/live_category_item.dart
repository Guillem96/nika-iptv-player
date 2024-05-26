import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/screens/live_category_channels_list/live_category_channels_list.dart';

class LiveCategoryItem extends StatelessWidget {
  final LiveCategory category;
  final Color accentColor;
  final bool isFavoriteSpecial;

  const LiveCategoryItem({
    super.key,
    required this.category,
    required this.accentColor,
    this.isFavoriteSpecial = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: _buildContent(),
      onTap: () {
        final args = LiveCategoryChannelsListArguments(category: category);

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
              color: accentColor,
              borderRadius: const BorderRadius.all(Radius.circular(8))),
          width: 64,
          height: 64,
          child: Center(
            child: Icon(isFavoriteSpecial ? Icons.star : Icons.tv),
          ),
        ),
        Expanded(
          child: Text(
            category.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Icon(Icons.arrow_right),
      ],
    );
  }
}

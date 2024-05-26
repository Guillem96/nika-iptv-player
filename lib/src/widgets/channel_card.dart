import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/widgets/channel_logo.dart';
import './../models/channel.dart';

class ChannelCard extends StatefulWidget {
  final Channel channel;
  final double width;
  final double height;
  final Color accentColor;
  final Function() onTap;
  final bool truncateText;

  const ChannelCard(
      {super.key,
      required this.channel,
      required this.onTap,
      required this.accentColor,
      this.width = 120,
      this.height = 80,
      this.truncateText = true});

  @override
  State<ChannelCard> createState() => _ChannelCardState();
}

class _ChannelCardState extends State<ChannelCard> {
  static const double borderRadius = 15;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: SizedBox(
          width: widget.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_thumbnail(), _channelTitle()],
          ),
        ),
      ),
    );
  }

  _thumbnail() {
    return SizedBox(
      height: widget.height,
      child: Ink(
        child: InkWell(
          focusColor: widget.accentColor.withAlpha(200),
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: widget.onTap,
          child: ChannelLogo(
            channel: widget.channel,
            accentColor: widget.accentColor,
          ),
        ),
      ),
    );
  }

  _channelTitle() {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        widget.channel.name,
        overflow:
            widget.truncateText ? TextOverflow.ellipsis : TextOverflow.visible,
        style: const TextStyle(
          fontSize: 12,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

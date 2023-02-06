import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/channel.dart';

class ChannelCard extends StatefulWidget {
  final Channel channel;
  final double width;
  final double height;
  final Color accentColor;
  final Function() onTap;

  const ChannelCard(
      {super.key,
      required this.channel,
      required this.onTap,
      required this.accentColor,
      this.width = 120,
      this.height = 80});

  @override
  State<ChannelCard> createState() => _ChannelCardState();
}

class _ChannelCardState extends State<ChannelCard> {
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
            children: [
              SizedBox(
                height: widget.height,
                child: Ink(
                  decoration: _channelCardDecoration(),
                  child: InkWell(
                    focusColor: widget.accentColor.withAlpha(200),
                    borderRadius: BorderRadius.circular(15),
                    onTap: widget.onTap,
                    child: Container(height: 26),
                  ),
                ),
              ),
              _channelTitle()
            ],
          ),
        ),
      ),
    );
  }

  _channelCardDecoration() {
    return BoxDecoration(
      image: DecorationImage(
        fit: BoxFit.fill,
        image: NetworkImage(widget.channel.logoUrl!),
      ),
    );
  }

  _channelTitle() {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        widget.channel.name,
        overflow: TextOverflow.fade,
        style: const TextStyle(
          fontSize: 12,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

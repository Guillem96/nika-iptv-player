import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/channel.dart';

class ChannelCard extends StatelessWidget {
  final Channel channel;
  final double width;
  final double height;
  final Function() onTap;

  const ChannelCard(
      {super.key,
      required this.channel,
      required this.onTap,
      this.width = 120,
      this.height = 80});

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: height,
                child: Ink(
                  decoration: _channelCardDecoration(),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: onTap,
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
        image: NetworkImage(channel.logoUrl!),
      ),
    );
  }

  _channelTitle() {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        channel.name,
        overflow: TextOverflow.fade,
        style: const TextStyle(
          fontSize: 12,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

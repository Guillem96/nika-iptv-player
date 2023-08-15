import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';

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
                  child: InkWell(
                    focusColor: widget.accentColor.withAlpha(200),
                    borderRadius: BorderRadius.circular(15),
                    onTap: widget.onTap,
                    child: SizedBox(
                      height: 26,
                      child: CachedNetworkImage(
                        imageUrl: widget.channel.logoUrl!,
                        placeholder: (context, url) => Center(
                          child: SpinKitWaveSpinner(
                            color: widget.accentColor,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          decoration: BoxDecoration(
                            color: widget.accentColor.withAlpha(50),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Center(
                            child: Icon(Icons.tv),
                          ),
                        ),
                      ),
                    ),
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

  _channelTitle() {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        widget.channel.name,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

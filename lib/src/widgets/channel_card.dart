import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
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
          child: SizedBox(
            height: 26,
            child: _thumbnailImage(),
          ),
        ),
      ),
    );
  }

  _thumbnailImage() {
    return CachedNetworkImage(
      imageUrl: widget.channel.logoUrl!,
      placeholder: (context, url) => _placeholderImage(),
      errorWidget: (context, url, error) => _errorImage(),
    );
  }

  _placeholderImage() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(100),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: SpinKitFadingCube(
          color: widget.accentColor,
          size: 25,
        ),
      ),
    );
  }

  _errorImage() {
    return Container(
      decoration: BoxDecoration(
        color: widget.accentColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: const Center(
        child: Icon(Icons.tv),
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

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nika_iptv_player/src/models/channel.dart';

class ChannelLogo extends StatelessWidget {
  final double iconHeight;
  final Channel channel;
  final Color accentColor;

  const ChannelLogo(
      {super.key,
      required this.channel,
      required this.accentColor,
      this.iconHeight = 64});

  @override
  Widget build(BuildContext context) {
    return _thumbnail();
  }

  _thumbnail() {
    return SizedBox(
      height: iconHeight,
      width: iconHeight * 1.77,
      child: _thumbnailImage(),
    );
  }

  _thumbnailImage() {
    return CachedNetworkImage(
      imageUrl: channel.logoUrl!,
      height: iconHeight,
      width: iconHeight * 1.77,
      placeholder: (context, url) => _placeholderImage(),
      errorWidget: (context, url, error) => _errorImage(),
    );
  }

  _placeholderImage() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(100),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: SpinKitFadingCube(
          color: accentColor,
          size: 25,
        ),
      ),
    );
  }

  _errorImage() {
    return Container(
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Icon(Icons.tv),
      ),
    );
  }
}

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/widgets/channel_card.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class VideoOverlay extends StatefulWidget {
  final VideoPlayerController controller;
  final List<Channel> channels;
  final int activeChannelIdx;
  final Color accentColor;
  final Future<void> Function(int) onChannelTap;

  const VideoOverlay({
    super.key,
    required this.controller,
    required this.channels,
    required this.activeChannelIdx,
    required this.accentColor,
    required this.onChannelTap,
  });

  @override
  State<VideoOverlay> createState() => _VideoOverlayState();
}

class _VideoOverlayState extends State<VideoOverlay> {
  IconData _icon = Icons.pause_circle_filled;
  bool _isPlaying = true;
  bool _isButtonVisible = true;
  Timer? _buttonDisappearTimer;

  @override
  void initState() {
    super.initState();
    _setButtonDisappearTimer();
  }

  @override
  void dispose() {
    super.dispose();
    _buttonDisappearTimer?.cancel();
  }

  _setButtonDisappearTimer() {
    if (!_isButtonVisible) {
      return;
    }

    if (_buttonDisappearTimer?.isActive ?? false) {
      _buttonDisappearTimer?.cancel();
    }

    _buttonDisappearTimer = Timer(const Duration(seconds: 2), () {
      setState(() {
        // Hide android status bar (battery, hour, etc.)
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);
        _isButtonVisible = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return _movementDetector(
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(color: Colors.transparent),
        child: AnimatedOpacity(
          opacity: _isButtonVisible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 500),
          child: Column(
            children: [
              _topBar(),
              _playPauseButton(),
              _bottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  _movementDetector({required Widget child}) {
    if (kIsWeb) {
      return MouseRegion(
        onEnter: _setButtonVisible,
        onHover: _setButtonVisible,
        child: child,
      );
    } else if (Platform.isAndroid || Platform.isIOS) {
      return GestureDetector(
        onTap: _setButtonVisible,
        child: child,
      );
    } else {
      throw Exception(
          'Invalid platform. Cannot set movement detector for video overlay.');
    }
  }

  _setButtonVisible([dynamic _]) {
    setState(() {
      _isButtonVisible = true;
      _setButtonDisappearTimer();
    });
  }

  _topBar() {
    return Expanded(
      child: Align(
        alignment: Alignment.topLeft,
        child: Container(
          width: MediaQuery.of(context).size.width,
          decoration: _barDecoration(),
          child: Padding(
            padding: const EdgeInsets.only(left: 10, top: 10, bottom: 20),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.arrow_back),
                ),
                Text(
                  widget.channels[widget.activeChannelIdx].name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _playPauseButton() {
    return IconButton(
      icon: Icon(_icon),
      color: Colors.white70,
      onPressed: _playOrPauseVideo,
      iconSize: 50,
    );
  }

  _bottomBar() {
    return Expanded(
      child: Container(
        width: MediaQuery.of(context).size.width,
        decoration: _barDecoration(reverse: true),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: SizedBox(
            height: 200,
            child: Padding(
              padding: const EdgeInsets.only(left: 10, top: 20, bottom: 10),
              child: NotificationListener<ScrollUpdateNotification>(
                onNotification: (notification) {
                  setState(() {
                    _isButtonVisible = true;
                    _setButtonDisappearTimer();
                  });
                  return true;
                },
                child: ListView.builder(
                  itemCount: widget.channels.length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (BuildContext context, int index) {
                    return ChannelCard(
                      channel: widget.channels[index],
                      accentColor: widget.accentColor,
                      onTap: () {
                        if (!_isButtonVisible) return;

                        widget.onChannelTap(index);
                        setState(() {
                          _isPlaying = true;
                          _icon = Icons.pause_circle_filled;
                          _isButtonVisible = true;
                          _setButtonDisappearTimer();
                        });
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _barDecoration({bool reverse = false}) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: reverse ? Alignment.bottomCenter : Alignment.topCenter,
        end: reverse ? Alignment.topCenter : Alignment.bottomCenter,
        colors: [
          Colors.black.withAlpha(150),
          Colors.transparent,
        ],
      ),
    );
  }

  _playOrPauseVideo() {
    if (!_isButtonVisible) {
      return;
    }

    if (!_isPlaying) {
      widget.controller.play().then((value) {
        setState(() {
          _isPlaying = true;
          _icon = Icons.pause_circle_filled;
        });
      });
    } else {
      widget.controller.pause().then((value) {
        setState(() {
          _isPlaying = false;
          _icon = Icons.play_circle_fill;
        });
      });
    }
  }
}

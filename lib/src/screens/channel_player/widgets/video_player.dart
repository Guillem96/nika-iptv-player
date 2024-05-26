import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/channel_player/widgets/video_overlay.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';
import 'package:video_player/video_player.dart';

class ChannelVideoPlayer extends StatefulWidget {
  final int activeChannelIdx;
  final List<Channel> channels;
  final IPTVProvider provider;

  const ChannelVideoPlayer({
    super.key,
    required this.provider,
    required this.activeChannelIdx,
    required this.channels,
  });

  @override
  State<ChannelVideoPlayer> createState() => _VideoPlayerState();
}

class _VideoPlayerState extends State<ChannelVideoPlayer> {
  late VideoPlayerController _controller;
  bool _loading = true;
  late int _selectedVideoIdx;
  late PlayerApiService _playerApi;
  late bool runningInApk;

  @override
  void initState() {
    super.initState();
    _selectedVideoIdx = widget.activeChannelIdx;

    _playerApi = PlayerApiService(
        baseUrl: widget.provider.baseUrl,
        username: widget.provider.username,
        password: widget.provider.password);

    runningInApk = const String.fromEnvironment('RUNNING_APK') == 'true';

    String url;
    if (runningInApk) {
      url = _playerApi.buildStreamUrl(widget.channels[_selectedVideoIdx]);
    } else {
      url =
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';
    }
    _initVideoController(url);
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? Loading(color: widget.provider.accentColor)
        : Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            color: Colors.black,
            child: Stack(
              children: [
                Center(
                  child: _controller.value.isInitialized
                      ? AspectRatio(
                          aspectRatio: _controller.value.aspectRatio,
                          child: VideoPlayer(_controller),
                        )
                      : Container(),
                ),
                VideoOverlay(
                  controller: _controller,
                  channels: widget.channels,
                  activeChannelIdx: widget.activeChannelIdx,
                  accentColor: widget.provider.accentColor,
                  onChannelTap: _changeActiveChannel,
                ),
              ],
            ),
          );
  }

  Future<void> _initVideoController(String url) async {
    setState(() {
      _loading = true;
    });

    if (runningInApk) {
      _controller = VideoPlayerController.contentUri(Uri.parse(url));
    } else {
      _controller = VideoPlayerController.networkUrl(Uri.parse(url));
    }

    await _controller.initialize();
    await _controller.play();
    setState(() {
      _loading = false;
    });
  }

  Future<void> _changeActiveChannel(int newActiveChannel) async {
    setState(() {
      _loading = true;
    });

    await _controller.dispose();

    String url;
    if (runningInApk) {
      url = _playerApi.buildStreamUrl(widget.channels[newActiveChannel]);
    } else {
      url =
          'http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
    }
    await _initVideoController(url);

    setState(() {
      _selectedVideoIdx = newActiveChannel;
      _loading = false;
    });
  }
}

import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/channel_player/widgets/video_player.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/services/utils.dart';
import 'package:nika_iptv_player/src/widgets/app_scaffold.dart';
import 'package:flutter/services.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class ChannelPlayerArguments {
  final Channel channel;
  final LiveCategory category;

  ChannelPlayerArguments({required this.channel, required this.category});
}

class ChannelPlayerScreen extends StatefulWidget {
  static const routeName = '/channel-video-player';

  final ChannelPlayerArguments args;

  const ChannelPlayerScreen({super.key, required this.args});

  @override
  State<ChannelPlayerScreen> createState() => _ChannelPlayerScreenState();
}

class _ChannelPlayerScreenState extends State<ChannelPlayerScreen> {
  final ProviderStorage _providerStorage = ProviderStorage();
  bool _isLoading = true;
  late final PlayerApiService _playerApi;
  late final List<Channel> _channels;
  int _activeChannelIdx = 0;
  IPTVProvider? _provider;

  @override
  void initState() {
    super.initState();

    // Keep phone awake
    WakelockPlus.enable();

    // Hide android status bar (battery, hour, etc.)
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);

    // Only allow landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);

    _loadChannels().then((_) {
      setState(() {
        _isLoading = false;
      });
    });
  }

  _loadChannels() async {
    final provider = await _providerStorage.getCurrent();
    if (provider == null) {
      throw Exception('Invalid state. Provider cannot be null.');
    }

    setState(() {
      _provider = provider;
    });
    _playerApi = PlayerApiService(
      baseUrl: provider.baseUrl,
      username: provider.username,
      password: provider.password,
    );
    _channels = await fetchCategoryChannels(
        _playerApi, _providerStorage, widget.args.category);
    _activeChannelIdx = _channels.indexWhere((chan) {
      return chan.streamId == widget.args.channel.streamId;
    });
  }

  @override
  void dispose() {
    // Back to phone sleep config
    WakelockPlus.disable();

    // Restore android status bar
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    // Restore not only landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hide: true,
      subTitle: _isLoading ? '' : activeChannel.name,
      body: _isLoading
          ? Loading(color: _provider?.accentColor ?? Colors.grey)
          : ChannelVideoPlayer(
              provider: _provider!,
              channels: _channels,
              activeChannelIdx: _activeChannelIdx,
            ),
    );
  }

  get activeChannel => _channels[_activeChannelIdx];
}

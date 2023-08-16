import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/channel_player/widgets/video_player.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/widgets/app_scaffold.dart';
import 'package:flutter/services.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';
import 'package:wakelock/wakelock.dart';

import '../../services/ads.dart';

class ChannelPlayerArguments {
  final int? activeChannelIdx;
  final List<Channel>? channels;

  ChannelPlayerArguments({this.activeChannelIdx = 0, this.channels});
}

class ChannelPlayerScreen extends StatefulWidget {
  static const routeName = '/channel-video-player';

  final ChannelPlayerArguments? args;

  const ChannelPlayerScreen({super.key, required this.args});

  @override
  State<ChannelPlayerScreen> createState() => _ChannelPlayerScreenState();
}

class _ChannelPlayerScreenState extends State<ChannelPlayerScreen> {
  final ProviderStorage _providerStorage = ProviderStorage();
  IPTVProvider? _provider;
  InterstitialAd? _interstitialAd;

  @override
  void initState() {
    super.initState();

    // Keep phone awake
    Wakelock.enable();

    // Hide android status bar (battery, hour, etc.)
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);

    // Only allow landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);

    _providerStorage.getCurrent().then((provider) {
      if (provider == null) {
        throw Exception('Invalid state. Provider cannot be null.');
      }

      setState(() {
        _provider = provider;
      });

      _loadInterstitialAd();
    });
  }

  @override
  void dispose() {
    // Back to phone sleep config
    Wakelock.disable();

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
      subTitle: activeChannel.name,
      body: _provider == null
          ? const Loading(color: Colors.grey)
          : ChannelVideoPlayer(
              provider: _provider!,
              channels: widget.args!.channels!,
              activeChannelIdx: widget.args?.activeChannelIdx ?? 0,
            ),
    );
  }

  get activeChannel =>
      widget.args!.channels![widget.args?.activeChannelIdx ?? 0];

  void _loadInterstitialAd() {
    if (!AdHelper.isPlatformSupported()) {
      return;
    }

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.show().then((value) => ad.dispose());
        },
        onAdFailedToLoad: (err) {
          print('Failed to load an interstitial ad: ${err.message}');
        },
      ),
    );
  }
}

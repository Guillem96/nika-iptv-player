import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/screens/channel_player/channel_player.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';

import '../../models/channel.dart';
import '../../widgets/app_scaffold.dart';

class LiveCategoryChannelsListArguments {
  final LiveCategory category;

  LiveCategoryChannelsListArguments({required this.category});
}

class LiveCategoryChannelsListScreen extends StatefulWidget {
  static const routeName = '/live-category-channels-simple';
  final LiveCategoryChannelsListArguments args;

  const LiveCategoryChannelsListScreen({super.key, required this.args});

  @override
  State<LiveCategoryChannelsListScreen> createState() =>
      _LiveCategoryChannelsSimpleListScreenState();
}

class _LiveCategoryChannelsSimpleListScreenState
    extends State<LiveCategoryChannelsListScreen> {
  bool _isLoading = true;
  Color _accentColor = Colors.grey;
  late final PlayerApiService _playerApi;
  late final List<Channel> _channels;
  final ProviderStorage _providerStorage = ProviderStorage();

  @override
  void initState() {
    super.initState();

    _providerStorage.getCurrent().then((provider) {
      if (provider == null) {
        throw Exception('Invalid state, current provider is null.');
      }

      setState(() {
        _accentColor = provider.accentColor;
      });

      _playerApi = PlayerApiService(
        baseUrl: provider.baseUrl,
        username: provider.username,
        password: provider.password,
      );

      _playerApi.findChannelsByCategory(widget.args.category).then((channels) {
        setState(() {
          _channels = channels;
          _isLoading = false;
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      subTitle: widget.args.category.name,
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: _isLoading
            ? Loading(color: _accentColor)
            : ListView.builder(
                itemCount: _channels.length,
                itemBuilder: (context, index) {
                  return ChannelSimpleItem(
                    liveCategory: widget.args.category,
                    channel: _channels[index],
                    accentColor: _accentColor,
                  );
                },
              ),
      ),
    );
  }
}

class ChannelSimpleItem extends StatelessWidget {
  final Channel channel;
  final LiveCategory liveCategory;

  final Color accentColor;
  final double iconHeight = 64;
  final double iconBorderRadius = 8;

  const ChannelSimpleItem(
      {super.key,
      required this.channel,
      required this.liveCategory,
      required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: () {
          _navigateChannelPlayer(context);
        },
        child: _buildContent());
  }

  Padding _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          _thumbnail(),
          Flexible(
            child: Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  channel.name,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _thumbnail() {
    return SizedBox(
      height: iconHeight,
      width: iconHeight,
      child: _thumbnailImage(),
    );
  }

  _thumbnailImage() {
    return CachedNetworkImage(
      imageUrl: channel.logoUrl!,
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

  _navigateChannelPlayer(BuildContext context) {
    final cpargs =
        ChannelPlayerArguments(category: liveCategory, channel: channel);

    Navigator.of(context)
        .pushNamed(ChannelPlayerScreen.routeName, arguments: cpargs);
  }
}

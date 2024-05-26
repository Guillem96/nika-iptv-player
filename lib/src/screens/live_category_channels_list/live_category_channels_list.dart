import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/channel_player/channel_player.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/services/utils.dart';
import 'package:nika_iptv_player/src/widgets/channel_logo.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/widgets/app_scaffold.dart';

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
  late final IPTVProvider _provider;
  late final PlayerApiService _playerApi;
  late final List<Channel> _channels;
  late final Set<int> _favoriteChannels;
  final ProviderStorage _providerStorage = ProviderStorage();

  @override
  void initState() {
    super.initState();
    _loadChannels().then((_) {
      setState(() {
        _isLoading = false;
      });
    });
  }

  _loadChannels() async {
    final provider = await _providerStorage.getCurrent();
    if (provider == null) {
      throw Exception('Invalid state, current provider is null.');
    }

    _provider = provider;
    setState(() {
      _accentColor = provider.accentColor;
    });

    _playerApi = PlayerApiService(
      baseUrl: provider.baseUrl,
      username: provider.username,
      password: provider.password,
    );

    _favoriteChannels = await _providerStorage.getFavorites(provider);
    _channels = await fetchCategoryChannels(
        _playerApi, _providerStorage, widget.args.category);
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
                  final channel = _channels[index];
                  return ChannelSimpleItem(
                    liveCategory: widget.args.category,
                    channel: channel,
                    accentColor: _accentColor,
                    isFav: _favoriteChannels.contains(channel.streamId),
                    onFavTap: () {
                      _onFav(channel);
                    },
                  );
                },
              ),
      ),
    );
  }

  Future<void> _onFav(Channel channel) async {
    if (_favoriteChannels.contains(channel.streamId)) {
      _favoriteChannels.remove(channel.streamId);
    } else {
      _favoriteChannels.add(channel.streamId);
    }
    await _providerStorage.setFavorites(_provider, _favoriteChannels);
    setState(() {});
  }
}

class ChannelSimpleItem extends StatelessWidget {
  final Channel channel;
  final LiveCategory liveCategory;
  final bool isFav;
  final Color accentColor;
  final double iconHeight = 64;
  final double iconBorderRadius = 8;
  final Function onFavTap;

  const ChannelSimpleItem(
      {super.key,
      required this.channel,
      required this.liveCategory,
      required this.accentColor,
      required this.onFavTap,
      this.isFav = false});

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
          ChannelLogo(
            channel: channel,
            accentColor: accentColor,
            iconHeight: 48,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                channel.name,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              onFavTap();
            },
            icon: const Icon(Icons.favorite),
            color: isFav ? Colors.redAccent : Colors.grey,
          )
        ],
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

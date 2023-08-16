import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/widgets/live_category_item.dart';
import 'package:nika_iptv_player/src/services/ads.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/widgets/app_scaffold.dart';
import 'package:collection/collection.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';

class LiveCategoriesListScreen extends StatefulWidget {
  static const routeName = '/live-categories';

  const LiveCategoriesListScreen({super.key});

  @override
  LiveCategoriesState createState() => LiveCategoriesState();
}

class LiveCategoriesState extends State<LiveCategoriesListScreen> {
  late final PlayerApiService _playerApi;
  final ProviderStorage _providerStorage = ProviderStorage();
  late final Set<String> favorites;
  List<BannerAd?> _bannerAds = [];

  IPTVProvider? _provider;
  bool _isLoading = true;
  bool _adsLoading = false;

  Map<String, List<Channel>> _channelsByCategory = {};

  static const adEvery = 10;

  @override
  void initState() {
    super.initState();

    _providerStorage.getCurrent().then((provider) {
      if (provider == null) {
        throw Exception('Invalid state, current provider is null.');
      }

      _playerApi = PlayerApiService(
        baseUrl: provider.baseUrl,
        username: provider.username,
        password: provider.password,
      );
      getChannelsByCategory();

      _providerStorage.getFavorites(provider).then((favs) {
        setState(() {
          favorites = favs;
          _provider = provider;
        });
      });
    });
  }

  void getChannelsByCategory() async {
    final categories = await _playerApi.allCategories();
    final categoriesMap = {for (var c in categories) c.id: c.name};

    final channels = await _playerApi.allChannels();
    final channelsByCategoryId =
        groupBy(channels, (c) => c.category == null ? '' : c.category!);

    generateAds(categories.length);

    setState(() {
      _channelsByCategory = {
        for (final cid in categoriesMap.keys)
          categoriesMap[cid]!: channelsByCategoryId[cid]!
      };

      _isLoading = false;
    });
  }

  void generateAds(int nCategories) {
    if (!AdHelper.isPlatformSupported()) {
      return;
    }

    final nAds = (nCategories / adEvery).ceil();
    final List<BannerAd?> bannerAds = List.filled(nAds, null);

    Iterable<int>.generate(nAds).map((i) {
      return BannerAd(
        adUnitId: AdHelper.bannerAdUnitId,
        request: const AdRequest(),
        size: AdSize.banner,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            setState(() {
              bannerAds[i] = ad as BannerAd;
            });
          },
          onAdFailedToLoad: (ad, err) {
            print('Failed to load a banner ad: ${err.message}');
            ad.dispose();
          },
        ),
      ).load();
    });
  }

  @override
  void dispose() {
    for (var ad in _bannerAds) {
      ad?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      subTitle: 'Live Categories',
      extraActions: [
        IconButton(
          onPressed: () {
            showSearch(
              context: context,
              delegate: _SearchDelegate(
                channelsByCategory: _channelsByCategory,
                favorites: favorites,
                accentColor: _provider?.accentColor ?? Colors.blueAccent,
                onFav: _onFav,
                bannerAds: _bannerAds,
                adEvery: adEvery,
              ),
            );
          },
          icon: const Icon(Icons.search),
        ),
      ],
      body: (_isLoading || _adsLoading)
          ? Loading(color: _provider?.accentColor ?? Colors.grey)
          : _listCategories(
              sortedLiveCategories(_channelsByCategory, favorites),
              favorites,
              _onFav,
              _provider?.accentColor ?? Colors.blueAccent,
              _bannerAds,
              adEvery,
            ),
    );
  }

  Future<void> _onFav(String ck) async {
    if (favorites.contains(ck)) {
      favorites.remove(ck);
    } else {
      favorites.add(ck);
    }
    await _providerStorage.setFavorites(_provider!, favorites);
    setState(() {});
  }
}

class _SearchDelegate extends SearchDelegate {
  final Map<String, List<Channel>> channelsByCategory;
  final Set<String> favorites;
  final Color accentColor;
  Future<void> Function(String) onFav;
  final List<BannerAd?> bannerAds;
  final int adEvery;

  _SearchDelegate(
      {required this.channelsByCategory,
      required this.favorites,
      required this.accentColor,
      required this.onFav,
      this.bannerAds = const [],
      this.adEvery = 5});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () => close(context, null),
        icon: const Icon(Icons.clear),
      )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () {
        if (query.isEmpty) {
          close(context, null);
        } else {
          query = '';
        }
      },
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final toShow = sortedLiveCategories(channelsByCategory, favorites)
        .where((element) =>
            element.key.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return _listCategories(
      toShow,
      favorites,
      (ck) {
        onFav(ck).then((_) {
          showResults(context);
        });
      },
      accentColor,
      bannerAds,
      adEvery,
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = channelsByCategory.keys
        .toList()
        .where((element) => element.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(suggestions[index]),
          onTap: () {
            query = suggestions[index].toString();
            showResults(context);
          },
        );
      },
    );
  }
}

Widget _listCategories(
  List<MapEntry<String, List<Channel>>> channelsByCategory,
  Set<String> favorites,
  Function(String) onFav,
  Color accentColor,
  List<BannerAd?> bannerAds,
  int adEvery,
) {
  return ListView.builder(
    restorationId: 'categoriesListView',
    itemCount: channelsByCategory.length,
    scrollDirection: Axis.vertical,
    itemBuilder: (BuildContext context, int index) {
      final item = channelsByCategory[index];
      final liveCategoryWidget = LiveCategoryItem(
        category: item.key,
        channels: item.value,
        accentColor: accentColor,
        isFav: favorites.contains(item.key),
        onFavPressed: () => onFav(item.key),
      );

      final adIdx = (index / adEvery).ceil();
      if (index % adEvery == 0 &&
          adIdx < bannerAds.length &&
          bannerAds[adIdx] != null) {
        final bannerAd = bannerAds[adIdx];
        return Column(
          children: [
            liveCategoryWidget,
            SizedBox(
              width: bannerAd!.size.width.toDouble(),
              height: bannerAd.size.height.toDouble(),
              child: AdWidget(ad: bannerAd),
            )
          ],
        );
      }

      return liveCategoryWidget;
    },
  );
}

List<MapEntry<String, List<Channel>>> sortedLiveCategories(
    Map<String, List<Channel>> channelsByCategory, Set<String> favorites) {
  final entries = channelsByCategory.entries.toList();
  entries.sort((a, b) {
    final aFav = favorites.contains(a.key);
    final bFav = favorites.contains(b.key);
    if (bFav && !aFav) {
      return 1;
    } else if (aFav && !bFav) {
      return -1;
    }
    return 0;
  });
  return entries;
}

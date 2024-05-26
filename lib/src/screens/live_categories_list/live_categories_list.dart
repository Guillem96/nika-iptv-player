import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/widgets/live_category_item.dart';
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

  IPTVProvider? _provider;
  bool _isLoading = true;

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

    setState(() {
      _channelsByCategory = {
        for (final cid in categoriesMap.keys)
          categoriesMap[cid]!: channelsByCategoryId[cid]!
      };

      _isLoading = false;
    });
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
              ),
            );
          },
          icon: const Icon(Icons.search),
        ),
      ],
      body: (_isLoading)
          ? Loading(color: _provider?.accentColor ?? Colors.grey)
          : _listCategories(
              sortedLiveCategories(_channelsByCategory, favorites),
              favorites,
              _onFav,
              _provider?.accentColor ?? Colors.blueAccent,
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

  _SearchDelegate(
      {required this.channelsByCategory,
      required this.favorites,
      required this.accentColor,
      required this.onFav});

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
) {
  return ListView.builder(
    restorationId: 'categoriesListView',
    itemCount: channelsByCategory.length,
    scrollDirection: Axis.vertical,
    itemBuilder: (BuildContext context, int index) {
      final item = channelsByCategory[index];
      return LiveCategoryItem(
        category: item.key,
        channels: item.value,
        accentColor: accentColor,
        isFav: favorites.contains(item.key),
        onFavPressed: () => onFav(item.key),
      );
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

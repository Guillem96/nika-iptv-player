import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/widgets/live_category_item.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/widgets/app_scaffold.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';

class LiveCategoriesListScreen extends StatefulWidget {
  static const routeName = '/live-categories';

  const LiveCategoriesListScreen({super.key});

  @override
  LiveCategoriesState createState() => LiveCategoriesState();
}

class LiveCategoriesState extends State<LiveCategoriesListScreen> {
  late final PlayerApiService _playerApi;
  late final List<LiveCategory> _categories;
  final ProviderStorage _providerStorage = ProviderStorage();
  late final Set<String> favorites;

  IPTVProvider? _provider;
  bool _isLoading = true;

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
      getCategories();

      _providerStorage.getFavorites(provider).then((favs) {
        setState(() {
          favorites = favs;
          _provider = provider;
        });
      });
    });
  }

  void getCategories() async {
    _categories = await _playerApi.allCategories();
    setState(() {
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
                categories: _categories,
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
              sortedLiveCategories(_categories, favorites),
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
  final List<LiveCategory> categories;
  final Set<String> favorites;
  final Color accentColor;
  Future<void> Function(String) onFav;

  _SearchDelegate(
      {required this.categories,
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
    final toShow = categories
        .where((element) =>
            element.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return _listCategories(toShow, accentColor);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = categories
        .where((element) =>
            element.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(suggestions[index].name),
          onTap: () {
            query = suggestions[index].toString();
            showResults(context);
          },
        );
      },
    );
  }
}

Widget _listCategories(List<LiveCategory> categories, Color accentColor) {
  return ListView.builder(
    restorationId: 'categoriesListView',
    itemCount: categories.length,
    scrollDirection: Axis.vertical,
    itemBuilder: (BuildContext context, int index) {
      final item = categories[index];
      return LiveCategoryItem(
        category: item,
        accentColor: accentColor,
      );
    },
  );
}

List<LiveCategory> sortedLiveCategories(
    List<LiveCategory> categories, Set<String> favorites) {
  final cats = categories.toList();
  cats.sort((a, b) {
    return a.name.compareTo(b.name);
  });
  return categories;
}

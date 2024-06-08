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

  IPTVProvider? _provider;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _providerStorage.getCurrent().then((provider) {
      if (provider == null) {
        throw Exception('Invalid state, current provider is null.');
      }

      setState(() {
        _provider = provider;
      });

      _playerApi = PlayerApiService(
        baseUrl: provider.baseUrl,
        username: provider.username,
        password: provider.password,
      );
      getCategories();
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
                accentColor: _provider?.accentColor ?? Colors.blueAccent,
              ),
            );
          },
          icon: const Icon(Icons.search),
        ),
      ],
      body: (_isLoading)
          ? Loading(color: _provider?.accentColor ?? Colors.grey)
          : _listCategories(
              sortedLiveCategories(_categories),
              _provider?.accentColor ?? Colors.grey,
              false,
            ),
    );
  }
}

class _SearchDelegate extends SearchDelegate {
  final List<LiveCategory> categories;
  final Color accentColor;

  _SearchDelegate({required this.categories, required this.accentColor});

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
    return _listCategories(toShow, accentColor, true);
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
            query = suggestions[index].name.toString();
            showResults(context);
          },
        );
      },
    );
  }
}

Widget _listCategories(
    List<LiveCategory> categories, Color accentColor, bool isSearch) {
  return ListView.builder(
    restorationId: 'categoriesListView',
    itemCount: categories.length + (isSearch ? 0 : 1),
    scrollDirection: Axis.vertical,
    itemBuilder: (BuildContext context, int index) {
      if (index == 0 && !isSearch) {
        return LiveCategoryItem(
          category: LiveCategory(id: 'fav', name: 'Favorites', parentId: -1),
          accentColor: accentColor,
          isFavoriteSpecial: true,
        );
      }
      final item = categories[index - (isSearch ? 0 : 1)];
      return LiveCategoryItem(
        category: item,
        accentColor: accentColor,
      );
    },
  );
}

List<LiveCategory> sortedLiveCategories(List<LiveCategory> categories) {
  final cats = categories.toList();
  cats.sort((a, b) {
    return a.name.compareTo(b.name);
  });
  return categories;
}

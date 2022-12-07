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

  IPTVProvider? _provider;
  bool _isLoading = true;
  Map<String, List<Channel>> _channelsByCategory = {};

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
      getChannelsByCategory();
    });
  }

  getChannelsByCategory() async {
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
              delegate: _SearchDelegate(_channelsByCategory),
            );
          },
          icon: const Icon(Icons.search),
        ),
      ],
      body: _isLoading
          ? Loading(color: _provider?.accentColor ?? Colors.grey)
          : _listCategories(_channelsByCategory.entries.toList()),
    );
  }
}

class _SearchDelegate extends SearchDelegate {
  final Map<String, List<Channel>> channelsByCategory;

  _SearchDelegate(this.channelsByCategory);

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
    final toShow = channelsByCategory.entries
        .toList()
        .where((element) =>
            element.key.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return _listCategories(toShow);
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
    List<MapEntry<String, List<Channel>>> channelsByCategory) {
  return ListView.builder(
    restorationId: 'categoriesListView',
    itemCount: channelsByCategory.length,
    scrollDirection: Axis.vertical,
    itemBuilder: (BuildContext context, int index) {
      final item = channelsByCategory[index];
      return LiveCategoryItem(category: item.key, channels: item.value);
    },
  );
}

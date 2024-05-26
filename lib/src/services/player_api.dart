import 'package:http/http.dart' as http;
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/epg.dart';
import 'dart:async';
import 'dart:convert';

import 'package:nika_iptv_player/src/models/live_category.dart';

final Map<String, CacheEntry> _cache = {};

class PlayerApiService {
  final String username;
  final String password;
  final String baseUrl;

  PlayerApiService(
      {required this.baseUrl, required this.username, required this.password});

  Future<List<LiveCategory>> allCategories() async {
    final cacheEntry = _cache['allCategories'];
    if (cacheEntry?.isValid ?? false) {
      print('Using cache allCategories');
      return cacheEntry!.data;
    }

    final url = '$_authUrl&action=get_live_categories';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final categoryList = jsonDecode(response.body) as List;
      final res = categoryList
          .map((e) => e as Map<String, dynamic>)
          .map(LiveCategory.fromJson)
          .toList();
      _cache['allCategories'] = CacheEntry(data: res);
      return res;
    } else {
      throw Exception('Error fetching categories: ${response.body}');
    }
  }

  Future<List<Channel>> allChannels() async {
    final cacheEntry = _cache['allChannels'];
    if (cacheEntry?.isValid ?? false) {
      print('Using cache allChannels');

      return cacheEntry!.data;
    }

    final url = '$_authUrl&action=get_live_streams';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final channelsList = jsonDecode(response.body) as List<dynamic>;
      final res = channelsList
          .map((e) => e as Map<String, dynamic>)
          .map(Channel.fromJson)
          .toList();
      _cache['allChannels'] = CacheEntry(data: res);
      return res;
    } else {
      throw Exception('Error fetching channels: ${response.body}');
    }
  }

  Future<List<Channel>> findChannelsByCategory(LiveCategory category) async {
    final cacheEntry = _cache['findChannelsByCategory_${category.name}'];
    if (cacheEntry?.isValid ?? false) {
      print('Using cache findChannelsByCategory_${category.name}');
      return cacheEntry!.data;
    }
    final url = '$_authUrl&action=get_live_streams&category_id=${category.id}';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final channelsList = jsonDecode(response.body) as List;
      final res = channelsList
          .map((e) => e as Map<String, dynamic>)
          .map(Channel.fromJson)
          .toList();
      _cache['findChannelsByCategory_${category.name}'] = CacheEntry(data: res);
      return res;
    } else {
      throw Exception('Error fetching channels: ${response.body}');
    }
  }

  Future<List<ChannelEPG>> fetchEPGByChannel(Channel channel) async {
    final url =
        '$_authUrl&action=get_simple_data_table&streamid=${channel.streamId}';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final epgListing = jsonDecode(response.body) as Map<String, dynamic>;
      return (epgListing['epg_listings'] as List)
          .map((e) => e as Map<String, dynamic>)
          .map(ChannelEPG.fromJson)
          .toList();
    } else {
      throw Exception('Error fetching EPG: ${response.body}');
    }
  }

  buildStreamUrl(Channel channel) =>
      '$baseUrl/$username/$password/${channel.streamId}';

  get _authUrl =>
      '$baseUrl/player_api.php?username=$username&password=$password';
}

class CacheEntry {
  final timeAt = DateTime.now().millisecondsSinceEpoch;
  final dynamic data;
  final int validityFor;

  CacheEntry({required this.data, this.validityFor = 60});

  bool get isValid =>
      (DateTime.now().millisecondsSinceEpoch - timeAt) / 1000 < validityFor;
}

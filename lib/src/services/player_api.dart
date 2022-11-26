import 'package:http/http.dart' as http;
import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/epg.dart';
import 'dart:async';
import 'dart:convert';

import 'package:nika_iptv_player/src/models/live_category.dart';

class PlayerApiService {
  final String username;
  final String password;
  final String baseUrl;

  PlayerApiService(
      {required this.baseUrl, required this.username, required this.password});

  Future<List<LiveCategory>> allCategories() async {
    final url = '$_authUrl&action=get_live_categories';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final categoryList = jsonDecode(response.body) as List;
      return categoryList
          .map((e) => e as Map<String, dynamic>)
          .map(LiveCategory.fromJson)
          .toList();
    } else {
      throw Exception('Error fetching categories: ${response.body}');
    }
  }

  Future<List<Channel>> allChannels() async {
    final url = '$_authUrl&action=get_live_streams';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final channelsList = jsonDecode(response.body) as List<dynamic>;
      return channelsList
          .map((e) => e as Map<String, dynamic>)
          .map(Channel.fromJson)
          .toList();
    } else {
      throw Exception('Error fetching channels: ${response.body}');
    }
  }

  Future<List<Channel>> findChannelsByCategory(LiveCategory category) async {
    final url = '$_authUrl&action=get_live_streams&category_id=${category.id}';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final channelsList = jsonDecode(response.body) as List;
      return channelsList
          .map((e) => e as Map<String, dynamic>)
          .map(Channel.fromJson)
          .toList();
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

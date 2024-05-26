import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/provider.dart';

class ProviderStorage {
  final _storage = const FlutterSecureStorage();
  static const _keyPrefix = '__nika_iptv_provider_db_';

  Future<void> setCurrent(IPTVProvider provider) async {
    await _storage.write(
      key: _composeKey('__current'),
      value: jsonEncode(provider.toJson()),
      iOptions: _getIOSOptions(),
      aOptions: _getAndroidOptions(),
      webOptions: _getWebOptions(),
    );
  }

  Future<IPTVProvider?> getCurrent() async {
    return get('__current');
  }

  Future<IPTVProvider?> get(String providerName) async {
    String? encodedProvider = await _storage.read(
        key: _composeKey(providerName),
        aOptions: _getAndroidOptions(),
        iOptions: _getIOSOptions());

    if (encodedProvider == null) {
      return null;
    }

    return IPTVProvider.fromJson(jsonDecode(encodedProvider));
  }

  Future<List<IPTVProvider>> findAll() async {
    final encodedProviders = await _storage.readAll(
        aOptions: _getAndroidOptions(), iOptions: _getIOSOptions());

    final nikaProviders = {
      for (final key in encodedProviders.keys)
        if (key.startsWith(_keyPrefix) && !key.endsWith('__current'))
          key: IPTVProvider.fromJson(jsonDecode(encodedProviders[key]!))
    };

    return nikaProviders.values.toList();
  }

  Future<void> save(IPTVProvider provider) async {
    await _storage.write(
      key: _composeKey(provider.name),
      value: jsonEncode(provider.toJson()),
      iOptions: _getIOSOptions(),
      aOptions: _getAndroidOptions(),
      webOptions: _getWebOptions(),
    );
  }

  Future<void> delete(IPTVProvider provider) async {
    await _storage.delete(
      key: _composeKey(provider.name),
      iOptions: _getIOSOptions(),
      aOptions: _getAndroidOptions(),
      webOptions: _getWebOptions(),
    );
  }

  Future<Set<int>> getFavorites(IPTVProvider current) async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesList =
        prefs.getStringList('${_composeKey(current.name)}_favorites')?.map((o) {
      return int.parse(o);
    });
    return favoritesList == null ? {} : Set.from(favoritesList);
  }

  Future<void> setFavorites(IPTVProvider current, Set<int> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      '${_composeKey(current.name)}_favorites',
      favorites.map((o) {
        return o.toString();
      }).toList(),
    );
  }

  String _composeKey(String name) {
    return '$_keyPrefix$name';
  }

  _getIOSOptions() => const IOSOptions(accountName: 'nika-iptv');

  _getAndroidOptions() =>
      const AndroidOptions(encryptedSharedPreferences: true);

  _getWebOptions() => const WebOptions();
}

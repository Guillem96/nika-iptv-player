import 'package:nika_iptv_player/src/models/channel.dart';
import 'package:nika_iptv_player/src/models/live_category.dart';
import 'package:nika_iptv_player/src/services/player_api.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';

Future<List<Channel>> fetchCategoryChannels(PlayerApiService service,
    ProviderStorage storage, LiveCategory category) async {
  final currentProvider = await storage.getCurrent();
  if (currentProvider == null) {
    throw Exception('Invalid state. Provider cannot be null.');
  }
  if (category.id == 'fav') {
    final favs = await storage.getFavorites(currentProvider);
    final allChannels = await service.allChannels();
    return allChannels.where((chan) {
      return favs.contains(chan.streamId);
    }).toList();
  } else {
    return await service.findChannelsByCategory(category);
  }
}

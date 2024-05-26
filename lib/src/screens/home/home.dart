import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/add_provider_form.dart';
import 'package:nika_iptv_player/src/screens/home/widgets/iptv_providers_list.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';

import '../../widgets/app_scaffold.dart';

/// Displays a list of SampleItems.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _providerStorage = ProviderStorage();
  List<IPTVProvider> providers = [];

  @override
  void initState() {
    _providerStorage
        .save(IPTVProvider(
            name: 'Casa Guillem',
            baseUrl: 'http://hi-ott.me',
            username: '***REMOVED***',
            password: '***REMOVED***',
            accentColor: Colors.greenAccent))
        .then((val) {
      _getAllProviders();
    });
    super.initState();
  }

  _getAllProviders() {
    _providerStorage.findAll().then((value) {
      setState(() {
        providers = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: IPTVProvidersList(
        providers: providers,
        afterEdit: _getAllProviders,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AddProviderFormScreen.routeName)
              .then(((value) => _getAllProviders()));
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}

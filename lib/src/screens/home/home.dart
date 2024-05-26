import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/add_provider_form.dart';
import 'package:nika_iptv_player/src/screens/home/widgets/iptv_providers_list.dart';
import 'package:nika_iptv_player/src/services/aws.dart';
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
    _setupProviders().then((_) {
      _getAllProviders();
    });
    super.initState();
  }

  _setupProviders() async {
    const awsRegion = String.fromEnvironment('AWS_DEFAULT_REGION');
    const awsAccessKeyId = String.fromEnvironment('AWS_ACCESS_KEY_ID');
    const awsSecretAccessKey = String.fromEnvironment('AWS_SECRET_ACCESS_KEY');
    const secretId = String.fromEnvironment('SECRET_ID');
    if (awsRegion == '' ||
        awsAccessKeyId == '' ||
        awsSecretAccessKey == '' ||
        secretId == '') {
      print('No AWS Secrets provided1');
    } else {
      final sm = AWSSecretsManager(
          region: awsRegion,
          awsAccessKeyId: awsAccessKeyId,
          awsSecretKey: awsSecretAccessKey);

      final secretString = await sm.fetchSecret(secretId);
      if (secretString == null) {
        throw Exception('Invalid AWS secret!');
      }

      final parsedJson = Map.from(jsonDecode(secretString));

      final providers = parsedJson.entries.map((entry) {
        return IPTVProvider(
          name: entry.key,
          baseUrl: entry.value['baseUrl'],
          username: entry.value['username'],
          password: entry.value['password'],
          accentColor: Color(
            int.parse(
                'FF${entry.value['color'].toUpperCase().replaceAll('#', '')}',
                radix: 16),
          ),
        );
      }).toList();
      await Future.wait(providers.map((prov) {
        return _providerStorage.save(prov);
      }));
    }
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

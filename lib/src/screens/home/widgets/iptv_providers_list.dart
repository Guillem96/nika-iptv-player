import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/live_categories_list.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';

class IPTVProvidersList extends StatefulWidget {
  final List<IPTVProvider> providers;
  const IPTVProvidersList({super.key, required this.providers});

  @override
  State<IPTVProvidersList> createState() => _IPTVProvidersListState();
}

class _IPTVProvidersListState extends State<IPTVProvidersList> {
  final _providerStorage = ProviderStorage();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.providers.length,
      itemBuilder: (BuildContext context, int index) {
        final e = widget.providers[index];
        return ProviderCard(
          provider: e,
          onTap: () {
            _providerStorage.setCurrent(e).then(
              (_) {
                Navigator.pushReplacementNamed(
                  context,
                  LiveCategoriesListScreen.routeName,
                );
              },
            );
          },
          onDelete: _deleteProviderAction(e),
          onEdit: () {}, // TODO
        );
      },
    );
  }

  Function() _deleteProviderAction(IPTVProvider provider) {
    return () {
      _providerStorage.delete(provider).then((_) {
        setState(() {
          widget.providers.remove(provider);
        });
      });
    };
  }
}

class ProviderCard extends StatelessWidget {
  final IPTVProvider provider;
  final Function() onTap;
  final Function() onDelete;
  final Function() onEdit;

  const ProviderCard(
      {super.key,
      required this.provider,
      required this.onTap,
      required this.onDelete,
      required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      height: 200,
      child: Card(
        color: provider.accentColor.withAlpha(120),
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              _iptvCardActionButtons(),
              Expanded(child: Container()),
              _iptvProviderName(),
            ],
          ),
        ),
      ),
    );
  }

  Align _iptvProviderName() {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Expanded(child: SizedBox(width: 10)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Icon(Icons.tv_outlined),
            ),
            Text(
              provider.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Padding _iptvCardActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: onDelete,
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}

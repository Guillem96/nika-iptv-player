import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/live_categories_list/live_categories_list.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/widgets/loading.dart';

import '../../../services/ads.dart';
import '../../add_provider_form/add_provider_form.dart';

class IPTVProvidersList extends StatefulWidget {
  final List<IPTVProvider> providers;
  final Function afterEdit;

  const IPTVProvidersList(
      {super.key, required this.providers, required this.afterEdit});

  @override
  State<IPTVProvidersList> createState() => _IPTVProvidersListState();
}

class _IPTVProvidersListState extends State<IPTVProvidersList> {
  final _providerStorage = ProviderStorage();
  BannerAd? _bannerAd;
  bool _isLoading = true;

  @override
  void initState() {
    if (AdHelper.isPlatformSupported()) {
      BannerAd(
        adUnitId: AdHelper.bannerAdUnitId,
        request: const AdRequest(),
        size: AdSize.banner,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            setState(() {
              _bannerAd = ad as BannerAd;
              _isLoading = false;
            });
          },
          onAdFailedToLoad: (ad, err) {
            print('Failed to load a banner ad: ${err.message}');
            ad.dispose();
          },
        ),
      ).load();
    }
    super.initState();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Loading(color: Colors.grey)
        : ListView.builder(
            itemCount: widget.providers.length + 1,
            itemBuilder: (BuildContext context, int index) {
              if (index >= widget.providers.length && _bannerAd != null) {
                return SizedBox(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                );
              }
              final e = widget.providers[index];
              return ProviderCard(
                provider: e,
                onTap: () async {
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
                onEdit: () {
                  final args = AddProviderFormEditArguments(
                    username: e.username,
                    password: e.password,
                    providerName: e.name,
                    baseUrl: e.baseUrl,
                    accentColor: e.accentColor,
                  );
                  Navigator.pushNamed(context, AddProviderFormScreen.routeName,
                          arguments: args)
                      .then((value) => widget.afterEdit());
                },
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

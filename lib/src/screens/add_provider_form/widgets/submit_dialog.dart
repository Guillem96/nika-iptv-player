import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SubmitNewProviderDialog extends StatelessWidget {
  final String providerName;
  final String username;
  final String password;
  final String baseUrl;
  final Color accent;

  final Function() onAccept;
  final Function() onBack;

  const SubmitNewProviderDialog(
      {super.key,
      required this.providerName,
      required this.username,
      required this.password,
      required this.baseUrl,
      required this.accent,
      required this.onAccept,
      required this.onBack});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.sureNewProvider),
      content: SingleChildScrollView(
        child: _fieldsInfo({
          AppLocalizations.of(context)!.providerNameLabel: providerName,
          AppLocalizations.of(context)!.providerUrlLabel: baseUrl,
          AppLocalizations.of(context)!.providerUsernameLabel: username,
          AppLocalizations.of(context)!.providerPasswordLabel: password
        }),
      ),
      actions: [
        Column(
          // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: accent,
                minimumSize: const Size.fromHeight(45),
              ),
              onPressed: onAccept,
              child: Text(AppLocalizations.of(context)!.accept),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.grey,
                minimumSize: const Size.fromHeight(45),
              ),
              onPressed: onBack,
              child: Text(AppLocalizations.of(context)!.back),
            )
          ],
        )
      ],
    );
  }

  _fieldsInfo(Map<String, String> fields) {
    return Column(
      children: fields.entries
          .map((e) {
            return [
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  e.key,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text(e.value),
              ),
              const SizedBox(height: 10),
            ];
          })
          .toList()
          .fold([], (previousValue, element) => previousValue + element),
    );
  }
}

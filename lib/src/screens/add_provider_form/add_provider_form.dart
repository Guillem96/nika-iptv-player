import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/widgets/color_button.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/widgets/form_field.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/widgets/submit_dialog.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/widgets/app_scaffold.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AddProviderFormScreen extends StatefulWidget {
  const AddProviderFormScreen({super.key});
  static const routeName = '/add-provider';

  @override
  State<AddProviderFormScreen> createState() => _AddProviderFormScreenState();
}

class _AddProviderFormScreenState extends State<AddProviderFormScreen> {
  static const double fontSize = 24;
  static const double verticalMargin = 20;

  static const colors = [
    Colors.pinkAccent,
    Colors.redAccent,
    Colors.purpleAccent,
    Colors.orangeAccent,
    Colors.greenAccent,
    Colors.indigoAccent,
  ];
  final colorsIdx = Iterable<int>.generate(colors.length).toList();

  final _formKey = GlobalKey<FormState>();
  final _providerStorage = ProviderStorage();

  String username = '';
  String password = '';
  String providerName = '';
  String baseUrl = '';

  int selectedColorIdx = 0;

  @override
  Widget build(BuildContext context) {
    final nameLabel = AppLocalizations.of(context)!.providerNameLabel;
    final usernameLabel = AppLocalizations.of(context)!.providerUsernameLabel;
    final passwordLabel = AppLocalizations.of(context)!.providerPasswordLabel;
    final colorLabel = AppLocalizations.of(context)!.providerColorLabel;
    final baseUrlLabel = AppLocalizations.of(context)!.providerUrlLabel;
    final submitText = AppLocalizations.of(context)!.submitFormButtonText;

    return AppScaffold(
      subTitle: AppLocalizations.of(context)!.newProviderTitle,
      body: _outerPadding(
        context,
        Form(
          key: _formKey,
          child: Column(
            children: [
              NikaTextFormField(
                label: nameLabel,
                onNewValue: (value) {
                  providerName = value!;
                },
                validator: (v) => _noEmptyValidator(context, v),
              ),
              _margin(),
              NikaTextFormField(
                label: baseUrlLabel,
                onNewValue: (value) {
                  baseUrl = value!;
                },
                validator: (v) => _noEmptyValidator(context, v),
              ),
              _margin(),
              NikaTextFormField(
                label: usernameLabel,
                onNewValue: (value) {
                  username = value!;
                },
                validator: (v) => _noEmptyValidator(context, v),
              ),
              _margin(),
              NikaTextFormField(
                label: passwordLabel,
                onNewValue: (value) {
                  password = value!;
                },
                validator: (v) => _noEmptyValidator(context, v),
              ),
              _margin(),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  colorLabel,
                  textAlign: TextAlign.left,
                ),
              ),
              Row(
                children: colorsIdx.map((colorIdx) {
                  return CircleButton(
                    color: colors[colorIdx],
                    isSelected: colorIdx == selectedColorIdx,
                    onTap: () {
                      setState(() {
                        selectedColorIdx = colorIdx;
                      });
                    },
                  );
                }).toList(),
              ),
              _margin(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: colors[selectedColorIdx]),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _submit();
                  }
                },
                child: Text(submitText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _submit() {
    showDialog<void>(
      context: context,
      barrierDismissible: true, // user can tap anywhere to close the pop up
      builder: (BuildContext context) {
        return SubmitNewProviderDialog(
          providerName: providerName,
          username: username,
          password: password,
          baseUrl: baseUrl,
          accent: colors[selectedColorIdx],
          onAccept: () {
            final np = IPTVProvider(
                name: providerName,
                baseUrl: baseUrl,
                username: username,
                password: password,
                accentColor: colors[selectedColorIdx]);
            _providerStorage.save(np).then((_) {
              Navigator.pop(context);
              Navigator.pop(context);
            });
          },
          onBack: () {
            Navigator.of(context).pop(); // Close the dialog
            FocusScope.of(context).unfocus();
          },
        );
      },
    );
  }

  _outerPadding(BuildContext context, Widget child) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Text(
              AppLocalizations.of(context)!.newProviderTitle,
              style: const TextStyle(fontSize: fontSize),
            ),
          ),
          _margin(),
          child,
        ],
      ),
    );
  }

  _margin() => const SizedBox(height: verticalMargin);

  String? _noEmptyValidator(BuildContext context, String? value) {
    if (value == '' || value == null) {
      return AppLocalizations.of(context)!.fieldCannotBeEmpty;
    }
    return null;
  }
}

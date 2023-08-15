import 'package:flutter/material.dart';
import 'package:nika_iptv_player/src/models/provider.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/widgets/color_button.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/widgets/form_field.dart';
import 'package:nika_iptv_player/src/screens/add_provider_form/widgets/submit_dialog.dart';
import 'package:nika_iptv_player/src/services/providers_storage.dart';
import 'package:nika_iptv_player/src/widgets/app_scaffold.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AddProviderFormEditArguments {
  final String username;
  final String password;
  final String providerName;
  final String baseUrl;
  final Color accentColor;

  AddProviderFormEditArguments(
      {required this.username,
      required this.password,
      required this.providerName,
      required this.baseUrl,
      required this.accentColor});
}

class AddProviderFormScreen extends StatefulWidget {
  static const routeName = '/add-provider';
  final AddProviderFormEditArguments? args;

  const AddProviderFormScreen({super.key, this.args});

  @override
  State<AddProviderFormScreen> createState() => _AddProviderFormScreenState();
}

class _AddProviderFormScreenState extends State<AddProviderFormScreen> {
  static const double fontSize = 24;
  static const double verticalMargin = 20;

  static const List<Color> colors = [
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
  void initState() {
    super.initState();
    setState(() {
      username = widget.args?.username ?? '';
      password = widget.args?.password ?? '';
      providerName = widget.args?.providerName ?? '';
      baseUrl = widget.args?.baseUrl ?? '';
      selectedColorIdx = colors
          .map((e) => e.value)
          .toList()
          .indexOf(widget.args?.accentColor.value ?? colors[0].value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final nameLabel = AppLocalizations.of(context)!.providerNameLabel;
    final usernameLabel = AppLocalizations.of(context)!.providerUsernameLabel;
    final passwordLabel = AppLocalizations.of(context)!.providerPasswordLabel;
    final colorLabel = AppLocalizations.of(context)!.providerColorLabel;
    final baseUrlLabel = AppLocalizations.of(context)!.providerUrlLabel;
    final submitText = AppLocalizations.of(context)!.submitFormButtonText;
    final isEdit = widget.args != null;
    final subTitle = isEdit
        ? AppLocalizations.of(context)!.editProviderTitle
        : AppLocalizations.of(context)!.newProviderTitle;

    return AppScaffold(
      subTitle: subTitle,
      body: _outerPadding(
        context,
        Form(
          key: _formKey,
          child: Column(
            children: [
              NikaTextFormField(
                disabled: isEdit,
                initialValue: providerName,
                label: nameLabel,
                onNewValue: (value) {
                  providerName = value!;
                },
                validator: (v) => _noEmptyValidator(context, v),
              ),
              _margin(),
              NikaTextFormField(
                initialValue: baseUrl,
                label: baseUrlLabel,
                onNewValue: (value) {
                  baseUrl = value!;
                },
                validator: (v) => _noEmptyValidator(context, v),
              ),
              _margin(),
              NikaTextFormField(
                initialValue: username,
                label: usernameLabel,
                onNewValue: (value) {
                  username = value!;
                },
                validator: (v) => _noEmptyValidator(context, v),
              ),
              _margin(),
              NikaTextFormField(
                initialValue: password,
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

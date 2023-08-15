import 'package:flutter/material.dart';

class NikaTextFormField extends StatelessWidget {
  final String? Function(String?)? validator;
  final void Function(String?) onNewValue;
  final String label;
  final String? initialValue;
  final bool disabled;

  const NikaTextFormField(
      {super.key,
      required this.label,
      required this.onNewValue,
      this.initialValue,
      this.validator,
      this.disabled = false});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      readOnly: disabled,
      enabled: !disabled,
      decoration: InputDecoration(
          labelText: label,
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
            borderSide: BorderSide(color: Colors.grey, width: 0.0),
          ),
          border: const OutlineInputBorder()),
      keyboardType: TextInputType.number,
      validator: validator?.call,
      onFieldSubmitted: onNewValue,
      onChanged: onNewValue,
    );
  }
}

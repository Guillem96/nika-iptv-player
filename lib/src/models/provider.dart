import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'provider.g.dart';

@JsonSerializable()
class IPTVProvider {
  final String name;

  @JsonKey(fromJson: _trimTrailingSlash, toJson: _trimTrailingSlash)
  final String baseUrl;

  final String username;

  final String password;

  @JsonKey(fromJson: _colorFromInt, toJson: _colorToInt)
  final Color accentColor;

  IPTVProvider(
      {required this.name,
      required this.baseUrl,
      required this.username,
      required this.password,
      this.accentColor = Colors.redAccent});

  factory IPTVProvider.fromJson(Map<String, dynamic> json) =>
      _$IPTVProviderFromJson(json);

  Map<String, dynamic> toJson() => _$IPTVProviderToJson(this);
}

String trimSuffix(String s, String suffix) {
  if (s.endsWith(suffix)) {
    return s.substring(0, s.length - suffix.length);
  }
  return s;
}

Color _colorFromInt(int value) {
  return Color(value);
}

int _colorToInt(Color c) {
  return c.value;
}

String _trimTrailingSlash(String s) {
  return trimSuffix(s, '/');
}

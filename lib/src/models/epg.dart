import 'package:json_annotation/json_annotation.dart';
import 'dart:convert';

part 'epg.g.dart';

@JsonSerializable()
class ChannelEPG {
  @JsonKey(name: 'channel_id')
  final String channelId;

  @JsonKey(fromJson: _decodeBase64)
  final String title;

  @JsonKey(fromJson: _decodeBase64)
  final String description;

  final DateTime start;
  final DateTime end;

  ChannelEPG(
      {required this.channelId,
      required this.title,
      required this.description,
      required this.start,
      required this.end});

  factory ChannelEPG.fromJson(Map<String, dynamic> json) =>
      _$ChannelEPGFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelEPGToJson(this);
}

String _decodeBase64(final String encoded) {
  return utf8.decode(base64.decode(encoded));
}

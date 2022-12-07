import 'package:json_annotation/json_annotation.dart';
part 'channel.g.dart';

@JsonSerializable()
class Channel {
  final int num;

  @JsonKey(name: 'category_id')
  final String? category;

  @JsonKey(name: 'tv_archive')
  final int tvArchive;

  @JsonKey(name: 'tv_archive_duration')
  final dynamic tvArchiveDuration;

  @JsonKey(name: 'stream_type')
  final String? streamType;

  @JsonKey(name: 'stream_id')
  final int streamId;

  final String name;

  @JsonKey(name: 'epg_channel_id')
  final String? epgCode;

  @JsonKey(name: 'stream_icon')
  final String? logoUrl;

  @JsonKey(name: 'direct_source')
  final String? directSource;

  Channel(
      {required this.num,
      required this.tvArchive,
      required this.tvArchiveDuration,
      required this.category,
      required this.name,
      this.epgCode,
      required this.logoUrl,
      required this.streamId,
      required this.streamType,
      this.directSource});

  factory Channel.fromJson(Map<String, dynamic> json) =>
      _$ChannelFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelToJson(this);
}

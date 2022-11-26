import 'package:json_annotation/json_annotation.dart';
part 'live_category.g.dart';

@JsonSerializable()
class LiveCategory {
  @JsonKey(name: 'category_id')
  final String id;

  @JsonKey(name: 'category_name')
  final String name;

  @JsonKey(name: 'parent_id')
  final int parentId;

  LiveCategory({required this.id, required this.name, required this.parentId});

  factory LiveCategory.fromJson(Map<String, dynamic> json) =>
      _$LiveCategoryFromJson(json);

  Map<String, dynamic> toJson() => _$LiveCategoryToJson(this);
}

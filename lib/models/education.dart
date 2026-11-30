import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.institution,
    required this.degree,
    required this.description,
    required this.startYear,
    this.endYear,
    this.institutionUrl = '',
    this.starCount = 0,
    this.isStarred = false,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  final String degree;
  final String description;
  final int startYear;
  final int? endYear;
  @JsonKey(defaultValue: '')
  final String institutionUrl;
  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}

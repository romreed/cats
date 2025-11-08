import 'package:json_annotation/json_annotation.dart';

part 'cat.g.dart';

@JsonSerializable()
class Cat {
  final String id; // Unique identifier for the cat
  final String? imageHash; // MD5 hash of the image for uniqueness check

  Cat({
    required this.id,
    this.imageHash,
  });

  factory Cat.fromJson(Map<String, dynamic> json) => _$CatFromJson(json);
  Map<String, dynamic> toJson() => _$CatToJson(this);
}

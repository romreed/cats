// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_cat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailyCat _$DailyCatFromJson(Map<String, dynamic> json) => DailyCat(
      cat: Cat.fromJson(json['cat'] as Map<String, dynamic>),
      savedDate: DateTime.parse(json['savedDate'] as String),
      localFilePath: json['localFilePath'] as String?,
    );

Map<String, dynamic> _$DailyCatToJson(DailyCat instance) => <String, dynamic>{
      'cat': instance.cat,
      'savedDate': instance.savedDate.toIso8601String(),
      'localFilePath': instance.localFilePath,
    };

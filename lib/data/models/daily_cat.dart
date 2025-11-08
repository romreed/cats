import 'package:json_annotation/json_annotation.dart';
import '../../core/utils/date_utils.dart' as date_utils;
import 'cat.dart';

part 'daily_cat.g.dart';

@JsonSerializable()
class DailyCat {
  final Cat cat;
  final DateTime savedDate;
  final String? localFilePath;

  DailyCat({
    required this.cat,
    required this.savedDate,
    this.localFilePath,
  });

  factory DailyCat.fromJson(Map<String, dynamic> json) =>
      _$DailyCatFromJson(json);
  Map<String, dynamic> toJson() => _$DailyCatToJson(this);

  // Get formatted date in dd.MM.yyyy format
  String get formattedDate => date_utils.DateUtils.formatDate(savedDate);

  // Get formatted date and time in dd.MM.yyyy HH:mm format
  String get formattedDateTime => date_utils.DateUtils.formatDateTime(savedDate);

  // Get formatted time in HH:mm format
  String get formattedTime => date_utils.DateUtils.formatTime(savedDate);

  // Get human-readable date label (Today, Yesterday, N days ago)
  String get dateLabel => date_utils.DateUtils.getDateLabel(savedDate);

  // Check if the cat was saved today
  bool get isToday => date_utils.DateUtils.isToday(savedDate);
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cats_offline/core/constants/storage_keys.dart';
import 'package:cats_offline/core/services/image_download_service.dart';
import 'package:cats_offline/core/storage/local_storage.dart';
import 'package:cats_offline/core/utils/date_utils.dart' as date_utils;
import 'package:cats_offline/data/models/cat.dart';
import 'package:cats_offline/data/models/daily_cat.dart';
import 'package:uuid/uuid.dart';
import 'daily_cats_repository_interface.dart';
import 'package:collection/collection.dart';

class DailyCatsRepositoryImpl implements DailyCatsRepository {
  DailyCatsRepositoryImpl({
    required LocalStorage localStorage,
    required ImageDownloadService imageDownloadService,
  })  : _localStorage = localStorage,
        _imageDownloadService = imageDownloadService;

  final LocalStorage _localStorage;
  final ImageDownloadService _imageDownloadService;

  static const _uuid = Uuid();

  @override
  FutureOr<DailyCat> getDailyCat() async {
    final today = DateTime.now();
    final todayKey = date_utils.DateUtils.getDateKey(today);

    // check if we loaded the cat today
    final lastFetchDate = _localStorage.getString(StorageKeys.lastFetchDateKey);
    if (lastFetchDate == todayKey) {
      // already downloaded today, trying to get it back from history.
      final history = await getCatsHistory();
      final DailyCat? todayCat = history.firstWhereOrNull(
        (cat) => date_utils.DateUtils.getDateKey(cat.savedDate) == todayKey,
      );
      if (todayCat != null) {
        return todayCat;
      }
    }

    // Try to download a unique cat (with retries if duplicate is found)
    const maxRetries = 5;
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      final catId = _uuid.v4();
      final fileName = '$catId.jpg';
      final downloadResult = await _imageDownloadService.downloadAndSaveImage(fileName);

      // Check if download was successful
      if (downloadResult.filePath == null || downloadResult.hash == null) {
        throw Exception('Failed to download cat image');
      }

      // Check if this image hash already exists in history
      final history = await getCatsHistory();
      final isDuplicate = history.any((cat) => cat.cat.imageHash == downloadResult.hash);

      if (!isDuplicate) {
        final cat = Cat(id: catId, imageHash: downloadResult.hash);
        final dailyCat = DailyCat(
          cat: cat,
          savedDate: today,
          localFilePath: downloadResult.filePath,
        );

        await saveCat(cat, today, downloadResult.filePath);
        await _localStorage.setString(StorageKeys.lastFetchDateKey, todayKey);
        return dailyCat;
      }

      // Duplicate found, delete the file and try again
      final file = File(downloadResult.filePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }

    // If we couldn't find a unique cat after max retries, return the last one anyway
    throw Exception('Could not find a unique cat after $maxRetries attempts');
  }

  @override
  FutureOr<List<DailyCat>> getCatsHistory() async {
    final historyJson = _localStorage.getString(StorageKeys.historyKey);
    if (historyJson == null || historyJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> historyList = jsonDecode(historyJson);
      // Sort by date
      return historyList.map((json) => DailyCat.fromJson(json as Map<String, dynamic>)).toList()
        ..sort((a, b) => b.savedDate.compareTo(a.savedDate));
    } catch (e) {
      return [];
    }
  }

  @override
  FutureOr<void> saveCat(Cat cat, DateTime date, [String? localFilePath]) async {
    final history = await getCatsHistory();

    // Check if there is already a cat with this date
    final existingIndex = history.indexWhere(
      (dailyCat) => date_utils.DateUtils.getDateKey(dailyCat.savedDate) == date_utils.DateUtils.getDateKey(date),
    );

    final dailyCat = DailyCat(
      cat: cat,
      savedDate: date,
      localFilePath: localFilePath,
    );

    if (existingIndex != -1) {
      // Replace the existing cat
      // This situation shouldn't happen, but I added it just in case.
      history[existingIndex] = dailyCat;
    } else {
      // Adding a new cat
      history.add(dailyCat);
    }

    history.sort((a, b) => b.savedDate.compareTo(a.savedDate));
    final historyJson = jsonEncode(
      history.map((dailyCat) => dailyCat.toJson()).toList(),
    );
    await _localStorage.setString(StorageKeys.historyKey, historyJson);
  }


  @override
  FutureOr<void> shiftCatsBackOneDay() async {
    final history = await getCatsHistory();

    if (history.isEmpty) {
      return;
    }

    // Move all cats back one day
    final shiftedHistory = history.map((dailyCat) {
      final newDate = dailyCat.savedDate.subtract(const Duration(days: 1));
      return DailyCat(
        cat: dailyCat.cat,
        savedDate: newDate,
        localFilePath: dailyCat.localFilePath,
      );
    }).toList();

    shiftedHistory.sort((a, b) => b.savedDate.compareTo(a.savedDate));
    final historyJson = jsonEncode(
      shiftedHistory.map((dailyCat) => dailyCat.toJson()).toList(),
    );
    await _localStorage.setString(StorageKeys.historyKey, historyJson);
    // Reset lastFetchDate so you can download a new cat today
    await _localStorage.remove(StorageKeys.lastFetchDateKey);
  }
}

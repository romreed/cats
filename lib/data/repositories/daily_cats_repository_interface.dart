import 'dart:async';

import 'package:cats_offline/data/models/cat.dart';
import 'package:cats_offline/data/models/daily_cat.dart';

abstract interface class DailyCatsRepository {
  // Get the cat of the day (if already downloaded today - return from cache, otherwise download a new one)
  FutureOr<DailyCat> getDailyCat();

  // Get history of saved cats
  FutureOr<List<DailyCat>> getCatsHistory();

  // Save a cat to history
  FutureOr<void> saveCat(Cat cat, DateTime date, [String? localFilePath]);

  // Move all cats back one day
  // Used when you need to make today's cat yesterday's cat
  FutureOr<void> shiftCatsBackOneDay();
}

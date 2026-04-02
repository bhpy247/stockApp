import 'package:hive/hive.dart';

class WatchlistStore {
  final Box _box = Hive.box('newWatchList');

  List<Map<String, String>> getWatchlist(String listName) {
    final raw = _box.get(listName, defaultValue: <Map>[]);
    return List<Map<String, String>>.from((raw as List).map((e) => Map<String, String>.from(e)));
  }

  Future<void> saveWatchlist(String listName, List<Map<String, String>> items) async {
    await _box.put(listName, items);
  }

  Future<void> seedIfNeeded() async {
    if (!_box.containsKey('List 2')) {
      await saveWatchlist('List 2', [
        {'symbol': 'AAPL', 'name': 'Apple Inc.', 'exchange': 'NASDAQ'},
        {'symbol': 'MSFT', 'name': 'Microsoft Corp.', 'exchange': 'NASDAQ'},
        {'symbol': 'GOOGL', 'name': 'Alphabet Inc.', 'exchange': 'NASDAQ'},
        {'symbol': 'AMZN', 'name': 'Amazon.com Inc.', 'exchange': 'NASDAQ'},
        {'symbol': 'TSLA', 'name': 'Tesla Inc.', 'exchange': 'NASDAQ'},
      ]);
    }
  }
}

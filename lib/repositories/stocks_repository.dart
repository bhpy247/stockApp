import '../api/fmpApiService.dart';
import '../api/upstox_socket_service.dart';
import '../data/watchlist_store.dart';
import '../model/candle_point.dart';
import '../model/stock_quote.dart';
import '../utils/chart_range.dart';

class StocksRepository {
  final TwelveDataApiService api;
  final TwelveDataSocketService socket;
  final WatchlistStore store;

  StocksRepository({required this.api, required this.socket, required this.store});

  Future<List<Map<String, String>>> getWatchlist(String name) async {
    await store.seedIfNeeded();
    return store.getWatchlist(name);
  }

  Future<List<StockQuote>> getQuotes(String listName) async {
    final items = await getWatchlist(listName);
    return api.fetchQuotes(items);
  }

  Future<List<CandlePoint>> getChart(String symbol, ChartRange range) {
    return api.fetchCandles(symbol, range);
  }

  Future<List<Map<String, dynamic>>> searchStocks(String query) {
    return api.searchStocks(query);
  }

  void connectSocket(List<String> symbols) {
    socket.connect(symbols);
  }
}

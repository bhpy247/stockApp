import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/fmpApiService.dart';
import '../api/upstox_socket_service.dart';
import '../data/watchlist_store.dart';
import '../model/candle_point.dart';
import '../model/chart_request_model.dart';
import '../model/stock_quote.dart';
import '../repositories/stocks_repository.dart';

final watchlistStoreProvider = Provider((ref) => WatchlistStore());
final twelveApiProvider = Provider((ref) => TwelveDataApiService());
final twelveSocketProvider = Provider((ref) => TwelveDataSocketService());

final stocksRepositoryProvider = Provider((ref) {
  return StocksRepository(
    api: ref.read(twelveApiProvider),
    socket: ref.read(twelveSocketProvider),
    store: ref.read(watchlistStoreProvider),
  );
});

final watchlistQuotesProvider = StateNotifierProvider<WatchlistController, List<StockQuote>>((ref) {
  return WatchlistController(ref.read(stocksRepositoryProvider), ref.read(twelveSocketProvider));
});

final chartProvider = FutureProvider.family<List<CandlePoint>, ChartRequest>((ref, request) {
  return ref.read(stocksRepositoryProvider).getChart(request.symbol, request.range);
});

class WatchlistController extends StateNotifier<List<StockQuote>> {
  final StocksRepository repo;
  final TwelveDataSocketService socket;

  WatchlistController(this.repo, this.socket) : super([]);

  Future<void> load(String listName) async {
    final data = await repo.getQuotes(listName);
    state = data;

    repo.connectSocket(data.map((e) => e.symbol).toList());

    socket.stream.listen((event) {
      final symbol = event['symbol'];
      final price = double.tryParse('${event['price'] ?? event['close'] ?? 0}') ?? 0;

      state = [
        for (final q in state)
          if (q.symbol == symbol)
            q.copyWith(
              ltp: price,
              change: q.prevClose == null ? q.change : price - q.prevClose!,
              changePercent: (q.prevClose == null || q.prevClose == 0)
                  ? q.changePercent
                  : ((price - q.prevClose!) / q.prevClose!) * 100,
            )
          else
            q,
      ];
    });
  }
}

// final chartProvider = FutureProvider.family<List<CandlePoint>, String>((ref, instrumentKey) {
//   return ref.read(stocksRepositoryProvider).getChart(instrumentKey);
// });

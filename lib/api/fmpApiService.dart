import 'package:dio/dio.dart';

import '../model/candle_point.dart';
import '../model/stock_quote.dart';
import '../utils/app_constants.dart';
import '../utils/chart_range.dart';

class TwelveDataApiService {
  final Dio dio;

  TwelveDataApiService()
    : dio = Dio(
        BaseOptions(
          baseUrl: AppConstants.twelveBaseUrl,
          queryParameters: {'apikey': AppConstants.twelveApiKey},
        ),
      );

  Future<List<StockQuote>> fetchQuotes(List<Map<String, String>> items) async {
    final symbols = items.map((e) => e['symbol']!).join(',');

    final res = await dio.get('/quote', queryParameters: {'symbol': symbols});

    final raw = res.data;
    print("fetchQuotes : called : $res");

    final List<Map<String, dynamic>> quotes = [];

    if (raw is Map<String, dynamic>) {
      if (raw.containsKey('symbol')) {
        quotes.add(raw);
      } else {
        for (final entry in raw.entries) {
          if (entry.value is Map<String, dynamic>) {
            quotes.add(Map<String, dynamic>.from(entry.value));
          }
        }
      }
    }

    return quotes.map((q) {
      final symbol = q['symbol'] ?? '';
      final matching = items.firstWhere(
        (e) => e['symbol'] == symbol,
        orElse: () => {'name': symbol, 'exchange': q['exchange'] ?? ''},
      );

      final price = double.tryParse('${q['close'] ?? q['price'] ?? 0}') ?? 0;
      final prevClose = double.tryParse('${q['previous_close'] ?? 0}') ?? 0;
      final open = double.tryParse('${q['open'] ?? 0}');
      final high = double.tryParse('${q['high'] ?? 0}');
      final low = double.tryParse('${q['low'] ?? 0}');
      final change = price - prevClose;
      final changePercent = prevClose == 0 ? 0 : ((price - prevClose) / prevClose) * 100;

      return StockQuote(
        symbol: symbol,
        companyName: matching['name'] ?? symbol,
        exchange: matching['exchange'] ?? '',
        ltp: price,
        changePercent: changePercent.toDouble(),
        change: change,
        open: open,
        high: high,
        low: low,
        prevClose: prevClose,
      );
    }).toList();
  }

  Future<List<CandlePoint>> fetchCandles(String symbol, ChartRange range) async {
    final res = await dio.get(
      '/time_series',
      queryParameters: {
        'symbol': symbol,
        'interval': range.interval,
        'outputsize': range.outputSize,
        'format': 'JSON',
      },
    );

    final values = (res.data['values'] ?? []) as List;

    return values
        .map((e) {
          return CandlePoint(
            time: DateTime.parse(e['datetime']),
            close: double.tryParse('${e['close']}') ?? 0,
          );
        })
        .toList()
        .reversed
        .toList();
  }

  Future<List<Map<String, dynamic>>> searchStocks(String query) async {
    final res = await dio.get(
      '/symbol_search',
      queryParameters: {'symbol': query, 'outputsize': 20},
    );

    return List<Map<String, dynamic>>.from(res.data['data'] ?? []);
  }
}

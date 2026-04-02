import '../utils/chart_range.dart';

class ChartRequest {
  final String symbol;
  final ChartRange range;

  const ChartRequest({required this.symbol, required this.range});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChartRequest &&
          runtimeType == other.runtimeType &&
          symbol == other.symbol &&
          range == other.range;

  @override
  int get hashCode => symbol.hashCode ^ range.hashCode;
}

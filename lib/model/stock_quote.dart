class StockQuote {
  final String symbol;
  final String companyName;
  final String exchange;
  final double ltp;
  final double changePercent;
  final double change;
  final double? open;
  final double? high;
  final double? low;
  final double? prevClose;

  const StockQuote({
    required this.symbol,
    required this.companyName,
    required this.exchange,
    required this.ltp,
    required this.changePercent,
    required this.change,
    this.open,
    this.high,
    this.low,
    this.prevClose,
  });

  StockQuote copyWith({
    double? ltp,
    double? changePercent,
    double? change,
    double? open,
    double? high,
    double? low,
    double? prevClose,
  }) {
    return StockQuote(
      symbol: symbol,
      companyName: companyName,
      exchange: exchange,
      ltp: ltp ?? this.ltp,
      changePercent: changePercent ?? this.changePercent,
      change: change ?? this.change,
      open: open ?? this.open,
      high: high ?? this.high,
      low: low ?? this.low,
      prevClose: prevClose ?? this.prevClose,
    );
  }
}

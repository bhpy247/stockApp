class StockHolding {
  final String symbol;
  final int shares;
  final double avgCost;

  const StockHolding({required this.symbol, required this.shares, required this.avgCost});

  double marketValue(double ltp) => shares * ltp;
  double totalReturn(double ltp) => (ltp - avgCost) * shares;
  double totalReturnPercent(double ltp) => ((ltp - avgCost) / avgCost) * 100;
}

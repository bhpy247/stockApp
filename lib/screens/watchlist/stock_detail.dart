import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../model/chart_request_model.dart';
import '../../model/stock_holdings.dart';
import '../../model/stock_quote.dart';
import '../../providers/providers.dart';
import '../../utils/chart_range.dart';
import '../components/line_chart_widget.dart';

class StockDetailPage extends ConsumerStatefulWidget {
  final StockQuote quote;
  final StockHolding holding;

  const StockDetailPage({super.key, required this.quote, required this.holding});

  @override
  ConsumerState<StockDetailPage> createState() => _StockDetailPageState();
}

class _StockDetailPageState extends ConsumerState<StockDetailPage> {
  ChartRange selectedRange = ChartRange.oneDay;

  @override
  Widget build(BuildContext context) {
    final quote = widget.quote;
    final holding = widget.holding;

    final chart = ref.watch(
      chartProvider(ChartRequest(symbol: quote.symbol, range: selectedRange)),
    );

    final positive = quote.changePercent >= 0;
    final mv = holding.marketValue(quote.ltp);
    final totalReturn = holding.totalReturn(quote.ltp);
    final totalReturnPct = holding.totalReturnPercent(quote.ltp);

    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Wallet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      Icon(Icons.keyboard_arrow_down),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00B386),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Trade',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BackButton(),
                    Text(
                      quote.symbol,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        quote.companyName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.add, size: 30),
                    const SizedBox(width: 18),
                    const Icon(Icons.notifications_none, size: 28),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  '₹${quote.ltp.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  '${positive ? '+' : ''}₹${quote.change.toStringAsFixed(2)} (${quote.changePercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    color: positive ? const Color(0xFF00B386) : Colors.red,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [_pill('INDUSTRIAL'), const SizedBox(width: 8), _pill('LARGE CAP')]),
                const SizedBox(height: 30),
                SizedBox(
                  height: 180,
                  child: chart.when(
                    data: (data) => StockLineChart(points: data),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Center(child: Text('Chart unavailable')),
                  ),
                ),
                const SizedBox(height: 18),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ChartRange.values.map((range) {
                      final isSelected = selectedRange == range;

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedRange = range;
                            });
                          },
                          child: _rangeChip(range.label, isSelected: isSelected),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Text('Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    SizedBox(width: 20),
                    Text('F&O', style: TextStyle(fontSize: 18, color: Colors.grey)),
                    SizedBox(width: 20),
                    Text('News', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Your Position',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                _positionGrid(
                  shares: '${holding.shares}',
                  marketValue: '₹${mv.toStringAsFixed(1)}',
                  avgCost: '₹${holding.avgCost.toStringAsFixed(1)}',
                  diversification: '5.16%',
                ),
                const SizedBox(height: 18),
                _returnsTile(
                  'Today’s Return',
                  '₹${totalReturn.toStringAsFixed(1)}',
                  '${totalReturnPct >= 0 ? '+' : ''}${totalReturnPct.toStringAsFixed(2)}%',
                ),
                _returnsTile(
                  'Total Return',
                  '₹${totalReturn.toStringAsFixed(1)}',
                  '${totalReturnPct >= 0 ? '+' : ''}${totalReturnPct.toStringAsFixed(2)}%',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
    child: Text(
      text,
      style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600),
    ),
  );

  static Widget _rangeChip(String label, {required bool isSelected}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF00B386) : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static Widget _positionGrid({
    required String shares,
    required String marketValue,
    required String avgCost,
    required String diversification,
  }) {
    Widget item(String title, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ],
    );

    return Wrap(
      spacing: 40,
      runSpacing: 24,
      children: [
        SizedBox(width: 120, child: item('SHARES', shares)),
        SizedBox(width: 140, child: item('MARKET VALUE', marketValue)),
        SizedBox(width: 120, child: item('AVG. COST', avgCost)),
        SizedBox(width: 180, child: item('PORTFOLIO DIVERSITY', diversification)),
      ],
    );
  }

  static Widget _returnsTile(String label, String value, String percent) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 18)),
        ),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(width: 8),
        Text(
          '($percent)',
          style: const TextStyle(
            color: Color(0xFF00B386),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class BottomNav extends StatelessWidget {
  const BottomNav();

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: 2,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: ''),
      ],
    );
  }
}

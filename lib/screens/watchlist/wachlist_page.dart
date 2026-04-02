import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stockapp/screens/watchlist/stock_detail.dart';

import '../../model/stock_holdings.dart';
import '../../providers/providers.dart';
import '../components/watchlist_tile.dart';

class WatchlistPage extends ConsumerStatefulWidget {
  const WatchlistPage({super.key});

  @override
  ConsumerState<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends ConsumerState<WatchlistPage> {
  final selectedList = 'List 2';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(watchlistQuotesProvider.notifier).load(selectedList));
  }

  @override
  Widget build(BuildContext context) {
    final quotes = ref.watch(watchlistQuotesProvider);

    return Scaffold(
      bottomNavigationBar: const BottomNav(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Watchlist',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                  Container(
                    width: 58,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.playlist_add_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'search for a ticker',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                  bottom: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                children: [
                  Text('List 1', style: TextStyle(color: Colors.grey.shade400, fontSize: 16)),
                  const SizedBox(width: 28),
                  const Text('List 2', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Icon(Icons.filter_list),
                  const SizedBox(width: 18),
                  const Icon(Icons.tune_sharp),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: quotes.length,
                itemBuilder: (_, i) => WatchlistTile(
                  quote: quotes[i],
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StockDetailPage(
                          quote: quotes[i],
                          holding: StockHolding(
                            symbol: quotes[i].symbol,
                            shares: 28,
                            avgCost: 400.2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

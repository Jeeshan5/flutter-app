// lib/main.dart
import 'package:flutter/material.dart';

void main() {
  runApp(const OrdersApp());
}

class OrdersApp extends StatelessWidget {
  const OrdersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orders UI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const OrdersPage(),
    );
  }
}

class Order {
  final String time;
  final String client;
  final String ticker;
  final String side; // "Buy" / "Sell"
  final String product; // "CNC", "NRML", etc.
  final int executed;
  final int total;
  final double price;

  Order({
    required this.time,
    required this.client,
    required this.ticker,
    required this.side,
    required this.product,
    required this.executed,
    required this.total,
    required this.price,
  });
}

final demoOrders = [
  Order(time: '08:14:31', client: 'AAA001', ticker: 'RELIANCE', side: 'Buy', product: 'CNC', executed: 50, total: 100, price: 250.50),
  Order(time: '08:14:31', client: 'AAA003', ticker: 'MRF', side: 'Buy', product: 'NRML', executed: 10, total: 20, price: 2700.00),
  Order(time: '08:14:31', client: 'AAA002', ticker: 'ASIANPAINT', side: 'Buy', product: 'NRML', executed: 10, total: 30, price: 1500.60),
  Order(time: '08:14:31', client: 'AAA002', ticker: 'TATAINVEST', side: 'Sell', product: 'INTRADAY', executed: 10, total: 10, price: 2300.10),
  // add more demo data to show pagination
  Order(time: '09:00:10', client: 'AAA004', ticker: 'INFY', side: 'Buy', product: 'CNC', executed: 5, total: 5, price: 1500.00),
  Order(time: '09:15:45', client: 'AAA005', ticker: 'HDFC', side: 'Sell', product: 'NRML', executed: 0, total: 10, price: 1250.75),
  Order(time: '09:20:12', client: 'AAA006', ticker: 'ICICI', side: 'Buy', product: 'NRML', executed: 2, total: 10, price: 945.10),
  Order(time: '09:40:00', client: 'AAA007', ticker: 'LT', side: 'Sell', product: 'INTRADAY', executed: 3, total: 20, price: 1800.00),
];

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedClient; // null = all
  final List<String> _selectedTickers = [];

  int _page = 0;
  final int _pageSize = 5;

  List<Order> orders = List<Order>.from(demoOrders);

  List<Order> get _filteredOrders {
    final q = _searchController.text.trim().toLowerCase();
    return orders.where((o) {
      if (_selectedClient != null && _selectedClient!.isNotEmpty) {
        if (o.client != _selectedClient) return false;
      }
      if (_selectedTickers.isNotEmpty) {
        if (!_selectedTickers.contains(o.ticker)) return false;
      }
      if (q.isNotEmpty) {
        final inAny = o.client.toLowerCase().contains(q) ||
            o.ticker.toLowerCase().contains(q) ||
            o.product.toLowerCase().contains(q);
        if (!inAny) return false;
      }
      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _selectedClient = null;
      _selectedTickers.clear();
      _searchController.clear();
      _page = 0;
    });
  }

  void _cancelAll() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel all orders?'),
        content: const Text('Are you sure you want to cancel all orders? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('No')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                orders.clear();
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All orders cancelled')));
            },
            child: const Text('Yes, cancel all'),
          )
        ],
      ),
    );
  }

  void _downloadCsv() {
    // For a demo we just show a snackbar. In a real app you'd generate a CSV or Excel file.
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Download started (demo)')));
  }

  void _toggleTicker(String ticker) {
    setState(() {
      if (_selectedTickers.contains(ticker)) {
        _selectedTickers.remove(ticker);
      } else {
        _selectedTickers.add(ticker);
      }
      _page = 0;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopTickerRow(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildHeaderRow(context),
                    const SizedBox(height: 12),
                    _buildFilterRow(context),
                    const SizedBox(height: 12),
                    LayoutBuilder(builder: (context, constraints) {
                      if (constraints.maxWidth >= 700) {
                        return _buildDataTableCard(context, constraints.maxWidth);
                      } else {
                        return _buildListCards(context);
                      }
                    }),
                    const SizedBox(height: 12),
                    _buildPagination(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopTickerRow(BuildContext context) {
    final tickers = [
      {'name': 'SIGNORIA', 'price': '0.00'},
      {'name': 'NIFTY BANK', 'price': '52,323.30'},
      {'name': 'NIFTY FIN SERVICE', 'price': '25,255.75'},
      {'name': 'RELCHEMQ', 'price': '162.73'},
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: tickers.map((t) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t['name']!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(t['price']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(child: Text('LK')),
        ],
      ),
    );
  }

  Widget _buildHeaderRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Open Orders', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _downloadCsv,
              icon: const Icon(Icons.download_outlined),
              label: const Text('Download'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: Colors.black),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _cancelAll,
              icon: const Icon(Icons.block),
              label: const Text('Cancel all'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildFilterRow(BuildContext context) {
    final allClients = orders.map((e) => e.client).toSet().toList()..sort();
    final uniqueTickers = orders.map((e) => e.ticker).toSet().toList()..sort();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedClient,
                    items: [const DropdownMenuItem(value: '', child: Text('All Clients'))] +
                        allClients.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) {
                      setState(() {
                        if (v == null || v.isEmpty) {
                          _selectedClient = null;
                        } else {
                          _selectedClient = v;
                        }
                        _page = 0;
                      });
                    },
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.person), hintText: 'Client'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search for a stock, future, option or index'),
                    onChanged: (_) {
                      setState(() {
                        _page = 0;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: uniqueTickers.map((t) {
                  final selected = _selectedTickers.contains(t);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(t),
                      selected: selected,
                      onSelected: (_) => _toggleTicker(t),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTableCard(BuildContext context, double width) {
    final rows = _filteredOrders;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.grey[200]),
            columns: const [
              DataColumn(label: Text('Time')),
              DataColumn(label: Text('Client')),
              DataColumn(label: Text('Ticker')),
              DataColumn(label: Text('Side')),
              DataColumn(label: Text('Product')),
              DataColumn(label: Text('Qty (Executed/Total)')),
              DataColumn(label: Text('Price')),
              DataColumn(label: Text('Actions')),
            ],
            rows: rows.map((o) {
              return DataRow(cells: [
                DataCell(Text(o.time)),
                DataCell(Text(o.client)),
                DataCell(Row(children: [Text(o.ticker), const SizedBox(width: 6), const Icon(Icons.info_outline, size: 16, color: Colors.blue)])),
                DataCell(Text(o.side)),
                DataCell(Text(o.product)),
                DataCell(Text('${o.executed}/${o.total}')),
                DataCell(Text(o.price.toStringAsFixed(2))),
                DataCell(IconButton(onPressed: () => _showRowActions(o), icon: const Icon(Icons.more_horiz))),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showRowActions(Order o) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(leading: const Icon(Icons.visibility), title: const Text('View'), onTap: () => Navigator.pop(ctx)),
            ListTile(leading: const Icon(Icons.cancel), title: const Text('Cancel order'), onTap: () {
              setState(() {
                orders.remove(o);
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order cancelled')));
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildListCards(BuildContext context) {
    final rows = _filteredOrders;
    if (rows.isEmpty) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(child: Text('No orders found', style: Theme.of(context).textTheme.titleMedium)),
        ),
      );
    }

    final paged = rows.skip(_page * _pageSize).take(_pageSize).toList();

    return Column(
      children: paged.map((o) {
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [Text(o.time, style: const TextStyle(color: Colors.grey)), const SizedBox(width: 12), Text(o.client, style: const TextStyle(fontWeight: FontWeight.bold))]),
                    PopupMenuButton<String>(
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'view', child: Text('View')),
                        const PopupMenuItem(value: 'cancel', child: Text('Cancel order')),
                      ],
                      onSelected: (v) {
                        if (v == 'cancel') {
                          setState(() {
                            orders.remove(o);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order cancelled')));
                        }
                      },
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(o.ticker, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Chip(label: Text(o.side)),
                    const SizedBox(width: 8),
                    Text(o.product),
                    const Spacer(),
                    Text('${o.executed}/${o.total}'),
                    const SizedBox(width: 16),
                    Text(o.price.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPagination(BuildContext context) {
    final total = _filteredOrders.length;
    final pages = (total / _pageSize).ceil().clamp(1, 9999);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: _page > 0
              ? () {
                  setState(() => _page = _page - 1);
                }
              : null,
          child: const Text('Previous'),
        ),
        const SizedBox(width: 8),
        Text('Page ${_page + 1} of $pages'),
        const SizedBox(width: 8),
        TextButton(
          onPressed: (_page + 1) < pages
              ? () {
                  setState(() => _page = _page + 1);
                }
              : null,
          child: const Text('Next'),
        ),
      ],
    );
  }
}

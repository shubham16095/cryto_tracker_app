import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return SplashScreenState();
  }
}

class SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const HomePage()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          "assets/logo.png",
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.currency_bitcoin,
            size: 100,
            color: Colors.blue,
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<StatefulWidget> createState() {
    return HomePageState();
  }
}

class HomePageState extends State<HomePage> {
  String? data;
  List coin_data = [];
  List filtered = [];
  bool loading = true;
  bool showSearch = false;
  final TextEditingController searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  void getData() async {
    try {
      final response =
          await http.get(Uri.parse('https://api.coinlore.net/api/tickers/'));
      if (response.statusCode == 200) {
        data = response.body;
        if (mounted) {
          setState(() {
            coin_data = jsonDecode(data!)['data'] ?? [];
            filtered = coin_data;
            loading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  void filteredSearch() {
    String text = searchCtrl.text.trim().toLowerCase();
    if (text.isEmpty) {
      setState(() {
        filtered = coin_data;
      });
    } else {
      setState(() {
        filtered = coin_data.where((coin) {
          final name = coin['name']?.toString().toLowerCase() ?? '';
          final symbol = coin['symbol']?.toString().toLowerCase() ?? '';
          return name.contains(text) || symbol.contains(text);
        }).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffe7edf0),
      appBar: AppBar(
        title: const Text("Crypto Tracker App"),
        actions: [
          IconButton(
              onPressed: () {
                setState(() {
                  showSearch = !showSearch;
                  searchCtrl.clear();
                  filtered = coin_data;
                });
              },
              icon: Icon(showSearch ? Icons.close : Icons.search))
        ],
      ),
      body: Column(
        children: [
          if (showSearch)
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                        controller: searchCtrl,
                        onChanged: (_) => filteredSearch(),
                        decoration: const InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            hintText: "Search coin",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.search))),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  ElevatedButton(
                      onPressed: filteredSearch, child: const Text("Search"))
                ],
              ),
            ),
          loading
              ? const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              : Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => getData(),
                    child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final change24h = double.tryParse(
                                  item['percent_change_24h']?.toString() ??
                                      '0') ??
                              0.0;
                          final isPositive = change24h >= 0;

                          return Padding(
                              padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                              child: ListTile(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              DetailPage(item)));
                                },
                                titleTextStyle: const TextStyle(fontSize: 18),
                                subtitleTextStyle:
                                    const TextStyle(fontSize: 15),
                                leadingAndTrailingTextStyle:
                                    const TextStyle(fontSize: 15),
                                tileColor: Colors.white,
                                leading: CircleAvatar(
                                    child: Text(
                                        (item['name']?.toString() ?? ' ')[0])),
                                title: Text(item['name'] ?? ''),
                                subtitle: Row(
                                  children: [
                                    Text("\$${item['price_usd'] ?? '0.00'}  "),
                                    Icon(
                                      isPositive
                                          ? Icons.arrow_upward
                                          : Icons.arrow_downward,
                                      color: isPositive
                                          ? Colors.green
                                          : Colors.red,
                                      size: 16,
                                    ),
                                    Text("${item['percent_change_24h'] ?? '0'}%",
                                        style: TextStyle(
                                          color: isPositive
                                              ? Colors.green
                                              : Colors.red,
                                        )),
                                  ],
                                ),
                                trailing: Text(item['symbol'] ?? ''),
                              ));
                        }),
                  ),
                )
        ],
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final Map detail_data;
  const DetailPage(this.detail_data, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffe7edf0),
      appBar: AppBar(
        title: const Text("Crypto Tracker App"),
      ),
      body: SingleChildScrollView(
        child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 4))
                ]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(detail_data['symbol'] ?? '',
                      style: const TextStyle(
                          fontSize: 25, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 10),
                Text("Name: ${detail_data['name'] ?? 'N/A'}",
                    style: textStyle()),
                Text("Price(USD): \$${detail_data['price_usd'] ?? 'N/A'}",
                    style: textStyle()),
                Text("Price(BTC): ${detail_data['price_btc'] ?? 'N/A'}",
                    style: textStyle()),
                Text("24H Change: ${detail_data['percent_change_24h'] ?? 'N/A'}%",
                    style: textStyle()),
                Text("1H Change: ${detail_data['percent_change_1h'] ?? 'N/A'}%",
                    style: textStyle()),
                Text("7D Change: ${detail_data['percent_change_7d'] ?? 'N/A'}%",
                    style: textStyle()),
                Text("Market Cap: \$${detail_data['market_cap_usd'] ?? 'N/A'}",
                    style: textStyle()),
                Text("Volume (24H): \$${detail_data['volume24'] ?? 'N/A'}",
                    style: textStyle()),
                Text("Total Supply: ${detail_data['tsupply'] ?? 'N/A'}",
                    style: textStyle()),
                Text("Circulating: ${detail_data['csupply'] ?? 'N/A'}",
                    style: textStyle()),
                Text("Max Supply: ${detail_data['msupply'] ?? 'N/A'}",
                    style: textStyle()),
              ],
            )),
      ),
    );
  }
}

TextStyle textStyle() {
  return const TextStyle(
    fontSize: 18,
    height: 1.8,
  );
}

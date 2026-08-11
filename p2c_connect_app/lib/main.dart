import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const P2CApp());
}

class P2CApp extends StatelessWidget {
  const P2CApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'P2C Connect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const P2CHomePage(),
    );
  }
}

class P2CHomePage extends StatefulWidget {
  const P2CHomePage({super.key});

  @override
  State<P2CHomePage> createState() => _P2CHomePageState();
}

class _P2CHomePageState extends State<P2CHomePage> {
  bool _isBackendConnected = false;
  bool _isLoading = true;
  List<dynamic> _products = [];

  final List<Map<String, String>> _fallbackProducts = [
    {
      'name': 'Organic Tomatoes',
      'farmer': 'Ramesh Kumar',
      'location': 'Vijayawada',
      'price': '₹40 / kg',
      'image': 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400'
    },
    {
      'name': 'Fresh Sona Masoori Rice',
      'farmer': 'Srinivas Rao',
      'location': 'Guntur',
      'price': '₹55 / kg',
      'image': 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400'
    },
    {
      'name': 'Farm Fresh Bananas',
      'farmer': 'Lakshmi Narayana',
      'location': 'Eluru',
      'price': '₹30 / dozen',
      'image': 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400'
    }
  ];

  @override
  void initState() {
    super.initState();
    _fetchBackendData();
  }

  Future<void> _fetchBackendData() async {
    try {
      final statusRes = await http
          .get(Uri.parse('http://localhost:8080/api/status'))
          .timeout(const Duration(seconds: 3));

      if (statusRes.statusCode == 200) {
        final productsRes =
            await http.get(Uri.parse('http://localhost:8080/api/products'));
        setState(() {
          _isBackendConnected = true;
          _products = jsonDecode(productsRes.body);
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint("Backend connection failed: $e");
    }

    setState(() {
      _isBackendConnected = false;
      _products = _fallbackProducts;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[700],
        title: const Row(
          children: [
            Icon(Icons.agriculture, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'P2C Connect',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Chip(
              avatar: Icon(
                _isBackendConnected ? Icons.check_circle : Icons.offline_bolt,
                color: Colors.white,
                size: 18,
              ),
              label: Text(
                _isBackendConnected ? 'Backend Live' : 'Offline Mode',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor:
                  _isBackendConnected ? Colors.green[900] : Colors.orange[800],
            ),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green[800]!, Colors.green[500]!],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Direct Producer to Consumer Marketplace',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Buy fresh crops directly from local farmers with zero middlemen commission.',
                          style: TextStyle(color: Colors.white90, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Featured Farm Produce',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () {
                          setState(() => _isLoading = true);
                          _fetchBackendData();
                        },
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final item = _products[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  item['image'] ??
                                      'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400',
                                  width: 90,
                                  height: 90,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Farmer: ${item['farmer']} (${item['location']})',
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item['price'] ?? '',
                                      style: TextStyle(
                                        color: Colors.green[800],
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          'Ordered ${item['name']} from ${item['farmer']}!'),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green[700],
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Buy Now'),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';

class MarketPrice {
  final String id;
  final String market;
  final String commodity;
  final double pricePerKg;
  final String change;

  MarketPrice({
    required this.id,
    required this.market,
    required this.commodity,
    required this.pricePerKg,
    required this.change,
  });

  factory MarketPrice.fromMap(String id, Map<String, dynamic> data) {
    return MarketPrice(
      id: id,
      market: data['market'] ?? '',
      commodity: data['commodity'] ?? 'Wheat',
      pricePerKg: (data['pricePerKg'] ?? 0.0).toDouble(),
      change: data['change'] ?? '0',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'market': market,
      'commodity': commodity,
      'pricePerKg': pricePerKg,
      'change': change,
    };
  }
}

class MandiService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<MarketPrice>> getMandiPrices() {
    return _db.collection('market_prices').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => MarketPrice.fromMap(doc.id, doc.data())).toList());
  }

  Future<void> updatePrice(String id, String market, double price, String change) {
    return _db.collection('market_prices').doc(id).update({
      'market': market,
      'pricePerKg': price,
      'change': change,
    });
  }

  Future<void> addMarket(String market, double price, String change) {
    return _db.collection('market_prices').add({
      'market': market,
      'commodity': 'Wheat',
      'pricePerKg': price,
      'change': change,
    });
  }
  
  Future<void> deleteMarket(String id) {
    return _db.collection('market_prices').doc(id).delete();
  }

  // Helper to initialize with default data if empty
  Future<void> initializeDefaults() async {
    var snapshot = await _db.collection('market_prices').get();
    if (snapshot.docs.isEmpty) {
      final List<Map<String, dynamic>> defaults = [
        {"market": "Multan", "pricePerKg": 92.0, "change": "+0.5"},
        {"market": "Lahore", "pricePerKg": 94.5, "change": "-0.2"},
        {"market": "Faisalabad", "pricePerKg": 93.0, "change": "+1.1"},
        {"market": "Sargodha", "pricePerKg": 91.5, "change": "+0.3"},
        {"market": "Gujranwala", "pricePerKg": 93.8, "change": "-0.5"},
      ];
      for (var hub in defaults) {
        await addMarket(hub['market'] as String, hub['pricePerKg'] as double, hub['change'] as String);
      }
    }
  }
}

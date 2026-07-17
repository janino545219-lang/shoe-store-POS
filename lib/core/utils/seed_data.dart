import 'package:cloud_firestore/cloud_firestore.dart';

// The catalogue this build ships with. Used to detect stale seed data (any
// previous catalogue) so it can be wiped and replaced with this one.
const _currentCatalogue = [
  'Nike Air Force 1 \'07',
  'Nike Air Max 90',
  'Nike Air Max 97',
  'Nike Dunk Low Retro',
  'Nike Air Jordan 1 Mid',
  'Nike Blazer Mid \'77',
  'Nike Cortez',
  'Nike Pegasus 40',
  'Nike React Infinity Run',
  'Nike ZoomX Vaporfly Next% 3',
];

Future<void> seedProducts() async {
  final db = FirebaseFirestore.instance;
  try {
    final existing = await db.collection('products').get();

    // Already seeded with the current catalogue → nothing to do.
    final existingNames = existing.docs.map((d) => d.data()['name'] as String?).toSet();
    final alreadySeeded = existing.docs.length == _currentCatalogue.length &&
        _currentCatalogue.every(existingNames.contains);
    if (alreadySeeded) return;

    // Wipe all existing products so we can replace with the current catalogue.
    if (existing.docs.isNotEmpty) {
      final delBatch = db.batch();
      for (final doc in existing.docs) {
        delBatch.delete(doc.reference);
      }
      await delBatch.commit();
    }

    final now = Timestamp.now();
    final batch = db.batch();

    final products = [
      {
        'name': 'Nike Air Force 1 \'07',
        'description': 'All-white leather street staple with padded collar and Air cushioning.',
        'category': 'Sneakers',
        'price': 6995.0,
        'cost': 2800.0,
        'stock': 50,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike Air Max 90',
        'description': 'Iconic lifestyle sneaker with visible Air cushioning and a classic silhouette.',
        'category': 'Sneakers',
        'price': 8995.0,
        'cost': 3600.0,
        'stock': 40,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike Air Max 97',
        'description': 'Wave-inspired design with full-length Air cushioning for a bold, comfortable ride.',
        'category': 'Sneakers',
        'price': 9995.0,
        'cost': 4000.0,
        'stock': 35,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike Dunk Low Retro',
        'description': 'Classic basketball-inspired silhouette with premium leather panels.',
        'category': 'Sneakers',
        'price': 7495.0,
        'cost': 3000.0,
        'stock': 45,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike Air Jordan 1 Mid',
        'description': 'Signature mid-top basketball shoe with iconic colour blocking and ankle support.',
        'category': 'Basketball',
        'price': 8495.0,
        'cost': 3400.0,
        'stock': 30,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike Blazer Mid \'77',
        'description': 'Vintage-inspired mid-top with a clean leather upper and retro swoosh.',
        'category': 'Casual',
        'price': 5995.0,
        'cost': 2400.0,
        'stock': 40,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike Cortez',
        'description': 'Retro running-inspired sneaker with a slim leather upper and herringbone sole.',
        'category': 'Sneakers',
        'price': 3995.0,
        'cost': 1600.0,
        'stock': 55,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike Pegasus 40',
        'description': 'Versatile daily trainer with responsive foam and breathable mesh upper.',
        'category': 'Running',
        'price': 7495.0,
        'cost': 3000.0,
        'stock': 40,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike React Infinity Run',
        'description': 'Stable, cushioned trainer designed to help reduce running injuries.',
        'category': 'Running',
        'price': 8295.0,
        'cost': 3300.0,
        'stock': 35,
        'status': 'active',
        'imageUrl': null,
      },
      {
        'name': 'Nike ZoomX Vaporfly Next% 3',
        'description': 'Elite racing shoe with ZoomX foam and a carbon fibre plate for maximum speed.',
        'category': 'Running',
        'price': 13995.0,
        'cost': 5600.0,
        'stock': 15,
        'status': 'active',
        'imageUrl': null,
      },
    ];

    for (final p in products) {
      final ref = db.collection('products').doc();
      batch.set(ref, {
        ...p,
        'id': ref.id,
        'createdAt': now,
        'updatedAt': now,
      });
    }

    await batch.commit();
  } catch (_) {}
}

Future<void> seedUsers() async {
  final db = FirebaseFirestore.instance;

  final users = [
    {
      'uid': 'SOV28jd6P2SQbJsy9JjkFNjOagb2',
      'name': 'Admin',
      'email': 'admin@brewco.ph',
      'role': 'admin',
      'isActive': true,
      'createdAt': Timestamp.now(),
    },
    {
      'uid': '8Gjzf9yTaGfTJk0VrvPeZmQNZwQ2',
      'name': 'Cashier',
      'email': 'cashier@brewco.ph',
      'role': 'cashier',
      'isActive': true,
      'createdAt': Timestamp.now(),
    },
  ];

  for (final user in users) {
    try {
      final uid = user['uid'] as String;
      final doc = await db.collection('users').doc(uid).get();
      if (!doc.exists) {
        await db.collection('users').doc(uid).set(user);
      }
    } catch (_) {}
  }
}

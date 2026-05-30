import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Modellerin yeri
import '../../models/app_user.dart';
import '../../models/coupon.dart';

// YENİ OLUŞTURDUĞUMUZ SAYFAYI İÇE AKTARIYORUZ
import 'create_coupon_screen.dart';

class BusinessDashboardScreen extends StatelessWidget {
  const BusinessDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('İşletme Paneli')),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snap.data!.data() as Map<String, dynamic>?;
          // Eğer data null ise hata vermesin diye kontrol
          if (data == null) {
            return const Center(child: Text('Kullanıcı verisi bulunamadı'));
          }

          final appUser = AppUser.fromMap(uid, data);

          final couponsQuery = FirebaseFirestore.instance
              .collection('coupons')
              .where('ownerId', isEqualTo: uid)
              .orderBy('createdAt', descending: true);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appUser.businessName ?? 'İşletmem',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Kupon kotası: ${appUser.couponQuota}'),
                const SizedBox(height: 16),

                // YENİ KUPON BUTONU
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // HATA ÇIKARAN "const" KELİMESİNİ KALDIRDIK:
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CreateCouponScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEA580C),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Yeni Kupon Oluştur'),
                  ),
                ),

                const SizedBox(height: 16),
                const Text(
                  'Kuponlarım',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: couponsQuery.snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text('Hata: ${snapshot.error}');
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final docs = snapshot.data?.docs ?? [];
                      if (docs.isEmpty) {
                        return const Center(
                          child: Text('Henüz kupon oluşturmadınız'),
                        );
                      }

                      final coupons = docs
                          .map(
                            (d) => Coupon.fromMap(
                              d.id,
                              d.data() as Map<String, dynamic>,
                            ),
                          )
                          .toList();

                      return ListView.builder(
                        itemCount: coupons.length,
                        itemBuilder: (context, index) {
                          final c = coupons[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(c.title),
                              subtitle: Text(
                                '${c.discount} • ${c.usedCount} kullanıldı',
                              ),
                              trailing: c.isActive
                                  ? const Text(
                                      'Aktif',
                                      style: TextStyle(color: Colors.green),
                                    )
                                  : const Text(
                                      'Pasif',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

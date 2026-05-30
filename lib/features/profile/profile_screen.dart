import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../models/app_user.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Oturum bulunamadı')),
      );
    }

    final uid = user.uid;

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snap.hasError) {
          return Scaffold(
            body: Center(child: Text('Hata: ${snap.error}')),
          );
        }

        final data = snap.data?.data() as Map<String, dynamic>?;
        // Data yoksa (yeni kayıt vb.) hata vermesin diye önlem
        if (data == null) {
           return const Scaffold(body: Center(child: Text("Profil yüklenemedi.")));
        }
        
        final appUser = AppUser.fromMap(uid, data);
        final isBusiness = appUser.role.trim() == 'business';

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA), // Daha modern bir gri tonu
          appBar: AppBar(
            title: const Text(
              'Profilim',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                onPressed: () {}, // İleride Ayarlar sayfası
                icon: const Icon(Icons.settings_outlined, color: Colors.black87),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // 1. Üst Kısım: Avatar ve İsim
                _buildProfileHeader(user.email ?? 'Kullanıcı'),
                
                const SizedBox(height: 24),

                // 2. Tasarruf Kartı (Herkese Görünür)
                _buildSavingsCard(appUser.totalSavings, appUser.usedCoupons.length),

                const SizedBox(height: 24),

                // 3. İşletme Paneli (Sadece Patronlara Özel)
                if (isBusiness) 
                  _buildBusinessCard(context, appUser),

                // 4. Genel Menü
                const SizedBox(height: 24),
                _buildMenuOption(
                  icon: Icons.help_outline,
                  title: 'Yardım ve Destek',
                  onTap: () {},
                ),
                _buildMenuOption(
                  icon: Icons.info_outline,
                  title: 'Uygulama Hakkında',
                  onTap: () {},
                ),
                _buildMenuOption(
                  icon: Icons.logout,
                  title: 'Çıkış Yap',
                  color: Colors.red,
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    if (context.mounted) context.go('/login');
                  },
                ),
                
                const SizedBox(height: 20),
                const Text(
                  "v1.0.0 • Seydişehir 42",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget: Profil Başlığı (Avatar + Email)
  Widget _buildProfileHeader(String email) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFEA580C), width: 2),
          ),
          child: const CircleAvatar(
            radius: 40,
            backgroundColor: Color(0xFFFED7AA),
            child: Icon(Icons.person, size: 40, color: Color(0xFFEA580C)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          email.split('@')[0], // Email'in baş kısmını isim gibi göster
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          email,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // Widget: Tasarruf Özeti (Gradient Kart)
  Widget _buildSavingsCard(int savings, int couponCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEA580C), Color(0xFFF97316)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEA580C).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.savings_outlined, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                "Toplam Kazancın",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "₺$savings",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "🎟️ $couponCount kupon kullandın",
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  // Widget: İşletme Kartı (Premium Görünüm)
  Widget _buildBusinessCard(BuildContext context, AppUser user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "İŞLETME PANELİ",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFEA580C),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.businessName ?? "İşletmem",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.store, color: Color(0xFFEA580C)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Kota Bilgisi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Kalan Kota:",
                style: TextStyle(color: Colors.grey[600]),
              ),
              Text(
                "${user.couponQuota} Adet",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (user.couponQuota / 20).clamp(0.0, 1.0), // Örnek 20 üzerinden gösterim
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFEA580C)),
              minHeight: 6,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Butonlar
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Ödeme sayfasına yönlendir (İleride)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Paket satın alma yakında! 🚀')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[100],
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Paket Al"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => context.push('/business'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1C1917), // Koyu siyah/kahve
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Panele Git"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget: Menü Seçeneği
  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = Colors.black87,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
      contentPadding: EdgeInsets.zero,
    );
  }
}
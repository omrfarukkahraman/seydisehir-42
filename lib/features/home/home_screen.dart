import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F4), // stone-50
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- ÜST GRADIENT HEADER ---
              _buildHeader(uid),

              const SizedBox(height: 16),

              // --- 3 KUTULUK İSTATİSTİK ---
              _buildStatsRow(),

              const SizedBox(height: 24),

              // --- 🔥 REKLAM SLIDER (BANNER) ---
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '✨ Haftanın Fırsatları',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1C1917),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _PromoSlider(),

              const SizedBox(height: 24),

              // --- POPÜLER KUPONLAR ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '🔥 Popüler Kuponlar',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1C1917),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildPopularCoupons(),

              const SizedBox(height: 24),

              // --- İŞLETME REKLAM ALANI ---
              _buildBusinessAd(context),

              const SizedBox(height: 24),

              // --- YAKLAŞAN ETKİNLİKLER ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '📅 Yaklaşan Etkinlikler',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1C1917),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildUpcomingEvents(),
            ],
          ),
        ),
      ),
    );
  }

  // --- Header Widget ---
  Widget _buildHeader(String uid) {
    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        int totalSavings = 0;
        int usedCount = 0;

        if (snapshot.hasData && snapshot.data!.data() != null) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          totalSavings = (data['totalSavings'] ?? 0) as int;
          final usedList = data['usedCoupons'] as List<dynamic>?;
          usedCount = usedList?.length ?? 0;
        }

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFEA580C),
                Color(0xFFF97316),
                Color(0xFFEF4444),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Seydişehir 42',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Şehrin fırsatları cebinde!',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.notifications_outlined,
                        color: Colors.white, size: 24),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _HeaderStat(
                        label: 'Toplam Tasarrufun', value: '₺$totalSavings'),
                    Container(
                        height: 40,
                        width: 1,
                        color: Colors.white.withOpacity(0.3)),
                    _HeaderStat(
                        label: 'Kullanılan Kupon',
                        value: '$usedCount',
                        alignRight: true),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _SmallStatCard(
              icon: Icons.local_offer_outlined,
              iconColor: const Color(0xFFEA580C),
              valueStream: FirebaseFirestore.instance
                  .collection('coupons')
                  .where('isActive', isEqualTo: true)
                  .snapshots(),
              valueBuilder: (snap) => snap.data?.docs.length.toString() ?? '-',
              label: 'Aktif Kupon',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SmallStatCard(
              icon: Icons.store_mall_directory_outlined,
              iconColor: const Color(0xFFF97316),
              valueStream: FirebaseFirestore.instance
                  .collection('coupons')
                  .where('isActive', isEqualTo: true)
                  .snapshots(),
              valueBuilder: (snap) {
                final docs = snap.data?.docs ?? [];
                final set =
                    docs.map((d) => d.data()['businessName'] ?? '').toSet();
                set.removeWhere((e) => e.toString().isEmpty);
                return set.length.toString();
              },
              label: 'İşletme',
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: _SmallStaticCard(
              icon: Icons.trending_up,
              iconColor: Colors.green,
              value: '%25',
              label: 'Ort. İndirim',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularCoupons() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('coupons')
          .where('isActive', isEqualTo: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const SizedBox();
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Henüz aktif kampanya yok.'));
        }
        return SizedBox(
          height: 260,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 280,
                child: _PopularCouponCard(data: docs[index].data()),
              );
            },
          ),
        );
      },
    );
  }

  // --- GÜNCELLENMİŞ İŞLETME REKLAM ALANI (BUTON ÇALIŞIYOR) ---
  Widget _buildBusinessAd(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5))
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('İşletmeni Büyüt! 🚀',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('Seydişehir\'de binlerce kişiye anında ulaş.',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7), fontSize: 12)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEA580C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      minimumSize: const Size(0, 36),
                    ),
                    onPressed: () {
                      // --- BİLGİ AL BUTONU AKSİYONU ---
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text("İşletme Başvurusu"),
                          content: const Text(
                            "Seydişehir 42'de yer almak için bize WhatsApp üzerinden ulaşabilirsiniz.\n\n📞 0555 555 55 55",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Kapat"),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("WhatsApp'tan Yaz"),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Bilgi Al'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.storefront, color: Colors.white, size: 60),
          ],
        ),
      ),
    );
  }

  // --- GÜNCELLENMİŞ YAKLAŞAN ETKİNLİKLER ---
  Widget _buildUpcomingEvents() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .where('isActive', isEqualTo: true)
          .limit(3)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const SizedBox();
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Yakında etkinlik yok.'));
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (final doc in docs) ...[
                _EventMiniCard(data: doc.data()),
                const SizedBox(height: 12),
              ]
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// 🔥 OTOMATİK KAYAN BANNER WIDGET'I
// ==========================================
class _PromoSlider extends StatefulWidget {
  const _PromoSlider();

  @override
  State<_PromoSlider> createState() => _PromoSliderState();
}

class _PromoSliderState extends State<_PromoSlider> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  final List<Map<String, String>> _banners = [
    {
      'image': 'https://placehold.co/800x400/EA580C/white?text=Kahve+Festivali',
      'title': 'Kahve Festivali Başlıyor!',
      'subtitle': 'Bu hafta sonu tüm kahvelerde %50 indirim.',
    },
    {
      'image': 'https://placehold.co/800x400/1D4ED8/white?text=Burger+Menu',
      'title': 'Acıkanlara Özel Menü',
      'subtitle': 'Kral Burger\'de 2 Kişilik Menü Sadece 200₺',
    },
    {
      'image': 'https://placehold.co/800x400/10B981/white?text=Yeni+Sezon',
      'title': 'Kış Sezonu Açıldı',
      'subtitle': 'Moda Giyim\'de %30 indirim fırsatını kaçırma.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_currentPage < _banners.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (int page) {
              setState(() => _currentPage = page);
            },
            itemCount: _banners.length,
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: NetworkImage(banner['image']!),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        banner['title']!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        banner['subtitle']!,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 8,
              width: _currentPage == index ? 24 : 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? const Color(0xFFEA580C)
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// --- YARDIMCI WIDGET'LAR ---

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final bool alignRight;

  const _HeaderStat(
      {required this.label, required this.value, this.alignRight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _SmallStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Stream<QuerySnapshot<Map<String, dynamic>>> valueStream;
  final String Function(AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>>)
      valueBuilder;
  final String label;

  const _SmallStatCard(
      {required this.icon,
      required this.iconColor,
      required this.valueStream,
      required this.valueBuilder,
      required this.label});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: valueStream,
      builder: (context, snapshot) {
        final value = valueBuilder(snapshot);
        return _SmallStaticCard(
            icon: icon, iconColor: iconColor, value: value, label: label);
      },
    );
  }
}

class _SmallStaticCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _SmallStaticCard(
      {super.key,
      required this.icon,
      required this.iconColor,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1C1917))),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF78716C)),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _PopularCouponCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _PopularCouponCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final businessName = data['businessName'] ?? 'İşletme';
    final title = data['title'] ?? '';
    final discount = data['discount'] ?? '';
    final imageUrl =
        data['imageUrl'] ?? 'https://placehold.co/600x400/png?text=Firsat';
    final category = data['category'] ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.broken_image,
                            color: Colors.grey))),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: const Color(0xFFEA580C),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(discount,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(category,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(businessName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventMiniCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _EventMiniCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final title = data['title'] ?? '';
    final date = data['date'];
    final imageUrl =
        data['imageUrl'] ?? 'https://placehold.co/200x200?text=Event';

    String dateText = '';
    if (date is Timestamp) {
      final d = date.toDate();
      dateText = '${d.day}.${d.month}.${d.year}';
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 5,
              offset: const Offset(0, 2))
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(imageUrl,
                width: 80, // RESİM BÜYÜTÜLDÜ (Okunurluk için)
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                    width: 80, height: 80, color: Colors.grey.shade200)),
          ),
          const SizedBox(width: 16), // Boşluk artırıldı
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16), // Font büyütüldü
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 14, color: Color(0xFFEA580C)), // İkon turuncu yapıldı
                    const SizedBox(width: 6),
                    Text(dateText,
                        style:
                            const TextStyle(fontSize: 13, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
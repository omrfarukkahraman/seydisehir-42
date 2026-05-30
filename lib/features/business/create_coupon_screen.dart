// Dosya Konumu: lib/features/business/create_coupon_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CreateCouponScreen extends StatefulWidget {
  const CreateCouponScreen({super.key});

  @override
  State<CreateCouponScreen> createState() => _CreateCouponScreenState();
}

class _CreateCouponScreenState extends State<CreateCouponScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form Kontrolcüleri
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();

  // Varsayılan Değerler
  String _selectedCategory = 'Kafeler';
  DateTime? _selectedDate;
  bool _isLoading = false;

  final List<String> _categories = [
    'Kafeler',
    'Restoran',
    'Moda',
    'Market',
    'Hizmet',
    'Diğer',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  // Tarih Seçici
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)), // Varsayılan 1 hafta sonra
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // Kuponu Kaydetme İşlemi (Transaction ile güvenli)
  Future<void> _submitCoupon() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen son kullanma tarihi seçin')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final firestore = FirebaseFirestore.instance;

      // Transaction başlat (Kota düşme ve kupon ekleme aynı anda)
      await firestore.runTransaction((transaction) async {
        // 1. Kullanıcı verisini oku (Kota kontrolü için)
        final userRef = firestore.collection('users').doc(uid);
        final userSnap = await transaction.get(userRef);

        if (!userSnap.exists) throw Exception("Kullanıcı bulunamadı");

        final data = userSnap.data()!;
        final currentQuota = (data['couponQuota'] ?? 0) as int;
        final businessName = data['businessName'] ?? 'İşletme';
        // Adres ve telefon user profilinden çekilebilir
        final address = "Seydişehir Merkez";
        final phone = "0555 555 55 55";

        // KOTA KONTROLÜ
        if (currentQuota <= 0) {
          throw Exception("Kupon kotanız yetersiz! Lütfen paket satın alın.");
        }

        // 2. Yeni Kupon Dokümanı Oluştur
        final newCouponRef = firestore.collection('coupons').doc();

        // 3. Verileri Hazırla
        final couponData = {
          'ownerId': uid,
          'businessId': uid,
          'businessName': businessName,
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'discount': '%${_discountCtrl.text.trim().replaceAll("%", "")}',
          'category': _selectedCategory,
          'imageUrl':
              'https://placehold.co/600x400/png?text=${_titleCtrl.text.split(" ").first}', // Demo resim
          'address': address,
          'phone': phone,
          'createdAt': FieldValue.serverTimestamp(),
          'validUntil': Timestamp.fromDate(_selectedDate!),
          'usedCount': 0,
          'isActive': true,
        };

        // 4. Yazma İşlemleri
        transaction.set(newCouponRef, couponData);
        transaction.update(userRef, {
          'couponQuota': FieldValue.increment(-1), // Kotadan 1 düş
        });
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kupon başarıyla oluşturuldu! 🚀'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop(); // Sayfayı kapat
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString().replaceAll("Exception:", "")}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Kampanya Oluştur')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Bilgilendirme Kartı
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text("Bu işlem kotanızdan 1 adet düşecektir."),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Başlık
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kampanya Başlığı',
                  hintText: 'Örn: Tüm Kahvelerde %20 İndirim',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Başlık giriniz' : null,
              ),
              const SizedBox(height: 16),

              // Açıklama
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Kampanya Detayları',
                  hintText: 'Örn: Pazartesi günleri geçerlidir...',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Açıklama giriniz' : null,
              ),
              const SizedBox(height: 16),

              // İndirim Oranı & Kategori (Yan yana)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _discountCtrl,
                      // İndirim input alanı dekorasyonu:
                      decoration: const InputDecoration(
                        labelText: 'İndirim Oranı',
                        hintText: '20',
                        prefixText:
                            '%', // <-- KULLANICI YAZARKEN BAŞINDA % GÖRÜR
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v!.isEmpty ? 'Giriniz' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      // DÜZELTME: 'value' yerine 'initialValue' ve 'key' kullanıldı.
                      key: ValueKey(_selectedCategory),
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(),
                      ),
                      items: _categories.map((c) {
                        return DropdownMenuItem(value: c, child: Text(c));
                      }).toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tarih Seçimi
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Son Kullanma Tarihi',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _selectedDate == null
                        ? 'Tarih Seçiniz'
                        : '${_selectedDate!.day}.${_selectedDate!.month}.${_selectedDate!.year}',
                    style: TextStyle(
                      color: _selectedDate == null ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Kaydet Butonu
              ElevatedButton(
                onPressed: _isLoading ? null : _submitCoupon,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEA580C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'KAMPANYAYI YAYINLA',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

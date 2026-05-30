// DOSYA: lib/features/events/events_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F4),
      appBar: AppBar(
        title: const Text(
          'Etkinlikler',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('events')
            .orderBy('date', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Henüz yaklaşan bir etkinlik yok."),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;
              return _EventCard(id: id, data: data);
            },
          );
        },
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;

  const _EventCard({required this.id, required this.data});

  @override
  Widget build(BuildContext context) {
    final title = data['title'] ?? 'Etkinlik';
    final description = data['description'] ?? '';
    final imageUrl = data['imageUrl'] ?? 'https://placehold.co/600x300';
    final location = data['location'] ?? 'Seydişehir';
    final attendees = data['attendees'] ?? 0;
    
    // Katılanların listesini al
    final List joinedUsers = data['joinedUsers'] ?? [];
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final bool hasJoined = joinedUsers.contains(currentUserId);

    final Timestamp? timestamp = data['date'];
    final DateTime date = timestamp?.toDate() ?? DateTime.now();
    
    const months = [
      '', 'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 
      'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'
    ];
    final monthStr = months[date.month];
    final dayStr = date.day.toString();
    final timeStr = "${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}";

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Resim ve Tarih
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        dayStr,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEA580C),
                        ),
                      ),
                      Text(
                        monthStr,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1C1917),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(location, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(timeStr, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF4B5563), height: 1.4),
                ),
                const SizedBox(height: 16),
                
                // Alt Kısım
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.group, color: Color(0xFFEA580C)),
                        const SizedBox(width: 8),
                        Text(
                          "$attendees Katılımcı",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1C1917),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: hasJoined 
                        ? null // Zaten katılmışsa buton çalışmaz
                        : () {
                          if (currentUserId == null) return;
                          
                          // Transaction ile güvenli artırma
                          FirebaseFirestore.instance.runTransaction((transaction) async {
                            final docRef = FirebaseFirestore.instance.collection('events').doc(id);
                            transaction.update(docRef, {
                              'attendees': FieldValue.increment(1),
                              'joinedUsers': FieldValue.arrayUnion([currentUserId])
                            });
                          });
                            
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Etkinliğe katıldınız! 🎉')),
                          );
                        },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasJoined ? Colors.green : const Color(0xFF1C1917),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.green.withOpacity(0.8),
                        disabledForegroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(hasJoined ? 'Katıldın ✓' : 'Katıl'),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
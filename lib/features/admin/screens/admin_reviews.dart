import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_worker_review_detail.dart';

class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({super.key});

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  bool _sortDesc = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Đánh giá Worker', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _sortDesc = !_sortDesc),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF1BA39C), minimumSize: const Size(double.infinity, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              icon: const Icon(Icons.swap_vert),
              label: Text('Sắp xếp sao: ${_sortDesc ? "Giảm dần" : "Tăng dần"}'),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'worker').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF1BA39C)));

                var workers = snapshot.data!.docs.map((d) => {'id': d.id, ...d.data() as Map<String, dynamic>}).toList();

                workers.sort((a, b) {
                  double r1 = (a['rating'] ?? 5.0).toDouble();
                  double r2 = (b['rating'] ?? 5.0).toDouble();
                  return _sortDesc ? r2.compareTo(r1) : r1.compareTo(r2);
                });

                return ListView.builder(
                  itemCount: workers.length,
                  itemBuilder: (context, index) {
                    final worker = workers[index];
                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WorkerReviewDetailScreen(workerId: worker['id']))),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(worker['fullName'] ?? 'Người dùng ẩn danh', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.star, color: Colors.amber, size: 16),
                                      Text(' ${(worker['rating'] ?? 5.0).toStringAsFixed(1)} ', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text('(${worker['reviewCount'] ?? 0} lượt đánh giá)', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                    ],
                                  )
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          ],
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
  }
}
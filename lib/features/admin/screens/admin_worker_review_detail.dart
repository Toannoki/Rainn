import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerReviewDetailScreen extends StatelessWidget {
  final String workerId;
  const WorkerReviewDetailScreen({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Chi tiết đánh giá', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('users').doc(workerId).get(),
        builder: (context, workerSnap) {
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('reviews').where('workerId', isEqualTo: workerId).snapshots(),
            builder: (context, reviewSnap) {
              if (!workerSnap.hasData || !reviewSnap.hasData) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF1BA39C)));
              }

              final worker = workerSnap.data!.data() as Map<String, dynamic>?;
              final reviews = reviewSnap.data!.docs;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(Icons.account_circle, size: 60, color: Color(0xFF1BA39C)),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(worker?['fullName'] ?? 'N/A', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                Text(' ${(worker?['rating'] ?? 5.0).toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(' (${reviews.length} đánh giá)', style: const TextStyle(color: Colors.grey)),
                              ],
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text('Lời đánh giá từ khách hàng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  ),
                  Expanded(
                    child: reviews.isEmpty
                        ? const Center(child: Text('Worker này chưa có đánh giá nào'))
                        : ListView.builder(
                      itemCount: reviews.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        final rev = reviews[index].data() as Map<String, dynamic>;
                        return Container(
                          // Sửa lỗi backgroundColor bằng cách đưa màu nền vào nội dung BoxDecoration hợp lệ
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(15),
                          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                // Sửa lỗi justifyContent và JustifyBetween thành MainAxisAlignment của Flutter
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(rev['clientName'] ?? 'Khách hàng ẩn danh', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Row(children: List.generate(rev['rating'] ?? 5, (i) => const Icon(Icons.star, color: Colors.amber, size: 12))),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(rev['comment'] ?? 'Không có nội dung', style: const TextStyle(color: Color(0xFF555555), height: 1.3)),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                ],
              );
            },
          );
        },
      ),
    );
  }
}
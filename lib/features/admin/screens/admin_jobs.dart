import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminJobsManagement extends StatelessWidget {
  const AdminJobsManagement({super.key});

  void _handleDeleteJob(BuildContext context, String jobId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa yêu cầu công việc này không? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('jobs').doc(jobId).delete();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Xóa bài', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusStyle(String? status) {
    switch (status) {
      case 'pending':
        return {'color': const Color(0xFFFF9500), 'text': 'Đang chờ', 'bg': const Color(0xFFFFF9F0)};
      case 'accepted':
        return {'color': const Color(0xFF007AFF), 'text': 'Đã nhận', 'bg': const Color(0xFFF0F7FF)};
      case 'completed':
        return {'color': const Color(0xFF1BA39C), 'text': 'Hoàn thành', 'bg': const Color(0xFFF0FAF9)};
      default:
        return {'color': Colors.grey, 'text': 'N/A', 'bg': const Color(0xFFF5F5F5)};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Quản lý bài đăng việc', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('jobs').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF1BA39C)));

          final jobs = snapshot.data!.docs;
          if (jobs.isEmpty) return const Center(child: Text('Chưa có bài đăng nào trên hệ thống'));

          return ListView.builder(
            itemCount: jobs.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final jobDoc = jobs[index];
              final job = jobDoc.data() as Map<String, dynamic>;
              final statusStyle = _getStatusStyle(job['status']);

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04), // Sửa lỗi cảnh báo deprecated withOpacity
                      blurRadius: 4,
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      // Sửa lỗi Undefined name 'JustifyBetween' thành MainAxisAlignment chuẩn của Flutter
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                job['subService'] ?? 'Dịch vụ không tên',
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1BA39C)),
                              ),
                              Text(job['groupService'] ?? 'Danh mục chung', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: statusStyle['bg'], borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            statusStyle['text'],
                            style: TextStyle(color: statusStyle['color'], fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF1BA39C)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(job['address'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 16, color: Colors.grey),
                        const SizedBox(width: 10),
                        Text('${job['workDate'] ?? ''} • ${job['workTime'] ?? ''}'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.wallet_outlined, size: 16, color: Colors.orange),
                        const SizedBox(width: 10),
                        Text(
                          job['price'] == 'Thương lượng' ? 'Thương lượng' : '${job['price']} VNĐ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      // Sửa lỗi layout justifyContent dòng 104 sang hệ thống MainAxisAlignment
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '📅 ${job['createdAt'] != null ? (job['createdAt'] as Timestamp).toDate().toLocal().toString().substring(0, 10) : 'Vừa xong'}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        TextButton.icon(
                          onPressed: () => _handleDeleteJob(context, jobDoc.id),
                          icon: const Icon(Icons.delete_sweep, color: Colors.red, size: 18),
                          label: const Text('Xóa bài', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                        )
                      ],
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageUsers extends StatefulWidget {
  const ManageUsers({super.key});

  @override
  State<ManageUsers> createState() => _ManageUsersState();
}

class _ManageUsersState extends State<ManageUsers> {
  String _currentTab = 'client';

  Future<void> _toggleUserStatus(String uid, String currentStatus) async {
    String newStatus = currentStatus == 'locked' ? 'active' : 'locked';
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'status': newStatus,
    });
  }

  void _handleDelete(BuildContext context, String uid) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cảnh báo'),
        content: const Text('Hành động này sẽ xóa vĩnh viễn tài khoản. Tiếp tục?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(uid).delete();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Xóa vĩnh viễn', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Quản lý tài khoản', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                _buildTabBtn('client', 'Khách hàng'),
                const SizedBox(width: 10),
                _buildTabBtn('worker', 'Thợ (Worker)'),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: _currentTab).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF1BA39C)));

                final users = snapshot.data!.docs;
                if (users.isEmpty) return const Center(child: Text('Danh sách trống.'));

                return ListView.builder(
                  itemCount: users.length,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    final userDoc = users[index];
                    final user = userDoc.data() as Map<String, dynamic>;
                    bool isLocked = user['status'] == 'locked';

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: isLocked ? Colors.grey[300] : const Color(0xFFE0F2F1),
                            child: Icon(Icons.person, color: isLocked ? Colors.grey : const Color(0xFF1BA39C)),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user['fullName'] ?? 'Chưa cập nhật tên', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text(user['email'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: isLocked ? Colors.red : Colors.green)),
                                    const SizedBox(width: 6),
                                    Text(isLocked ? 'Đã khóa' : 'Đang hoạt động', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                )
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(isLocked ? Icons.lock : Icons.lock_open, color: isLocked ? Colors.red : const Color(0xFF1BA39C)),
                            onPressed: () => _toggleUserStatus(userDoc.id, user['status'] ?? 'active'),
                          ),
                          IconButton(
                            // Loại bỏ hằng số const tĩnh sai vị trí đầu lệnh và sửa sang Icons.delete_outline chuẩn Flutter
                            icon: const Icon(Icons.delete_outline, color: Colors.grey),
                            onPressed: () => _handleDelete(context, userDoc.id),
                          ),
                        ],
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

  Widget _buildTabBtn(String key, String label) {
    bool isActive = _currentTab == key;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentTab = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF1BA39C) : const Color(0xFFF0F2F5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: isActive ? Colors.white : Colors.grey[600], fontSize: 13)),
        ),
      ),
    );
  }
}
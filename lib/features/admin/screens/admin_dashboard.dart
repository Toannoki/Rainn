import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text('Bạn muốn đăng xuất khỏi quyền Admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Đăng xuất',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Rainn Admin Panel',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1BA39C),
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Color(0xFFFF2D55),
              size: 26,
            ),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRealtimeStats(),
            const SizedBox(height: 25),

            const Text(
              "Quản lý hệ thống",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),

            const SizedBox(height: 15),

            _buildAdminGrid(context),
          ],
        ),
      ),
    );
  }

  Widget _buildRealtimeStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .snapshots(),
      builder: (context, userSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('jobs')
              .snapshots(),
          builder: (context, jobSnap) {
            int userCount = userSnap.data?.size ?? 0;
            int jobCount = jobSnap.data?.size ?? 0;

            return Row(
              children: [
                _statCard(
                  'Thành viên',
                  '$userCount',
                  Icons.people_outline,
                  Colors.blue,
                ),

                const SizedBox(width: 15),

                _statCard(
                  'Công việc',
                  '$jobCount',
                  Icons.work_outline,
                  Colors.orange,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _statCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 30,
            ),

            const SizedBox(height: 10),

            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminGrid(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Quản lý tài khoản',
        'icon': Icons.people,
        'route': '/admin/users',
        'color': const Color(0xFF1BA39C),
      },
      {
        'title': 'Quản lý danh mục',
        'icon': Icons.grid_view,
        'route': '/admin/categories',
        'color': Colors.orange,
      },
      {
        'title': 'Quản lý dịch vụ',
        'icon': Icons.build,
        'route': '/admin/services',
        'color': Colors.indigo,
      },
      {
        'title': 'Đánh giá Worker',
        'icon': Icons.star_border,
        'route': '/admin/reviews',
        'color': Colors.amber,
      },
      {
        'title': 'Quản lý bài đăng',
        'icon': Icons.list_alt,
        'route': '/admin/jobs',
        'color': Colors.green,
      },
      {
        'title': 'Báo cáo doanh thu',
        'icon': Icons.bar_chart,
        'route': '/admin/analytics',
        'color': Colors.pink,
      },
      {
        'title': 'Cấu hình hệ thống',
        'icon': Icons.settings,
        'route': '/admin/settings',
        'color': Colors.grey,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 1.1,
      ),
      itemCount: menuItems.length,
      itemBuilder: (context, index) {
        final item = menuItems[index];

        return InkWell(
          onTap: () => context.push(item['route']),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                )
              ],
              border: Border.all(
                color: (item['color'] as Color)
                    .withOpacity(0.15),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor:
                  (item['color'] as Color)
                      .withOpacity(0.1),
                  child: Icon(
                    item['icon'] as IconData,
                    color: item['color'] as Color,
                    size: 28,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  item['title'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
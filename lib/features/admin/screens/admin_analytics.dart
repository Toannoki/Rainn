import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  String _formatMoney(double amount) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Báo cáo & Thống kê', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('jobs').snapshots(),
        builder: (context, jobSnapshot) {
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, userSnapshot) {
              if (!jobSnapshot.hasData || !userSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF1BA39C)));
              }

              double totalRevenue = 0;
              int completedJobs = 0;
              int pendingJobs = 0;
              int totalUsers = userSnapshot.data!.size;

              for (var doc in jobSnapshot.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                String status = data['status'] ?? '';
                if (status == 'completed') {
                  completedJobs++;
                  if (data['price'] != null) {
                    String priceStr = data['price'].toString().replaceAll(RegExp(r'[^0-9]'), '');
                    double? priceNum = double.tryParse(priceStr);
                    if (priceNum != null) totalRevenue += priceNum;
                  }
                } else if (status == 'pending') {
                  pendingJobs++;
                }
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1BA39C),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        children: [
                          // Sửa lỗi whiteAtext thành Colors.white70 hoặc Colors.white vặn chỉnh chữ
                          const Text('Tổng giao dịch hoàn thành', style: TextStyle(color: Colors.white70, fontSize: 14)),
                          const SizedBox(height: 10),
                          Text(_formatMoney(totalRevenue), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          // Sửa cảnh báo deprecation bằng cách sử dụng .withValues
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.trending_up, color: Colors.white, size: 16),
                                Text(' +12% tháng này', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      childAspectRatio: 1.2,
                      children: [
                        _buildStatBox('$completedJobs', 'Đơn xong', Icons.work_history, const Color(0xFF2196F3), const Color(0xFFE3F2FD)),
                        _buildStatBox('$pendingJobs', 'Đang chờ', Icons.lock_clock, const Color(0xFFFF9800), const Color(0xFFFFF3E0)),
                        _buildStatBox('$totalUsers', 'Thành viên', Icons.supervised_user_circle, const Color(0xFF9C27B0), const Color(0xFFF3E5F5)),
                        _buildStatBox('100%', 'Hệ thống ổn định', Icons.gpp_good, const Color(0xFF4CAF50), const Color(0xFFE8F5E9)),
                      ],
                    ),
                    const SizedBox(height: 25),
                    // Sửa lỗi #333333 thành Color(0xFF333333) chuẩn cấu trúc Flutter
                    const Text('Hoạt động trong tuần', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                    const SizedBox(height: 15),
                    Container(
                      height: 200,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 100,
                          barTouchData: BarTouchData(enabled: false),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  List<String> days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(days[value.toInt() % 7], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  );
                                },
                              ),
                            ),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          barGroups: [40, 70, 55, 90, 65, 85, 100].asMap().entries.map((e) {
                            return BarChartGroupData(x: e.key, barRods: [
                              BarChartRodData(toY: e.value.toDouble(), color: const Color(0xFF1BA39C), width: 14, borderRadius: BorderRadius.circular(7))
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatBox(String num, String label, IconData icon, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          // Sửa lỗi định dạng màu sắc hệ HEX chữ tại dòng 159
          Text(num, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}
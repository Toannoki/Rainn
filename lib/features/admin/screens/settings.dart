import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _commissionController = TextEditingController();
  final _minWithdrawController = TextEditingController();
  final _hotlineController = TextEditingController();
  bool _isMaintenance = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance.collection('system').doc('config').get().then((doc) {
      if (doc.exists) {
        setState(() {
          _commissionController.text = doc.data()?['commissionRate']?.toString() ?? '10';
          _minWithdrawController.text = doc.data()?['minWithdraw']?.toString() ?? '50000';
          _hotlineController.text = doc.data()?['hotline'] ?? '1900xxxx';
          _isMaintenance = doc.data()?['isMaintenance'] ?? false;
        });
      }
    });
  }

  Future<void> _handleSave() async {
    setState(() => _saving = true);
    await FirebaseFirestore.instance.collection('system').doc('config').set({
      'commissionRate': double.tryParse(_commissionController.text) ?? 10.0,
      'minWithdraw': int.tryParse(_minWithdrawController.text) ?? 50000,
      'hotline': _hotlineController.text.trim(),
      'isMaintenance': _isMaintenance,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã lưu cài đặt hệ thống!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Cấu hình hệ thống', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
        actions: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: ElevatedButton(
              onPressed: _saving ? null : _handleSave,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE0F2F1)),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Lưu', style: TextStyle(color: Color(0xFF1BA39C), fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tài chính & Hoa hồng', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                const Text('Phần trăm phí dịch vụ (%)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(controller: _commissionController, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder(), prefixIcon: Icon(Icons.percent))),
                const SizedBox(height: 15),
                const Text('Số tiền rút tối thiểu (VNĐ)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(controller: _minWithdrawController, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder(), prefixIcon: Icon(Icons.account_balance_wallet_outlined))),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Hỗ trợ & Liên hệ', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                const Text('Số điện thoại Hotline', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(controller: _hotlineController, keyboardType: TextInputType.phone, decoration: const InputDecoration(border: OutlineInputBorder(), prefixIcon: Icon(Icons.call_outlined))),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: SwitchListTile(
              title: const Text("Chế độ bảo trì", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text("Khi bật, ứng dụng Client sẽ tạm ngưng chức năng đặt đơn hàng."),
              value: _isMaintenance,
              activeThumbColor: Colors.red,
              activeTrackColor: Colors.red.withValues(alpha: 0.3),
              onChanged: (val) => setState(() => _isMaintenance = val),
            ),
          ),
        ],
      ),
    );
  }
}
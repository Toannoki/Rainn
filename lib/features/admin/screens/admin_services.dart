import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageServices extends StatefulWidget {
  const ManageServices({super.key});

  @override
  State<ManageServices> createState() => _ManageServicesState();
}

class _ManageServicesState extends State<ManageServices> {
  String? _selectedCategoryId;
  final _serviceController = TextEditingController();
  String? _editServiceId;

  // Thêm hoặc cập nhật dịch vụ con vào Firestore
  Future<void> _handleSaveService() async {
    if (_serviceController.text.trim().isEmpty || _selectedCategoryId == null) return;

    if (_editServiceId != null) {
      await FirebaseFirestore.instance.collection('services').doc(_editServiceId).update({
        'name': _serviceController.text.trim(),
        'categoryId': _selectedCategoryId,
      });
    } else {
      await FirebaseFirestore.instance.collection('services').add({
        'name': _serviceController.text.trim(),
        'categoryId': _selectedCategoryId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    _resetForm();
  }

  void _resetForm() {
    _serviceController.clear();
    _editServiceId = null;
    Navigator.pop(context);
  }

  void _showServiceModal({String? id, String? initialName}) {
    _editServiceId = id;
    if (initialName != null) _serviceController.text = initialName;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _editServiceId != null ? 'Sửa dịch vụ chi tiết' : 'Thêm dịch vụ chi tiết',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _serviceController,
                decoration: InputDecoration(
                  hintText: 'Tên dịch vụ (VD: Sửa bo mạch máy giặt)...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleSaveService,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1BA39C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('LƯU LẠI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              TextButton(onPressed: _resetForm, child: const Text('Đóng', style: TextStyle(color: Colors.grey)))
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Quản lý dịch vụ chi tiết', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
      ),
      body: Column(
        children: [
          // 1. Danh sách chọn Danh mục chính phía trên
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            height: 65,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('categories').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: LinearProgressIndicator(color: Color(0xFF1BA39C)));
                final cats = snap.data!.docs;

                if (cats.isEmpty) return const Center(child: Text('Chưa có danh mục nào'));

                // Tự động chọn danh mục đầu tiên nếu chưa chọn
                if (_selectedCategoryId == null && cats.isNotEmpty) {
                  _selectedCategoryId = cats[0].id;
                }

                return ListView.builder(
                  // Sửa lỗi horizontal sai cú pháp bằng scrollDirection chuẩn Flutter
                  scrollDirection: Axis.horizontal,
                  itemCount: cats.length,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemBuilder: (context, idx) {
                    final catDoc = cats[idx];
                    final catData = catDoc.data() as Map<String, dynamic>;
                    bool isSelected = _selectedCategoryId == catDoc.id;

                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(catData['name'] ?? ''),
                        selected: isSelected,
                        selectedColor: const Color(0xFF1BA39C),
                        backgroundColor: const Color(0xFFF0F2F5),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF666666),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _selectedCategoryId = catDoc.id);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // 2. Danh sách hiển thị các dịch vụ con tương ứng
          Expanded(
            child: _selectedCategoryId == null
                ? const Center(child: Text('Vui lòng chọn một danh mục chính'))
                : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('services')
                  .where('categoryId', isEqualTo: _selectedCategoryId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF1BA39C)));
                final services = snapshot.data!.docs;

                if (services.isEmpty) {
                  return const Center(
                    child: Text('Danh mục này chưa có dịch vụ chi tiết', style: TextStyle(color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  itemCount: services.length,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemBuilder: (context, index) {
                    final serviceDoc = services[index];
                    // Ép kiểu Map để loại bỏ lỗi truy cập dữ liệu động
                    final serviceData = serviceDoc.data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0F2F1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            // Sửa đổi Ionicons bị lỗi sang Icons mặc định của hệ thống
                            child: const Icon(Icons.grid_view, color: Color(0xFF1BA39C), size: 20),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              serviceData['name'] ?? '',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF333333)),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                            onPressed: () => _showServiceModal(id: serviceDoc.id, initialName: serviceData['name']),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                            onPressed: () {
                              FirebaseFirestore.instance.collection('services').doc(serviceDoc.id).delete();
                            },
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_selectedCategoryId != null) {
            _showServiceModal();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Vui lòng đợi hệ thống nạp danh mục chính!')),
            );
          }
        },
        backgroundColor: const Color(0xFF1BA39C),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
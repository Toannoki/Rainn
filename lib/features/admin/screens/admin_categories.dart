import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  final _nameController = TextEditingController();
  String? _editId;

  Future<void> _handleSave() async {
    if (_nameController.text.trim().isEmpty) return;

    if (_editId != null) {
      await FirebaseFirestore.instance.collection('categories').doc(_editId).update({
        'name': _nameController.text.trim(),
      });
    } else {
      await FirebaseFirestore.instance.collection('categories').add({
        'name': _nameController.text.trim(),
        'icon': 'https://placeholder.com/icon.png',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    _resetForm();
  }

  void _resetForm() {
    _nameController.clear();
    _editId = null;
    Navigator.pop(context);
  }

  void _showFormModal({String? id, String? initialName}) {
    _editId = id;
    if (initialName != null) _nameController.text = initialName;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        // Sửa lỗi EdgeInsets.boxInsets thành MediaQuery để tránh crash giao diện khi hiện bàn phím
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
                _editId != null ? 'Sửa danh mục' : 'Thêm mới',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Tên danh mục...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1BA39C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Quản lý Danh mục', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Color(0xFF1BA39C), size: 32),
            onPressed: () => _showFormModal(),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('categories').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF1BA39C)));

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              return Container(
                // Đưa border vào BoxDecoration để giải quyết lỗi khai báo sai tham số named parameter
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFF9F9F9))),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                    const SizedBox(width: 15),
                    Expanded(child: Text(doc['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
                    IconButton(
                      // Sửa đổi create_outline thành mẫu Icons.edit chuẩn
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showFormModal(id: doc.id, initialName: doc['name']),
                    ),
                    IconButton(
                      // Sửa đổi trash_outline thành mẫu Icons.delete_outline chuẩn
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        FirebaseFirestore.instance.collection('categories').doc(doc.id).delete();
                      },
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
}
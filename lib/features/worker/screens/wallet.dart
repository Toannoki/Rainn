import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _amountController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNoController = TextEditingController();
  final _ownerController = TextEditingController();

  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
  double _balance = 0; 
  bool _isSubmitting = false;

  String _activeFilter = 'all';

  @override
  void initState() {
    super.initState();
    _listenToWalletData();
  }

  void _listenToWalletData() {
    if (_currentUserId.isEmpty) return;

    FirebaseFirestore.instance
        .collection('users')
        .doc(_currentUserId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists && mounted) {
        setState(() {
          _balance = double.tryParse(snapshot.data() != null ? (snapshot.data() as Map<String, dynamic>)['balance'].toString() : '0') ?? 0;
        });
      }
    });
  }

  Future<void> _submitWithdrawRequest() async {
    final int? amount = int.tryParse(_amountController.text.trim());
    final String bankName = _bankNameController.text.trim();
    final String accountNo = _accountNoController.text.trim();
    final String accountOwner = _ownerController.text.trim().toUpperCase();

    if (amount == null || amount < 50000) {
      _showSnackBar("Số tiền rút tối thiểu là 50,000đ", isError: true);
      return;
    }
    if (amount > _balance) {
      _showSnackBar("Số dư tài khoản không đủ để thực hiện.", isError: true);
      return;
    }

    if (bankName.isEmpty || accountNo.isEmpty || accountOwner.isEmpty) {
      _showSnackBar("Vui lòng nhập đầy đủ thông tin ngân hàng.", isError: true);
      return;
    }

    if (accountNo.length < 9 || accountNo.length > 16) {
      _showSnackBar("Số tài khoản ngân hàng không hợp lệ.", isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    await Future.delayed(const Duration(milliseconds: 1500));

    try {
      final batch = FirebaseFirestore.instance.batch();

      final withdrawRef = FirebaseFirestore.instance.collection('withdrawals').doc();
      batch.set(withdrawRef, {
        'userId': _currentUserId,
        'userName': FirebaseAuth.instance.currentUser?.displayName ?? "Worker",
        'amount': amount,
        'bankName': bankName,
        'accountNo': accountNo,
        'accountOwner': accountOwner,
        'status': 'success',
        'createdAt': FieldValue.serverTimestamp(),
      });

      final transactionRef = FirebaseFirestore.instance.collection('transactions').doc();
      batch.set(transactionRef, {
        'userId': _currentUserId,
        'jobTitle': 'Rút tiền về t/k $bankName ($accountNo)',
        'amount': amount,
        'type': 'withdraw',
        'status': 'success',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Cập nhật và khấu trừ số dư trực tiếp của tài khoản
      final userRef = FirebaseFirestore.instance.collection('users').doc(_currentUserId);
      batch.update(userRef, {'balance': _balance - amount});

      await batch.commit();

      if (mounted) {
        Navigator.pop(context); // Đóng BottomSheet
        _showSuccessDialog(bankName, accountNo, amount); // Hiện hộp thoại thành công đẹp mắt
        _clearFormFields();
      }
    } catch (e) {
      _showSnackBar("Đã xảy ra lỗi hệ thống, vui lòng thử lại.", isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSuccessDialog(String bank, String account, int amount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF1BA39C), size: 60),
            SizedBox(height: 10),
            Text('Giao dịch thành công', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hệ thống ngân hàng đối tác đã xử lý hoàn tất giao dịch rút tiền của bạn.', style: TextStyle(color: Colors.grey, fontSize: 13), textAlign: TextAlign.center),
            const Divider(height: 25),
            _buildDetailRow('Ngân hàng:', bank),
            _buildDetailRow('Số tài khoản:', account),
            _buildDetailRow('Số tiền:', '${NumberFormat("#,###").format(amount)}đ', isBold: true),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1BA39C),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('ĐỒNG Ý', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w500, fontSize: 14, color: const Color(0xFF333333))),
        ],
      ),
    );
  }

  void _clearFormFields() {
    _amountController.clear();
    _bankNameController.clear();
    _accountNoController.clear();
    _ownerController.clear();
  }

  void _showSnackBar(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: isError ? Colors.redAccent : const Color(0xFF1BA39C)),
    );
  }

  void _openWithdrawBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 25, right: 25, top: 25
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Yêu cầu rút tiền', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 10),
                _buildInputField(_amountController, 'Số tiền muốn rút (VNĐ)', 'Ví dụ: 100000', TextInputType.number),
                _buildInputField(_bankNameController, 'Ngân hàng', 'Ví dụ: Vietcombank, MB Bank...', TextInputType.text),
                _buildInputField(_accountNoController, 'Số tài khoản', 'Nhập số tài khoản ngân hàng', TextInputType.number),
                _buildInputField(_ownerController, 'Tên chủ tài khoản', 'NGUYEN VAN A', TextInputType.text, capitalize: true),

                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : () async {
                      setModalState(() => _isSubmitting = true);
                      await _submitWithdrawRequest();
                      setModalState(() => _isSubmitting = false);
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1BA39C),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                    ),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('XÁC NHẬN RÚT TIỀN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Query txQuery = FirebaseFirestore.instance.collection('transactions').where('userId', isEqualTo: _currentUserId).orderBy('createdAt', descending: true);
    if (_activeFilter != 'all') {
      txQuery = txQuery.where('type', isEqualTo: _activeFilter);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Ví tiền của tôi', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1BA39C))),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: const Color(0xFF1BA39C),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [BoxShadow(color: const Color(0xFF1BA39C).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Số dư hiện tại', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Text('${NumberFormat("#,###").format(_balance)}đ', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                InkWell(
                  onTap: _openWithdrawBottomSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(color: const Color(0xFF333333), borderRadius: BorderRadius.circular(15)),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text('Rút tiền về thẻ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),

          _buildFilterTabs(),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: txQuery.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final txList = snapshot.data!.docs;
                if (txList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey[300]),
                        const SizedBox(height: 10),
                        const Text('Bạn chưa có giao dịch nào.', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: txList.length,
                  itemBuilder: (context, index) {
                    final tx = txList[index].data() as Map<String, dynamic>;
                    final bool isIncome = tx['type'] == 'income';
                    final int amount = int.tryParse(tx['amount'].toString()) ?? 0;
                    final Timestamp? createdAt = tx['createdAt'];

                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF9F9F9)))),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isIncome ? const Color(0xFFE0F2F1) : const Color(0xFFFFEBEE),
                            radius: 22,
                            child: Icon(
                              isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                              color: isIncome ? const Color(0xFF1BA39C) : const Color(0xFFFF3B30),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tx['jobTitle'] ?? 'Giao dịch', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF333333))),
                                const SizedBox(height: 4),
                                Text(
                                  createdAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(createdAt.toDate()) : 'Đang xử lý...',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${isIncome ? "+" : "-"}${NumberFormat("#,###").format(amount)}đ',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isIncome ? const Color(0xFF1BA39C) : const Color(0xFFFF3B30)),
                              ),
                              if (tx['status'] == 'pending')
                                const Text('Chờ duyệt', style: TextStyle(color: Colors.orange, fontSize: 10, fontStyle: FontStyle.italic)),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String label, String hint, TextInputType inputType, {bool capitalize = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF666666), fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: inputType,
            textCapitalization: capitalize ? TextCapitalization.characters : TextCapitalization.none,
            decoration: InputDecoration(
              hintText: hint,
              fillColor: const Color(0xFFF5F5F5),
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.all(15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          _filterChip('all', 'Tất cả'),
          const SizedBox(width: 8),
          _filterChip('income', 'Tiền cộng'),
          const SizedBox(width: 8),
          _filterChip('withdraw', 'Tiền rút'),
        ],
      ),
    );
  }

  Widget _filterChip(String filterKey, String label) {
    final bool isSelected = _activeFilter == filterKey;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = filterKey),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1BA39C) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontWeight: FontWeight.w600, fontSize: 13)),
      ),
    );
  }
}
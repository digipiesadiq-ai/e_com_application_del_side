import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/dp_widgets.dart';
import '../providers/delivery_partner_provider.dart';

class DpBankAccountScreen extends StatefulWidget {
  const DpBankAccountScreen({super.key});

  @override
  State<DpBankAccountScreen> createState() => _DpBankAccountScreenState();
}

class _DpBankAccountScreenState extends State<DpBankAccountScreen> {
  final _holderNameCtrl = TextEditingController();
  final _accountNumberCtrl = TextEditingController();
  final _confirmAccountCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();

  String? _accountType;
  bool _isLoading = false;

  static const _accountTypes = ['Savings', 'Current'];

  @override
  void dispose() {
    _holderNameCtrl.dispose();
    _accountNumberCtrl.dispose();
    _confirmAccountCtrl.dispose();
    _ifscCtrl.dispose();
    _bankNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_holderNameCtrl.text.trim().isEmpty ||
        _accountNumberCtrl.text.trim().isEmpty ||
        _ifscCtrl.text.trim().isEmpty ||
        _bankNameCtrl.text.trim().isEmpty ||
        _accountType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }
    if (_accountNumberCtrl.text != _confirmAccountCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account numbers do not match')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('delivery_partners')
          .doc(uid)
          .update({
            'bankDetails': {
              'holderName': _holderNameCtrl.text.trim(),
              'accountNumber': _accountNumberCtrl.text.trim(),
              'ifscCode': _ifscCtrl.text.trim().toUpperCase(),
              'bankName': _bankNameCtrl.text.trim(),
              'accountType': _accountType,
            },
            'documentStatus.bankAccount': 'approved',
          });

      Provider.of<DeliveryPartnerProvider>(
        context,
        listen: false,
      ).documentStatus['bankAccount'] = 'approved';

      setState(() => _isLoading = false);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          'Bank Account Details',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your earnings will be credited to this account',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            DpInputField(
              label: 'Account Holder Name',
              hint: 'As per bank records',
              controller: _holderNameCtrl,
            ),
            DpInputField(
              label: 'Account Number',
              hint: 'Enter account number',
              keyboardType: TextInputType.number,
              controller: _accountNumberCtrl,
            ),
            DpInputField(
              label: 'Confirm Account Number',
              hint: 'Re-enter account number',
              keyboardType: TextInputType.number,
              controller: _confirmAccountCtrl,
            ),
            DpInputField(
              label: 'IFSC Code',
              hint: 'e.g. SBIN0001234',
              controller: _ifscCtrl,
            ),
            DpInputField(
              label: 'Bank Name',
              hint: 'e.g. State Bank of India',
              controller: _bankNameCtrl,
            ),

            // Account type toggle
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Account Type',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: _accountTypes.map((type) {
                      final selected = _accountType == type;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _accountType = type),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selected ? kPrimary : kPrimaryLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              type,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Info note
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kPrimaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: kPrimary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Make sure your account details are correct. Incorrect details may delay your payouts.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            DpPrimaryButton(
              label: 'Submit',
              isLoading: _isLoading,
              onTap: _submit,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

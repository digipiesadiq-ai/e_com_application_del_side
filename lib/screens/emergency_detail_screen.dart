import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/dp_widgets.dart';
import '../providers/delivery_partner_provider.dart';

class DpEmergencyDetailsScreen extends StatefulWidget {
  const DpEmergencyDetailsScreen({super.key});

  @override
  State<DpEmergencyDetailsScreen> createState() =>
      _DpEmergencyDetailsScreenState();
}

class _DpEmergencyDetailsScreenState extends State<DpEmergencyDetailsScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _altPhoneCtrl = TextEditingController();

  String? _relationship;
  bool _isLoading = false;

  static const _relationships = [
    'Father',
    'Mother',
    'Spouse',
    'Sibling',
    'Friend',
    'Other',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _altPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _relationship == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }
    if (_phoneCtrl.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid phone number')),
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
            'emergencyContact': {
              'name': _nameCtrl.text.trim(),
              'phone': _phoneCtrl.text.trim(),
              'altPhone': _altPhoneCtrl.text.trim(),
              'relationship': _relationship,
            },
            'documentStatus.emergencyDetails': 'approved',
          });

      Provider.of<DeliveryPartnerProvider>(
        context,
        listen: false,
      ).documentStatus['emergencyDetails'] = 'approved';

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
          'Emergency Details',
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
              'This contact will be notified in case of an emergency',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            DpInputField(
              label: 'Contact Name',
              hint: 'Enter full name',
              controller: _nameCtrl,
            ),

            // Relationship
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Relationship',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _relationships.map((rel) {
                      final selected = _relationship == rel;
                      return GestureDetector(
                        onTap: () => setState(() => _relationship = rel),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? kPrimary : kPrimaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            rel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            DpInputField(
              label: 'Phone Number',
              hint: '+91 9999988888',
              keyboardType: TextInputType.phone,
              controller: _phoneCtrl,
            ),
            DpInputField(
              label: 'Alternate Phone (Optional)',
              hint: '+91 9999988888',
              keyboardType: TextInputType.phone,
              controller: _altPhoneCtrl,
            ),

            // Note
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange.shade600,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Please provide a contact who is easily reachable and aware of your work.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange.shade800,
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

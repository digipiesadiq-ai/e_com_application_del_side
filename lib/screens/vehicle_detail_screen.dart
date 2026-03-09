import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/dp_widgets.dart';
import '../providers/delivery_partner_provider.dart';

class DpVehicleDetailsScreen extends StatefulWidget {
  const DpVehicleDetailsScreen({super.key});

  @override
  State<DpVehicleDetailsScreen> createState() => _DpVehicleDetailsScreenState();
}

class _DpVehicleDetailsScreenState extends State<DpVehicleDetailsScreen> {
  final _vehicleNumberCtrl = TextEditingController();
  final _vehicleModelCtrl = TextEditingController();
  final _vehicleColorCtrl = TextEditingController();
  final _rcNumberCtrl = TextEditingController();

  String? _vehicleType;
  bool _isLoading = false;

  static const _vehicleTypes = ['2-Wheeler', '3-Wheeler', '4-Wheeler'];

  @override
  void dispose() {
    _vehicleNumberCtrl.dispose();
    _vehicleModelCtrl.dispose();
    _vehicleColorCtrl.dispose();
    _rcNumberCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_vehicleType == null ||
        _vehicleNumberCtrl.text.trim().isEmpty ||
        _vehicleModelCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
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
            'vehicleDetails': {
              'vehicleType': _vehicleType,
              'vehicleNumber': _vehicleNumberCtrl.text.trim().toUpperCase(),
              'vehicleModel': _vehicleModelCtrl.text.trim(),
              'vehicleColor': _vehicleColorCtrl.text.trim(),
              'rcNumber': _rcNumberCtrl.text.trim().toUpperCase(),
            },
            'documentStatus.vehicleDetails': 'approved',
          });

      // update local provider status
      Provider.of<DeliveryPartnerProvider>(
        context,
        listen: false,
      ).documentStatus['vehicleDetails'] = 'approved';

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
          'Vehicle Details',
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
              'Enter your vehicle details for verification',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            // Vehicle Type
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Vehicle Type',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: _vehicleTypes.map((type) {
                      final selected = _vehicleType == type;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _vehicleType = type),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selected ? kPrimary : kPrimaryLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected ? kPrimary : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  type == '2-Wheeler'
                                      ? Icons.two_wheeler
                                      : type == '3-Wheeler'
                                      ? Icons.electric_rickshaw
                                      : Icons.directions_car,
                                  color: selected ? Colors.white : kPrimary,
                                  size: 26,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  type,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: selected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ],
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
              label: 'Vehicle Number',
              hint: 'e.g. MH12AB1234',
              controller: _vehicleNumberCtrl,
            ),
            DpInputField(
              label: 'Vehicle Model',
              hint: 'e.g. Honda Activa 6G',
              controller: _vehicleModelCtrl,
            ),
            DpInputField(
              label: 'Vehicle Color',
              hint: 'e.g. Black',
              controller: _vehicleColorCtrl,
            ),
            DpInputField(
              label: 'RC Number',
              hint: 'e.g. MH12 2023 0012345',
              controller: _rcNumberCtrl,
            ),

            const SizedBox(height: 8),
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

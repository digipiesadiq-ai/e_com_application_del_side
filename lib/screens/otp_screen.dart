import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/delivery_partner_provider.dart';
import '../widgets/dp_widgets.dart';
import 'orders_screen.dart';
import 'personal_info_screen.dart';
import 'registration_complete_screen.dart';

class DpOtpScreen extends StatefulWidget {
  const DpOtpScreen({super.key});

  @override
  State<DpOtpScreen> createState() => _DpOtpScreenState();
}

class _DpOtpScreenState extends State<DpOtpScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_otp.length < 6) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter 6-digit OTP')));
      return;
    }
    final provider = Provider.of<DeliveryPartnerProvider>(
      context,
      listen: false,
    );
    final success = await provider.verifyOTP(_otp);
    if (!mounted) return;
    // AFTER: final success = await provider.verifyOTP(_otp);
    if (provider.authStatus == AuthStatus.pending) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DpRegistrationCompleteScreen()),
        (r) => false,
      );
      return;
    }
    if (success) {
      final destination = provider.partnerData?.registrationStatus == 'approved'
          ? const DpOrdersScreen()
          : const DpPersonalInfoScreen();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => destination),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Invalid OTP')),
      );
    }
  }

  Widget _buildOtpBox(int index) {
    return SizedBox(
      width: 44,
      height: 52,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: kPrimaryLight,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kPrimary, width: 1.5),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeliveryPartnerProvider>(context);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter OTP to verify',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'A 6 digit OTP has been sent to your phone number ${provider.phone}',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Change',
                style: TextStyle(color: kPrimary, fontSize: 14),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Enter OTP Text',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),

            // 6 OTP boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, _buildOtpBox),
            ),
            const SizedBox(height: 32),

            DpPrimaryButton(
              label: 'Verify OTP',
              // isLoading: provider.isLoading,
              onTap: () async {
                await _verify();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DpPersonalInfoScreen(),
                  ),
                );
              }, // _otp.length == 6 ? _verify : null,
            ),
            const SizedBox(height: 16),

            Center(
              child: TextButton(
                onPressed: () {
                  Provider.of<DeliveryPartnerProvider>(
                    context,
                    listen: false,
                  ).sendOTP(provider.phone);
                },
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 13),
                    children: [
                      TextSpan(
                        text: "Didn't receive OTP? ",
                        style: TextStyle(color: Colors.black54),
                      ),
                      TextSpan(
                        text: 'Resend',
                        style: TextStyle(
                          color: kPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

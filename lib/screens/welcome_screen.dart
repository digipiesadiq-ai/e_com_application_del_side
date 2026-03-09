import 'package:flutter/material.dart';
import '../widgets/dp_widgets.dart';
import 'documents_screen.dart';

class DpWelcomeScreen extends StatelessWidget {
  const DpWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            // Blue header banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              decoration: const BoxDecoration(
                color: kPrimary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.delivery_dining,
                    size: 72,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Welcome to the Team!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Just a few steps to complete and then you can start earning with us',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Progress steps
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  _Step(
                    icon: Icons.person,
                    label: 'Personal Information',
                    done: true,
                  ),
                  _Step(
                    icon: Icons.description,
                    label: 'Personal Documents',
                    done: false,
                  ),
                  _Step(
                    icon: Icons.two_wheeler,
                    label: 'Vehicle Details',
                    done: false,
                  ),
                  _Step(
                    icon: Icons.account_balance,
                    label: 'Bank Account Details',
                    done: false,
                  ),
                  _Step(
                    icon: Icons.emergency,
                    label: 'Emergency Details',
                    done: false,
                    isLast: true,
                  ),
                ],
              ),
            ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.all(24),
              child: DpPrimaryButton(
                label: 'Continue',
                onTap: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const DpDocumentsScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool done;
  final bool isLast;

  const _Step({
    required this.icon,
    required this.label,
    required this.done,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: done ? kPrimary : kPrimaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: done ? Colors.white : kPrimary,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 28,
                color: done ? kPrimary : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: done ? FontWeight.w600 : FontWeight.w400,
            color: done ? kPrimary : Colors.black54,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/delivery_partner_provider.dart';
import '../widgets/dp_widgets.dart';
import 'orders_screen.dart';

class DpRegistrationCompleteScreen extends StatelessWidget {
  const DpRegistrationCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryPartnerProvider>(
      builder: (_, provider, __) {
        final status = provider.documentStatus;

        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: kBg,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: const Text(
              'Registration Complete',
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
                // Under verification banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kPrimary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Your application is under Verification',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Account will get activated soon',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Section statuses
                _StatusTile(
                  title: 'Personal Information',
                  icon: Icons.person_outline,
                  status: status['personalInfo'] ?? 'pending',
                ),
                _StatusTile(
                  title: 'Personal Documents',
                  icon: Icons.badge_outlined,
                  status:
                      (status['aadhar'] == 'uploaded' ||
                          status['aadhar'] == 'approved')
                      ? 'uploaded'
                      : 'pending',
                ),
                _StatusTile(
                  title: 'Vehicle Details',
                  icon: Icons.two_wheeler_outlined,
                  status: status['vehicleDetails'] ?? 'pending',
                ),
                _StatusTile(
                  title: 'Bank Account Details',
                  icon: Icons.account_balance_outlined,
                  status: status['bankAccount'] ?? 'pending',
                ),
                _StatusTile(
                  title: 'Emergency Details',
                  icon: Icons.emergency_outlined,
                  status: status['emergencyDetails'] ?? 'pending',
                ),

                const SizedBox(height: 32),

                // ADD after the blue verification banner:
                Consumer<DeliveryPartnerProvider>(
                  builder: (_, provider, __) {
                    final status =
                        provider.partnerData?.registrationStatus ?? 'pending';
                    final reason = provider.partnerData?.rejectionReason ?? '';

                    if (status == 'rejected' && reason.isNotEmpty)
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.cancel_outlined,
                              color: Colors.red,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Application Rejected',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Reason: $reason',
                                    style: TextStyle(
                                      color: Colors.red.shade700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    return const SizedBox.shrink();
                  },
                ),

                //
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DpOrdersScreen()),
                  ),
                  child: Text("add Order side"),
                ),

                Center(
                  child: TextButton(
                    onPressed: () {
                      // Navigate back to your main app's home
                      // Replace with your app's main route
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Text(
                      'Need Help? Contact Us',
                      style: TextStyle(
                        color: kPrimary,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final String status;

  const _StatusTile({
    required this.title,
    required this.icon,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isApproved = status == 'approved';
    final isUploaded = status == 'uploaded';
    final isDone = isApproved || isUploaded;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDone
                  ? const Color(0xFF00B86B).withOpacity(0.1)
                  : Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDone ? const Color(0xFF00B86B) : Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                StatusBadge(status: isApproved ? 'approved' : 'pending'),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ],
      ),
    );
  }
}

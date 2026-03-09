import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/delivery_partner_provider.dart';
import '../widgets/dp_widgets.dart';
import 'bank_account_detail_screen.dart';
import 'document_upload_screen.dart';
import 'emergency_detail_screen.dart';
import 'registration_complete_screen.dart';
import 'vehicle_detail_screen.dart';

class DpDocumentsScreen extends StatelessWidget {
  const DpDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryPartnerProvider>(
      builder: (_, provider, __) {
        final status = provider.documentStatus;
        String getStatus(String key) {
          return (status[key] ?? 'pending').toString();
        }

        bool isPending(String key) => getStatus(key) == 'pending';
        bool isApproved(String key) =>
            getStatus(key) == 'approved' || getStatus(key) == 'uploaded';

        ///  PENDING DOCUMENTS
        final pendingDocs = <_DocItem>[
          if (isPending('aadhar') ||
              isPending('pan') ||
              isPending('drivingLicense'))
            const _DocItem(
              title: 'Personal Documents',
              key: 'personal_docs',
              icon: Icons.badge_outlined,
              screen: DpDocumentUploadScreen(docGroup: 'personal_docs'),
            ),

          if (isPending('vehicleDetails'))
            const _DocItem(
              title: 'Vehicle Details',
              key: 'vehicleDetails',
              icon: Icons.two_wheeler_outlined,
              screen: DpVehicleDetailsScreen(),
            ),

          if (isPending('bankAccount'))
            const _DocItem(
              title: 'Bank Account Details',
              key: 'bankAccount',
              icon: Icons.account_balance_outlined,
              screen: DpBankAccountScreen(),
            ),

          if (isPending('emergencyDetails'))
            const _DocItem(
              title: 'Emergency Details',
              key: 'emergencyDetails',
              icon: Icons.emergency_outlined,
              screen: DpEmergencyDetailsScreen(),
            ),
        ];

        /// ------------------ COMPLETED DOCUMENTS ------------------
        final completedDocs = <_DocItem>[
          if (isApproved('aadhar'))
            const _DocItem(
              title: 'Aadhar Card',
              key: 'aadhar',
              icon: Icons.credit_card,
              screen: null,
            ),

          if (isApproved('pan'))
            const _DocItem(
              title: 'PAN Card',
              key: 'pan',
              icon: Icons.credit_card,
              screen: null,
            ),

          if (isApproved('drivingLicense'))
            const _DocItem(
              title: 'Driving License',
              key: 'drivingLicense',
              icon: Icons.credit_card,
              screen: null,
            ),

          if (isApproved('vehicleDetails'))
            const _DocItem(
              title: 'Vehicle Details',
              key: 'vehicleDetails',
              icon: Icons.two_wheeler_outlined,
              screen: null,
            ),

          if (isApproved('bankAccount'))
            const _DocItem(
              title: 'Bank Account Details',
              key: 'bankAccount',
              icon: Icons.account_balance_outlined,
              screen: null,
            ),

          if (isApproved('emergencyDetails'))
            const _DocItem(
              title: 'Emergency Details',
              key: 'emergencyDetails',
              icon: Icons.emergency_outlined,
              screen: null,
            ),
        ];

        final allDone = pendingDocs.isEmpty;

        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: kBg,
            elevation: 0,
            leading: const BackButton(color: Colors.black),
            title: const Text(
              'Personal Documents',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                /// Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload focused photos of below documents for faster verification',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 24),

                        /// Pending Section
                        if (pendingDocs.isNotEmpty) ...[
                          const Text(
                            'Pending Documents',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...pendingDocs.map(
                            (doc) => DocListTile(
                              title: doc.title,
                              status: 'pending',
                              // icon: doc.icon, // if supported
                              onTap: doc.screen != null
                                  ? () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => doc.screen!,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        /// Completed Section
                        if (completedDocs.isNotEmpty) ...[
                          const Text(
                            'Completed Documents',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...completedDocs.map(
                            (doc) => DocListTile(
                              title: doc.title,
                              status: 'approved',
                              //icon: doc.icon, // if supported
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                /// Submit Button (Fixed Behavior)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: DpPrimaryButton(
                    label: 'Submit',
                    isLoading: provider.isLoading,
                    onTap: allDone
                        ? () async {
                            final success = await provider.submitRegistration();
                            if (success && context.mounted) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const DpRegistrationCompleteScreen(),
                                ),
                                (r) => false,
                              );
                            }
                          }
                        : null,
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

class _DocItem {
  final String title;
  final String key;
  final IconData icon;
  final Widget? screen;

  const _DocItem({
    required this.title,
    required this.key,
    required this.icon,
    required this.screen,
  });
}

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/delivery_partner_provider.dart';
// import '../widgets/dp_widgets.dart';
// import 'document_upload_screen.dart';
// import 'registration_complete_screen.dart';
//
// class DpDocumentsScreen extends StatelessWidget {
//   const DpDocumentsScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<DeliveryPartnerProvider>(
//       builder: (_, provider, __) {
//         final status = provider.documentStatus;
//
//         final pendingDocs = <_DocItem>[
//           if (status['aadhar'] == 'pending' ||
//               status['pan'] == 'pending' ||
//               status['drivingLicense'] == 'pending')
//             _DocItem(
//               title: 'Personal Documents',
//               key: 'personal_docs',
//               icon: Icons.badge_outlined,
//               screen: const DpDocumentUploadScreen(docGroup: 'personal_docs'),
//             ),
//           if (status['vehicleDetails'] == 'pending' ||
//               status['vehicleDetails'] == null)
//             _DocItem(
//               title: 'Vehicle Details',
//               key: 'vehicleDetails',
//               icon: Icons.two_wheeler_outlined,
//               screen: const DpDocumentUploadScreen(docGroup: 'vehicleDetails'),
//             ),
//           if (status['bankAccount'] == 'pending' ||
//               status['bankAccount'] == null)
//             _DocItem(
//               title: 'Bank Account Details',
//               key: 'bankAccount',
//               icon: Icons.account_balance_outlined,
//               screen: const DpDocumentUploadScreen(docGroup: 'bankAccount'),
//             ),
//           if (status['emergencyDetails'] == 'pending' ||
//               status['emergencyDetails'] == null)
//             _DocItem(
//               title: 'Emergency Details',
//               key: 'emergencyDetails',
//               icon: Icons.emergency_outlined,
//               screen: const DpDocumentUploadScreen(
//                 docGroup: 'emergencyDetails',
//               ),
//             ),
//         ];
//
//         final completedDocs = <_DocItem>[
//           if (status['personalInfo'] == 'approved')
//             _DocItem(
//               title: 'Personal Information',
//               key: 'personalInfo',
//               icon: Icons.person_outline,
//               screen: null,
//             ),
//           if (status['aadhar'] == 'uploaded' || status['aadhar'] == 'approved')
//             _DocItem(
//               title: 'Aadhar Card',
//               key: 'aadhar',
//               icon: Icons.credit_card,
//               screen: null,
//             ),
//           if (status['pan'] == 'uploaded' || status['pan'] == 'approved')
//             _DocItem(
//               title: 'PAN Card',
//               key: 'pan',
//               icon: Icons.credit_card,
//               screen: null,
//             ),
//         ];
//
//         final allDone = pendingDocs.isEmpty;
//
//         return Scaffold(
//           backgroundColor: kBg,
//           appBar: AppBar(
//             backgroundColor: kBg,
//             elevation: 0,
//             leading: const BackButton(color: Colors.black),
//             title: const Text(
//               'Personal Documents',
//               style: TextStyle(
//                 color: Colors.black,
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           body: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Upload focused photos of below documents for faster verification',
//                   style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Pending
//                 if (pendingDocs.isNotEmpty) ...[
//                   const Text(
//                     'Pending Documents',
//                     style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
//                   ),
//                   const SizedBox(height: 10),
//                   ...pendingDocs.map(
//                     (doc) => DocListTile(
//                       title: doc.title,
//                       status: 'pending',
//                       onTap: doc.screen != null
//                           ? () => Navigator.push(
//                               context,
//                               MaterialPageRoute(builder: (_) => doc.screen!),
//                             )
//                           : null,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                 ],
//
//                 // Completed
//                 if (completedDocs.isNotEmpty) ...[
//                   const Text(
//                     'Completed Documents',
//                     style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
//                   ),
//                   const SizedBox(height: 10),
//                   ...completedDocs.map(
//                     (doc) => DocListTile(title: doc.title, status: 'approved'),
//                   ),
//                   const SizedBox(height: 20),
//                 ],
//
//                 const Spacer(),
//
//                 DpPrimaryButton(
//                   label: allDone ? 'Submit' : 'Submit',
//                   isLoading: provider.isLoading,
//                   onTap: () async {
//                     // final success = await provider.submitRegistration();
//                     // if (success && context.mounted) {
//                     //   Navigator.pushAndRemoveUntil(
//                     //     context,
//                     //     MaterialPageRoute(
//                     //       builder: (_) => const DpRegistrationCompleteScreen(),
//                     //     ),
//                     //     (r) => false,
//                     //   );
//                     // }
//
//                     Navigator.pushAndRemoveUntil(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const DpRegistrationCompleteScreen(),
//                       ),
//                       (r) => false,
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//
// class _DocItem {
//   final String title;
//   final String key;
//   final IconData icon;
//   final Widget? screen;
//   const _DocItem({
//     required this.title,
//     required this.key,
//     required this.icon,
//     required this.screen,
//   });
// }

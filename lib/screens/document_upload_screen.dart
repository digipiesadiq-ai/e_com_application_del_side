import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/delivery_partner_provider.dart';
import '../widgets/dp_widgets.dart';

/// docGroup can be: 'personal_docs', 'vehicleDetails', 'bankAccount', 'emergencyDetails'
class DpDocumentUploadScreen extends StatelessWidget {
  final String docGroup;
  const DpDocumentUploadScreen({super.key, required this.docGroup});

  @override
  Widget build(BuildContext context) {
    if (docGroup == 'personal_docs') {
      return const _PersonalDocsScreen();
    }
    // Generic placeholder for other doc groups
    return _GenericDocScreen(docGroup: docGroup);
  }
}

// ─── Personal Docs (Aadhar, PAN, Driving License) ───────────────
class _PersonalDocsScreen extends StatelessWidget {
  const _PersonalDocsScreen();

  @override
  Widget build(BuildContext context) {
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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Upload focused photos of below documents for faster verification',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          _DocCard(
            title: 'Aadhar Card',
            icon: Icons.credit_card,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _AadharUploadScreen()),
            ),
          ),
          _DocCard(
            title: 'PAN Card',
            icon: Icons.credit_card_outlined,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const _SingleDocUploadScreen(
                  docKey: 'pan',
                  title: 'PAN Card',
                ),
              ),
            ),
          ),
          _DocCard(
            title: 'Driving License',
            icon: Icons.drive_eta_outlined,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const _SingleDocUploadScreen(
                  docKey: 'driving_front',
                  title: 'Driving License',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const _DocCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, color: kPrimary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

// ─── Aadhar Upload (front + back) ───────────────────────────────
class _AadharUploadScreen extends StatelessWidget {
  const _AadharUploadScreen();

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryPartnerProvider>(
      builder: (_, provider, __) {
        final files = provider.localFiles;

        Future<void> _submit() async {
          if (!files.containsKey('aadhar_front')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please upload at least the front side'),
              ),
            );
            return;
          }
          final success = await provider.submitDocumentImages('aadhar');
          if (success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Aadhar uploaded successfully!')),
            );
            Navigator.pop(context);
          }
        }

        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: kBg,
            elevation: 0,
            leading: const BackButton(color: Colors.black),
            title: const Text(
              'Aadhar Card Details',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upload focused photo of your Aadhar Card for faster verification',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),

                _UploadSlot(
                  label:
                      'Front side photo of your Aadhar card with your clear name and photo',
                  fileKey: 'aadhar_front',
                  file: files['aadhar_front'],
                  onPick: (fromCamera) => provider.pickImage(
                    'aadhar_front',
                    fromCamera: fromCamera,
                  ),
                ),
                const SizedBox(height: 16),

                _UploadSlot(
                  label: 'Back side photo of your Aadhar card',
                  fileKey: 'aadhar_back',
                  file: files['aadhar_back'],
                  onPick: (fromCamera) =>
                      provider.pickImage('aadhar_back', fromCamera: fromCamera),
                ),

                const Spacer(),
                DpPrimaryButton(
                  label: 'Submit',
                  isLoading: provider.isLoading,
                  onTap: _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Generic single doc upload (PAN, Driving License) ──────────
class _SingleDocUploadScreen extends StatelessWidget {
  final String docKey;
  final String title;
  const _SingleDocUploadScreen({required this.docKey, required this.title});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryPartnerProvider>(
      builder: (_, provider, __) {
        final files = provider.localFiles;

        Future<void> _submit() async {
          if (!files.containsKey(docKey)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please upload a photo first')),
            );
            return;
          }
          final success = await provider.submitDocumentImages(docKey);
          if (success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$title uploaded successfully!')),
            );
            Navigator.pop(context);
          }
        }

        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: kBg,
            elevation: 0,
            leading: const BackButton(color: Colors.black),
            title: Text(
              title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _UploadSlot(
                  label: 'Upload a clear photo of your $title',
                  fileKey: docKey,
                  file: files[docKey],
                  onPick: (fromCamera) =>
                      provider.pickImage(docKey, fromCamera: fromCamera),
                ),
                const Spacer(),
                DpPrimaryButton(
                  label: 'Submit',
                  isLoading: provider.isLoading,
                  onTap: _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Generic placeholder for Vehicle / Bank / Emergency ─────────
class _GenericDocScreen extends StatelessWidget {
  final String docGroup;
  const _GenericDocScreen({required this.docGroup});

  String get _title {
    switch (docGroup) {
      case 'vehicleDetails':
        return 'Vehicle Details';
      case 'bankAccount':
        return 'Bank Account Details';
      case 'emergencyDetails':
        return 'Emergency Details';
      default:
        return docGroup;
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Build out specific forms for each docGroup
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text(
          _title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              '$_title form coming soon',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Upload slot widget ───────────────────────────────────────────
class _UploadSlot extends StatelessWidget {
  final String label;
  final String fileKey;
  final File? file;
  final void Function(bool fromCamera) onPick;

  const _UploadSlot({
    required this.label,
    required this.fileKey,
    required this.file,
    required this.onPick,
  });

  void _showPickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: kPrimary),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                onPick(true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: kPrimary),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                onPick(false);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPickerOptions(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: file != null ? kPrimary : Colors.grey.shade200,
            width: file != null ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            if (file != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file!,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle, color: Color(0xFF00B86B), size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Uploaded',
                    style: TextStyle(
                      color: Color(0xFF00B86B),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ] else ...[
              Icon(
                Icons.credit_card_outlined,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.cloud_upload_outlined, color: kPrimary, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Upload Photo',
                    style: TextStyle(
                      color: kPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

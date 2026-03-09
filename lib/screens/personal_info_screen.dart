import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/delivery_partner_provider.dart';
import '../widgets/dp_widgets.dart';
import 'welcome_screen.dart';

class DpPersonalInfoScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? existingData;
  const DpPersonalInfoScreen({
    super.key,
    this.isEditing = false,
    this.existingData,
  });

  @override
  State<DpPersonalInfoScreen> createState() => _DpPersonalInfoScreenState();
}

class _DpPersonalInfoScreenState extends State<DpPersonalInfoScreen> {
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _fatherNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _primaryPhoneCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _secondaryCtrl = TextEditingController();
  final _bloodGroupCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _referralCtrl = TextEditingController();

  List<String> _selectedLanguages = [];

  static const _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  static const _languages = [
    'English',
    'Hindi',
    'Kannada',
    'Tamil',
    'Telugu',
    'Malayalam',
    'Marathi',
    'Bengali',
    'Gujarati',
    'Punjabi',
  ];

  @override
  void initState() {
    super.initState();

    final data = widget.existingData;
    if (data == null) return;
    _firstNameCtrl.text = data['firstName'] ?? '';
    _lastNameCtrl.text = data['lastName'] ?? '';
    _addressCtrl.text = data['address'];
    _bloodGroupCtrl.text = data['bloodGroup'];
    _fatherNameCtrl.text = data['fatherName'];
    _referralCtrl.text = data['referralCode'];
    _primaryPhoneCtrl.text = data['phone'];
    _whatsappCtrl.text = data['whatsappPhone'];
    _dobCtrl.text = data['dob'];
    _cityCtrl.text = data['city'];
    _secondaryCtrl.text = data['secondaryPhone'];
    setState(
      () => _selectedLanguages = List<String>.from(data['languages'] ?? []),
    );

    //  _selectedLanguages. = data[''];

    // ADD this if editing:
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   final data = Provider.of<DeliveryPartnerProvider>(
    //     context,
    //     listen: false,
    //   ).partnerData;
    //   if (data == null) return;
    //   _firstNameCtrl.text = data.firstName;
    //   _lastNameCtrl.text = data.lastName;
    //   _fatherNameCtrl.text = data.fatherName;
    //   _dobCtrl.text = data.dob;
    //   _primaryPhoneCtrl.text = data.phone;
    //   _whatsappCtrl.text = data.whatsappPhone;
    //   _secondaryCtrl.text = data.secondaryPhone;
    //   _bloodGroupCtrl.text = data.bloodGroup;
    //   _cityCtrl.text = data.city;
    //   _addressCtrl.text = data.address;
    //   _referralCtrl.text = data.referralCode;
    //   setState(() => _selectedLanguages = List.from(data.languages));
    // });
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _fatherNameCtrl.dispose();
    _dobCtrl.dispose();
    _primaryPhoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _secondaryCtrl.dispose();
    _bloodGroupCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _referralCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995),
      firstDate: DateTime(1950),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: kPrimary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _dobCtrl.text =
          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
    }
  }

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setBS) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Languages',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _languages.map((lang) {
                  final selected = _selectedLanguages.contains(lang);
                  return FilterChip(
                    label: Text(lang),
                    selected: selected,
                    selectedColor: kPrimary.withOpacity(0.15),
                    checkmarkColor: kPrimary,
                    labelStyle: TextStyle(
                      color: selected ? kPrimary : Colors.black87,
                    ),
                    onSelected: (v) {
                      setBS(() {
                        if (v) {
                          _selectedLanguages.add(lang);
                        } else {
                          _selectedLanguages.remove(lang);
                        }
                      });
                      setState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              DpPrimaryButton(
                label: 'Done',
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_firstNameCtrl.text.trim().isEmpty ||
        _lastNameCtrl.text.trim().isEmpty ||
        _dobCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final provider = Provider.of<DeliveryPartnerProvider>(
      context,
      listen: false,
    );
    final success = await provider.submitPersonalInfo(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      fatherName: _fatherNameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      dob: _dobCtrl.text,
      whatsappPhone: _whatsappCtrl.text.trim(),
      secondaryPhone: _secondaryCtrl.text.trim(),
      bloodGroup: _bloodGroupCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      languages: _selectedLanguages,
      referralCode: _referralCtrl.text.trim(),
    );

    if (!mounted) return;
    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DpWelcomeScreen()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Error occurred')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeliveryPartnerProvider>(context);
    final localFiles = provider.localFiles;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          'Personal Information',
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
              'Enter the details below so we can get to know and serve you better',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            DpInputField(
              label: 'First Name',
              hint: 'Please enter first name',
              controller: _firstNameCtrl,
            ),
            DpInputField(
              label: 'Last Name',
              hint: 'Please enter last name',
              controller: _lastNameCtrl,
            ),
            DpInputField(
              label: "Father's Name",
              hint: "Please enter father's name",
              controller: _fatherNameCtrl,
            ),

            // Date of birth
            DpInputField(
              label: 'Date of Birth',
              hint: 'DD-MM-YYYY',
              controller: _dobCtrl,
              readOnly: true,
              onTap: _pickDate,
              suffix: const Icon(
                Icons.calendar_today,
                size: 18,
                color: kPrimary,
              ),
            ),

            DpInputField(
              label: 'Primary mobile number',
              hint: '+91 9999988888',
              keyboardType: TextInputType.phone,
              controller: _primaryPhoneCtrl,
            ),
            DpInputField(
              label: 'WhatsApp number',
              hint: '+91 9999988888',
              keyboardType: TextInputType.phone,
              controller: _whatsappCtrl,
            ),
            DpInputField(
              label: 'Secondary mobile number (Optional)',
              hint: 'e.g. 9999999999',
              keyboardType: TextInputType.phone,
              controller: _secondaryCtrl,
            ),

            // Blood Group dropdown
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Blood Group',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: kPrimaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: Text(
                          'Enter blood group here',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                        value: _bloodGroupCtrl.text.isEmpty
                            ? null
                            : _bloodGroupCtrl.text,
                        items: _bloodGroups
                            .map(
                              (g) => DropdownMenuItem(value: g, child: Text(g)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _bloodGroupCtrl.text = v ?? ''),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            DpInputField(
              label: 'City',
              hint: 'e.g. Bangalore',
              controller: _cityCtrl,
            ),
            DpInputField(
              label: 'Enter complete address here',
              hint: 'Search address',
              controller: _addressCtrl,
              maxLines: 2,
            ),

            // Languages
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Languages you know',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: _showLanguagePicker,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: kPrimaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedLanguages.isEmpty
                                  ? 'Select one or multiple'
                                  : _selectedLanguages.join(', '),
                              style: TextStyle(
                                fontSize: 14,
                                color: _selectedLanguages.isEmpty
                                    ? Colors.grey.shade500
                                    : Colors.black87,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Profile photo
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Profile Picture',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Avatar preview
                      // FIND the CircleAvatar for profile, REPLACE child logic:
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.grey.shade300,
                        backgroundImage: localFiles.containsKey('profile')
                            ? FileImage(localFiles['profile']!) as ImageProvider
                            : (widget.existingData?['profilePhotoUrl'] ?? '')
                                  .isNotEmpty
                            ? NetworkImage(
                                widget.existingData!['profilePhotoUrl'],
                              )
                            : null,
                        child:
                            (localFiles['profile'] == null &&
                                (widget.existingData?['profilePhotoUrl'] ?? '')
                                    .isEmpty)
                            ? const Icon(
                                Icons.person,
                                size: 36,
                                color: Colors.grey,
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      TextButton.icon(
                        onPressed: () => Provider.of<DeliveryPartnerProvider>(
                          context,
                          listen: false,
                        ).pickImage('profile'),
                        icon: const Icon(
                          Icons.cloud_upload_outlined,
                          color: kPrimary,
                        ),
                        label: const Text(
                          'Upload Photo',
                          style: TextStyle(color: kPrimary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            DpInputField(
              label: 'Referral code (Optional)',
              hint: 'Enter referral code',
              controller: _referralCtrl,
            ),

            const SizedBox(height: 8),
            DpPrimaryButton(
              label: 'Submit',
              //  isLoading: provider.isLoading,
              onTap: _submit,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

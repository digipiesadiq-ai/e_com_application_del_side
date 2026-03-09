import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/dp_widgets.dart';

class DpAskForLeaveScreen extends StatefulWidget {
  const DpAskForLeaveScreen({super.key});

  @override
  State<DpAskForLeaveScreen> createState() => _DpAskForLeaveScreenState();
}

class _DpAskForLeaveScreenState extends State<DpAskForLeaveScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: const BackButton(color: Colors.black),
        centerTitle: true,
        title: const Text(
          'Ask for Leave',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: kPrimary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: kPrimary,
          indicatorWeight: 2.5,
          tabs: const [
            Tab(text: 'New Application'),
            Tab(text: 'My Application'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_NewApplicationTab(), _MyApplicationsTab()],
      ),
    );
  }
}

// ─── New Application Tab ──────────────────────────────────────────
class _NewApplicationTab extends StatefulWidget {
  @override
  State<_NewApplicationTab> createState() => _NewApplicationTabState();
}

class _NewApplicationTabState extends State<_NewApplicationTab> {
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  final _commentsCtrl = TextEditingController();

  String? _days;
  String? _reason;
  bool _isLoading = false;

  static const _dayOptions = ['1', '2', '3', '4', '5', '6', '7'];
  static const _reasonOptions = [
    'Personal',
    'Medical',
    'Family Emergency',
    'Festival',
    'Other',
  ];

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _commentsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: kPrimary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      ctrl.text =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    }
  }

  Future<void> _submit() async {
    if (_days == null ||
        _fromCtrl.text.isEmpty ||
        _toCtrl.text.isEmpty ||
        _reason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }
    setState(() => _isLoading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      await FirebaseFirestore.instance.collection('leave_applications').add({
        'partnerId': uid,
        'days': _days,
        'from': _fromCtrl.text,
        'to': _toCtrl.text,
        'reason': _reason,
        'comments': _commentsCtrl.text,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      setState(() => _isLoading = false);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const _LeaveSuccessScreen()),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Request your leave details down below',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 20),

          // How many days dropdown
          _LabeledDropdown(
            label: 'How many days?',
            hint: 'Select',
            value: _days,
            items: _dayOptions,
            onChanged: (v) => setState(() => _days = v),
          ),

          // From date
          DpInputField(
            label: 'From',
            hint: 'dd/mm/yyyy',
            controller: _fromCtrl,
            readOnly: true,
            onTap: () => _pickDate(_fromCtrl),
            suffix: const Icon(Icons.calendar_today, size: 16, color: kPrimary),
          ),

          // To date
          DpInputField(
            label: 'To',
            hint: 'dd/mm/yyyy',
            controller: _toCtrl,
            readOnly: true,
            onTap: () => _pickDate(_toCtrl),
            suffix: const Icon(Icons.calendar_today, size: 16, color: kPrimary),
          ),

          // Reason dropdown
          _LabeledDropdown(
            label: 'Reason for leave',
            hint: 'Select',
            value: _reason,
            items: _reasonOptions,
            onChanged: (v) => setState(() => _reason = v),
          ),

          // Comments
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Comments',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _commentsCtrl,
                  maxLines: 5,
                  maxLength: 200,
                  decoration: InputDecoration(
                    hintText: 'Explain reason for leave in detail',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: kPrimaryLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
              ],
            ),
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
    );
  }
}

// ─── My Applications Tab ──────────────────────────────────────────
class _MyApplicationsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('leave_applications')
          .where('partnerId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (_, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: kPrimary),
          );
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.beach_access_outlined,
                  size: 64,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 12),
                Text(
                  'No leave applications yet',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _LeaveCard(data: data);
          },
        );
      },
    );
  }
}

class _LeaveCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _LeaveCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final status = data['status'] ?? 'pending';
    Color statusColor;
    switch (status) {
      case 'approved':
        statusColor = const Color(0xFF00B86B);
        break;
      case 'rejected':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.orange;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${data['from']} → ${data['to']}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status[0].toUpperCase() + status.substring(1),
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${data['days']} day(s) · ${data['reason']}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          if ((data['comments'] ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              data['comments'],
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Leave Success Screen ─────────────────────────────────────────
class _LeaveSuccessScreen extends StatelessWidget {
  const _LeaveSuccessScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success badge
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: kPrimary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: kPrimary,
                  size: 60,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Your application is\nsubmitted successfully',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Please wait and check your application\nstatus under My Application',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: 140,
                height: 46,
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.popUntil(context, (r) => r.isFirst),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: kPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Okay',
                    style: TextStyle(
                      color: kPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Labeled Dropdown ─────────────────────────────────────────────
class _LabeledDropdown extends StatelessWidget {
  final String label;
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _LabeledDropdown({
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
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
                value: value,
                hint: Text(
                  hint,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                ),
                items: items
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

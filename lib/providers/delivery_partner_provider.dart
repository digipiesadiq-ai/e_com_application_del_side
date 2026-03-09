import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/delivery_partner_model.dart';

enum AuthStatus { idle, loading, otpSent, verified, pending, error }

class DeliveryPartnerProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // ---------- Auth state ----------
  AuthStatus _authStatus = AuthStatus.idle;
  String _verificationId = '';
  String? _errorMessage;
  String _phone = '';

  AuthStatus get authStatus => _authStatus;
  String? get errorMessage => _errorMessage;
  String get phone => _phone;

  // ---------- Partner data ----------
  DeliveryPartnerModel? _partnerData;
  DeliveryPartnerModel? get partnerData => _partnerData;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isPickingImage = false;
  bool get isPickingImage => _isPickingImage;

  // ---------- Document files (local, before upload) ----------
  // Key: e.g. 'aadhar_front', 'aadhar_back', 'pan', 'driving_license', 'profile'
  final Map<String, File> _localFiles = {};
  Map<String, File> get localFiles => _localFiles;

  bool _isActive = false;
  bool get isActive => _isActive;

  // void partneractive() {
  //   _isActive = !_isActive;
  //   notifyListeners();
  // }

  // ---------- Document upload status ----------
  // Values: 'pending' | 'uploading' | 'uploaded' | 'approved' | 'rejected'
  final Map<String, String> _documentStatus = {
    'personalInfo': 'approved', // completed after personal info form
    'vehicleDetails': 'pending',
    'bankAccount': 'pending',
    'emergencyDetails': 'pending',
    'aadhar': 'pending',
    'pan': 'pending',
    'drivingLicense': 'pending',
  };
  Map<String, String> get documentStatus => _documentStatus;

  // ─────────────────────────────────────────────
  //  1. SEND OTP
  //
  Future<void> sendOTP(String phone) async {
    _setLoading(AuthStatus.loading);
    _phone = phone;
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android only)
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          _errorMessage = e.message ?? 'Verification failed';
          _authStatus = AuthStatus.error;
          notifyListeners();
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _authStatus = AuthStatus.otpSent;
          notifyListeners();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      _errorMessage = e.toString();
      _authStatus = AuthStatus.error;
      notifyListeners();
    }
  }

  // VERIFY OTP

  Future<bool> verifyOTP(String otp) async {
    _setLoading(AuthStatus.loading);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: otp,
      );
      return await _signInWithCredential(credential);
    } catch (e) {
      _errorMessage = 'Invalid OTP. Please try again.';
      _authStatus = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      final result = await _auth.signInWithCredential(credential);
      final user = result.user;
      if (user != null) {
        // Check if partner doc already exists
        final doc = await _firestore
            .collection('delivery_partners')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          _partnerData = DeliveryPartnerModel.fromMap(
            doc.data() as Map<String, dynamic>,
          );
        } else {
          _partnerData = DeliveryPartnerModel(uid: user.uid, phone: _phone);
          // Create initial doc
          await _firestore
              .collection('delivery_partners')
              .doc(user.uid)
              .set(_partnerData!.toMap());
        }

        // ── GATE CHECK ──
        final regStatus = _partnerData?.registrationStatus ?? 'pending';
        _authStatus = regStatus == 'approved'
            ? AuthStatus.verified
            : AuthStatus.pending; // add pending to AuthStatus enum
        notifyListeners();
        return true;

        // _authStatus = AuthStatus.verified;
        // notifyListeners();
        // return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Sign-in failed. Please try again.';
      _authStatus = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  // ─────────────────────────────────────────────
  //  3. SUBMIT PERSONAL INFO
  //
  Future<bool> submitPersonalInfo({
    required String firstName,
    required String lastName,
    required String fatherName,
    required String dob,
    required String phone,
    required String whatsappPhone,
    required String secondaryPhone,
    required String bloodGroup,
    required String city,
    required String address,
    required List<String> languages,
    required String referralCode,
  }) async {
    _setLoading(null);
    try {
      final uid = _auth.currentUser!.uid;

      // Upload profile photo if selected
      String profileUrl = _partnerData?.profilePhotoUrl ?? '';
      if (_localFiles.containsKey('profile')) {
        profileUrl = await _uploadFile(uid, 'profile', _localFiles['profile']!);
      }

      final updated =
          (_partnerData ?? DeliveryPartnerModel(uid: uid, phone: _phone))
              .copyWith(
                firstName: firstName,
                lastName: lastName,
                fatherName: fatherName,

                dob: dob,
                whatsappPhone: whatsappPhone,
                secondaryPhone: secondaryPhone,
                bloodGroup: bloodGroup,
                city: city,
                address: address,
                languages: languages,
                profilePhotoUrl: profileUrl,
                referralCode: referralCode,
                documentStatus: {
                  ..._documentStatus,
                  'personalInfo': 'approved',
                },
              );

      await _firestore
          .collection('delivery_partners')
          .doc(uid)
          .set(updated.toMap(), SetOptions(merge: true));
      _partnerData = updated;
      _documentStatus['personalInfo'] = 'approved';
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─────────────────────────────────────────────
  //  4. PICK IMAGE (profile or document)
  // ─────────────────────────────────────────────
  Future<void> pickImage(String key, {bool fromCamera = false}) async {
    final XFile? file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      _localFiles[key] = File(file.path);
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  //  5. UPLOAD DOCUMENT IMAGES & SUBMIT
  // ─────────────────────────────────────────────
  Future<bool> submitDocumentImages(String docType) async {
    _setLoading(null);
    try {
      final uid = _auth.currentUser!.uid;
      final Map<String, String> newUrls = Map<String, String>.from(
        _partnerData?.documentUrls ?? {},
      );

      // Upload all files for this docType
      // e.g. docType='aadhar' => keys 'aadhar_front', 'aadhar_back'
      // docType='pan' => key 'pan'
      final relevantKeys = _localFiles.keys
          .where((k) => k.startsWith(docType))
          .toList();

      for (final key in relevantKeys) {
        final url = await _uploadFile(uid, key, _localFiles[key]!);
        newUrls[key] = url;
      }

      _documentStatus[_normalizeDocType(docType)] = 'uploaded';

      final updated = _partnerData!.copyWith(
        documentUrls: newUrls,
        documentStatus: Map<String, String>.from(_documentStatus),
      );

      await _firestore
          .collection('delivery_partners')
          .doc(uid)
          .update(updated.toMap());

      _partnerData = updated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─────────────────────────────────────────────
  //  6. FINAL SUBMIT (mark as under verification)
  // ─────────────────────────────────────────────
  Future<bool> submitRegistration() async {
    _setLoading(true as AuthStatus?);
    try {
      final uid = _auth.currentUser!.uid;

      await _firestore.collection('delivery_partners').doc(uid).set({
        'registrationStatus': 'under_verification',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      _partnerData = _partnerData?.copyWith(
        registrationStatus: 'under_verification',
      );

      _setLoading(false as AuthStatus?);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false as AuthStatus?);
      return false;
    }
  }

  // ─────────────────────────────────────────────
  //  HELPERS
  // ─────────────────────────────────────────────
  Future<String> _uploadFile(String uid, String key, File file) async {
    final ref = _storage.ref('delivery_partners/$uid/$key.jpg');
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }

  String _normalizeDocType(String key) {
    if (key.startsWith('aadhar')) return 'aadhar';
    if (key.startsWith('pan')) return 'pan';
    if (key.startsWith('driving')) return 'drivingLicense';
    return key;
  }

  void _setLoading(AuthStatus? status) {
    _isLoading = true;
    if (status != null) _authStatus = status;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void reset() {
    _authStatus = AuthStatus.idle;
    _verificationId = '';
    _errorMessage = null;
    _phone = '';
    _partnerData = null;
    _localFiles.clear();
    _isLoading = false;
    notifyListeners();
  }
}

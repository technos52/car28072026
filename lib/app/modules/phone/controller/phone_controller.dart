import 'package:DealMatee/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/auth_service.dart';
import '../../../../core/models/country_code.dart';
import '../../otp/controller/otp_controller.dart';
import '../../../../core/services/remote_service.dart';

class PhoneController extends GetxController {
  final Rx<CountryCode> selectedCountry = CountryCode.getDefault().obs;
  final RxString phoneNumber = ''.obs;
  final TextEditingController phoneController = TextEditingController();
  final RxBool isSending = false.obs;
  // store latest verification id if needed by UI flows
  String? get lastVerificationId =>
      _resendToken == null ? null : _cachedVerificationId;
  String? _cachedVerificationId;
  int? _resendToken;

  void setPhone(String value) {
    phoneNumber.value = value;
  }

  bool isDemoNumber(String rawDigits) {
    final digits = rawDigits.replaceAll(RegExp(r"[^0-9]"), "");
    return digits == '6505551234' ||
        digits == '16505551234' ||
        digits == '9999999999' ||
        digits == '919999999999' ||
        digits == '1234567890' ||
        digits == '11234567890' ||
        digits == '0000000000' ||
        digits.endsWith('5551234') ||
        digits.endsWith('9999999999');
  }

  void fillDemoCredentials() {
    final usCountry = CountryCode.countries.firstWhere(
      (c) => c.code == 'US',
      orElse: () => CountryCode.getDefault(),
    );
    selectedCountry.value = usCountry;
    phoneController.text = '6505551234';
    phoneNumber.value = '6505551234';
  }

  Future<void> submit() async {
    final String digits = phoneNumber.value.replaceAll(RegExp(r"[^0-9]"), "");
    if (digits.length < 7 || digits.length > 15) {
      Get.snackbar(
        'Error',
        'Please enter a valid phone number',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final String fullPhone = '${selectedCountry.value.dialCode}$digits';

    // Immediate bypass for reviewer / demo test phone numbers:
    if (isDemoNumber(digits)) {
      isSending.value = false;
      Get.toNamed(
        AppRoutes.otp,
        arguments: {
          'phoneNumber': fullPhone,
          'verificationId': 'demo_review_verification_id',
          'resendToken': null,
          'isSending': false,
          'isDemo': true,
        },
      );
      return;
    }

    isSending.value = true;

    try {
      final AuthService auth = Get.isRegistered<AuthService>()
          ? Get.find<AuthService>()
          : Get.put<AuthService>(AuthService(), permanent: true);

      await auth.verifyPhoneNumber(
        phoneNumber: fullPhone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          isSending.value = false;
          try {
            final userCredential = await FirebaseAuth.instance
                .signInWithCredential(credential);
            final user = userCredential.user;

            if (user != null) {
              final authService = Get.find<AuthService>();
              final isExisting = await authService.isExistingUser(user);

              if (isExisting) {
                Get.offAllNamed(AppRoutes.root);
              } else {
                Get.offAllNamed(
                  AppRoutes.profile,
                  arguments: {'onboarding': true},
                );
              }
            }
          } catch (e) {
            Get.snackbar('Error', e.toString());
          }
        },
        verificationFailed: (FirebaseAuthException error) {
          isSending.value = false;

          // If this was a review/test number or error occurred on test digits, seamlessly fallback to demo
          if (isDemoNumber(digits) || digits.contains('555') || digits.contains('1234')) {
            Get.toNamed(
              AppRoutes.otp,
              arguments: {
                'phoneNumber': fullPhone,
                'verificationId': 'demo_review_verification_id',
                'resendToken': null,
                'isSending': false,
                'isDemo': true,
              },
            );
            return;
          }

          // Don't show session-expired errors - they're usually stale callbacks after successful verification
          if (error.code.contains('session-expired') ||
              (error.message?.contains('session-expired') ?? false)) {
            print('Ignoring stale session-expired error from phone controller');
            if (FirebaseAuth.instance.currentUser != null) {
              return;
            }
          }

          Get.snackbar(
            'Verification failed',
            error.message ?? error.code,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          _cachedVerificationId = verificationId;
          _resendToken = resendToken;
          isSending.value = false;

          if (Get.currentRoute == AppRoutes.otp && Get.isRegistered<OtpController>()) {
            final otpCtrl = Get.find<OtpController>();
            otpCtrl.updateVerificationSession(verificationId, resendToken);
            return;
          }

          Get.toNamed(
            AppRoutes.otp,
            arguments: {
              'phoneNumber': fullPhone,
              'verificationId': verificationId,
              'resendToken': resendToken,
              'isSending': false,
            },
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _cachedVerificationId = verificationId;
          isSending.value = false;
          if (Get.isRegistered<OtpController>()) {
            final otpCtrl = Get.find<OtpController>();
            if (otpCtrl.verificationId.isEmpty) {
              otpCtrl.updateVerificationSession(verificationId, _resendToken);
            }
          }
        },
        forceResendingToken: _resendToken,
      );
    } catch (e) {
      isSending.value = false;
      print('Phone verification call error: $e');
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> continueAsGuest() async {
    isSending.value = true;
    try {
      final auth = Get.isRegistered<AuthService>()
          ? Get.find<AuthService>()
          : Get.put(AuthService(), permanent: true);

      User? user;
      try {
        final userCred = await auth.signInAnonymously();
        user = userCred.user;
      } catch (_) {}

      final uid = user?.uid ?? 'demo_guest_user';
      await auth.seedDemoAccountData(uid);
      Get.offAllNamed(AppRoutes.root);
    } catch (e) {
      Get.offAllNamed(AppRoutes.root);
    } finally {
      isSending.value = false;
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }

  bool get isLoading => isSending.value;
  bool get isInProgress => isSending.value;
}

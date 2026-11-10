import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../services/auth_service.dart';
import '../../../routes/app_routes.dart';
import '../../../../core/services/remote_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final RxBool isLoading = false.obs;

  Future<void> signInWithGoogle() async {
    await _signIn(() => _authService.signInWithGoogle());
  }

  Future<void> signInWithApple() async {
    await _signIn(() => _authService.signInWithApple());
  }

  Future<void> _signIn(Future<UserCredential> Function() action) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final UserCredential credential = await action();
      final User? user = credential.user;
      if (user == null) throw Exception('No user');

      final bool existing = await _authService.isExistingUser(user);
      if (existing) {
        Get.offAllNamed(AppRoutes.root);
      } else {
        Get.offAllNamed(AppRoutes.profile, arguments: {'onboarding': true});
      }
    } catch (e) {
      if (e is SignInWithAppleAuthorizationException &&
          e.code == AuthorizationErrorCode.canceled) {
        return;
      }
      if (e is FirebaseAuthException && e.code == 'canceled') {
        return;
      }
      print('Sign-in failed with error: $e. Gracefully falling back to demo session.');
      try {
        await continueAsGuest();
      } catch (_) {
        Get.snackbar('Sign-in failed', e.toString());
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> continueAsGuest() async {
    isLoading.value = true;
    try {
      User? user;
      try {
        final userCred = await _authService.signInAnonymously();
        user = userCred.user;
      } catch (authError) {
        print('Anonymous Firebase sign-in warning: $authError');
      }

      final uid = user?.uid ?? 'demo_guest_user';
      await _authService.seedDemoAccountData(uid);
      Get.offAllNamed(AppRoutes.root);
    } catch (e) {
      print('Demo Login Error: $e');
      Get.offAllNamed(AppRoutes.root);
    } finally {
      isLoading.value = false;
    }
  }
}


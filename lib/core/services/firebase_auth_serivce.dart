import 'package:evently/core/services/snack_bar_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

abstract class FirebaseAuthService {
  static Future<bool> createAccount({
    required String name,
    required String emailAddress,
    required String password,
  }) async {
    EasyLoading.show();
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailAddress.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
      await FirebaseAuth.instance.signOut();
      SnackBarService.showSuccessMessage('Account created successfully');
      return true;
    } on FirebaseAuthException catch (e) {
      SnackBarService.showErrorMessage(e.message ?? 'Failed to create account.');
      return false;
    } catch (_) {
      SnackBarService.showErrorMessage('Something went wrong. Please try again.');
      return false;
    } finally {
      EasyLoading.dismiss();
    }
  }

  static Future<bool> login({
    required String emailAddress,
    required String password,
  }) async {
    EasyLoading.show();
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailAddress.trim(),
        password: password,
      );
      SnackBarService.showSuccessMessage('Logged in successfully');
      return true;
    } on FirebaseAuthException catch (e) {
      SnackBarService.showErrorMessage(e.message ?? 'Failed to login.');
      return false;
    } catch (_) {
      SnackBarService.showErrorMessage('Something went wrong. Please try again.');
      return false;
    } finally {
      EasyLoading.dismiss();
    }
  }

  static Future<void> signOut() => FirebaseAuth.instance.signOut();

  static Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      SnackBarService.showSuccessMessage('Password reset email sent.');
      return true;
    } on FirebaseAuthException catch (e) {
      SnackBarService.showErrorMessage(e.message ?? 'Could not send reset email.');
      return false;
    } catch (_) {
      SnackBarService.showErrorMessage('Something went wrong. Please try again.');
      return false;
    }
  }
}

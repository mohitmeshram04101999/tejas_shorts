import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:socialhook/common/controller/base_controller.dart';
import 'package:socialhook/common/functions/debounce_action.dart';
import 'package:socialhook/common/manager/firebase_notification_manager.dart';
import 'package:socialhook/common/manager/logger.dart';
import 'package:socialhook/common/manager/session_manager.dart';
import 'package:socialhook/common/service/api/common_service.dart';
import 'package:socialhook/common/service/api/notification_service.dart';
import 'package:socialhook/common/service/api/user_service.dart';
import 'package:socialhook/common/service/subscription/subscription_manager.dart';
import 'package:socialhook/languages/dynamic_translations.dart';
import 'package:socialhook/languages/languages_keys.dart';
import 'package:socialhook/model/general/settings_model.dart';
import 'package:socialhook/model/user_model/user_model.dart' as user;
import 'package:socialhook/screen/dashboard_screen/dashboard_screen.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:socialhook/utilities/const_res.dart';

class AuthScreenController extends BaseController {
  TextEditingController fullNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController forgetEmailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPassController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Fetch settings to ensure itemBaseUrl is available
    CommonService.instance.fetchGlobalSettings();
    FirebaseNotificationManager.instance;
  }

  Future<void> onLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty) {
      return showSnackBar(LKey.enterEmail.tr);
    }
    if (password.isEmpty) {
      return showSnackBar(LKey.enterAPassword.tr);
    }

    showLoader();

    if (GetUtils.isEmail(email)) {
      final UserCredential? credential = await signInWithEmailAndPassword();

      if (credential == null) {
        stopLoader();
        return showSnackBar(LKey.userNotFound.tr);
      }

      // Email verification check disabled - allow login without verification
      // if (credential.user?.emailVerified == false) {
      //   stopLoader();
      //   // Show dialog to resend verification email
      //   _showResendVerificationDialog(email);
      //   return;
      // }

      String fullname = credential.user?.displayName ?? email.split('@')[0];
      final user.User? data = await _registration(
          identity: email, loginMethod: LoginMethod.email, fullname: fullname, loginVia: LoginVia.loginInUser);
      stopLoader();

      if (data != null) {
        _navigateScreen(data);
      }
    } else {
      final user.User? data = await _registration(
          identity: email, loginMethod: LoginMethod.email, loginVia: LoginVia.logInFakeUser, password: password);
      stopLoader();

      if (data != null) {
        _navigateScreen(data);
      }
    }
  }

  Future<void> onCreateAccount() async {
    if (fullNameController.text.trim().isEmpty) {
      return showSnackBar(LKey.fullNameEmpty.tr);
    }
    if (emailController.text.trim().isEmpty) {
      return showSnackBar(LKey.enterEmail.tr);
    }
    if (passwordController.text.trim().isEmpty) {
      return showSnackBar(LKey.enterAPassword.tr);
    }
    if (confirmPassController.text.trim().isEmpty) {
      return showSnackBar(LKey.confirmPasswordEmpty.tr);
    }
    if (!GetUtils.isEmail(emailController.text.trim())) {
      return showSnackBar(LKey.invalidEmail.tr);
    }
    if (passwordController.text.trim() != confirmPassController.text.trim()) {
      return showSnackBar(LKey.passwordMismatch.tr);
    }
    showLoader();
    UserCredential? credential = await createUserWithEmailAndPassword();
    if (credential != null) {
      await _registration(
          identity: emailController.text.trim(),
          loginMethod: LoginMethod.email,
          fullname: fullNameController.text.trim(),
          loginVia: LoginVia.loginInUser);
      credential.user?.updateDisplayName(fullNameController.text.trim());
      // Email verification disabled - don't send verification email
      // credential.user?.sendEmailVerification();
      Get.back();
      Get.back();
      // showSnackBar(LKey.verificationLinkSent.tr);
    }
  }

  void onGoogleTap() async {
    showLoader();
    UserCredential? credential;
    try {
      credential = await signInWithGoogle();
    } catch (e) {
      stopLoader();
      Loggers.error('Google login error: $e');
      String errorMessage = e.toString();
      if (errorMessage.contains('canceled') || errorMessage.contains('cancel')) {
        showSnackBar('Google sign-in was canceled');
      } else if (errorMessage.contains('network')) {
        showSnackBar('Network error. Please check your internet connection.');
      } else {
        showSnackBar('Failed to sign in with Google: ${e.toString()}');
      }
      return;
    }

    if (credential?.user == null) {
      stopLoader();
      showSnackBar('Failed to get user information from Google');
      return;
    }
    
    user.User? data = await _registration(
        identity: credential?.user?.email ?? '',
        loginMethod: LoginMethod.google,
        fullname: credential?.user?.displayName ?? credential?.user?.email?.split('@')[0],
        loginVia: LoginVia.loginInUser);
    stopLoader();
    if (data != null) {
      _navigateScreen(data);
    } else {
      showSnackBar('Failed to register/login user');
    }
  }

  void onAppleTap() async {
    showLoader();
    UserCredential? credential;
    try {
      credential = await signInWithApple();
      Loggers.info(
          'EMAIL : ${credential.user?.email} FULLNAME : ${credential.user?.displayName ?? credential.user?.email?.split('@')[0]}');
    } catch (e) {
      Loggers.error(e);
      Get.back();
    }
    if (credential?.user == null) return;
    user.User? data = await _registration(
        identity: credential?.user?.email ?? '',
        loginMethod: LoginMethod.apple,
        fullname: credential?.user?.displayName ?? credential?.user?.email?.split('@')[0],
        loginVia: LoginVia.loginInUser);
    Get.back();
    if (data != null) {
      _navigateScreen(data);
    }
  }

  Future<user.User?> _registration(
      {required String identity,
      required LoginMethod loginMethod,
      String? fullname,
      required LoginVia loginVia,
      String? password}) async {
    String? deviceToken = await FirebaseNotificationManager.instance.getNotificationToken();
    if (deviceToken == null) return null;

    user.User? userData;
    switch (loginVia) {
      case LoginVia.loginInUser:
        userData = await UserService.instance
            .logInUser(identity: identity, loginMethod: loginMethod, deviceToken: deviceToken, fullName: fullname);
      case LoginVia.logInFakeUser:
        userData = await UserService.instance
            .logInFakeUser(identity: identity, loginMethod: loginMethod, deviceToken: deviceToken, password: password);
    }

    Setting? setting = SessionManager.instance.getSettings();
    if (userData?.isDummy == 0 && userData?.newRegister == true && setting?.registrationBonusStatus == 1) {
      final translations = Get.find<DynamicTranslations>();
      final languageData = translations.keys[userData?.appLanguage] ?? {};

      NotificationService.instance.pushNotification(
          title: languageData[LKey.registrationBonusTitle] ?? LKey.registrationBonusTitle.tr,
          body: languageData[LKey.registrationBonusDescription] ?? LKey.registrationBonusDescription.tr,
          type: NotificationType.other,
          deviceType: userData?.device,
          token: userData?.deviceToken,
          authorizationToken: userData?.token?.authToken);
    }
    SubscriptionManager.shared.login('${userData?.id}');
    if (userData != null) {
      // Subscribe My Following Ids For Live streaming notification
      return userData;
    }
    return null;
  }

  Future<UserCredential?> createUserWithEmailAndPassword() async {
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: emailController.text.trim(), password: passwordController.text.trim());
      SessionManager.instance.setPassword(passwordController.text.trim());
      return credential;
    } on FirebaseAuthException catch (e) {
      stopLoader();
      Loggers.error(e.message);
      if (e.code == 'weak-password') {
        showSnackBar(LKey.weakPassword.tr);
      } else if (e.code == 'email-already-in-use') {
        showSnackBar(LKey.accountExists.tr);
      } else {
        showSnackBar(e.message);
      }
      return null;
    }
  }

  Future<UserCredential?> signInWithEmailAndPassword() async {
    try {
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: emailController.text.trim(), password: passwordController.text.trim());
      return credential;
    } on FirebaseAuthException catch (e) {
      stopLoader();
      if (e.code == 'user-not-found') {
        showSnackBar(LKey.noUserFound.tr);
        Loggers.info(LKey.noUserFound.tr);
      } else if (e.code == 'wrong-password') {
        showSnackBar(LKey.incorrectPassword.tr);
        Loggers.info(LKey.incorrectPassword.tr);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      // Initialize GoogleSignIn with serverClientId (required for Android in google_sign_in 7.2.0)
      // Check if Web Client ID is configured
      if (googleSignInWebClientId.contains('XXXXXXXXXXXX')) {
        throw Exception('Web Client ID not configured. Please add it in const_res.dart');
      }
      
      // Configure GoogleSignIn instance
      await GoogleSignIn.instance.initialize(
        serverClientId: googleSignInWebClientId,
      );
      
      // Trigger the authentication flow using authenticate() method
      final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate();

      // Obtain the auth details from the request (authentication is a getter, not async)
      final GoogleSignInAuthentication googleAuth = account.authentication;

      if (googleAuth.idToken == null) {
        throw Exception('Failed to get ID token from Google');
      }

      // Create a new credential
      // Note: For google_sign_in 7.2.0, authentication object has idToken
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Once signed in, return the UserCredential
      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      Loggers.error('Google Sign-In Error: $e');
      rethrow;
    }
  }

  Future<UserCredential> signInWithApple() async {
    // Request credential for the currently signed in Apple account.
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
    );

    // Create an `OAuthCredential` from the credential returned by Apple.
    final oauthCredential = OAuthProvider("apple.com")
        .credential(idToken: appleCredential.identityToken, accessToken: appleCredential.authorizationCode);

    return await FirebaseAuth.instance.signInWithCredential(oauthCredential);
  }

  void forgetPassword() async {
    final email = forgetEmailController.text.trim();
    if (email.isEmpty) {
      showSnackBar(LKey.enterEmail.tr);
      return;
    }
    showLoader();
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      stopLoader();
      Get.back(); // Close the BottomSheet
      showSnackBar(LKey.resetPasswordLinkSent.tr);
    } on FirebaseAuthException catch (e) {
      stopLoader();
      showSnackBar(e.message ?? "An error occurred. Please try again.");
    }
  }

  void _showResendVerificationDialog(String email) {
    Get.dialog(
      AlertDialog(
        title: Text(LKey.verifyEmailFirst.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Verification email has been sent to $email'),
            const SizedBox(height: 10),
            const Text('Please check your email and click the verification link.'),
            const SizedBox(height: 10),
            const Text('Didn\'t receive the email?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _resendVerificationEmail();
            },
            child: const Text('Resend Email'),
          ),
        ],
      ),
    );
  }

  Future<void> _resendVerificationEmail() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        showSnackBar('Verification email sent! Please check your inbox.');
      } else {
        // Try to sign in again to get current user
        final credential = await signInWithEmailAndPassword();
        if (credential != null && !credential.user!.emailVerified) {
          await credential.user!.sendEmailVerification();
          showSnackBar('Verification email sent! Please check your inbox.');
        }
      }
    } catch (e) {
      Loggers.error('Error resending verification email: $e');
      showSnackBar('Error sending verification email. Please try again.');
    }
  }

  void _navigateScreen(user.User? data) {
    DebounceAction.shared.call(() async {
      // Ensure settings are loaded before navigating (for itemBaseUrl)
      if (SessionManager.instance.getSettings()?.itemBaseUrl == null) {
        await CommonService.instance.fetchGlobalSettings();
      }
      SessionManager.instance.setLogin(true);
      SessionManager.instance.setUser(data);
      Get.offAll(() => DashboardScreen(myUser: data));
    }, milliseconds: 250);
  }
}

enum LoginVia { loginInUser, logInFakeUser }

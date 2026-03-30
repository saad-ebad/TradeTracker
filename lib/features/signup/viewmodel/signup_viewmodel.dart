import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../fdk/view/dashboard_screen.dart';
import '../../../data/onboarding_repository.dart';
import '../../../data/onboardig_state.dart';
import '../../../data/services/location_service.dart';
import '../model/signup_models.dart';
import '../view/add_service.dart';
import '../view/add_product.dart';
import '../view/email_entry_screen.dart';
import '../view/email_verification_screen.dart';
import '../view/set_pin_screen.dart';
import '../view/welcome_screen.dart';

final signupViewModelProvider = Provider<SignupViewModel>((ref) {
  return SignupViewModel();
});

class SignupViewModel {
  SignupViewModel() {
    _onboardingRepository = OnboardingRepository();
    _locationService = LocationService(_onboardingRepository);
  }

  late final OnboardingRepository _onboardingRepository;
  late final LocationService _locationService;

  EmailModel? email;
  OtpModel? otp;
  BusinessSetupModel? business;
  PinModel? pin;

  // Navigate to next screen
  void goToEmailEntry(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EmailEntryScreen()),
    );
  }

  Future<void> onEmailSubmitted(BuildContext context, String email) async {
    this.email = EmailModel(email);
    // TODO: integrate your API call here to send verification code to [email].
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EmailVerificationScreen()),
    );
  }

  Future<void> verifyOtpAndProceed(BuildContext context, String code) async {
    if (email == null) return;

    otp = OtpModel(code);
    // TODO: verify the OTP with your backend before proceeding.

    await _onboardingRepository.setEmailVerified(email!.email);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SetPinScreen()),
    );
  }

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> onPinSet(BuildContext context, String pinValue) async {
    pin = PinModel(pinValue);

    final hash = _hashPin(pinValue);
    await _onboardingRepository.setPin(hash);

    // Run location in background - do not block navigation.
    // getCurrentPosition() can hang on simulators/emulators.
    _locationService.captureCountryAndCurrency();
  }

  Future<OnboardingState> loadOnboardingState() {
    return _onboardingRepository.getState();
  }

  Future<void> saveCurrencySelection(
    String currency,
    String currencySymbol,
  ) async {
    await _onboardingRepository.setCurrency(
      currency: currency,
      currencySymbol: currencySymbol,
    );
  }

  Future<void> completeBusinessSetupAndNavigate(
    BuildContext context, {
    required BusinessSetupModel businessData,
  }) async {
    business = businessData;

    final type = businessData.businessType == 'product' ? 'product' : 'service';
    await _onboardingRepository.setBusinessType(type);

    if (type == 'product') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AddProductScreen(onboardingRepository: _onboardingRepository),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AddServiceScreen(onboardingRepository: _onboardingRepository),
        ),
      );
    }
  }

  void goToWelcome(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  void completeSignup(
    BuildContext context, {
    BusinessSetupModel? businessData,
    PinModel? pinData,
  }) {
    if (businessData != null) business = businessData;
    if (pinData != null) pin = pinData;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardScreen(),
      ),
      (route) => false,
    );
  }
}
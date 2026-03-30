import 'data/onboarding_repository.dart';

enum StartDestination {
  email,
  pin,
  businessSetup,
  addProduct,
  addService,
  dashboard,
}

class OnboardingFlow {
  final OnboardingRepository _repo;

  OnboardingFlow(this._repo);

  Future<StartDestination> resolveStart() async {
    final state = await _repo.getState();

    if (state.onboardingCompleted) {
      return StartDestination.dashboard;
    }

    if (!state.emailVerified) {
      return StartDestination.email;
    }

    if (!state.pinCreated) {
      return StartDestination.pin;
    }

    // After PIN, you will set location & currency.
    // Then business type, then product/service item.
    if (state.businessType == null) {
      return StartDestination.businessSetup;
    }

    if (state.businessType == 'product') {
      // if no product, go to add product
      final hasProduct = await _repo.hasAnyProduct();
      if (!hasProduct) return StartDestination.addProduct;
    } else if (state.businessType == 'service') {
      final hasService = await _repo.hasAnyService();
      if (!hasService) return StartDestination.addService;
    }

    return StartDestination.dashboard;
  }
}
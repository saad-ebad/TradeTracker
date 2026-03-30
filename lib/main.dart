import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/onboarding_repository.dart';
import 'features/fdk/view/dashboard_screen.dart';
import 'features/signup/view/set_pin_screen.dart';
import 'features/signup/view/business_setup_screen.dart';
import 'features/signup/view/welcome_screen.dart';
import 'features/signup/view/add_product.dart';
import 'features/signup/view/add_service.dart';
import 'onboarding_flow.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const OnboardingEntry(),
    );
  }
}

class OnboardingEntry extends StatefulWidget {
  const OnboardingEntry({super.key});

  @override
  State<OnboardingEntry> createState() => _OnboardingEntryState();
}

class _OnboardingEntryState extends State<OnboardingEntry> {
  StartDestination? _destination;

  @override
  void initState() {
    super.initState();
    _resolveStart();
  }

  Future<void> _resolveStart() async {
    final repo = OnboardingRepository();
    final flow = OnboardingFlow(repo);
    final dest = await flow.resolveStart();
    if (!mounted) return;
    setState(() {
      _destination = dest;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_destination == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    switch (_destination!) {
      case StartDestination.email:
        // First-time users can still see Welcome, which then leads to EmailEntry.
        return const WelcomeScreen();
      case StartDestination.pin:
        return const SetPinScreen();
      case StartDestination.businessSetup:
        return const BusinessSetupScreen();
      case StartDestination.addProduct:
        return AddProductScreen(onboardingRepository: OnboardingRepository());
      case StartDestination.addService:
        return AddServiceScreen(onboardingRepository: OnboardingRepository());
      case StartDestination.dashboard:
        return DashboardScreen();
    }
  }
}

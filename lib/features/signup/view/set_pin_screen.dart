import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ziepie_khatta_app/features/signup/view/business_setup_screen.dart';

import '../../../core/themes/app_theme.dart';
import '../viewmodel/signup_viewmodel.dart';
import '../widgets/pin_input_field.dart';

class SetPinScreen extends ConsumerStatefulWidget {
  const SetPinScreen({super.key});

  @override
  ConsumerState<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends ConsumerState<SetPinScreen> {
  String _firstPin = '';
  String _confirmPin = '';
  bool _pinMatch = false;
  bool _showConfirm = false;

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.read(signupViewModelProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back, size: 18),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.language, size: 16),
                          SizedBox(width: 4),
                          Text('English', style: TextStyle(fontSize: 14)),
                          Icon(Icons.keyboard_arrow_down, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(Icons.shield, color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Set App PIN',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'This PIN protects your business data',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 40),
                      // Create PIN
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Create 4-digit PIN', style: TextStyle(fontWeight: FontWeight.w500)),
                      ),
                      const SizedBox(height: 12),
                      PinInputField(
                        onCompleted: (pin) {
                          setState(() {
                            _firstPin = pin;
                            _showConfirm = true;
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      // Confirm PIN
                      if (_showConfirm) ...[
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Confirm your PIN', style: TextStyle(fontWeight: FontWeight.w500)),
                        ),
                        const SizedBox(height: 12),
                        PinInputField(
                          onCompleted: (pin) {
                            setState(() {
                              _confirmPin = pin;
                              _pinMatch = (_firstPin == pin);
                            });
                          },
                          onChanged: () {
                            // reset match status if typing
                            if (_pinMatch) setState(() => _pinMatch = true);
                          },
                        ),
                        const SizedBox(height: 12),
                        if (_confirmPin.length == 4)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _pinMatch ? Icons.check_circle : Icons.cancel,
                                color: _pinMatch ? Colors.green : Colors.red,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _pinMatch ? 'PINs match' : "PINs don't match",
                                style: TextStyle(
                                  color: _pinMatch ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                      ],
                      const SizedBox(height: 30),
                      // Continue button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: (_firstPin.length == 4 &&
                              _confirmPin.length == 4 &&
                              _pinMatch)
                              ? () async {
                            try {
                              await viewModel.onPinSet(context, _firstPin);
                            } catch (e) {
                              debugPrint(e.toString());
                            }

                            if (!context.mounted) return;

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BusinessSetupScreen(),
                              ),
                            );
                          }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 4,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.arrow_forward),
                              SizedBox(width: 8),
                              Text('Continue', style: TextStyle(fontSize: 18)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      // Security info
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: Color(0xFFDBEAFE),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.info, color: AppTheme.primaryBlue, size: 16),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('PIN Security',
                                      style: TextStyle(fontWeight: FontWeight.w500)),
                                  SizedBox(height: 4),
                                  Text(
                                    'Your PIN will be required to access the app. You can change it later in Settings if forgotten.',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom help
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lightbulb, size: 14),
                    const SizedBox(width: 4),
                    const Text('Use memorable digits', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 16),
                    const Icon(Icons.settings, size: 14),
                    const SizedBox(width: 4),
                    const Text('Change in Settings', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
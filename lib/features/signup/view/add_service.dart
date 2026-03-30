import 'package:flutter/material.dart';
import '../../../data/onboarding_repository.dart';
import '../../fdk/view/dashboard_screen.dart';

class AddServiceScreen extends StatefulWidget {
  final OnboardingRepository onboardingRepository;

  const AddServiceScreen({super.key, required this.onboardingRepository});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  bool _saving = false;

  Future<void> _onSave() async {
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim());

    if (name.isEmpty || price == null) return;

    setState(() => _saving = true);

    try {
      await widget.onboardingRepository.addService(
        name: name,
        price: price,
      );

      await widget.onboardingRepository.setOnboardingCompleted();

      if (!mounted) return;
      MaterialPageRoute(builder: (context) => DashboardScreen());

    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Service")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Service Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Service Price",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _onSave,
                child: _saving
                    ? const CircularProgressIndicator()
                    : const Text("Save Service"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
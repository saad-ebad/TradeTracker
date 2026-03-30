// import 'package:flutter/material.dart';
// import '../../../data/onboarding_repository.dart';
//
// class AddProductScreen extends StatefulWidget {
//   final OnboardingRepository onboardingRepository;
//
//   const AddProductScreen({
//     super.key,
//     required this.onboardingRepository,
//   });
//
//   @override
//   State<AddProductScreen> createState() => _AddProductScreenState();
// }
//
// class _AddProductScreenState extends State<AddProductScreen> {
//   final _nameController = TextEditingController();
//   final _priceController = TextEditingController();
//   bool _saving = false;
//
//   Future<void> _onSave() async {
//     final name = _nameController.text.trim();
//     final priceText = _priceController.text.trim();
//     if (name.isEmpty || priceText.isEmpty) return;
//
//     final price = double.tryParse(priceText);
//     if (price == null) return;
//
//     setState(() => _saving = true);
//     try {
//       await widget.onboardingRepository.addProduct(
//         name: name,
//         price: price,
//       );
//
//       // First product added → onboarding complete
//       await widget.onboardingRepository.setOnboardingCompleted();
//
//       if (!mounted) return;
//       Navigator.of(context).pushReplacementNamed('/dashboard');
//     } finally {
//       if (mounted) setState(() => _saving = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Placeholder(); // replace with your design
//   }
// }


import 'package:flutter/material.dart';
import '../../../data/onboarding_repository.dart';
import '../../fdk/view/dashboard_screen.dart';

class AddProductScreen extends StatefulWidget {
  final OnboardingRepository onboardingRepository;

  const AddProductScreen({super.key, required this.onboardingRepository});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameController = TextEditingController();
  final _stockController = TextEditingController();
  final _priceController = TextEditingController();

  String _unit = 'pcs';
  bool _saving = false;

  Future<void> _onSave() async {
    final name = _nameController.text.trim();
    final stock = int.tryParse(_stockController.text.trim());
    final price = double.tryParse(_priceController.text.trim());

    if (name.isEmpty || stock == null || price == null) return;

    setState(() => _saving = true);

    try {
      await widget.onboardingRepository.addProduct(
        name: name,
        price: price,
        stock: stock,
        unit: _unit,
      );

      await widget.onboardingRepository.setOnboardingCompleted();

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardScreen()),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Product Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Available Stock",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField(
              value: _unit,
              items: const [
                DropdownMenuItem(value: "pcs", child: Text("Pieces")),
                DropdownMenuItem(value: "kg", child: Text("Kilogram")),
                DropdownMenuItem(value: "ltr", child: Text("Litre")),
              ],
              onChanged: (value) {
                setState(() {
                  _unit = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Unit",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Price",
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
                    : const Text("Save Product"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
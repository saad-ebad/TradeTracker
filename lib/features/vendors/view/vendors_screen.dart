




import 'package:flutter/material.dart';
import 'package:flutter_contacts_service/flutter_contacts_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ziepie_khatta_app/features/vendors/view/vendor_ledger_screen.dart';
import '../../../core/themes/app_theme.dart';
import '../../../data/app_database.dart';
import '../../customers/view/customers_screen.dart';
import '../../fdk/view/dashboard_screen.dart';
import '../../fdk/view/make_sale_screen.dart';
import '../../fdk/view/products_services_screen.dart';
import '../../fdk/widgets/bottom_nav_bar.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../model/add_vendor_model.dart';
import '../model/vendor_model.dart';
import '../viewmodel/vendors_viewmodel.dart';
import '../widgets/vendor_card.dart';

class VendorsScreen extends ConsumerStatefulWidget {
  final bool openAddVendorModal;
  const VendorsScreen({super.key, this.openAddVendorModal = false});

  @override
  ConsumerState<VendorsScreen> createState() => _VendorsScreenState();
}

class _VendorsScreenState extends ConsumerState<VendorsScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filter);
    // If widget.openAddVendorModal is true, show modal after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.openAddVendorModal) {
        _showAddVendorModal();
      }
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_filter);
    _searchController.dispose();
    super.dispose();
  }

  void _filter() {
    setState(() {}); // rebuild with new search text
  }

  List<Vendor> _getFilteredVendors() {
    final vendors = ref.watch(vendorsViewModelProvider);
    final query = _searchController.text;
    if (query.isEmpty && _selectedFilter == 'all') return vendors;
    return vendors.where((v) {
      final matchesQuery = v.name.toLowerCase().contains(query.toLowerCase()) ||
          v.phone.toLowerCase().contains(query.toLowerCase());
      if (_selectedFilter == 'all') return matchesQuery;
      if (_selectedFilter == 'you-owe') {
        return matchesQuery && v.balanceType == VendorBalanceType.youOwe && v.balance > 0;
      }
      if (_selectedFilter == 'vendor-owes') {
        return matchesQuery && v.balanceType == VendorBalanceType.vendorOwes && v.balance > 0;
      }
      return matchesQuery;
    }).toList();
  }

  void _showAddVendorModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => const AddVendorModal(), // no currencySymbol needed
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredVendors = _getFilteredVendors();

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
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Vendors',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _showAddVendorModal,
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, size: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              // Search
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search vendors...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Add Vendor Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ElevatedButton(
                  onPressed: _showAddVendorModal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 18),
                      SizedBox(width: 8),
                      Text('Add Vendor'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Filter tabs (with localized labels)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _buildFilterTab('All', 'all'),
                    _buildFilterTab('ادا کرنے ہیں /ایڈوانس', 'you-owe'),
                    _buildFilterTab('وصول کرنے ہیں', 'vendor-owes'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Vendors list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredVendors.length,
                  itemBuilder: (context, index) {
                    final vendor = filteredVendors[index];
                    return VendorCard(
                      vendor: vendor,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VendorLedgerScreen(vendor: vendor),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 5) return;
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const CustomersScreen()),
              );
              break;
            case 2:
            // Already here
              break;
            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProductsServicesScreen()),
              );
              break;
            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MakeSaleScreen()),
              );
              break;
          }
        },
      ),
    );
  }

  Widget _buildFilterTab(String label, String filterValue) {
    final isSelected = _selectedFilter == filterValue;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filterValue;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

// AddVendorModal (now ConsumerStatefulWidget)
class AddVendorModal extends ConsumerStatefulWidget {
  const AddVendorModal({super.key});

  @override
  ConsumerState<AddVendorModal> createState() => _AddVendorModalState();
}

class _AddVendorModalState extends ConsumerState<AddVendorModal> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _balanceController = TextEditingController();
  VendorBalanceType _selectedBalanceType = VendorBalanceType.youOwe;

  Future<void> _pickContact() async {
    // Request permission
    PermissionStatus status = await Permission.contacts.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contacts permission denied')),
        );
      }
      return;
    }

    try {
      // Open device contact picker (returns ContactInfo? on selection, null if canceled)
      final ContactInfo? contact = await FlutterContactsService.openDeviceContactPicker();
      if (contact != null && mounted) {
        // Set name
        if (contact.displayName != null && contact.displayName!.isNotEmpty) {
          _nameController.text = contact.displayName!;
        }
        // Set first phone number (if available)
        if (contact.phones != null && contact.phones!.isNotEmpty) {
          // Assuming Phone object has a 'value' field. Adjust if different.
          _phoneController.text = contact.phones!.first.value ?? '';
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking contact: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyAsync = ref.watch(currencySymbolProvider);
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Add Vendor',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickContact,
            icon: const Icon(Icons.contacts),
            label: const Text('Pick from Contacts'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Vendor Name *',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Opening Balance (Optional)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildBalanceTypeButton(
                        'ادا کرنے ہیں /ایڈوانس',
                        VendorBalanceType.youOwe,
                        Colors.red,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildBalanceTypeButton(
                        'وصول کرنے ہیں',
                        VendorBalanceType.vendorOwes,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _balanceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(12),
                      child: currencyAsync.when(
                        data: (symbol) => Text(symbol),
                        loading: () => const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                        error: (_, __) => const Text('₹'),
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Leave as 0 if no opening balance',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveVendor,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Save Vendor'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildBalanceTypeButton(String label, VendorBalanceType type, Color color) {
    final isSelected = _selectedBalanceType == type;
    return InkWell(
      onTap: () => setState(() => _selectedBalanceType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey.shade50,
          border: Border.all(color: isSelected ? color : Colors.grey.shade300, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  void _saveVendor() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter vendor name')),
      );
      return;
    }
    final balance = double.tryParse(_balanceController.text) ?? 0;
    final model = AddVendorModel(
      name: _nameController.text,
      phone: _phoneController.text,
      openingBalance: balance,
      balanceType: _selectedBalanceType,
    );
    // Now ref is available because this is a ConsumerState
    ref.read(vendorsViewModelProvider.notifier).addVendor(model);
    Navigator.pop(context);
  }
}
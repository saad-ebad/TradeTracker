import 'package:ziepie_khatta_app/features/vendors/model/vendor_model.dart';

class AddVendorModel {
  final String name;
  final String phone;
  final double openingBalance;
  final VendorBalanceType balanceType;

  AddVendorModel({
    required this.name,
    required this.phone,
    required this.openingBalance,
    required this.balanceType,
  });
}
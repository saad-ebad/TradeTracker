
import 'customer_model.dart';

class AddCustomerModel {
  final String name;
  final String phone;
  final double openingBalance;
  final BalanceType balanceType;

  AddCustomerModel({
    required this.name,
    required this.phone,
    required this.openingBalance,
    required this.balanceType,
  });
}
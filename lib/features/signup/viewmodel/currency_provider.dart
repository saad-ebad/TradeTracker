import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/app_database.dart';

final currencySymbolProvider = FutureProvider<String>((ref) async {
  return await AppDatabase.instance.getCurrencySymbol();
});
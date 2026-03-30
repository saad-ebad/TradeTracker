import 'package:sqflite/sqflite.dart';
import 'app_database.dart';
import 'onboardig_state.dart';

class OnboardingRepository {
  static const _table = 'users_onboarding';

  Future<OnboardingState> getState() async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(_table, limit: 1);
    if (result.isEmpty) {
      // create initial row
      final id = await db.insert(_table, OnboardingState().toMap());
      return OnboardingState(id: id);
    } else {
      return OnboardingState.fromMap(result.first);
    }
  }

  Future<void> _saveState(OnboardingState state) async {
    final db = await AppDatabase.instance.database;
    if (state.id == null) {
      await db.insert(_table, state.toMap());
      return;
    }
    await db.update(
      _table,
      state.toMap(),
      where: 'id = ?',
      whereArgs: [state.id],
    );
  }

  Future<void> setEmailVerified(String email) async {
    final current = await getState();
    final updated = current.copyWith(
      email: email,
      emailVerified: true,
    );
    await _saveState(updated);
  }

  Future<void> setPin(String pinHash) async {
    final current = await getState();
    final updated = current.copyWith(
      pinHash: pinHash,
      pinCreated: true,
    );
    await _saveState(updated);
  }

  Future<void> setCurrency({
    required String currency,
    required String currencySymbol,
    String? country,
  }) async {
    final current = await getState();
    final updated = current.copyWith(
      currency: currency,
      currencySymbol: currencySymbol,
      country: country ?? current.country,
    );
    await _saveState(updated);
  }

  Future<void> setLocationAndCurrency({
    required String country,
    required String currency,
    required String currencySymbol,
  }) async {
    final current = await getState();
    final updated = current.copyWith(
      country: country,
      currency: currency,
      currencySymbol: currencySymbol,
    );
    await _saveState(updated);
  }

  Future<void> setBusinessType(String businessType) async {
    final current = await getState();
    final updated = current.copyWith(businessType: businessType);
    await _saveState(updated);
  }

  Future<void> setOnboardingCompleted() async {
    final current = await getState();
    final updated = current.copyWith(onboardingCompleted: true);
    await _saveState(updated);
  }

  // Products / Services

  Future<void> addProduct({
    required String name,
    required double price,
    required int stock,
    required String unit,
  }) async {
    final db = await AppDatabase.instance.database;

    await db.insert('products', {
      'name': name,
      'price': price,
      'stock': stock,
      'unit': unit,
    });
  }

  Future<void> addService({
    required String name,
    required double price,
  }) async {
    final db = await AppDatabase.instance.database;
    await db.insert('services', {
      'name': name,
      'price': price,
    });
  }

  Future<bool> hasAnyProduct() async {
    final db = await AppDatabase.instance.database;
    final result =
    await db.rawQuery('SELECT COUNT(*) as cnt FROM products LIMIT 1');
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  Future<bool> hasAnyService() async {
    final db = await AppDatabase.instance.database;
    final result =
    await db.rawQuery('SELECT COUNT(*) as cnt FROM services LIMIT 1');
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }
}
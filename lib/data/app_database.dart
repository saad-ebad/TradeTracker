//
//
//
// import 'package:path/path.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:sqflite/sqflite.dart';
// import '../../features/fdk/model/product_model.dart';
// import '../../features/customers/model/customer_model.dart';
// import '../../features/customers/model/transaction_model.dart';
// import '../../features/vendors/model/vendor_model.dart';
// import '../../features/vendors/model/vendor_transaction_model.dart';
//
// class AppDatabase {
//   AppDatabase._internal();
//   static final AppDatabase instance = AppDatabase._internal();
//
//   static const _dbName = 'ziepie_khatta_app.db';
//   static const _dbVersion = 6;
//
//   Database? _db;
//
//   Future<Database> get database async {
//     if (_db != null) return _db!;
//     _db = await _initDb();
//     return _db!;
//   }
//
//   Future<Database> _initDb() async {
//     final dir = await getApplicationDocumentsDirectory();
//     final path = join(dir.path, _dbName);
//     return openDatabase(
//       path,
//       version: _dbVersion,
//       onCreate: _onCreate,
//       onUpgrade: _onUpgrade,
//     );
//   }
//
//   Future<void> _onCreate(Database db, int version) async {
//     // Users onboarding
//     await db.execute('''
//       CREATE TABLE users_onboarding (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         email TEXT,
//         email_verified INTEGER NOT NULL DEFAULT 0,
//         pin TEXT,
//         pin_created INTEGER NOT NULL DEFAULT 0,
//         country TEXT,
//         currency TEXT,
//         currency_symbol TEXT,
//         business_type TEXT,
//         onboarding_completed INTEGER NOT NULL DEFAULT 0
//       );
//     ''');
//
//     // Products and services
//     await db.execute('''
//       CREATE TABLE products (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         name TEXT NOT NULL,
//         price REAL NOT NULL,
//         stock INTEGER,
//         unit TEXT
//       );
//     ''');
//
//     await db.execute('''
//       CREATE TABLE services (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         name TEXT NOT NULL,
//         price REAL NOT NULL
//       );
//     ''');
//
//     // Customers and their transactions
//     await db.execute('''
//       CREATE TABLE customers (
//         id TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         phone TEXT,
//         balance REAL NOT NULL,
//         balanceType INTEGER NOT NULL
//       );
//     ''');
//
//     await db.execute('''
//       CREATE TABLE transactions (
//         id TEXT PRIMARY KEY,
//         customerId TEXT NOT NULL,
//         title TEXT NOT NULL,
//         dateTime INTEGER NOT NULL,
//         amount REAL NOT NULL,
//         type INTEGER NOT NULL,
//         items TEXT,
//         runningBalance REAL NOT NULL,
//         paymentMethod TEXT,
//         amountTendered REAL,
//         FOREIGN KEY (customerId) REFERENCES customers (id) ON DELETE CASCADE
//       );
//     ''');
//
//     // Vendors and their transactions
//     await db.execute('''
//       CREATE TABLE vendors (
//         id TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         phone TEXT,
//         balance REAL NOT NULL,
//         balanceType INTEGER NOT NULL
//       );
//     ''');
//
//     await db.execute('''
//       CREATE TABLE vendor_transactions (
//         id TEXT PRIMARY KEY,
//         vendorId TEXT NOT NULL,
//         title TEXT NOT NULL,
//         dateTime INTEGER NOT NULL,
//         amount REAL NOT NULL,
//         type INTEGER NOT NULL,
//         items TEXT,
//         runningBalance REAL NOT NULL,
//         paymentMethod TEXT,
//         amountTendered REAL,
//         FOREIGN KEY (vendorId) REFERENCES vendors (id) ON DELETE CASCADE
//       );
//     ''');
//   }
//
//   Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
//     if (oldVersion < 2) {
//       await db.execute("ALTER TABLE products ADD COLUMN stock INTEGER;");
//       await db.execute("ALTER TABLE products ADD COLUMN unit TEXT;");
//     }
//     if (oldVersion < 3) {
//       await db.execute('''
//         CREATE TABLE customers (
//           id TEXT PRIMARY KEY,
//           name TEXT NOT NULL,
//           phone TEXT,
//           balance REAL NOT NULL,
//           balanceType INTEGER NOT NULL
//         );
//       ''');
//       await db.execute('''
//         CREATE TABLE transactions (
//           id TEXT PRIMARY KEY,
//           customerId TEXT NOT NULL,
//           title TEXT NOT NULL,
//           dateTime INTEGER NOT NULL,
//           amount REAL NOT NULL,
//           type INTEGER NOT NULL,
//           items TEXT,
//           runningBalance REAL NOT NULL,
//           FOREIGN KEY (customerId) REFERENCES customers (id) ON DELETE CASCADE
//         );
//       ''');
//     }
//     if (oldVersion < 4) {
//       await db.execute("ALTER TABLE transactions ADD COLUMN paymentMethod TEXT;");
//       await db.execute("ALTER TABLE transactions ADD COLUMN amountTendered REAL;");
//     }
//     if (oldVersion < 5) {
//       await db.execute('''
//         CREATE TABLE vendors (
//           id TEXT PRIMARY KEY,
//           name TEXT NOT NULL,
//           phone TEXT,
//           balance REAL NOT NULL,
//           balanceType INTEGER NOT NULL
//         );
//       ''');
//     }
//     if (oldVersion < 6) {
//       await db.execute('''
//         CREATE TABLE vendor_transactions (
//           id TEXT PRIMARY KEY,
//           vendorId TEXT NOT NULL,
//           title TEXT NOT NULL,
//           dateTime INTEGER NOT NULL,
//           amount REAL NOT NULL,
//           type INTEGER NOT NULL,
//           items TEXT,
//           runningBalance REAL NOT NULL,
//           paymentMethod TEXT,
//           amountTendered REAL,
//           FOREIGN KEY (vendorId) REFERENCES vendors (id) ON DELETE CASCADE
//         );
//       ''');
//     }
//   }
//
//   // ---------- Products & Services ----------
//   Future<int> insertProduct(Product product) async {
//     final db = await database;
//     return await db.insert('products', {
//       'name': product.name,
//       'price': product.price,
//       'stock': product.stock,
//       'unit': product.unit,
//     });
//   }
//
//   Future<int> insertService(Product service) async {
//     final db = await database;
//     return await db.insert('services', {
//       'name': service.name,
//       'price': service.price,
//     });
//   }
//
//   Future<int> updateProduct(int id, Product product) async {
//     final db = await database;
//     return await db.update(
//       'products',
//       {
//         'name': product.name,
//         'price': product.price,
//         'stock': product.stock,
//         'unit': product.unit,
//       },
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//   }
//
//   Future<int> updateService(int id, Product service) async {
//     final db = await database;
//     return await db.update(
//       'services',
//       {
//         'name': service.name,
//         'price': service.price,
//       },
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//   }
//
//   Future<int> deleteProduct(int id) async {
//     final db = await database;
//     return await db.delete('products', where: 'id = ?', whereArgs: [id]);
//   }
//
//   Future<int> deleteService(int id) async {
//     final db = await database;
//     return await db.delete('services', where: 'id = ?', whereArgs: [id]);
//   }
//
//   Future<List<Product>> getAllItems() async {
//     final db = await database;
//     final List<Product> items = [];
//
//     final List<Map<String, dynamic>> productMaps = await db.query('products');
//     for (final map in productMaps) {
//       items.add(Product(
//         id: 'p_${map['id']}',
//         name: map['name'],
//         price: map['price'],
//         type: ItemType.product,
//         stock: map['stock'],
//         unit: map['unit'],
//       ));
//     }
//
//     final List<Map<String, dynamic>> serviceMaps = await db.query('services');
//     for (final map in serviceMaps) {
//       items.add(Product(
//         id: 's_${map['id']}',
//         name: map['name'],
//         price: map['price'],
//         type: ItemType.service,
//         stock: null,
//       ));
//     }
//
//     return items;
//   }
//
//   // ---------- Customers ----------
//   Future<void> insertCustomer(Customer customer) async {
//     final db = await database;
//     await db.insert('customers', {
//       'id': customer.id,
//       'name': customer.name,
//       'phone': customer.phone,
//       'balance': customer.balance,
//       'balanceType': customer.balanceType.index,
//     });
//   }
//
//   Future<List<Customer>> getCustomers() async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query('customers');
//     return maps.map((map) => Customer(
//       id: map['id'],
//       name: map['name'],
//       phone: map['phone'] ?? '',
//       balance: map['balance'],
//       balanceType: BalanceType.values[map['balanceType']],
//     )).toList();
//   }
//
//   Future<void> updateCustomer(Customer customer) async {
//     final db = await database;
//     await db.update(
//       'customers',
//       {
//         'name': customer.name,
//         'phone': customer.phone,
//         'balance': customer.balance,
//         'balanceType': customer.balanceType.index,
//       },
//       where: 'id = ?',
//       whereArgs: [customer.id],
//     );
//   }
//
//   Future<void> deleteCustomer(String id) async {
//     final db = await database;
//     await db.delete('customers', where: 'id = ?', whereArgs: [id]);
//   }
//
//   // ---------- Customer Transactions ----------
//   Future<void> insertTransaction(TransactionItem transaction) async {
//     final db = await database;
//     await db.insert('transactions', {
//       'id': transaction.id,
//       'customerId': transaction.customerId,
//       'title': transaction.title,
//       'dateTime': transaction.dateTime.millisecondsSinceEpoch,
//       'amount': transaction.amount,
//       'type': transaction.type.index,
//       'items': transaction.items,
//       'runningBalance': transaction.runningBalance,
//       'paymentMethod': transaction.paymentMethod,
//       'amountTendered': transaction.amountTendered,
//     });
//   }
//
//   Future<List<TransactionItem>> getTransactionsForCustomer(String customerId) async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'transactions',
//       where: 'customerId = ?',
//       whereArgs: [customerId],
//       orderBy: 'dateTime DESC',
//     );
//     return maps.map((map) => TransactionItem(
//       id: map['id'],
//       customerId: map['customerId'],
//       title: map['title'],
//       dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime']),
//       amount: map['amount'],
//       type: TransactionType.values[map['type']],
//       items: map['items'] ?? '',
//       runningBalance: map['runningBalance'],
//       paymentMethod: map['paymentMethod'],
//       amountTendered: map['amountTendered'] != null ? (map['amountTendered'] as num).toDouble() : null,
//     )).toList();
//   }
//
//   // ---------- Vendors ----------
//   Future<void> insertVendor(Vendor vendor) async {
//     final db = await database;
//     await db.insert('vendors', {
//       'id': vendor.id,
//       'name': vendor.name,
//       'phone': vendor.phone,
//       'balance': vendor.balance,
//       'balanceType': vendor.balanceType.index,
//     });
//   }
//
//   Future<List<Vendor>> getVendors() async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query('vendors');
//     return maps.map((map) => Vendor(
//       id: map['id'],
//       name: map['name'],
//       phone: map['phone'] ?? '',
//       balance: map['balance'],
//       balanceType: VendorBalanceType.values[map['balanceType']],
//     )).toList();
//   }
//
//   Future<void> updateVendor(Vendor vendor) async {
//     final db = await database;
//     await db.update(
//       'vendors',
//       {
//         'name': vendor.name,
//         'phone': vendor.phone,
//         'balance': vendor.balance,
//         'balanceType': vendor.balanceType.index,
//       },
//       where: 'id = ?',
//       whereArgs: [vendor.id],
//     );
//   }
//
//   Future<void> deleteVendor(String id) async {
//     final db = await database;
//     await db.delete('vendors', where: 'id = ?', whereArgs: [id]);
//   }
//
//   // ---------- Vendor Transactions ----------
//   Future<void> insertVendorTransaction(VendorTransaction transaction) async {
//     final db = await database;
//     await db.insert('vendor_transactions', {
//       'id': transaction.id,
//       'vendorId': transaction.vendorId,
//       'title': transaction.title,
//       'dateTime': transaction.dateTime.millisecondsSinceEpoch,
//       'amount': transaction.amount,
//       'type': transaction.type.index,
//       'items': transaction.itemsJson,
//       'runningBalance': transaction.runningBalance,
//       'paymentMethod': transaction.paymentMethod,
//       'amountTendered': transaction.amountTendered,
//     });
//   }
//
//   Future<List<VendorTransaction>> getTransactionsForVendor(String vendorId) async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'vendor_transactions',
//       where: 'vendorId = ?',
//       whereArgs: [vendorId],
//       orderBy: 'dateTime DESC',
//     );
//     return maps.map((map) => VendorTransaction.fromMap(map)).toList();
//   }
//
//   Future<String> getCurrencySymbol() async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query('users_onboarding', limit: 1);
//     if (maps.isNotEmpty && maps.first['currency_symbol'] != null) {
//       return maps.first['currency_symbol'];
//     }
//     return '₹';
//   }
//
//   // In AppDatabase class (app_database.dart)
//
//   Future<void> updateTransaction(TransactionItem transaction) async {
//     final db = await database;
//     await db.update(
//       'transactions',
//       {
//         'title': transaction.title,
//         'dateTime': transaction.dateTime.millisecondsSinceEpoch,
//         'amount': transaction.amount,
//         'type': transaction.type.index,
//         'items': transaction.items,
//         'runningBalance': transaction.runningBalance,
//         'paymentMethod': transaction.paymentMethod,
//         'amountTendered': transaction.amountTendered,
//       },
//       where: 'id = ?',
//       whereArgs: [transaction.id],
//     );
//   }
//
//   Future<void> deleteTransaction(String id) async {
//     final db = await database;
//     await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
//   }
// }


import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../features/fdk/model/product_model.dart';
import '../../features/customers/model/customer_model.dart';
import '../../features/customers/model/transaction_model.dart';
import '../../features/vendors/model/vendor_model.dart';
import '../../features/vendors/model/vendor_transaction_model.dart';

class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase instance = AppDatabase._internal();

  static const _dbName = 'ziepie_khatta_app.db';
  static const _dbVersion = 6;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users onboarding
    await db.execute('''
      CREATE TABLE users_onboarding (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT,
        email_verified INTEGER NOT NULL DEFAULT 0,
        pin TEXT,
        pin_created INTEGER NOT NULL DEFAULT 0,
        country TEXT,
        currency TEXT,
        currency_symbol TEXT,
        business_type TEXT,
        onboarding_completed INTEGER NOT NULL DEFAULT 0
      );
    ''');

    // Products and services
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER,
        unit TEXT
      );
    ''');

    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL
      );
    ''');

    // Customers and their transactions
    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT,
        balance REAL NOT NULL,
        balanceType INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        customerId TEXT NOT NULL,
        title TEXT NOT NULL,
        dateTime INTEGER NOT NULL,
        amount REAL NOT NULL,
        type INTEGER NOT NULL,
        items TEXT,
        runningBalance REAL NOT NULL,
        paymentMethod TEXT,
        amountTendered REAL,
        FOREIGN KEY (customerId) REFERENCES customers (id) ON DELETE CASCADE
      );
    ''');

    // Vendors and their transactions
    await db.execute('''
      CREATE TABLE vendors (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT,
        balance REAL NOT NULL,
        balanceType INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE vendor_transactions (
        id TEXT PRIMARY KEY,
        vendorId TEXT NOT NULL,
        title TEXT NOT NULL,
        dateTime INTEGER NOT NULL,
        amount REAL NOT NULL,
        type INTEGER NOT NULL,
        items TEXT,
        runningBalance REAL NOT NULL,
        paymentMethod TEXT,
        amountTendered REAL,
        FOREIGN KEY (vendorId) REFERENCES vendors (id) ON DELETE CASCADE
      );
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("ALTER TABLE products ADD COLUMN stock INTEGER;");
      await db.execute("ALTER TABLE products ADD COLUMN unit TEXT;");
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE customers (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          phone TEXT,
          balance REAL NOT NULL,
          balanceType INTEGER NOT NULL
        );
      ''');
      await db.execute('''
        CREATE TABLE transactions (
          id TEXT PRIMARY KEY,
          customerId TEXT NOT NULL,
          title TEXT NOT NULL,
          dateTime INTEGER NOT NULL,
          amount REAL NOT NULL,
          type INTEGER NOT NULL,
          items TEXT,
          runningBalance REAL NOT NULL,
          FOREIGN KEY (customerId) REFERENCES customers (id) ON DELETE CASCADE
        );
      ''');
    }
    if (oldVersion < 4) {
      await db.execute("ALTER TABLE transactions ADD COLUMN paymentMethod TEXT;");
      await db.execute("ALTER TABLE transactions ADD COLUMN amountTendered REAL;");
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE vendors (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          phone TEXT,
          balance REAL NOT NULL,
          balanceType INTEGER NOT NULL
        );
      ''');
    }
    if (oldVersion < 6) {
      await db.execute('''
        CREATE TABLE vendor_transactions (
          id TEXT PRIMARY KEY,
          vendorId TEXT NOT NULL,
          title TEXT NOT NULL,
          dateTime INTEGER NOT NULL,
          amount REAL NOT NULL,
          type INTEGER NOT NULL,
          items TEXT,
          runningBalance REAL NOT NULL,
          paymentMethod TEXT,
          amountTendered REAL,
          FOREIGN KEY (vendorId) REFERENCES vendors (id) ON DELETE CASCADE
        );
      ''');
    }
  }

  // ---------- Products & Services ----------
  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert('products', {
      'name': product.name,
      'price': product.price,
      'stock': product.stock,
      'unit': product.unit,
    });
  }

  Future<int> insertService(Product service) async {
    final db = await database;
    return await db.insert('services', {
      'name': service.name,
      'price': service.price,
    });
  }

  Future<int> updateProduct(int id, Product product) async {
    final db = await database;
    return await db.update(
      'products',
      {
        'name': product.name,
        'price': product.price,
        'stock': product.stock,
        'unit': product.unit,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateService(int id, Product service) async {
    final db = await database;
    return await db.update(
      'services',
      {
        'name': service.name,
        'price': service.price,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteService(int id) async {
    final db = await database;
    return await db.delete('services', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Product>> getAllItems() async {
    final db = await database;
    final List<Product> items = [];

    final List<Map<String, dynamic>> productMaps = await db.query('products');
    for (final map in productMaps) {
      items.add(Product(
        id: 'p_${map['id']}',
        name: map['name'],
        price: map['price'],
        type: ItemType.product,
        stock: map['stock'],
        unit: map['unit'],
      ));
    }

    final List<Map<String, dynamic>> serviceMaps = await db.query('services');
    for (final map in serviceMaps) {
      items.add(Product(
        id: 's_${map['id']}',
        name: map['name'],
        price: map['price'],
        type: ItemType.service,
        stock: null,
      ));
    }

    return items;
  }

  // ---------- Customers ----------
  Future<void> insertCustomer(Customer customer) async {
    final db = await database;
    await db.insert('customers', {
      'id': customer.id,
      'name': customer.name,
      'phone': customer.phone,
      'balance': customer.balance,
      'balanceType': customer.balanceType.index,
    });
  }

  Future<List<Customer>> getCustomers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('customers');
    return maps.map((map) => Customer(
      id: map['id'],
      name: map['name'],
      phone: map['phone'] ?? '',
      balance: map['balance'],
      balanceType: BalanceType.values[map['balanceType']],
    )).toList();
  }

  Future<void> updateCustomer(Customer customer) async {
    final db = await database;
    await db.update(
      'customers',
      {
        'name': customer.name,
        'phone': customer.phone,
        'balance': customer.balance,
        'balanceType': customer.balanceType.index,
      },
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  Future<void> deleteCustomer(String id) async {
    final db = await database;
    await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Customer Transactions ----------
  Future<void> insertTransaction(TransactionItem transaction) async {
    final db = await database;
    await db.insert('transactions', {
      'id': transaction.id,
      'customerId': transaction.customerId,
      'title': transaction.title,
      'dateTime': transaction.dateTime.millisecondsSinceEpoch,
      'amount': transaction.amount,
      'type': transaction.type.index,
      'items': transaction.items,
      'runningBalance': transaction.runningBalance,
      'paymentMethod': transaction.paymentMethod,
      'amountTendered': transaction.amountTendered,
    });
  }

  Future<List<TransactionItem>> getTransactionsForCustomer(String customerId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'customerId = ?',
      whereArgs: [customerId],
      orderBy: 'dateTime DESC',
    );
    return maps.map((map) => TransactionItem(
      id: map['id'],
      customerId: map['customerId'],
      title: map['title'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime']),
      amount: map['amount'],
      type: TransactionType.values[map['type']],
      items: map['items'] ?? '',
      runningBalance: map['runningBalance'],
      paymentMethod: map['paymentMethod'],
      amountTendered: map['amountTendered'] != null ? (map['amountTendered'] as num).toDouble() : null,
    )).toList();
  }

  Future<void> updateTransaction(TransactionItem transaction) async {
    final db = await database;
    await db.update(
      'transactions',
      {
        'title': transaction.title,
        'dateTime': transaction.dateTime.millisecondsSinceEpoch,
        'amount': transaction.amount,
        'type': transaction.type.index,
        'items': transaction.items,
        'runningBalance': transaction.runningBalance,
        'paymentMethod': transaction.paymentMethod,
        'amountTendered': transaction.amountTendered,
      },
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Vendors ----------
  Future<void> insertVendor(Vendor vendor) async {
    final db = await database;
    await db.insert('vendors', {
      'id': vendor.id,
      'name': vendor.name,
      'phone': vendor.phone,
      'balance': vendor.balance,
      'balanceType': vendor.balanceType.index,
    });
  }

  Future<List<Vendor>> getVendors() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('vendors');
    return maps.map((map) => Vendor(
      id: map['id'],
      name: map['name'],
      phone: map['phone'] ?? '',
      balance: map['balance'],
      balanceType: VendorBalanceType.values[map['balanceType']],
    )).toList();
  }

  Future<Vendor?> getVendorById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'vendors',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    final map = maps.first;
    return Vendor(
      id: map['id'],
      name: map['name'],
      phone: map['phone'] ?? '',
      balance: map['balance'],
      balanceType: VendorBalanceType.values[map['balanceType']],
    );
  }

  Future<void> updateVendor(Vendor vendor) async {
    final db = await database;
    await db.update(
      'vendors',
      {
        'name': vendor.name,
        'phone': vendor.phone,
        'balance': vendor.balance,
        'balanceType': vendor.balanceType.index,
      },
      where: 'id = ?',
      whereArgs: [vendor.id],
    );
  }

  Future<void> deleteVendor(String id) async {
    final db = await database;
    await db.delete('vendors', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Vendor Transactions ----------
  Future<void> insertVendorTransaction(VendorTransaction transaction) async {
    final db = await database;
    await db.insert('vendor_transactions', {
      'id': transaction.id,
      'vendorId': transaction.vendorId,
      'title': transaction.title,
      'dateTime': transaction.dateTime.millisecondsSinceEpoch,
      'amount': transaction.amount,
      'type': transaction.type.index,
      'items': transaction.itemsJson,
      'runningBalance': transaction.runningBalance,
      'paymentMethod': transaction.paymentMethod,
      'amountTendered': transaction.amountTendered,
    });
  }

  Future<List<VendorTransaction>> getTransactionsForVendor(String vendorId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'vendor_transactions',
      where: 'vendorId = ?',
      whereArgs: [vendorId],
      orderBy: 'dateTime DESC',
    );
    return maps.map((map) => VendorTransaction.fromMap(map)).toList();
  }

  Future<void> updateVendorTransaction(VendorTransaction transaction) async {
    final db = await database;
    await db.update(
      'vendor_transactions',
      {
        'title': transaction.title,
        'dateTime': transaction.dateTime.millisecondsSinceEpoch,
        'amount': transaction.amount,
        'type': transaction.type.index,
        'items': transaction.itemsJson,
        'runningBalance': transaction.runningBalance,
        'paymentMethod': transaction.paymentMethod,
        'amountTendered': transaction.amountTendered,
      },
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteVendorTransaction(String id) async {
    final db = await database;
    await db.delete('vendor_transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> getCurrencySymbol() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users_onboarding', limit: 1);
    if (maps.isNotEmpty && maps.first['currency_symbol'] != null) {
      return maps.first['currency_symbol'];
    }
    return '₹';
  }



  // Inside AppDatabase class

  /// Returns total sales amount for today
  Future<double> getTodaySales() async {
    final db = await database;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.rawQuery('''
    SELECT COALESCE(SUM(amount), 0) as total
    FROM transactions
    WHERE type = ? AND dateTime BETWEEN ? AND ?
  ''', [TransactionType.sale.index, startOfDay.millisecondsSinceEpoch, endOfDay.millisecondsSinceEpoch]);

    return (result.first['total'] as num).toDouble();
  }

  /// Total amount owed to you (receivable)
  /// = sum of customer balances where balanceType = owesYou
  ///   + sum of vendor balances where balanceType = vendorOwes
  Future<double> getTotalReceivable() async {
    final db = await database;

    // Customers that owe you (balanceType = 0 = owesYou)
    final customerResult = await db.rawQuery('''
    SELECT COALESCE(SUM(balance), 0) as total
    FROM customers
    WHERE balanceType = 0
  ''');
    double customerTotal = (customerResult.first['total'] as num).toDouble();

    // Vendors that owe you (balanceType = 1 = vendorOwes)
    final vendorResult = await db.rawQuery('''
    SELECT COALESCE(SUM(balance), 0) as total
    FROM vendors
    WHERE balanceType = 1
  ''');
    double vendorTotal = (vendorResult.first['total'] as num).toDouble();

    return customerTotal + vendorTotal;
  }

  /// Total amount you owe to others (payable)
  /// = sum of customer balances where balanceType = youOwe
  ///   + sum of vendor balances where balanceType = youOwe
  Future<double> getTotalPayable() async {
    final db = await database;

    // Customers you owe (balanceType = 1 = youOwe)
    final customerResult = await db.rawQuery('''
    SELECT COALESCE(SUM(balance), 0) as total
    FROM customers
    WHERE balanceType = 1
  ''');
    double customerTotal = (customerResult.first['total'] as num).toDouble();

    // Vendors you owe (balanceType = 0 = youOwe)
    final vendorResult = await db.rawQuery('''
    SELECT COALESCE(SUM(balance), 0) as total
    FROM vendors
    WHERE balanceType = 0
  ''');
    double vendorTotal = (vendorResult.first['total'] as num).toDouble();

    return customerTotal + vendorTotal;
  }
}

// Extension to add copyWith to Vendor (place in vendor_model.dart if not already)
extension VendorCopy on Vendor {
  Vendor copyWith({
    String? id,
    String? name,
    String? phone,
    double? balance,
    VendorBalanceType? balanceType,
  }) {
    return Vendor(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      balance: balance ?? this.balance,
      balanceType: balanceType ?? this.balanceType,
    );
  }
}
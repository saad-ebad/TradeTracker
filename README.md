TradeTracker
A Flutter-based offline-first business management app for small businesses.
Manage customers, vendors, sales, purchases, and inventory seamlessly.

https://img.shields.io/badge/Flutter-3.0+-blue.svg
https://img.shields.io/badge/License-MIT-green.svg

📱 Features
Customers & Vendors – Add, edit, and delete contacts. Track balances (you owe / they owe) and view transaction history.

Sales & Purchases – Create invoices and purchase orders with product/service selection. Real-time stock updates on purchase.

Inventory Management – Manage products (with stock and unit) and services. Stock levels update automatically when purchasing from vendors.

Transactions & Ledger – Record payments, view running balances, and generate detailed transaction history.

Offline-First – All data is stored locally using SQLite. Works without internet.

Reactive UI – Built with Riverpod for automatic UI updates when data changes.

Search & Filter – Quickly find customers, vendors, and products.

Dashboard – At-a-glance view of today's sales, total receivable, and total payable.

🛠 Tech Stack
Framework – Flutter (Dart)

State Management – Riverpod

Local Database – SQLite (sqflite)

Local Storage – path_provider

Architecture – MVVM with Repository pattern
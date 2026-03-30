// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../viewmodel/fdk_viewmodel.dart';
// import '../widgets/bottom_nav_bar.dart';
//
// class SettingsScreen extends ConsumerWidget {
//   const SettingsScreen({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final viewModel = ref.watch(fdkViewModelProvider);
//     final status = viewModel.systemStatus;
//     final appInfo = viewModel.appInfo;
//
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Row(
//                   children: [
//                     IconButton(
//                       onPressed: () => Navigator.pop(context),
//                       icon: Container(
//                         width: 40,
//                         height: 40,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.8),
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.arrow_back, size: 18),
//                       ),
//                     ),
//                     const Expanded(
//                       child: Center(
//                         child: Text(
//                           'Settings',
//                           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                     ),
//                     IconButton(
//                       onPressed: () {},
//                       icon: Container(
//                         width: 40,
//                         height: 40,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.8),
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.more_vert, size: 18),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   child: Column(
//                     children: [
//                       // Status card
//                       Container(
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           gradient: const LinearGradient(
//                             colors: [Color(0xFF10B981), Color(0xFF059669)],
//                           ),
//                           borderRadius: BorderRadius.circular(24),
//                         ),
//                         child: Column(
//                           children: [
//                             Row(
//                               children: [
//                                 Container(
//                                   width: 48,
//                                   height: 48,
//                                   decoration: BoxDecoration(
//                                     color: Colors.white.withOpacity(0.2),
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                   child: const Icon(Icons.check_circle, color: Colors.white),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 const Expanded(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text('System Status', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
//                                       Text('All systems operational', style: TextStyle(color: Colors.white70, fontSize: 12)),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 16),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: Container(
//                                     padding: const EdgeInsets.all(12),
//                                     decoration: BoxDecoration(
//                                       color: Colors.white.withOpacity(0.1),
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     child: Column(
//                                       children: [
//                                         const Icon(Icons.wifi, color: Colors.white),
//                                         const SizedBox(height: 4),
//                                         Text(
//                                           status.offlineReady ? 'Ready' : 'Not Ready',
//                                           style: const TextStyle(color: Colors.white70, fontSize: 12),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: Container(
//                                     padding: const EdgeInsets.all(12),
//                                     decoration: BoxDecoration(
//                                       color: Colors.white.withOpacity(0.1),
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     child: Column(
//                                       children: [
//                                         const Icon(Icons.storage, color: Colors.white),
//                                         const SizedBox(height: 4),
//                                         Text(
//                                           '${status.storageUsedGB} GB / ${status.storageTotalGB} GB',
//                                           style: const TextStyle(color: Colors.white70, fontSize: 12),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 24),
//                       _buildSettingsItem(
//                         icon: Icons.store,
//                         title: 'Business Settings',
//                         subtitle: 'Shop name, currency & details',
//                         color: Colors.blue,
//                         onTap: () {},
//                       ),
//                       _buildSettingsItem(
//                         icon: Icons.inventory,
//                         title: 'Products & Services',
//                         subtitle: 'Manage your inventory',
//                         color: Colors.purple,
//                         onTap: () {},
//                       ),
//                       _buildSettingsItem(
//                         icon: Icons.people,
//                         title: 'Employees',
//                         subtitle: 'Staff & payroll management',
//                         color: Colors.orange,
//                         onTap: () {},
//                       ),
//                       const SizedBox(height: 16),
//                       Container(
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           gradient: const LinearGradient(
//                             colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
//                           ),
//                           borderRadius: BorderRadius.circular(24),
//                         ),
//                         child: Row(
//                           children: [
//                             Container(
//                               width: 48,
//                               height: 48,
//                               decoration: BoxDecoration(
//                                 color: Colors.white.withOpacity(0.2),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: const Icon(Icons.download, color: Colors.white),
//                             ),
//                             const SizedBox(width: 12),
//                             const Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text('Data Export', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
//                                   Text('Download your ledger & reports', style: TextStyle(color: Colors.white70, fontSize: 12)),
//                                 ],
//                               ),
//                             ),
//                             const Icon(Icons.arrow_forward, color: Colors.white),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       _buildSettingsItem(
//                         icon: Icons.cloud_upload,
//                         title: 'Backup & Restore',
//                         subtitle: 'Protect your business data',
//                         color: Colors.green,
//                         onTap: () {},
//                       ),
//                       _buildSettingsItem(
//                         icon: Icons.lock,
//                         title: 'Change PIN',
//                         subtitle: 'Update security PIN',
//                         color: Colors.red,
//                         onTap: () {},
//                       ),
//                       const SizedBox(height: 24),
//                       Container(
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.5),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child: Column(
//                           children: [
//                             const Text('Digital Ledger App', style: TextStyle(fontSize: 12, color: Colors.grey)),
//                             const SizedBox(height: 4),
//                             Text('Version ${appInfo.version}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                             const SizedBox(height: 4),
//                             Text('Last backup: ${appInfo.lastBackup}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: BottomNavBar(
//         currentIndex: 5,
//         onTap: (index) {
//           // Handle navigation
//         },
//       ),
//     );
//   }
//
//   Widget _buildSettingsItem({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.8),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: Colors.grey.shade200),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 48,
//               height: 48,
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(icon, color: color),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
//                   Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                 ],
//               ),
//             ),
//             const Icon(Icons.chevron_right, color: Colors.grey),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ziepie_khatta_app/features/fdk/view/products_services_screen.dart';

import '../../customers/view/customers_screen.dart';
import '../../vendors/view/vendors_screen.dart';
import '../viewmodel/fdk_viewmodel.dart';
import '../widgets/bottom_nav_bar.dart';
import 'dashboard_screen.dart';
import 'make_sale_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get the notifier (not the state) for systemStatus and appInfo
    final viewModel = ref.read(fdkViewModelProvider.notifier);
    final status = viewModel.systemStatus;
    final appInfo = viewModel.appInfo;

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
                          'Settings',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.more_vert, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Status card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF059669)],
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.check_circle,
                                      color: Colors.white),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('System Status',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600)),
                                      Text('All systems operational',
                                          style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      children: [
                                        const Icon(Icons.wifi, color: Colors.white),
                                        const SizedBox(height: 4),
                                        Text(
                                          status.offlineReady ? 'Ready' : 'Not Ready',
                                          style: const TextStyle(
                                              color: Colors.white70, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      children: [
                                        const Icon(Icons.storage, color: Colors.white),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${status.storageUsedGB} GB / ${status.storageTotalGB} GB',
                                          style: const TextStyle(
                                              color: Colors.white70, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildSettingsItem(
                        icon: Icons.store,
                        title: 'Business Settings',
                        subtitle: 'Shop name, currency & details',
                        color: Colors.blue,
                        onTap: () {},
                      ),
                      _buildSettingsItem(
                        icon: Icons.inventory,
                        title: 'Products & Services',
                        subtitle: 'Manage your inventory',
                        color: Colors.purple,
                        onTap: () {},
                      ),
                      _buildSettingsItem(
                        icon: Icons.people,
                        title: 'Employees',
                        subtitle: 'Staff & payroll management',
                        color: Colors.orange,
                        onTap: () {},
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child:
                              const Icon(Icons.download, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Data Export',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600)),
                                  Text('Download your ledger & reports',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward, color: Colors.white),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildSettingsItem(
                        icon: Icons.cloud_upload,
                        title: 'Backup & Restore',
                        subtitle: 'Protect your business data',
                        color: Colors.green,
                        onTap: () {},
                      ),
                      _buildSettingsItem(
                        icon: Icons.lock,
                        title: 'Change PIN',
                        subtitle: 'Update security PIN',
                        color: Colors.red,
                        onTap: () {},
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Text('Digital Ledger App',
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Text('Version ${appInfo.version}',
                                style:
                                const TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Text('Last backup: ${appInfo.lastBackup}',
                                style:
                                const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 5,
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
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const VendorsScreen()),
              );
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

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
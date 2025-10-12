// // File: lib/screens/agent_dashboard.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:logistics_toolkit/features/blank.dart';
// import '../dashboard/widgets/feature_card.dart';
// import '../features/complains/mycomplain.dart';
// // import '../features/laod_assignment/presentation/screen/new_load.dart';
// import '../features/shipment/shipper_form_page.dart';
// import '../services/onesignal_notification_service.dart';

// import 'package:supabase_flutter/supabase_flutter.dart';

// import '../widgets/common/app_bar.dart';
// import 'package:easy_localization/easy_localization.dart';

// /*
// import '../features/load_board/presentation/cubits/load_cubit.dart';
// import '../features/laod_assignment/presentation/screen/load_assignment_screen.dart';
// import '../features/shipment_creator/presentation/screen/new_load.dart';
// import '../features/active_trips/presentation/screen/myTrips.dart';
// import '../features/complains/mycomplain.dart';
// */
// import '../features/settings/presentation/screen/settings_page.dart';

// // UserService class - handles all Supabase operations
// class UserService {
//   final SupabaseClient _supabase = Supabase.instance.client;

//   Future<Map<String, dynamic>?> getUserProfile() async {
//     try {
//       final user = _supabase.auth.currentUser;
//       if (user == null) return null;

//       final response = await _supabase
//           .from('user_profiles')
//           .select('*')
//           .eq('user_id', user.id)
//           .single();

//       return response;
//     } catch (e) {
//       print('error_fetch_user_profile: $e'.tr());
//       return null;
//     }
//   }

//   Future<Map<String, int>> getShipmentStats(String customUserId) async {
//     try {
//       // Get all shipments assigned to this user's company
//       final response = await _supabase
//           .from('shipment'.tr())
//           .select('booking_status'.tr())
//           .eq('shipper_id', customUserId);

//       int activeLoads = 0;
//       int completedLoads = 0;

//       for (var shipment in response) {
//         final status = shipment['booking_status'].toString().toLowerCase();
//         if (status == 'Completed'.tr() || status == 'Cancelled'.tr()) {
//           completedLoads++;
//         } else {
//           // Any status other than completed is considered active
//           activeLoads++;
//         }
//       }

//       return {'activeLoads': activeLoads, 'completedLoads': completedLoads};
//     } catch (e) {
//       print('error_fetch_shipment_stats: $e'.tr());
//       return {'activeLoads'.tr(): 0, 'completedLoads'.tr(): 0};
//     }
//   }
// }

// // Main ShipperDashboard StatefulWidget
// class ShipperDashboard extends StatefulWidget {
//   const ShipperDashboard({Key? key}) : super(key: key);

//   @override
//   State<ShipperDashboard> createState() => _ShipperDashboardState();
// }

// // THIS IS WHERE THE MAIN STATE CLASS GOES
// class _ShipperDashboardState extends State<ShipperDashboard> {
//   // Service instance
//   final UserService _userService = UserService();

//   // State variables
//   Map<String, dynamic>? userProfile;
//   Map<String, int> shipmentStats = {'activeLoads'.tr(): 0, 'completedLoads'.tr(): 0};
//   bool isLoading = true;
//   bool isLoadingStats = true;

//   // Static data for other metrics (you can replace these later with real data)
//   final Map<String, dynamic> staticData = {
//     'totalCustomers'.tr(): 48,
//     'monthlyCommission'.tr(): 45750.00,
//     'pendingPayments'.tr(): 12350.00,
//     'networkPartners'.tr(): 35,
//     'marketRating'.tr(): 0.0,
//   };

//   @override
//   void initState() {
//     super.initState();
//     _loadUserProfile();
//     initializeOneSignalAndStorePlayerId();
//   }

//   // Load user profile from Supabase
//   Future<void> _loadUserProfile() async {
//     final profile = await _userService.getUserProfile();
//     setState(() {
//       userProfile = profile;
//       isLoading = false;
//     });

//     // Load shipment stats after getting user profile
//     if (profile != null && profile['custom_user_id'] != null) {
//       _loadShipmentStats(profile['custom_user_id']);
//     }
//   }

//   // Load shipment statistics
//   Future<void> _loadShipmentStats(String customUserId) async {
//     final stats = await _userService.getShipmentStats(customUserId);
//     setState(() {
//       shipmentStats = stats;
//       isLoadingStats = false;
//     });
//   }

//   // Main build method - this builds the entire screen
//   @override
//   Widget build(BuildContext context) {
//     final currentLocale = context.locale;
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: _buildAppBar(),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             // Agent Performance Overview Card
//             _buildPerformanceOverviewCard(),
//             const SizedBox(height: 20),

//             // Main Feature Grid
//             GridView.count(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               crossAxisCount: 2,
//               crossAxisSpacing: 16,
//               mainAxisSpacing: 16,
//               childAspectRatio: 1.1,
//               children: [
//                 FeatureCard(
//                   title: 'find_shipments'.tr(),
//                   subtitle: 'available_loads'.tr(),
//                   icon: Icons.search_outlined,
//                   color: Colors.teal,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => BlankPage()),
//                   ),
//                   /*
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => BlocProvider(
//                         create: (context) => ShipmentCubit(),
//                         child: const LoadAssignmentScreen(),
//                       ),
//                     ),
//                   ),*/
//                 ),
//                 FeatureCard(
//                   title: 'create_shipment'.tr(),
//                   subtitle: 'post_new_load_request'.tr(),
//                   icon: Icons.add_box_rounded,
//                   color: Colors.teal,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => ShipperFormPage()),
//                   ),
//                 ),
//                 /*
//                 FeatureCard(
//                   title: 'Load Board',
//                   subtitle: 'Browse & post loads',
//                   icon: Icons.view_list_outlined,
//                   color: Colors.blue,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => BlocProvider(
//                         create: (context) => ShipmentCubit(),
//                         child: const AllLoadsScreen(),
//                       ),
//                     ),
//                   ),
//                 ),*/
//                 FeatureCard(
//                   title: 'active_trips'.tr(),
//                   subtitle: 'monitor_live_locations'.tr(),
//                   icon: Icons.map_outlined,
//                   color: Colors.orange,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => BlankPage()),
//                   ),
//                 ),
//                 /*
//                 FeatureCard(
//                   title: 'My Trucks',
//                   subtitle: 'Add & track vehicles',
//                   icon: Icons.local_shipping_outlined,
//                   color: Colors.blue,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => Mytrucks()),
//                   ),
//                 ),
//                 FeatureCard(
//                   title: 'My Drivers',
//                   subtitle: 'Add & track drivers',
//                   icon: Icons.people_outlined,
//                   color: Colors.deepPurple,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => MyDriverPage()),
//                   ),
//                 ),
//                 FeatureCard(
//                   title: 'Ratings',
//                   subtitle: 'Ratings',
//                   icon: Icons.star_outline,
//                   color: Colors.orange,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => TripRatingsPage()),
//                   ),
//                 ),*/
//                 FeatureCard(
//                   title: 'complaints'.tr(),
//                   subtitle: 'my_complaints'.tr(),
//                   icon: Icons.feedback_outlined,
//                   color: Colors.deepOrange,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => ComplaintHistoryPage(),
//                     ),
//                   ),
//                 ),
//                 /*
//                 // Invoice Card
//                 FeatureCard(
//                   title: 'Invoice',
//                   subtitle: 'Generate or View Invoice',
//                   icon: Icons.receipt_long, // Use a relevant icon for invoices
//                   color: Colors.blue,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => ShipmentListScreen(),
//                     ),
//                   ),
//                 ),*/
//                 /*
//                 // Bilty (Consignment Note) Card
//                 FeatureCard(
//                   title: 'Bilty',
//                   subtitle: 'Create Bilty / Consignment Note',
//                   icon: Icons.local_shipping_outlined,
//                   color: Colors.green,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => ComplaintHistoryPage(),
//                     ),
//                   ),
//                 ),

//                 // Truck Documents Vault Card
//                 FeatureCard(
//                   title: 'Truck Documents',
//                   subtitle: 'Manage Truck Records',
//                   icon: Icons.directions_bus_filled_outlined,
//                   color: Colors.amber,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => TruckDocsScreen()),
//                   ),
//                 ),

//                 // Driver Documents Vault Card
//                 FeatureCard(
//                   title: 'Driver Documents',
//                   subtitle: 'Manage Driver Records',
//                   icon: Icons.person_outline,
//                   color: Colors.deepPurple,
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => DriverDocumentsPage(),
//                     ),
//                   ),
//                 ),
//                 */
//               ],
//             ),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   // AppBar with Supabase integration
//   PreferredSizeWidget _buildAppBar() {
//     return CustomAppBar(
//       showProfile: true,
//       showNotifications: true,
//       showMessages: false, // may change later
//       userProfile: userProfile,
//       isLoading: isLoading,
//       onProfileTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => SettingsPage()),
//         );
//       },
//     );
//   }

//   // Performance Overview Card with real shipment data
//   Widget _buildPerformanceOverviewCard() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.green.shade700, Colors.green.shade500],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.green.withOpacity(0.3),
//             blurRadius: 10,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//                Text(
//                 'performanceOverview'.tr(),
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(Icons.star, color: Colors.white, size: 16),
//                     const SizedBox(width: 4),
//                     Text(
//                       '${staticData['marketRating']}',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: isLoadingStats
//                     ? _buildLoadingOverviewItem(
//                         'activeLoads'.tr(),
//                         Icons.local_shipping,
//                       )
//                     : _buildOverviewItem(
//                         'activeLoads'.tr(),
//                         '${shipmentStats['activeLoads']}',
//                         Icons.local_shipping,
//                       ),
//               ),
//               Expanded(
//                 child: isLoadingStats
//                     ? _buildLoadingOverviewItem('completed'.tr(), Icons.check_circle)
//                     : _buildOverviewItem(
//                         'completed'.tr(),
//                         '${shipmentStats['completedLoads']}',
//                         Icons.check_circle,
//                       ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // Loading state for overview items
//   Widget _buildLoadingOverviewItem(String label, IconData icon) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(icon, color: Colors.white70, size: 16),
//             const SizedBox(width: 6),
//             Text(
//               label,
//               style: const TextStyle(color: Colors.white70, fontSize: 13),
//             ),
//           ],
//         ),
//         const SizedBox(height: 4),
//         Container(
//           width: 40,
//           height: 20,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.3),
//             borderRadius: BorderRadius.circular(4),
//           ),
//         ),
//       ],
//     );
//   }

//   // Helper for overview items
//   Widget _buildOverviewItem(String label, String value, IconData icon) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(icon, color: Colors.white70, size: 16),
//             const SizedBox(width: 6),
//             Text(
//               label,
//               style: const TextStyle(color: Colors.white70, fontSize: 13),
//             ),
//           ],
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ],
//     );
//   }
// }

//----------------NEW CODE BY PRATHAM------------------------
/*
// File: lib/screens/agent_dashboard.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logistics_toolkit/features/blank.dart';
import 'package:logistics_toolkit/features/trips/myTrips_history.dart';
import '../dashboard/widgets/feature_card.dart';
import '../features/complains/mycomplain.dart';
// import '../features/laod_assignment/presentation/screen/new_load.dart';
import '../features/shipment/shipper_form_page.dart';
import '../services/onesignal_notification_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/common/app_bar.dart';
import 'package:easy_localization/easy_localization.dart';

*/
/*
import '../features/load_board/presentation/cubits/load_cubit.dart';
import '../features/laod_assignment/presentation/screen/load_assignment_screen.dart';
import '../features/shipment_creator/presentation/screen/new_load.dart';
import '../features/active_trips/presentation/screen/myTrips.dart';
import '../features/complains/mycomplain.dart';
*/ /*

import '../features/settings/presentation/screen/settings_page.dart';

// UserService class - handles all Supabase operations
class UserService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('user_profiles')
          .select('*')
          .eq('user_id', user.id)
          .single();

      return response;
    } catch (e) {
      print('error_fetch_user_profile: $e'.tr());
      return null;
    }
  }

  Future<Map<String, int>> getShipmentStats(String customUserId) async {
    try {
      // Get all shipments assigned to this user's company
      final response = await _supabase
          .from('shipment'.tr())
          .select('booking_status'.tr())
          .eq('shipper_id', customUserId);

      int activeLoads = 0;
      int completedLoads = 0;

      for (var shipment in response) {
        final status = shipment['booking_status'].toString().toLowerCase();
        if (status == 'Completed'.tr() || status == 'Cancelled'.tr()) {
          completedLoads++;
        } else {
          // Any status other than completed is considered active
          activeLoads++;
        }
      }

      return {'activeLoads': activeLoads, 'completedLoads': completedLoads};
    } catch (e) {
      print('error_fetch_shipment_stats: $e'.tr());
      return {'activeLoads'.tr(): 0, 'completedLoads'.tr(): 0};
    }
  }
}

// Main ShipperDashboard StatefulWidget
class ShipperDashboard extends StatefulWidget {
  const ShipperDashboard({Key? key}) : super(key: key);

  @override
  State<ShipperDashboard> createState() => _ShipperDashboardState();
}

// THIS IS WHERE THE MAIN STATE CLASS GOES
class _ShipperDashboardState extends State<ShipperDashboard> {
  // Service instance
  final UserService _userService = UserService();

  // State variables
  Map<String, dynamic>? userProfile;
  Map<String, int> shipmentStats = {'activeLoads'.tr(): 0, 'completedLoads'.tr(): 0};
  bool isLoading = true;
  bool isLoadingStats = true;

  // Static data for other metrics (you can replace these later with real data)
  final Map<String, dynamic> staticData = {
    'totalCustomers'.tr(): 48,
    'monthlyCommission'.tr(): 45750.00,
    'pendingPayments'.tr(): 12350.00,
    'networkPartners'.tr(): 35,
    'marketRating'.tr(): 0.0,
  };

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    initializeOneSignalAndStorePlayerId();
  }

  // Load user profile from Supabase
  Future<void> _loadUserProfile() async {
    final profile = await _userService.getUserProfile();
    setState(() {
      userProfile = profile;
      isLoading = false;
    });

    // Load shipment stats after getting user profile
    if (profile != null && profile['custom_user_id'] != null) {
      _loadShipmentStats(profile['custom_user_id']);
    }
  }

  // Load shipment statistics
  Future<void> _loadShipmentStats(String customUserId) async {
    final stats = await _userService.getShipmentStats(customUserId);
    setState(() {
      shipmentStats = stats;
      isLoadingStats = false;
    });
  }

  // Main build method - this builds the entire screen
  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Agent Performance Overview Card
            _buildPerformanceOverviewCard(),
            const SizedBox(height: 20),

            // Main Feature Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                FeatureCard(
                  title: 'find_shipments'.tr(),
                  subtitle: 'available_loads'.tr(),
                  icon: Icons.search_outlined,
                  color: Colors.teal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => BlankPage()),
                  ),
                  */
/*
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (context) => ShipmentCubit(),
                        child: const LoadAssignmentScreen(),
                      ),
                    ),
                  ),*/ /*

                ),
                FeatureCard(
                  title: 'create_shipment'.tr(),
                  subtitle: 'post_new_load_request'.tr(),
                  icon: Icons.add_box_rounded,
                  color: Colors.teal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ShipperFormPage()),
                  ),
                ),
                */
/*
                FeatureCard(
                  title: 'Load Board',
                  subtitle: 'Browse & post loads',
                  icon: Icons.view_list_outlined,
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (context) => ShipmentCubit(),
                        child: const AllLoadsScreen(),
                      ),
                    ),
                  ),
                ),*/ /*

                FeatureCard(
                  title: 'active_trips'.tr(),
                  subtitle: 'monitor_live_locations'.tr(),
                  icon: Icons.map_outlined,
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => BlankPage()),
                  ),
                ),
                */
/*
                FeatureCard(
                  title: 'My Trucks',
                  subtitle: 'Add & track vehicles',
                  icon: Icons.local_shipping_outlined,
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Mytrucks()),
                  ),
                ),
                FeatureCard(
                  title: 'My Drivers',
                  subtitle: 'Add & track drivers',
                  icon: Icons.people_outlined,
                  color: Colors.deepPurple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MyDriverPage()),
                  ),
                ),
                FeatureCard(
                  title: 'Ratings',
                  subtitle: 'Ratings',
                  icon: Icons.star_outline,
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TripRatingsPage()),
                  ),
                ),*/ /*

                FeatureCard(
                  title: 'complaints'.tr(),
                  subtitle: 'my_complaints'.tr(),
                  icon: Icons.feedback_outlined,
                  color: Colors.deepOrange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ComplaintHistoryPage(),
                    ),
                  ),
                ),

                // Invoice Card
                FeatureCard(
                  title: 'Invoice',
                  subtitle: 'View Invoice',
                  icon: Icons.receipt_long, // Use a relevant icon for invoices
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MyTripsHistory(),
                    ),
                  ),
                ),
                */
/*
                // Bilty (Consignment Note) Card
                FeatureCard(
                  title: 'Bilty',
                  subtitle: 'Create Bilty / Consignment Note',
                  icon: Icons.local_shipping_outlined,
                  color: Colors.green,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ComplaintHistoryPage(),
                    ),
                  ),
                ),

                // Truck Documents Vault Card
                FeatureCard(
                  title: 'Truck Documents',
                  subtitle: 'Manage Truck Records',
                  icon: Icons.directions_bus_filled_outlined,
                  color: Colors.amber,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TruckDocsScreen()),
                  ),
                ),

                // Driver Documents Vault Card
                FeatureCard(
                  title: 'Driver Documents',
                  subtitle: 'Manage Driver Records',
                  icon: Icons.person_outline,
                  color: Colors.deepPurple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DriverDocumentsPage(),
                    ),
                  ),
                ),
                */ /*

              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // AppBar with Supabase integration
  PreferredSizeWidget _buildAppBar() {
    return CustomAppBar(
      showProfile: true,
      showNotifications: true,
      showMessages: false, // may change later
      userProfile: userProfile,
      isLoading: isLoading,
      onProfileTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => SettingsPage()),
        );
      },
    );
  }

  // Performance Overview Card with real shipment data
  Widget _buildPerformanceOverviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade700, Colors.green.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text(
                'performanceOverview'.tr(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${staticData['marketRating']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: isLoadingStats
                    ? _buildLoadingOverviewItem(
                        'activeLoads'.tr(),
                        Icons.local_shipping,
                      )
                    : _buildOverviewItem(
                        'activeLoads'.tr(),
                        '${shipmentStats['activeLoads']}',
                        Icons.local_shipping,
                      ),
              ),
              Expanded(
                child: isLoadingStats
                    ? _buildLoadingOverviewItem('completed'.tr(), Icons.check_circle)
                    : _buildOverviewItem(
                        'completed'.tr(),
                        '${shipmentStats['completedLoads']}',
                        Icons.check_circle,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Loading state for overview items
  Widget _buildLoadingOverviewItem(String label, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          width: 40,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }

  // Helper for overview items
  Widget _buildOverviewItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
*/

// File: lib/screens/agent_dashboard.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logistics_toolkit/features/blank.dart';
import 'package:logistics_toolkit/features/trips/myTrips_history.dart';
import '../dashboard/widgets/feature_card.dart';
import '../features/complains/mycomplain.dart';
// import '../features/laod_assignment/presentation/screen/new_load.dart';
import '../features/shipment/shipper_form_page.dart';
import '../features/tracking/shared_shipments_page.dart';
import '../features/trips/myTrips.dart';
import '../services/onesignal_notification_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/common/app_bar.dart';

/*
import '../features/load_board/presentation/cubits/load_cubit.dart';
import '../features/laod_assignment/presentation/screen/load_assignment_screen.dart';
import '../features/shipment_creator/presentation/screen/new_load.dart';
import '../features/active_trips/presentation/screen/myTrips.dart';
import '../features/complains/mycomplain.dart';
*/
import '../features/settings/presentation/screen/settings_page.dart';

// UserService class - handles all Supabase operations
class UserService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('user_profiles')
          .select('*')
          .eq('user_id', user.id)
          .single();

      return response;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  Future<Map<String, int>> getShipmentStats(String customUserId) async {
    try {
      // Get all shipments assigned to this user's company
      final response = await _supabase
          .from('shipment')
          .select('booking_status')
          .eq('shipper_id', customUserId);

      int activeLoads = 0;
      int completedLoads = 0;

      for (var shipment in response) {
        final status = shipment['booking_status'].toString().toLowerCase();
        if (status == 'Completed' || status == 'Cancelled') {
          completedLoads++;
        } else {
          // Any status other than completed is considered active
          activeLoads++;
        }
      }

      return {'activeLoads': activeLoads, 'completedLoads': completedLoads};
    } catch (e) {
      print('Error fetching shipment stats: $e');
      return {'activeLoads': 0, 'completedLoads': 0};
    }
  }
}

// Main ShipperDashboard StatefulWidget
class ShipperDashboard extends StatefulWidget {
  const ShipperDashboard({super.key});

  @override
  State<ShipperDashboard> createState() => _ShipperDashboardState();
}

// THIS IS WHERE THE MAIN STATE CLASS GOES
class _ShipperDashboardState extends State<ShipperDashboard> {
  // Service instance
  final UserService _userService = UserService();

  // State variables
  Map<String, dynamic>? userProfile;
  Map<String, int> shipmentStats = {'activeLoads': 0, 'completedLoads': 0};
  bool isLoading = true;
  bool isLoadingStats = true;

  // Static data for other metrics (you can replace these later with real data)
  final Map<String, dynamic> staticData = {
    'totalCustomers': 48,
    'monthlyCommission': 45750.00,
    'pendingPayments': 12350.00,
    'networkPartners': 35,
    'marketRating': 0.0,
  };

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    initializeOneSignalAndStorePlayerId();
  }

  // Load user profile from Supabase
  Future<void> _loadUserProfile() async {
    final profile = await _userService.getUserProfile();
    setState(() {
      userProfile = profile;
      isLoading = false;
    });

    // Load shipment stats after getting user profile
    if (profile != null && profile['custom_user_id'] != null) {
      _loadShipmentStats(profile['custom_user_id']);
    }
  }

  // Load shipment statistics
  Future<void> _loadShipmentStats(String customUserId) async {
    final stats = await _userService.getShipmentStats(customUserId);
    setState(() {
      shipmentStats = stats;
      isLoadingStats = false;
    });
  }

  /// refresh handler
  Future<void> _handleRefresh() async {
    await _loadUserProfile(); // reload profile
    if (userProfile != null && userProfile!['custom_user_id'] != null) {
      await _loadShipmentStats(userProfile!['custom_user_id']);
    }
  }

  // Main build method - this builds the entire screen
  @override
  Widget build(BuildContext context) {

    final currentLocale = context.locale;

    return Scaffold(
      //backgroundColor: const Color(0xFFF5F7FA),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Agent Performance Overview Card
              _buildPerformanceOverviewCard(),
              const SizedBox(height: 20),

              // Main Feature Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  /* FeatureCard(
                  title: 'Find Shipments',
                  subtitle: 'Available loads',
                  icon: Icons.search_outlined,
                  color: Colors.teal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BlankPage()),
                  ),
                  /*
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (context) => ShipmentCubit(),
                        child: const LoadAssignmentScreen(),
                      ),
                    ),
                  ),*/
                ),*/
                  FeatureCard(
                    title: 'create_shipment'.tr(),
                    subtitle: 'post_new_load_request'.tr(),
                    icon: Icons.add_box_rounded,
                    color: Colors.teal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ShipperFormPage(),
                      ),
                    ),
                  ),
                  /*
                FeatureCard(
                  title: 'Load Board',
                  subtitle: 'Browse & post loads',
                  icon: Icons.view_list_outlined,
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (context) => ShipmentCubit(),
                        child: const AllLoadsScreen(),
                      ),
                    ),
                  ),
                ),*/
                  FeatureCard(
                    title: 'activeTrips'.tr(),
                    subtitle: 'monitorLiveLocations'.tr(),
                    icon: Icons.map_outlined,
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyShipments(),
                      ),
                    ),
                  ),
                  FeatureCard(
                    title: 'sharedtrips'.tr(),
                    subtitle: 'sharedtracking'.tr(),
                    icon: Icons.share_location,
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SharedShipmentsPage(),
                      ),
                    ),
                  ),
                  /*
                FeatureCard(
                  title: 'My Trucks',
                  subtitle: 'Add & track vehicles',
                  icon: Icons.local_shipping_outlined,
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Mytrucks()),
                  ),
                ),
                FeatureCard(
                  title: 'My Drivers',
                  subtitle: 'Add & track drivers',
                  icon: Icons.people_outlined,
                  color: Colors.deepPurple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MyDriverPage()),
                  ),
                ),
                FeatureCard(
                  title: 'Ratings',
                  subtitle: 'Ratings',
                  icon: Icons.star_outline,
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TripRatingsPage()),
                  ),
                ),*/
                  FeatureCard(
                    title: 'complaints'.tr(),
                    subtitle: 'my_complaints'.tr(),
                    icon: Icons.feedback_outlined,
                    color: Colors.deepOrange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ComplaintHistoryPage(),
                      ),
                    ),
                  ),

                  // Invoice Card
                  FeatureCard(
                    title: 'invoice'.tr(),
                    subtitle: 'request_invoice'.tr(),
                    icon:
                    Icons.receipt_long, // Use a relevant icon for invoices
                    color: Colors.blue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MyTripsHistory()),
                    ),
                  ),
                  /*
                // Bilty (Consignment Note) Card
                FeatureCard(
                  title: 'Bilty',
                  subtitle: 'Create Bilty / Consignment Note',
                  icon: Icons.local_shipping_outlined,
                  color: Colors.green,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ComplaintHistoryPage(),
                    ),
                  ),
                ),

                // Truck Documents Vault Card
                FeatureCard(
                  title: 'Truck Documents',
                  subtitle: 'Manage Truck Records',
                  icon: Icons.directions_bus_filled_outlined,
                  color: Colors.amber,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TruckDocsScreen()),
                  ),
                ),

                // Driver Documents Vault Card
                FeatureCard(
                  title: 'Driver Documents',
                  subtitle: 'Manage Driver Records',
                  icon: Icons.person_outline,
                  color: Colors.deepPurple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DriverDocumentsPage(),
                    ),
                  ),
                ),
                */
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // AppBar with Supabase integration
  PreferredSizeWidget _buildAppBar() {
    return CustomAppBar(
      showProfile: true,
      showNotifications: true,
      showMessages: false, // may change later
      userProfile: userProfile,
      isLoading: isLoading,
      onProfileTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingsPage()),
        );
      },
    );
  }

  // Performance Overview Card with real shipment data
  Widget _buildPerformanceOverviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade700, Colors.green.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'performanceOverview'.tr(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${staticData['marketRating']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: isLoadingStats
                    ? _buildLoadingOverviewItem(
                  'activeLoads'.tr(),
                  Icons.local_shipping,
                )
                    : _buildOverviewItem(
                  'activeLoads'.tr(),
                  '${shipmentStats['activeLoads']}',
                  Icons.local_shipping,
                ),
              ),
              Expanded(
                child: isLoadingStats
                    ? _buildLoadingOverviewItem('completed'.tr(), Icons.check_circle)
                    : _buildOverviewItem(
                  'completed'.tr(),
                  '${shipmentStats['completedLoads']}',
                  Icons.check_circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Loading state for overview items
  Widget _buildLoadingOverviewItem(String label, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          width: 40,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }

  // Helper for overview items
  Widget _buildOverviewItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

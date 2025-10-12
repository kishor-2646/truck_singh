import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/notifications/real_time_notification_service.dart';
import 'location_tracking_manager.dart';
import 'shipment_monitor.dart';

// This is the single entry point for all background tasks.
@pragma('vm:entry-point')
void onStart(ServiceInstance service) {
  WidgetsFlutterBinding.ensureInitialized();

  // Set the service as a foreground service immediately
  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
  }

  // Handle stop command
  service.on('stopService').listen((event) {
    // We will stop the managers inside the main logic block
    service.stopSelf();
  });

  // Start the actual logic
  _runServiceLogic(service);
}

void _runServiceLogic(ServiceInstance service) async {
  LocationTrackingManager? locationTracker;
  ShipmentMonitor? shipmentMonitor;
  // NEW: Instantiate the notification service
  final notificationService = RealTimeNotificationService();

  // Make sure the stopService listener can access the managers
  service.on('stopService').listen((event) {
    locationTracker?.stop();
    shipmentMonitor?.stop();
  });

  try {
    // Read credentials from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final supabaseUrl = prefs.getString('supabaseUrl');
    final supabaseAnonKey = prefs.getString('supabaseAnonKey');

    if (supabaseUrl == null || supabaseAnonKey == null) {
      throw Exception("Supabase credentials not found in SharedPreferences.");
    }

    // Initialize Supabase in this background isolate
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
    final supabaseClient = Supabase.instance.client;

    // --- Start All Background Timers and Listeners ---

    // 1. Initialize and start Notification Polling Timer
    await notificationService.initialize();
    Timer.periodic(const Duration(minutes: 15), (timer) async {
      final userId = prefs.getString('current_user_id');
      if (userId != null) {
        await notificationService.checkForNewNotifications(userId: userId);
      }
    });

    // 2. Start Location Tracking and Shipment Monitoring
    final user = await _awaitUserSession(supabaseClient.auth);
    if (user != null) {
      final driverProfile = await _fetchDriverProfile(supabaseClient, user.id);
      if (driverProfile != null) {
        final customUserId = driverProfile['custom_user_id'];

        locationTracker = LocationTrackingManager(
          serviceInstance: service,
          supabaseClient: supabaseClient,
          userId: user.id,
          customUserId: customUserId,
        );
        locationTracker.start();

        shipmentMonitor = ShipmentMonitor(
          supabaseClient: supabaseClient,
          customUserId: customUserId,
          onShipmentUpdate: (shipment) {
            locationTracker?.setActiveShipment(shipment);
          },
        );
        shipmentMonitor.start();
      } else {
        throw Exception("Driver profile not found.");
      }
    } else {
      throw Exception("User not signed in.");
    }
  } catch (e) {
    print("Error during background service startup: $e");
    service.stopSelf();
  }
}

// --- Helper Functions ---

Future<User?> _awaitUserSession(GoTrueClient auth) async {
  final completer = Completer<User?>();
  if (auth.currentUser != null) {
    return auth.currentUser;
  }
  final subscription = auth.onAuthStateChange.listen((data) {
    if (data.event == AuthChangeEvent.signedIn && data.session?.user != null) {
      if (!completer.isCompleted) completer.complete(data.session!.user);
    }
  });
  Future.delayed(const Duration(seconds: 15), () {
    if (!completer.isCompleted) completer.complete(auth.currentUser);
  });
  completer.future.whenComplete(() => subscription.cancel());
  return completer.future;
}

Future<Map<String, dynamic>?> _fetchDriverProfile(
  SupabaseClient client,
  String userId,
) async {
  try {
    return await client
        .from('user_profiles')
        .select('custom_user_id, truck_owner_id')
        .eq('user_id', userId)
        .single();
  } catch (e) {
    print('Error fetching driver profile in background: $e');
    return null;
  }
}

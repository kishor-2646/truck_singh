/*
// lib/services/driver/location_tracking_manager.dart
import 'dart:async';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LocationTrackingManager {
  final ServiceInstance serviceInstance;
  final SupabaseClient supabaseClient;
  final String userId;
  final String customUserId;

  Timer? _locationTimer;
  Map<String, dynamic>? _activeShipment;
  bool _isRunning = false;

  LocationTrackingManager({
    required this.serviceInstance,
    required this.supabaseClient,
    required this.userId,
    required this.customUserId,
  });

  void setActiveShipment(Map<String, dynamic>? shipment) {
    _activeShipment = shipment;
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    print("LocationTrackingManager: Started for user $customUserId");
    // Start a timer to send location updates every 60 seconds.
    _locationTimer = Timer.periodic(
      const Duration(seconds: 60),
      _updateLocation,
    );
  }

  void stop() {
    print("LocationTrackingManager: Stopped.");
    _locationTimer?.cancel();
    _isRunning = false;
  }

  Future<void> _updateLocation(Timer timer) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      // ✅ MODIFIED CODE: Call the RPC function instead of building the data locally.
      await supabaseClient.rpc('update_driver_location', params: {
        'user_id_input': userId,
        'custom_user_id_input': customUserId,
        'longitude_input': position.longitude,
        'latitude_input': position.latitude,
        'heading_input': position.heading,
        'speed_input': position.speed,
        'shipment_id_input': _activeShipment?['shipment_id'],
      });

      print("LocationTrackingManager: Location updated successfully via RPC.");
      // Broadcast location to LiveTrackingPage (for moving truck marker)
      serviceInstance.invoke('update',{
        'lat':position.latitude,
        'lng':position.longitude,
        'heading':position.heading,
        'speed':position.speed,
      });

      // Update the foreground notification with the latest status
      if (serviceInstance is AndroidServiceInstance) {
        final androidServiceInstance =
        serviceInstance as AndroidServiceInstance;
        final formattedTime = DateFormat('HH:mm:ss').format(DateTime.now());
        androidServiceInstance.setForegroundNotificationInfo(
          title: "Live Tracking Active",
          content: "Location updated at $formattedTime",
        );
      }
    } on TimeoutException {
      print("LocationTrackingManager Error: Timed out getting location.");
    } catch (e) {
      print("LocationTrackingManager Error: $e");
    }
  }
}*/


// lib/services/driver/location_tracking_manager.dart
import 'dart:async';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LocationTrackingManager {
  final ServiceInstance serviceInstance;
  final SupabaseClient supabaseClient;
  final String userId;
  final String customUserId;

  Timer? _locationTimer;
  Map<String, dynamic>? _activeShipment;
  bool _isRunning = false;

  LocationTrackingManager({
    required this.serviceInstance,
    required this.supabaseClient,
    required this.userId,
    required this.customUserId,
  });

  void setActiveShipment(Map<String, dynamic>? shipment) {
    _activeShipment = shipment;
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    print("LocationTrackingManager: Started for user $customUserId");
    // Start a timer to send location updates every 60 seconds.
    _locationTimer = Timer.periodic(
      const Duration(seconds: 60),
      _updateLocation,
    );
  }

  void stop() {
    print("LocationTrackingManager: Stopped.");
    _locationTimer?.cancel();
    _isRunning = false;
  }

  Future<void> _updateLocation(Timer timer) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      // ✅ MODIFIED CODE: Call the RPC function instead of building the data locally.
      await supabaseClient.rpc(
        'update_driver_loc',
        params: {
          'user_id_input': userId,
          'custom_user_id_input': customUserId,
          'longitude_input': position.longitude,
          'latitude_input': position.latitude,
          'heading_input': position.heading,
          'speed_input': position.speed,
          'shipment_id_input': _activeShipment?['shipment_id'],
        },
      );

      print("LocationTrackingManager: Location updated successfully via RPC.");
      // Broadcast location to LiveTrackingPage (for moving truck marker)
      serviceInstance.invoke('update', {
        'lat': position.latitude,
        'lng': position.longitude,
        'heading': position.heading,
        'speed': position.speed,
      });

      // Update the foreground notification with the latest status
      if (serviceInstance is AndroidServiceInstance) {
        final androidServiceInstance =
        serviceInstance as AndroidServiceInstance;
        final formattedTime = DateFormat('HH:mm:ss').format(DateTime.now());
        androidServiceInstance.setForegroundNotificationInfo(
          title: "Live Tracking Active",
          content: "Location updated at $formattedTime",
        );
      }
    } on TimeoutException {
      print("LocationTrackingManager Error: Timed out getting location.");
    } catch (e) {
      print("LocationTrackingManager Error: $e");
    }
  }
}

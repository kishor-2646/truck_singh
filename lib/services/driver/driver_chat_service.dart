import 'package:supabase_flutter/supabase_flutter.dart';

class DriverService {
  final SupabaseClient _client = Supabase.instance.client;

  // Helper to get the current user's custom ID
  String? get _currentDriverId {
    return _client.auth.currentUser?.userMetadata?['custom_user_id'];
  }

  // Fetches all active shipments assigned to the current driver
  Future<List<Map<String, dynamic>>> getActiveShipmentsForDriver() async {
    final driverId = _currentDriverId;
    if (driverId == null) {
      throw Exception('Driver not authenticated or custom_user_id is missing.');
    }

    final response = await _client
        .from('shipment')
        .select('shipment_id, pickup, drop, assigned_agent')
        .eq('assigned_driver', driverId)
        .filter('booking_status', 'in', [
      'Accepted',
      'En Route to Pickup',
      'Arrived at Pickup',
      'In Transit',
    ]).order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Fetches the profile of the owner/agent associated with the current driver
  Future<Map<String, dynamic>?> getAssociatedOwner() async {
    final driverId = _currentDriverId;
    if (driverId == null) {
      throw Exception('Driver not authenticated or custom_user_id is missing.');
    }

    // 1. Find the owner's ID from the driver_relation table
    final relationResponse = await _client
        .from('driver_relation')
        .select('owner_custom_id')
        .eq('driver_custom_id', driverId)
        .maybeSingle();

    if (relationResponse == null ||
        relationResponse['owner_custom_id'] == null) {
      return null; // No owner found for this driver
    }

    final ownerId = relationResponse['owner_custom_id'];

    // 2. Fetch the full profile for that owner ID
    final profileResponse = await _client
        .from('user_profiles')
        .select('name, custom_user_id')
        .eq('custom_user_id', ownerId)
        .single();

    return profileResponse;
  }
}

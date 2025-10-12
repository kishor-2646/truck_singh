import 'package:supabase_flutter/supabase_flutter.dart';
import "../services/user_data_service.dart";

class ShipmentService {
  static final _supabase = Supabase.instance.client;

  /// Fetches all available shipments from the marketplace.
  static Future<List<Map<String, dynamic>>>
      getAvailableMarketplaceShipments() async {
    try {
      final response = await _supabase
          .from('shipment')
          .select('*, shipper:user_profiles!fk_shipper_custom_id(name)')
          .eq('booking_status', 'Pending');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print("Error fetching marketplace shipments: $e");
      rethrow;
    }
  }

  /// Assigns a marketplace shipment to the current user (agent/company).
  static Future<void> acceptMarketplaceShipment({
    required String shipmentId,
  }) async {
    try {
      final companyId = await UserDataService.getCustomUserId();
      if (companyId == null) {
        throw Exception("Could not find company ID for the current user.");
      }

      await _supabase.from('shipment').update({
        'booking_status': 'Accepted',
        'assigned_agent': companyId
      }).eq('shipment_id', shipmentId);
    } catch (e) {
      print("Error accepting marketplace shipment: $e");
      rethrow;
    }
  }

  /*static Future<void> acceptMarketplaceShipment({
    required String shipmentId,
  }) async {
    try {
      final companyId = await UserDataService.getCustomUserId();
      if (companyId == null) {
        throw Exception("Could not find company ID for the current user.");
      }

      // This returns updated row(s) or throws on error
      final response = await _supabase
          .from('shipment')
          .update({
        'booking_status': 'Accepted',
        'assigned_agent': companyId,
      })
          .eq('shipment_id', shipmentId);

      if (response == null || (response is List && response.isEmpty)) {
        throw Exception('No rows were updated. Possible RLS permission issue or wrong ID.');
      }
      // No need to check response.error, rely on exceptions from Supabase package.
    } catch (e) {
      print("Error accepting marketplace shipment: $e");
      rethrow;
    }
  }*/


  /// Fetches all shipments assigned to the current user (agent).
  static Future<List<Map<String, dynamic>>> getAllMyShipments() async {
    try {
      final customUserId = await UserDataService.getCustomUserId();
      if (customUserId == null) {
        throw Exception("User not logged in or has no custom ID");
      }

      final shipmentsRes = await _supabase
          .from('shipment')
          .select('*, shipper:user_profiles!fk_shipper_custom_id(name)')
          .eq('assigned_agent', customUserId);

      return List<Map<String, dynamic>>.from(shipmentsRes);
    } catch (e) {
      print("Error fetching assigned shipments: $e");
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getShipmentsByStatus({
    required List<String> statuses,
    String? searchQuery,
  }) async {
    try {
      // Start the query by calling .select() immediately after .from()
      var query = Supabase.instance.client
          .from('shipment')
          .select() // This returns a filterable query builder
          .inFilter('booking_status', statuses);

      // Now, apply the optional .or() filter for the search query
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        query = query.or(
          'shipment_id.ilike.%$q%,pickup.ilike.%$q%,drop.ilike.%$q%',
        );
      }

      // Finally, apply any ordering and execute the query
      final response = await query.order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error in getShipmentsByStatus: $e');
      throw Exception('Failed to fetch shipments by status.');
    }
  }

  /// Fetches all COMPLETED shipments for the current user (agent).
  static Future<List<Map<String, dynamic>>> getAllMyCompletedShipments() async {
    try {
      final customUserId = await UserDataService.getCustomUserId();
      if (customUserId == null) {
        throw Exception("User not logged in or has no custom ID");
      }

      final shipmentsRes = await _supabase
          .from('shipment')
          .select('*, shipper:user_profiles!fk_shipper_custom_id(name)')
          .eq('assigned_agent', customUserId)
          .eq('booking_status', 'Completed'); // Filter for completed status

      return List<Map<String, dynamic>>.from(shipmentsRes);
    } catch (e) {
      print("Error fetching completed shipments: $e");
      rethrow;
    }
  }

  // New: Assigns a truck to a specific shipment.
  static Future<void> assignTruck({
    required String shipmentId,
    required String truckNumber,
  }) async {
    try {
      await _supabase.from('shipment').update(
          {'assigned_truck': truckNumber}).eq('shipment_id', shipmentId);
    } catch (e) {
      print("Error assigning truck: $e");
      rethrow;
    }
  }

  /// Assigns a driver to a specific shipment.
  static Future<void> assignDriver({
    required String shipmentId,
    required String driverUserId,
  }) async {
    try {
      await _supabase.from('shipment').update(
          {'assigned_driver': driverUserId}).eq('shipment_id', shipmentId);
    } catch (e) {
      print("Error assigning driver: $e");
      rethrow;
    }
  }

  /// Updates the booking status of a shipment.
  static Future<void> updateStatus(String shipmentId, String newStatus) async {
    try {
      await _supabase
          .from('shipment')
          .update({'booking_status': newStatus}).eq('shipment_id', shipmentId);
    } catch (e) {
      print("Error updating shipment status: $e");
      rethrow;
    }
  }
}

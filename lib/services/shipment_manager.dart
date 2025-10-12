import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class ShipmentManager {
  static final supabase = Supabase.instance.client;

  /// This is now the single, authoritative function to update a shipment's status.
  /// It simply updates the database, and the webhook handles the notification.
  static Future<void> updateShipmentStatus(
    String shipmentId,
    String newStatus,
  ) async {
    try {
      // Step 1: Update the status in the 'shipment' table.
      // The webhook will automatically trigger the Edge Function on this update.
      await supabase
          .from('shipment')
          .update({'booking_status': newStatus}).eq('shipment_id', shipmentId);

      debugPrint(
          "✅ Shipment $shipmentId status updated to $newStatus. Webhook will trigger notification.");
    } catch (e) {
      debugPrint('❌ Error in updateShipmentStatus: $e');
      rethrow;
    }
  }
}

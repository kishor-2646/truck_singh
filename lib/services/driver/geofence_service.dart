import 'package:geolocator/geolocator.dart';
import '../shipment_manager.dart'; // Assumed path to your new ShipmentManager

// Helper class to make LatLng available in the background isolate
class LatLng {
  final double latitude;
  final double longitude;
  LatLng(this.latitude, this.longitude);
}

class GeofenceService {
  // Define radii as constants for easy modification
  static const double EN_ROUTE_RADIUS = 5000; // 5km
  static const double ARRIVED_RADIUS = 500; // 500m

  static Future<String?> checkGeofences(
    Position currentPosition,
    Map<String, dynamic> shipment,
  ) async {
    // --- ADDED: Robust data validation to prevent crashes ---
    final pickupLat = shipment['pickup_lat'] as double?;
    final pickupLng = shipment['pickup_lng'] as double?;
    final dropLat = shipment['drop_lat'] as double?;
    final dropLng = shipment['drop_lng'] as double?;

    if (pickupLat == null ||
        pickupLng == null ||
        dropLat == null ||
        dropLng == null) {
      print(
        "❌ Geofence check failed: Shipment ${shipment['shipment_id']} has incomplete location data.",
      );
      return null; // Stop execution if coordinates are missing
    }
    // -----------------------------------------------------------

    final shipmentId = shipment['shipment_id'];
    String currentStatus = shipment['booking_status'];

    final distanceToPickup = Geolocator.distanceBetween(
      currentPosition.latitude,
      currentPosition.longitude,
      pickupLat,
      pickupLng,
    );

    final distanceToDropoff = Geolocator.distanceBetween(
      currentPosition.latitude,
      currentPosition.longitude,
      dropLat,
      dropLng,
    );

    String? newStatus;

    // Use a switch statement for clarity
    switch (currentStatus) {
      case 'Accepted':
        if (distanceToPickup < EN_ROUTE_RADIUS) {
          newStatus = 'En Route to Pickup';
        }
        break;

      case 'En Route to Pickup':
        if (distanceToPickup < ARRIVED_RADIUS) {
          newStatus = 'Arrived at Pickup';
        }
        break;

      case 'Arrived at Pickup':
        if (distanceToPickup > ARRIVED_RADIUS) {
          newStatus = 'In Transit';
        }
        break;

      case 'In Transit':
        if (distanceToDropoff < ARRIVED_RADIUS) {
          newStatus = 'Arrived at Drop';
        }
        break;

      default:
        break;
    }

    // If a status change was triggered, update via the central manager
    if (newStatus != null) {
      // MODIFIED: Calls the central ShipmentManager for better architecture
      await ShipmentManager.updateShipmentStatus(shipmentId, newStatus);
      return newStatus; // Return the new status
    }

    return null; // No status change
  }
}

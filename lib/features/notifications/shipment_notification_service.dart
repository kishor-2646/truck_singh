import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'notification_manager.dart';

class ShipmentNotificationService {
  static final ShipmentNotificationService _instance =
  ShipmentNotificationService._internal();
  factory ShipmentNotificationService() => _instance;
  ShipmentNotificationService._internal();

  final NotificationManager _notificationManager = NotificationManager();

  /// Update shipment status and trigger notifications
  Future<void> updateShipmentStatus({
    required String shipmentId,
    required String newStatus,
    String? notes,
    String? location,
  }) async {
    try {
      final supabase = Supabase.instance.client;

      // Get shipment details for notifications
      final shipment = await supabase
          .from('shipment')
          .select('shipper_id, assigned_driver, assigned_agent, pickup, drop')
          .eq('shipment_id', shipmentId)
          .maybeSingle();

      if (shipment == null) {
        debugPrint('${tr("shipment_not_found")}: $shipmentId');
        return;
      }

      // Update shipment status
      await supabase.from('shipment').update({
        'booking_status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('shipment_id', shipmentId);

      // Add to shipment_updates table for tracking
      await supabase.from('shipment_updates').insert({
        'shipment_id': shipmentId,
        'status': newStatus,
        'notes': notes,
        'location': location,
        'timestamp': DateTime.now().toIso8601String(),
      });

      // Create notifications for all relevant users
      await _createShipmentStatusNotifications(shipment, newStatus, shipmentId);

      debugPrint('${tr("shipment_status_updated")}: $shipmentId -> $newStatus');
    } catch (e) {
      debugPrint('${tr("error_updating_shipment_status")}: $e');
      rethrow;
    }
  }

  /// Create notifications for shipment status update
  Future<void> _createShipmentStatusNotifications(
      Map<String, dynamic> shipment,
      String newStatus,
      String shipmentId,
      ) async {
    try {
      final supabase = Supabase.instance.client;
      final pickup = shipment['pickup'] ?? tr('pickup');
      final drop = shipment['drop'] ?? tr('drop');

      // Get user IDs for notifications
      final usersToNotify = <String>[];

      // Add shipper
      if (shipment['shipper_id'] != null) {
        final shipperProfile = await supabase
            .from('user_profiles')
            .select('user_id')
            .eq('custom_user_id', shipment['shipper_id'])
            .maybeSingle();
        if (shipperProfile != null && shipperProfile['user_id'] != null) {
          usersToNotify.add(shipperProfile['user_id']);
        }
      }

      // Add driver
      if (shipment['assigned_driver'] != null) {
        final driverProfile = await supabase
            .from('user_profiles')
            .select('user_id')
            .eq('custom_user_id', shipment['assigned_driver'])
            .maybeSingle();
        if (driverProfile != null && driverProfile['user_id'] != null) {
          usersToNotify.add(driverProfile['user_id']);
        }
      }

      // Add agent
      if (shipment['assigned_agent'] != null) {
        final agentProfile = await supabase
            .from('user_profiles')
            .select('user_id')
            .eq('custom_user_id', shipment['assigned_agent'])
            .maybeSingle();
        if (agentProfile != null && agentProfile['user_id'] != null) {
          usersToNotify.add(agentProfile['user_id']);
        }
      }

      // Create notifications for all users
      for (final userId in usersToNotify) {
        await _notificationManager.createShipmentNotification(
          userId: userId,
          shipmentId: shipmentId,
          status: newStatus,
          pickup: pickup,
          drop: drop,
        );
      }

      debugPrint(
          '${tr("created_notifications")}: ${usersToNotify.length} -> $shipmentId');
    } catch (e) {
      debugPrint('${tr("error_creating_notifications")}: $e');
    }
  }

  /// Assign driver to shipment
  Future<void> assignDriverToShipment({
    required String shipmentId,
    required String driverCustomId,
  }) async {
    try {
      final supabase = Supabase.instance.client;

      final shipment = await supabase
          .from('shipment')
          .select('shipper_id, assigned_agent, pickup, drop, material_inside')
          .eq('shipment_id', shipmentId)
          .maybeSingle();

      if (shipment == null) {
        debugPrint('${tr("shipment_not_found")}: $shipmentId');
        return;
      }

      await supabase.from('shipment').update({
        'assigned_driver': driverCustomId,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('shipment_id', shipmentId);

      await _createDriverAssignmentNotifications(
          shipment, driverCustomId, shipmentId);

      debugPrint('${tr("driver_assigned")}: $shipmentId -> $driverCustomId');
    } catch (e) {
      debugPrint('${tr("error_assigning_driver")}: $e');
      rethrow;
    }
  }

  /// Create notifications for driver assignment
  Future<void> _createDriverAssignmentNotifications(
      Map<String, dynamic> shipment,
      String driverCustomId,
      String shipmentId,
      ) async {
    try {
      final supabase = Supabase.instance.client;
      final pickup = shipment['pickup'] ?? tr('pickup');
      final drop = shipment['drop'] ?? tr('drop');

      final driverProfile = await supabase
          .from('user_profiles')
          .select('user_id, name')
          .eq('custom_user_id', driverCustomId)
          .maybeSingle();

      if (driverProfile != null && driverProfile['user_id'] != null) {
        await _notificationManager.createNotification(
          userId: driverProfile['user_id'],
          title: tr('new_shipment_assignment'),
          message: tr('driver_assignment_message', args: [
            shipmentId,
            pickup,
            drop
          ]),
          type: 'shipment',
          sourceType: 'app',
          sourceId: shipmentId,
        );
      }

      if (shipment['assigned_agent'] != null) {
        final agentProfile = await supabase
            .from('user_profiles')
            .select('user_id, name')
            .eq('custom_user_id', shipment['assigned_agent'])
            .maybeSingle();

        if (agentProfile != null && agentProfile['user_id'] != null) {
          await _notificationManager.createNotification(
            userId: agentProfile['user_id'],
            title: tr('driver_assigned_to_shipment'),
            message: tr('agent_assignment_message', args: [
              driverProfile?['name'] ?? driverCustomId,
              shipmentId
            ]),
            type: 'shipment',
            sourceType: 'app',
            sourceId: shipmentId,
          );
        }
      }
    } catch (e) {
      debugPrint('${tr("error_driver_assignment_notifications")}: $e');
    }
  }

  /// Assign agent to shipment
  Future<void> assignAgentToShipment({
    required String shipmentId,
    required String agentCustomId,
  }) async {
    try {
      final supabase = Supabase.instance.client;

      await supabase.from('shipment').update({
        'assigned_agent': agentCustomId,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('shipment_id', shipmentId);

      debugPrint('${tr("agent_assigned")}: $shipmentId -> $agentCustomId');
    } catch (e) {
      debugPrint('${tr("error_assigning_agent")}: $e');
      rethrow;
    }
  }

  /// Mark shipment as ready (Accepted)
  Future<void> markShipmentAsReady(String shipmentId) async {
    await updateShipmentStatus(
      shipmentId: shipmentId,
      newStatus: tr('status_accepted'),
      notes: tr('shipment_ready_for_pickup'),
    );
  }

  /// Get shipment details
  Future<Map<String, dynamic>?> getShipmentDetails(String shipmentId) async {
    try {
      final supabase = Supabase.instance.client;

      final shipment = await supabase
          .from('shipment')
          .select()
          .eq('shipment_id', shipmentId)
          .maybeSingle();

      return shipment;
    } catch (e) {
      debugPrint('${tr("error_getting_shipment_details")}: $e');
      return null;
    }
  }

  /// Get shipments for current user based on role
  Future<List<Map<String, dynamic>>> getShipmentsForCurrentUser() async {
    try {
      final supabase = Supabase.instance.client;
      final currentUser = supabase.auth.currentUser;

      if (currentUser == null) return [];

      final profile = await supabase
          .from('user_profiles')
          .select('custom_user_id, role')
          .eq('user_id', currentUser.id)
          .maybeSingle();

      if (profile == null) return [];

      final customUserId = profile['custom_user_id'];
      final role = profile['role'];

      List<Map<String, dynamic>> shipments = [];

      switch (role) {
        case 'shipper':
          shipments = await supabase
              .from('shipment')
              .select()
              .eq('shipper_id', customUserId)
              .order('created_at', ascending: false);
          break;
        case 'driver_individual':
        case 'driver_company':
          shipments = await supabase
              .from('shipment')
              .select()
              .eq('assigned_driver', customUserId)
              .order('created_at', ascending: false);
          break;
        case 'truckowner':
          shipments = await supabase
              .from('shipment')
              .select()
              .eq('assigned_agent', customUserId)
              .order('created_at', ascending: false);
          break;
        case 'admin':
          shipments = await supabase
              .from('shipment')
              .select()
              .order('created_at', ascending: false);
          break;
      }

      return List<Map<String, dynamic>>.from(shipments);
    } catch (e) {
      debugPrint('${tr("error_getting_shipments_current_user")}: $e');
      return [];
    }
  }

  /// Get notifications for current user
  Future<List<Map<String, dynamic>>> getNotificationsForCurrentUser() async {
    try {
      final supabase = Supabase.instance.client;
      final currentUser = supabase.auth.currentUser;

      if (currentUser == null) return [];

      final notifications = await supabase
          .from('notifications')
          .select()
          .eq('user_id', currentUser.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(notifications);
    } catch (e) {
      debugPrint('${tr("error_getting_notifications")}: $e');
      return [];
    }
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      final supabase = Supabase.instance.client;

      await supabase.from('notifications').update({
        'read': true,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', notificationId);

      debugPrint('${tr("notification_marked_read")}: $notificationId');
    } catch (e) {
      debugPrint('${tr("error_marking_notification_read")}: $e');
      rethrow;
    }
  }

  /// Mark all notifications as read
  Future<void> markAllNotificationsAsRead() async {
    try {
      final supabase = Supabase.instance.client;
      final currentUser = supabase.auth.currentUser;

      if (currentUser == null) return;

      await supabase
          .from('notifications')
          .update({
        'read': true,
        'updated_at': DateTime.now().toIso8601String(),
      })
          .eq('user_id', currentUser.id)
          .eq('read', false);

      debugPrint(tr("all_notifications_marked_read"));
    } catch (e) {
      debugPrint('${tr("error_marking_all_notifications_read")}: $e');
      rethrow;
    }
  }
}

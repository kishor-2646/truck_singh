import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final SupabaseClient _supabase = Supabase.instance.client;
Future<void> initializeOneSignalAndStorePlayerId() async {
  // OneSignal is initialized in main.dart
  await OneSignal.Notifications.requestPermission(true);

  // Add a listener that fires whenever the Player ID changes
  OneSignal.User.pushSubscription.addObserver((state) {
    final playerId = state.current.id;
    if (playerId != null) {
      updatePlayerIdInSupabase(playerId);
    }
  });

  // Also get the current ID in case it's already available
  final currentId = OneSignal.User.pushSubscription.id;
  if (currentId != null) {
    updatePlayerIdInSupabase(currentId);
  }
}

// NEW HELPER FUNCTION: Updates the Player ID in Supabase
Future<void> updatePlayerIdInSupabase(String playerId) async {
  try {
    await _supabase.rpc('update_onesignal_player_id', params: {
      'new_player_id': playerId,
    });
    print("✅ OneSignal Player ID updated successfully: $playerId");
  } catch (e) {
    print('❌ Error storing OneSignal Player ID via RPC: $e');
  }
}

// NEW: Function to initialize OneSignal and save the Player ID
Future<void> initializeOneSignalAndStorePlayerIddriver() async {
  // OneSignal is initialized in main.dart. We just need to get the Player ID.
  final permissionAccepted =
      await OneSignal.Notifications.requestPermission(true);

  if (permissionAccepted) {
    final playerId = OneSignal.User.pushSubscription.id;
    if (playerId != null) {
      try {
        // Use the secure RPC function to update the player ID
        await Supabase.instance.client
            .rpc('update_onesignal_player_id', params: {
          'new_player_id': playerId,
        });
        print("✅ OneSignal Player ID for driver stored successfully via RPC.");
      } catch (e) {
        print('❌ Error storing driver OneSignal Player ID via RPC: $e');
      }
    }
  }
}

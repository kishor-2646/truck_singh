/*
import 'package:flutter/material.dart';

/// user_role.dart
///
/// This file defines the `UserRole` enum, representing the various user types
/// in the app (e.g., Driver, Shipper, Fleet Manager).
///
/// It also provides helpful extensions:
/// - `displayName`: A user-friendly label for UI
/// - `dbValue`: Maps enum to Supabase-friendly string values
/// - `icon`: Assigns an icon to each role for UI components
/// - `fromDbValue`: Converts Supabase string back to enum
/// - `prefix`: A short custom string used for things like ID tags or role codes
///
/// Used in:
/// - Role selection screens
/// - Profile creation and updates
/// - Dashboard routing (via role check)

enum UserRole {
  driverIndividual,
  driverCompany,
  truckOwner,
  shipper,
  //fleetManager,
  agent,
  Admin,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.agent:
        return 'Agent';
      case UserRole.driverIndividual:
        return 'Driver (Individual)';
      case UserRole.driverCompany:
        return 'Driver (Company)';
      case UserRole.truckOwner:
        return 'Truck Owner';
      case UserRole.shipper:
        return 'Shipper';
    // case UserRole.fleetManager:
    //   return 'Fleet Manager';

      case UserRole.Admin:
        return 'Admin';
    }
  }

  String get dbValue {
    switch (this) {
      case UserRole.agent:
        return 'agent';
      case UserRole.driverIndividual:
        return 'driver_individual';
      case UserRole.driverCompany:
        return 'driver_company';
      case UserRole.truckOwner:
        return 'truckowner';
      case UserRole.shipper:
        return 'shipper';
    // case UserRole.fleetManager:
    //   return 'fleet_manager';

      case UserRole.Admin:
        return 'Admin';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.agent:
        return Icons.support_agent;
      case UserRole.driverIndividual:
        return Icons.person;
      case UserRole.driverCompany:
        return Icons.groups;
      case UserRole.truckOwner:
        return Icons.local_shipping;
      case UserRole.shipper:
        return Icons.shopping_cart;
    // case UserRole.fleetManager:
    //   return Icons.manage_accounts;

      case UserRole.Admin:
        return Icons.add_moderator_outlined;
    }
  }

  static UserRole? fromDbValue(String? value) {
    switch (value) {
      case 'agent':
        return UserRole.agent;
      case 'driver_individual':
        return UserRole.driverIndividual;
      case 'driver_company':
        return UserRole.driverCompany;
      case 'truckowner':
        return UserRole.truckOwner;
      case 'shipper':
        return UserRole.shipper;
    // case 'fleet_manager':
    //   return UserRole.fleetManager;

      case 'Admin':
        return UserRole.Admin;
      default:
        return null;
    }
  }

  String get prefix {
    switch (this) {
      case UserRole.agent:
        return 'AGNT';
      case UserRole.driverIndividual:
        return 'DRVI';
      case UserRole.driverCompany:
        return 'DRVC';
      case UserRole.truckOwner:
        return 'TRUK';
      case UserRole.shipper:
        return 'SHIP';
    // case UserRole.fleetManager:
    //   return 'FLMT';

      case UserRole.Admin:
        return 'ADM';
    }
  }
}
*/


import 'package:flutter/material.dart';

/// user_role.dart
///
/// This file defines the `UserRole` enum, representing the various user types
/// in the app (e.g., Driver, Shipper, Fleet Manager).
///
/// It also provides helpful extensions:
/// - `displayName`: A user-friendly label for UI
/// - `dbValue`: Maps enum to Supabase-friendly string values
/// - `icon`: Assigns an icon to each role for UI components
/// - `fromDbValue`: Converts Supabase string back to enum
/// - `prefix`: A short custom string used for things like ID tags or role codes
///
/// Used in:
/// - Role selection screens
/// - Profile creation and updates
/// - Dashboard routing (via role check)

enum UserRole {
  // driverIndividual,
  // driverCompany,
  driver,
  truckOwner,
  shipper,
  //fleetManager,
  agent,
  Admin,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.agent:
        return 'Agent';
    // case UserRole.driverIndividual:
    //   return 'Driver (Individual)';
    // case UserRole.driverCompany:
    //   return 'Driver (Company)';
      case UserRole.driver:
        return 'Driver';
      case UserRole.truckOwner:
        return 'Truck Owner';
      case UserRole.shipper:
        return 'Shipper';
    // case UserRole.fleetManager:
    //   return 'Fleet Manager';

      case UserRole.Admin:
        return 'Admin';
    }
  }

  String get dbValue {
    switch (this) {
      case UserRole.agent:
        return 'agent';
    // case UserRole.driverIndividual:
    //   return 'driver_individual';
    // case UserRole.driverCompany:
    //   return 'driver_company';
      case UserRole.driver:
        return 'driver';
      case UserRole.truckOwner:
        return 'truckowner';
      case UserRole.shipper:
        return 'shipper';
    // case UserRole.fleetManager:
    //   return 'fleet_manager';

      case UserRole.Admin:
        return 'Admin';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.agent:
        return Icons.support_agent;
    // case UserRole.driverIndividual:
    //   return Icons.person;
    // case UserRole.driverCompany:
    //   return Icons.groups;
      case UserRole.driver:
        return Icons.groups;
      case UserRole.truckOwner:
        return Icons.local_shipping;
      case UserRole.shipper:
        return Icons.shopping_cart;
    // case UserRole.fleetManager:
    //   return Icons.manage_accounts;

      case UserRole.Admin:
        return Icons.add_moderator_outlined;
    }
  }

  static UserRole? fromDbValue(String? value) {
    switch (value) {
      case 'agent':
        return UserRole.agent;
    // case 'driver_individual':
    //   return UserRole.driverIndividual;
    // case 'driver_company':
    //   return UserRole.driverCompany;
      case 'driver':
        return UserRole.driver;
      case 'truckowner':
        return UserRole.truckOwner;
      case 'shipper':
        return UserRole.shipper;
    // case 'fleet_manager':
    //   return UserRole.fleetManager;

      case 'Admin':
        return UserRole.Admin;
      default:
        return null;
    }
  }

  String get prefix {
    switch (this) {
      case UserRole.agent:
        return 'AGNT';
    // case UserRole.driverIndividual:
    //   return 'DRVI';
    // case UserRole.driverCompany:
    //   return 'DRVC';
      case UserRole.driver:
        return 'DRV';
      case UserRole.truckOwner:
        return 'TRUK';
      case UserRole.shipper:
        return 'SHIP';
    // case UserRole.fleetManager:
    //   return 'FLMT';

      case UserRole.Admin:
        return 'ADM';
    }
  }
}

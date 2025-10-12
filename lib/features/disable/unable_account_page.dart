import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dart:async';
import '../../config/theme.dart';
import 'otp_activation_service.dart';
import 'otp_verification_page.dart';

class UnableAccountPage extends StatefulWidget {
  final Map<String, dynamic> userProfile;

  const UnableAccountPage({super.key, required this.userProfile});

  @override
  State<UnableAccountPage> createState() => _UnableAccountPageState();
}

class _UnableAccountPageState extends State<UnableAccountPage> {
  final supabase = Supabase.instance.client;
  bool _isSendingOtp = false;
  bool _isRequestingAccess = false;
  bool _hasRelation = false;
  bool _isCheckingRelation = true;
  String? _ownerCustomId;

  @override
  void initState() {
    super.initState();
    // Debug: print('UnableAccountPage initialized with user profile: ${widget.userProfile}');
    _checkDriverRelation();
  }

  String get userName => widget.userProfile['name'] ?? 'Unknown User';
  String get customUserId => widget.userProfile['custom_user_id'] ?? '';
  String get phoneNumber =>
      widget.userProfile['mobile_number'] ?? 'Not provided';
  String get email => widget.userProfile['email'] ?? 'Not provided';
  String get role => widget.userProfile['role'] ?? '';
  String? get profilePicture => widget.userProfile['profile_picture'];

  // Helper method to check if user is agent or truck owner
  bool _isAgentOrTruckOwner() {
    return role == 'agent' || role == 'truckowner';
  }

  // Helper method to determine if request activation should be used
  bool _shouldUseRequestActivation() {
    // Agents and truck owners always use OTP for their own accounts
    if (_isAgentOrTruckOwner()) {
      return false;
    }
    // Drivers use request system only if they have a managing agent/truck owner
    return _hasRelation;
  }

  String get formattedRole {
    switch (role) {
      case 'driver_individual':
        return 'Individual Driver';
      case 'driver_company':
        return 'Company Driver';
      case 'truckowner':
        return 'Truck Owner';
      case 'agent':
        return 'Agent';
      case 'shipper':
        return 'Shipper';
      case 'fleet_manager':
        return 'Fleet Manager';
      default:
        return role.toUpperCase();
    }
  }

  Future<void> _checkDriverRelation() async {
    try {
      // Debug: print('Checking driver relation for customUserId: $customUserId');

      // First, let's verify the customUserId is not empty
      if (customUserId.isEmpty) {
        // Debug: print('Error: customUserId is empty');
        if (mounted) {
          setState(() {
            _hasRelation = false;
            _isCheckingRelation = false;
          });
        }
        return;
      }

      // Debug: Check what data exists in driver_relation table
      // final allRelations = await supabase
      //     .from('driver_relation')
      //     .select('driver_custom_id, owner_custom_id')
      //     .limit(5);
      // print('Sample driver_relation entries: $allRelations');

      // Check if driver has any relationships (can be multiple)
      final response = await supabase
          .from('driver_relation')
          .select('owner_custom_id')
          .eq('driver_custom_id', customUserId);

      // Debug: print('Driver relation query result: $response');

      if (mounted) {
        setState(() {
          _hasRelation = response.isNotEmpty;
          // If there are multiple relationships, just use the first one for notifications
          _ownerCustomId =
          response.isNotEmpty ? response[0]['owner_custom_id'] : null;
          _isCheckingRelation = false;
        });

        // Debug: print('_hasRelation set to: $_hasRelation');
        // if (_hasRelation) {
        //   print('Owner custom ID: $_ownerCustomId');
        //   print('Total relationships found: ${response.length}');
        // }
      }
    } catch (e) {
      // Debug: print('Error checking driver relation: $e');
      if (mounted) {
        setState(() {
          _hasRelation = false;
          _isCheckingRelation = false;
        });
      }
    }
  }

  Future<void> _requestAccessFromOwner() async {
    if (_isRequestingAccess || _ownerCustomId == null) return;

    setState(() {
      _isRequestingAccess = true;
    });

    try {
      // Get owner details for notification
      final ownerResponse = await supabase
          .from('user_profiles')
          .select('user_id, name, role')
          .eq('custom_user_id', _ownerCustomId!)
          .single();

      // Create notification using the NotificationManager RPC
      await supabase.rpc(
        'create_smart_notification',
        params: {
          'user_id': ownerResponse['user_id'],
          'title': 'Account Activation Request',
          'message':
          'Driver $userName (ID: $customUserId) is requesting account activation. Their account is currently disabled and they need your approval to reactivate it.',
          'type': 'account_activation_request',
          'priority': 'high',
          'data': {
            'driver_custom_id': customUserId,
            'driver_name': userName,
            'driver_email': email,
            'driver_phone': phoneNumber,
            'request_type': 'account_activation',
          },
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Access request sent to your ${ownerResponse['role'] == 'agent' ? 'agent' : 'truck owner'}',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send access request: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRequestingAccess = false;
        });
      }
    }
  }

  Future<void> _sendOtpForSelfActivation() async {
    if (_isSendingOtp) return;

    setState(() {
      _isSendingOtp = true;
    });

    try {
      // Use email for OTP (simplified approach)
      if (email == 'Not provided' || !email.contains('@')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No valid email found in your profile. Please contact support.',
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
        return;
      }

      print('Sending OTP to email from user_profiles: $email');

      // Send OTP using our service
      final result = await OtpActivationService.sendActivationOtp(email: email);

      if (!mounted) return;

      if (result['ok'] == true) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Activation OTP sent to $email'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Navigate to OTP verification page
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => OtpVerificationPage(
              email: email,
              phoneNumber: phoneNumber,
              customUserId: customUserId,
              isEmail: true,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send OTP: ${result['error']}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error sending OTP: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSendingOtp = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    try {
      await OtpActivationService.signOut();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error signing out: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Account Disabled'),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Status Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.block, size: 60, color: Colors.red.shade700),
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                'Account Disabled',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Description
              Text(
                'Your account has been disabled. Please contact your administrator or request activation below.',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // Profile Card
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Profile Picture
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.teal.withOpacity(0.1),
                        backgroundImage:
                        profilePicture != null && profilePicture!.isNotEmpty
                            ? NetworkImage(profilePicture!)
                            : null,
                        child: profilePicture == null || profilePicture!.isEmpty
                            ? const Icon(
                          Icons.person,
                          size: 50,
                          color: AppColors.teal,
                        )
                            : null,
                      ),

                      const SizedBox(height: 16),

                      // User Details
                      _buildDetailRow('Name', userName),
                      _buildDetailRow('User ID', customUserId),
                      _buildDetailRow('Phone', phoneNumber),
                      _buildDetailRow('Email', email),
                      _buildDetailRow('Role', formattedRole),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Conditional Activation Section
              if (_isCheckingRelation)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: const Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Checking account status...'),
                    ],
                  ),
                )
              else if (_shouldUseRequestActivation())
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.supervisor_account,
                        color: Colors.orange.shade600,
                        size: 32,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Request Account Activation',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade800,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your account is managed by an agent/truck owner. Request activation approval from them.',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.security,
                        color: Colors.blue.shade600,
                        size: 32,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Activate Your Account',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isAgentOrTruckOwner()
                            ? 'Verify your email address to reactivate your account.'
                            : 'Verify your email address to activate your account and start using the app.',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Conditional Action Button
              if (!_isCheckingRelation)
                SizedBox(
                  width: double.infinity,
                  child: _shouldUseRequestActivation()
                      ? ElevatedButton.icon(
                    onPressed: _isRequestingAccess
                        ? null
                        : _requestAccessFromOwner,
                    icon: _isRequestingAccess
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                        : const Icon(Icons.send),
                    label: Text(
                      _isRequestingAccess
                          ? 'Sending Request...'
                          : 'Request Access',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  )
                      : ElevatedButton.icon(
                    onPressed:
                    _isSendingOtp ? null : _sendOtpForSelfActivation,
                    icon: _isSendingOtp
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                        : const Icon(Icons.verified_user),
                    label: Text(
                      _isSendingOtp
                          ? 'Sending OTP...'
                          : _isAgentOrTruckOwner()
                          ? 'Send OTP & Reactivate'
                          : 'Send OTP & Activate',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // Sign Out Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Help Text
              Text(
                'Need immediate assistance? Contact support at:\nsupport@logisticapp.com',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade500),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: TextStyle(color: Colors.grey.shade800)),
          ),
        ],
      ),
    );
  }
}

// //lib/shipper/new_load.dart (may rename to shipper_form)
// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:slide_to_act/slide_to_act.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:intl/intl.dart';
// import 'package:uuid/uuid.dart';

// import '../../../../config/config.dart';
// import '../../../../widgets/common/app_bar.dart';

// //TO-DO
// // Add private shipment feature
// // add pickup date

// //Done
// // Custom appbar
// // Animation presets
// // Progress bar
// // Added animation to next/back button
// /// Add a pop of, confirming success
// /// Add animation Everywhere
// /// Better UI for each pages/steps
// final String GOOGLE_MAPS_API_KEY = AppConfig.googleMapsApiKey;

// // Data model for a selected place
// class Place {
//   final String description;
//   final double lat;
//   final double lng;
//   Place({required this.description, required this.lat, required this.lng});
// }

// class ShipperFormPage extends StatefulWidget {
//   const ShipperFormPage({super.key});

//   @override
//   _ShipperFormPageState createState() => _ShipperFormPageState();
// }

// class _ShipperFormPageState extends State<ShipperFormPage>
//     with TickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _itemController = TextEditingController();
//   final _weightController = TextEditingController();
//   final _materialController = TextEditingController();
//   final _notesController = TextEditingController();

//   // Animation controllers
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   // State variables
//   Place? _pickupPlace;
//   Place? _dropPlace;
//   DateTime? _selectedDate;
//   String? _selectedTruckType;
//   String? _pickupTime;
//   String? _selectedShipperId;
//   bool _isFormValid = false;
//   String? _selectedShipperName;
//   bool _isLoadingShipper = true;
//   bool _isSubmitting = false;

//   // Page Controller for multi step form
//   final PageController _pageController = PageController();
//   int _currentStep = 0;

//   final List<Map<String, dynamic>> _truckTypes = [
//     {'name': 'Mini Truck', 'icon': Icons.local_shipping},
//     {'name': 'Pickup Truck', 'icon': Icons.fire_truck},
//     {'name': 'Container Truck', 'icon': Icons.inventory_2},
//     {'name': 'Refrigerated Truck', 'icon': Icons.ac_unit},
//     {'name': 'Flatbed Truck', 'icon': Icons.crop_16_9},
//     {'name': 'Tanker Truck', 'icon': Icons.local_drink},
//     {'name': 'Trailer', 'icon': Icons.emoji_transportation},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _fetchShippers();
//     _loadDraft();
//     _initAnimations();
//   }

//   // Initialize Animations
//   void _initAnimations() {
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
//     );

//     _slideAnimation =
//         Tween<Offset>(begin: const Offset(0.0, 0.3), end: Offset.zero).animate(
//           CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
//         );

//     _fadeController.forward();
//     _slideController.forward();
//   }

//   @override
//   void dispose() {
//     _itemController.dispose();
//     _weightController.dispose();
//     _materialController.dispose();
//     _notesController.dispose();
//     _pageController.dispose();
//     _fadeController.dispose();
//     _slideController.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchShippers() async {
//     try {
//       final userId = Supabase.instance.client.auth.currentUser?.id;
//       final res = await Supabase.instance.client
//           .from('user_profiles')
//           .select('custom_user_id, name')
//           .eq('user_id', userId!)
//           .single();

//       setState(() {
//         _selectedShipperId = res['custom_user_id'];
//         _selectedShipperName = res['name'];
//         _isLoadingShipper = false;
//       });
//     } catch (e) {
//       print('Error fetching shipper info: $e');
//       setState(() {
//         _isLoadingShipper = false;
//       });
//     }
//   }

//   void _saveDraft() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('pickup', _pickupPlace?.description ?? '');
//     await prefs.setString('drop', _dropPlace?.description ?? '');
//     await prefs.setString('item', _itemController.text);
//     await prefs.setString('weight', _weightController.text);
//     await prefs.setString('material', _materialController.text);
//     await prefs.setString('notes', _notesController.text);
//     if (_selectedDate != null) {
//       await prefs.setString('deliveryDate', _selectedDate!.toIso8601String());
//     }
//     if (_selectedTruckType != null) {
//       await prefs.setString('truckType', _selectedTruckType!);
//     }
//     if (_pickupTime != null) {
//       await prefs.setString('pickupTime', _pickupTime!);
//     }
//     // Save coordinates
//     if (_pickupPlace != null) {
//       await prefs.setDouble('pickup_lat', _pickupPlace!.lat);
//       await prefs.setDouble('pickup_lng', _pickupPlace!.lng);
//     }
//     if (_dropPlace != null) {
//       await prefs.setDouble('drop_lat', _dropPlace!.lat);
//       await prefs.setDouble('drop_lng', _dropPlace!.lng);
//     }
//   }

//   void _loadDraft() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       // Load places with coordinates
//       final pickupDesc = prefs.getString('pickup') ?? '';
//       final dropDesc = prefs.getString('drop') ?? '';
//       if (pickupDesc.isNotEmpty) {
//         _pickupPlace = Place(
//           description: pickupDesc,
//           lat: prefs.getDouble('pickup_lat') ?? 0.0,
//           lng: prefs.getDouble('pickup_lng') ?? 0.0,
//         );
//       }
//       if (dropDesc.isNotEmpty) {
//         _dropPlace = Place(
//           description: dropDesc,
//           lat: prefs.getDouble('drop_lat') ?? 0.0,
//           lng: prefs.getDouble('drop_lng') ?? 0.0,
//         );
//       }

//       _itemController.text = prefs.getString('item') ?? '';
//       _weightController.text = prefs.getString('weight') ?? '';
//       _materialController.text = prefs.getString('material') ?? '';
//       _notesController.text = prefs.getString('notes') ?? '';
//       _pickupTime = prefs.getString('pickupTime');
//       final dateString = prefs.getString('deliveryDate');
//       if (dateString != null) {
//         _selectedDate = DateTime.tryParse(dateString);
//       }
//       _selectedTruckType = prefs.getString('truckType');
//     });
//   }

//   void _clearForm() async {
//     _formKey.currentState?.reset();
//     _itemController.clear();
//     _weightController.clear();
//     _materialController.clear();
//     _notesController.clear();
//     setState(() {
//       _pickupPlace = null;
//       _dropPlace = null;
//       _selectedDate = null;
//       _pickupTime = null;
//       _selectedTruckType = null;
//       _isFormValid = false;
//     });
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//   }

//   void _validateForm() {
//     setState(() {
//       _isFormValid =
//           _pickupPlace != null &&
//           _dropPlace != null &&
//           _itemController.text.isNotEmpty &&
//           _weightController.text.isNotEmpty &&
//           _materialController.text.isNotEmpty &&
//           _selectedDate != null &&
//           _pickupTime != null &&
//           _selectedTruckType != null;
//     });
//     _saveDraft();
//   }

//   // Navigate next Steps with animation
//   void _nextStep() {
//     if (_currentStep < 3) {
//       setState(() => _currentStep++);
//       _pageController.nextPage(
//         duration: const Duration(milliseconds: 400),
//         curve: Curves.easeInOutCubic,
//       );

//       // Reset animations for new step
//       _fadeController.reset();
//       _slideController.reset();
//       _fadeController.forward();
//       _slideController.forward();
//     }
//   }

//   // Navigate previous Steps
//   void _previousStep() {
//     if (_currentStep > 0) {
//       setState(() => _currentStep--);
//       _pageController.previousPage(
//         duration: const Duration(milliseconds: 400),
//         curve: Curves.easeInOutCubic,
//       );

//       // Reset animations for previous step
//       _fadeController.reset();
//       _slideController.reset();
//       _fadeController.forward();
//       _slideController.forward();
//     }
//   }

//   Future<String?> _submitToSupabase() async {
//     if (!_isFormValid) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please fill all required fields')),
//       );
//       return null;
//     }

//     String shipmentId;
//     try {
//       final today = DateFormat('yyyyMMdd').format(DateTime.now());
//       final prefix = 'SHP-$today';

//       final response = await Supabase.instance.client
//           .from('shipment')
//           .select('shipment_id')
//           .like('shipment_id', '$prefix%')
//           .order('shipment_id', ascending: false)
//           .limit(1);

//       int newNumber = 1;
//       if (response.isNotEmpty) {
//         final lastId = response.first['shipment_id'] as String;
//         final lastNumPart = lastId.split('-').last;
//         newNumber = (int.tryParse(lastNumPart) ?? 0) + 1;
//       }
//       shipmentId = '$prefix-${newNumber.toString().padLeft(4, '0')}';
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('ID generation failed: $e')));
//       return null;
//     }

//     try {
//       await Supabase.instance.client.from('shipment').insert({
//         'shipment_id': shipmentId,
//         'shipper_id': _selectedShipperId,
//         'pickup': _pickupPlace!.description,
//         'drop': _dropPlace!.description,
//         'pickup_lat': _pickupPlace!.lat,
//         'pickup_lng': _pickupPlace!.lng,
//         'drop_lat': _dropPlace!.lat,
//         'drop_lng': _dropPlace!.lng,
//         'shipping_item': _itemController.text,
//         'weight': _weightController.text,
//         'delivery_date': _selectedDate!.toIso8601String(),
//         'material_inside': _materialController.text,
//         'truck_type': _selectedTruckType,
//         'pickup_time': _pickupTime,
//         'notes': _notesController.text,
//         'booking_status': 'Pending',
//       });
//       return shipmentId;
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error submitting shipment: $e')));
//       return null;
//     }
//   }

//   Future<void> submitShipmentUpdate(String shipmentId) async {
//     try {
//       final supabase = Supabase.instance.client;
//       final authUserId = supabase.auth.currentUser?.id;
//       final userProfile = await supabase
//           .from('user_profiles')
//           .select('custom_user_id')
//           .eq('user_id', authUserId!)
//           .maybeSingle();

//       await supabase.from('shipment_updates').insert({
//         'shipment_id': shipmentId,
//         'notes': 'Initial Booking Created',
//         'updated_by_user_id': userProfile?['custom_user_id'],
//       });
//     } catch (e) {
//       debugPrint("❌ Shipment update error: $e");
//     }
//   }

//   Future<void> _searchAddress(bool isPickup) async {
//     final result = await Navigator.push<Place>(
//       context,
//       MaterialPageRoute(builder: (_) => const AddressSearchPage()),
//     );

//     if (result != null && mounted) {
//       setState(() {
//         if (isPickup) {
//           _pickupPlace = result;
//         } else {
//           _dropPlace = result;
//         }
//         _validateForm();
//       });
//     }
//   }

//   Future<void> _pickOnMap(bool isPickup) async {
//     final result = await Navigator.push<Place>(
//       context,
//       MaterialPageRoute(builder: (_) => const MapPickerPage()),
//     );
//     _handlePlaceSelection(result, isPickup);
//   }

//   void _handlePlaceSelection(Place? result, bool isPickup) {
//     if (result != null && mounted) {
//       setState(() {
//         if (isPickup) {
//           _pickupPlace = result;
//         } else {
//           _dropPlace = result;
//         }
//         _validateForm();
//       });
//     }
//   }

//   Future<void> _pickDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now().add(const Duration(days: 1)),
//       firstDate: DateTime.now(),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//     );
//     if (picked != null) setState(() => _selectedDate = picked);
//   }

//   Future<void> _pickTime() async {
//     final picked = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.now(),
//     );
//     if (picked != null) setState(() => _pickupTime = picked.format(context));
//   }

//   // Submit button function
//   Future<void> _submitShipment() async {
//     final shipmentId = await _submitToSupabase();
//     if (shipmentId != null) {
//       await submitShipmentUpdate(shipmentId);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Submitted Successfully!'),
//           backgroundColor: Colors.green,
//         ),
//       );
//       _clearForm();
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => ShipmentPreviewPage(shipmentId: shipmentId),
//         ),
//       );
//     }
//   }

//   Widget sectionTitle(String text) => Padding(
//     padding: const EdgeInsets.all(8.0),
//     child: Text(
//       text,
//       style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//     ),
//   );

//   Widget requiredTextField(
//     TextEditingController controller,
//     String label, {
//     bool isNumeric = false,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Text(
//             '$label *',
//             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//           ),
//         ),
//         TextFormField(
//           controller: controller,
//           keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
//           decoration: InputDecoration(hintText: 'Enter $label'),
//           validator: (val) =>
//               val == null || val.trim().isEmpty ? 'Enter $label' : null,
//           onChanged: (_) => _validateForm(),
//         ),
//       ],
//     );
//   }

//   Widget addressField({required bool isPickup}) {
//     final place = isPickup ? _pickupPlace : _dropPlace;
//     final label = isPickup ? 'Pickup Location' : 'Drop-off Location';

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Text(
//             '$label *',
//             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//           ),
//         ),
//         InkWell(
//           onTap: () => _searchAddress(isPickup),
//           child: Container(
//             decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
//             child: InputDecorator(
//               decoration: InputDecoration(
//                 suffixIcon: IconButton(
//                   onPressed: () => _pickOnMap(isPickup),
//                   tooltip: 'Select on map',
//                   icon: Icon(Icons.location_on),
//                 ),
//                 suffixIconColor: Colors.orange,
//                 contentPadding: const EdgeInsets.symmetric(
//                   vertical: 15.0,
//                   horizontal: 10.0,
//                 ),
//                 border: InputBorder.none,
//               ),
//               child: Text(
//                 place?.description ?? 'Tap to select address',
//                 style: TextStyle(fontSize: 16),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // Stepsheader > Progressbar
//   // This tells the User on which step he is and what he needs to do
//   // May need another page as widget
//   Widget buildProgressbar() => FadeTransition(
//     opacity: _fadeAnimation,
//     child: SlideTransition(
//       position: _slideAnimation,
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         margin: const EdgeInsets.symmetric(vertical: 10),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(15),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.1),
//               spreadRadius: 2,
//               blurRadius: 10,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Step ${_currentStep + 1} of 4',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 TextButton.icon(
//                   onPressed: _saveDraft,
//                   icon: const Icon(Icons.save, size: 18),
//                   label: const Text('Save Draft'),
//                   style: TextButton.styleFrom(
//                     foregroundColor: Colors.orange,
//                     backgroundColor: Colors.orange.shade50,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: List.generate(4, (index) {
//                 return Expanded(
//                   child: Container(
//                     height: 8,
//                     margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
//                     decoration: BoxDecoration(
//                       color: index <= _currentStep
//                           ? Colors.orange
//                           : Colors.grey.shade300,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                   ),
//                 );
//               }),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _getStepDescription(),
//               style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );

//   String _getStepDescription() {
//     switch (_currentStep) {
//       case 0:
//         return 'Choose your preferred truck type';
//       case 1:
//         return 'Enter shipment details';
//       case 2:
//         return 'Set pickup and delivery locations';
//       case 3:
//         return 'Schedule and preferences';
//       default:
//         return '';
//     }
//   }

//   Widget truckTypeList() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const SizedBox(height: 8),
//         Wrap(
//           spacing: 10,
//           runSpacing: 10,
//           children: _truckTypes.map((type) {
//             final isSelected = _selectedTruckType == type['name'];
//             return GestureDetector(
//               onTap: () {
//                 setState(() {
//                   _selectedTruckType = type['name'];
//                 });
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: isSelected ? Colors.orange.shade200 : Colors.white,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(
//                     color: isSelected ? Colors.orange : Colors.orangeAccent,
//                     width: 2,
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(type['icon'], size: 20, color: Colors.orange),
//                     const SizedBox(width: 8),
//                     Text(type['name']),
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }

//   //Form steps
//   Widget _buildStep1() {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _isLoadingShipper
//               ? const CircularProgressIndicator()
//               : Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 10.0),
//                   child: Text(
//                     _selectedShipperName != null
//                         ? 'Hi, ${_selectedShipperName!} 👋'
//                         : 'Hi there!',
//                     style: const TextStyle(
//                       fontSize: 26,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//           buildProgressbar(),
//           sectionTitle('Select Truck Type'),
//           const SizedBox(height: 10),
//           _buildTrucksGrid(),
//         ],
//       ),
//     );
//   }

//   //BIG-BIG Icons and Name, with animation
//   Widget _buildTrucksGrid() {
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         childAspectRatio: 1.6,
//         crossAxisSpacing: 10,
//         mainAxisSpacing: 10,
//       ),
//       itemCount: _truckTypes.length,
//       itemBuilder: (context, index) {
//         final type = _truckTypes[index];
//         final isSelected = _selectedTruckType == type['name'];

//         return GestureDetector(
//           onTap: () {
//             setState(() {
//               _selectedTruckType = type['name'];
//             });
//             _validateForm();
//           },
//           child: Container(
//             decoration: BoxDecoration(
//               color: isSelected ? Colors.orange.shade100 : Colors.white,
//               borderRadius: BorderRadius.circular(15),
//               border: Border.all(
//                 color: isSelected ? Colors.orange : Colors.grey.shade300,
//                 width: isSelected ? 3 : 1,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.1),
//                   spreadRadius: 1,
//                   blurRadius: 5,
//                   offset: const Offset(0, 3),
//                 ),
//               ],
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   type['icon'],
//                   size: 40,
//                   color: isSelected ? Colors.orange : Colors.grey.shade600,
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   type['name'],
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontWeight: isSelected
//                         ? FontWeight.bold
//                         : FontWeight.normal,
//                     color: isSelected ? Colors.orange.shade800 : Colors.black87,
//                   ),
//                 ),
//                 if (isSelected)
//                   const Padding(
//                     padding: EdgeInsets.only(top: 5),
//                     child: Icon(
//                       Icons.check_circle,
//                       color: Colors.orange,
//                       size: 20,
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildStep2() {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           buildProgressbar(),
//           sectionTitle('Shipment Details'),
//           const SizedBox(height: 10),
//           requiredTextField(_itemController, 'Shipping Item'),
//           const SizedBox(height: 16),
//           requiredTextField(_weightController, 'Weight (Ton)', isNumeric: true),
//           const SizedBox(height: 20),

//           // Weight guidelines
//           FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.amber.shade50,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.amber.shade200),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Icon(Icons.info, color: Colors.amber.shade700, size: 20),
//                       const SizedBox(width: 8),
//                       Text(
//                         'Weight Guidelines',
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: Colors.amber.shade800,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Please ensure accurate weight for proper truck allocation and pricing.',
//                     style: TextStyle(
//                       color: Colors.amber.shade700,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStep3() {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           buildProgressbar(),
//           sectionTitle('Pickup & Delivery'),
//           const SizedBox(height: 10),
//           addressField(isPickup: true),
//           const SizedBox(height: 20),
//           addressField(isPickup: false),
//           const SizedBox(height: 20),

//           // Distance calculator section
//           if (_pickupPlace != null && _dropPlace != null)
//             FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.green.shade50,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.green.shade200),
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         Icon(Icons.route, color: Colors.green.shade700),
//                         const SizedBox(width: 8),
//                         Text(
//                           'Route Selected',
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             color: Colors.green.shade800,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Great! We\'ll calculate the best route for your shipment.',
//                       style: TextStyle(
//                         color: Colors.green.shade700,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStep4() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           buildProgressbar(),
//           sectionTitle('Schedule & Details'),
//           const SizedBox(height: 10),

//           // Date and time selection
//           FadeTransition(
//             opacity: _fadeAnimation,
//             child: SlideTransition(
//               position: _slideAnimation,
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.grey.withOpacity(0.1),
//                       spreadRadius: 1,
//                       blurRadius: 8,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     ListTile(
//                       leading: Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.orange.shade100,
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Icon(
//                           Icons.calendar_today,
//                           color: Colors.orange.shade700,
//                         ),
//                       ),
//                       title: Text(
//                         _selectedDate == null
//                             ? 'Select Delivery Date *'
//                             : 'Delivery: ${DateFormat('MMM dd, yyyy').format(_selectedDate!)}',
//                         style: TextStyle(
//                           color: _selectedDate == null
//                               ? Colors.red
//                               : Colors.black87,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       subtitle: _selectedDate == null
//                           ? const Text('Tap to choose date')
//                           : Text(
//                               '${_selectedDate!.difference(DateTime.now()).inDays + 1} days from now',
//                             ),
//                       onTap: _pickDate,
//                     ),
//                     const Divider(height: 1),
//                     ListTile(
//                       leading: Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.blue.shade100,
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Icon(
//                           Icons.access_time,
//                           color: Colors.blue.shade700,
//                         ),
//                       ),
//                       title: Text(
//                         _pickupTime == null
//                             ? 'Select Pickup Time *'
//                             : 'Pickup: $_pickupTime',
//                         style: TextStyle(
//                           color: _pickupTime == null
//                               ? Colors.red
//                               : Colors.black87,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       subtitle: _pickupTime == null
//                           ? const Text('Tap to choose time')
//                           : const Text('Preferred pickup time'),
//                       onTap: _pickTime,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           const SizedBox(height: 20),
//           sectionTitle('Additional Details'),
//           const SizedBox(height: 10),
//           requiredTextField(_materialController, 'Material Inside'),
//           const SizedBox(height: 16),

//           // Enhanced notes field
//           FadeTransition(
//             opacity: _fadeAnimation,
//             child: SlideTransition(
//               position: _slideAnimation,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Special Instructions (Optional)',
//                     style: TextStyle(
//                       fontWeight: FontWeight.w600,
//                       fontSize: 16,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Container(
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.grey.withOpacity(0.1),
//                           spreadRadius: 1,
//                           blurRadius: 8,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//                     ),
//                     child: TextFormField(
//                       controller: _notesController,
//                       decoration: InputDecoration(
//                         hintText:
//                             'Any special handling instructions, delivery notes, or requirements...',
//                         hintStyle: TextStyle(color: Colors.grey.shade500),
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade300),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade300),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(
//                             color: Colors.orange,
//                             width: 2,
//                           ),
//                         ),
//                         contentPadding: const EdgeInsets.all(16),
//                       ),
//                       maxLines: 4,
//                       keyboardType: TextInputType.multiline,
//                       onChanged: (_) => _saveDraft(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const SizedBox(height: 20),

//           // Summary card
//           if (_isFormValid)
//             FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [Colors.green.shade50, Colors.green.shade100],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.circular(15),
//                   border: Border.all(color: Colors.green.shade300),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Icon(Icons.check_circle, color: Colors.green.shade700),
//                         const SizedBox(width: 8),
//                         Text(
//                           'Ready to Submit',
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             color: Colors.green.shade800,
//                             fontSize: 16,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Your shipment details are complete. Review and submit when ready.',
//                       style: TextStyle(
//                         color: Colors.green.shade700,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: Colors.grey.shade50,
//       appBar: CustomAppBar(
//         pageTitle: 'Create Shipment',
//         showProfile: false,
//         showNotifications: false,
//         showMessages: false,
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Form(
//             key: _formKey,
//             onChanged: _validateForm,
//             child: Column(
//               children: [
//                 Expanded(
//                   child: PageView(
//                     controller: _pageController,
//                     physics: const NeverScrollableScrollPhysics(),
//                     children: [
//                       _buildStep1(),
//                       _buildStep2(),
//                       _buildStep3(),
//                       _buildStep4(),
//                     ],
//                   ),
//                 ),

//                 // Enhanced navigation buttons
//                 Container(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   child: Row(
//                     children: [
//                       if (_currentStep > 0)
//                         Expanded(
//                           flex: 1,
//                           child: ElevatedButton.icon(
//                             onPressed: () {
//                               FocusScope.of(context).unfocus();
//                               _previousStep();
//                             },
//                             icon: const Icon(Icons.arrow_back, size: 18),
//                             label: const Text('Back'),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.grey.shade600,
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(vertical: 16),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                           ),
//                         )
//                       else
//                         const Expanded(flex: 1, child: SizedBox()),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         flex: 2,
//                         child: _currentStep == 3
//                             ? ElevatedButton.icon(
//                                 onPressed: _isFormValid && !_isSubmitting
//                                     ? () {
//                                         FocusScope.of(context).unfocus();
//                                         _submitShipment();
//                                       }
//                                     : null,
//                                 icon: _isSubmitting
//                                     ? const SizedBox(
//                                         width: 18,
//                                         height: 18,
//                                         child: CircularProgressIndicator(
//                                           color: Colors.white,
//                                           strokeWidth: 2,
//                                         ),
//                                       )
//                                     : const Icon(Icons.send, size: 18),
//                                 label: Text(
//                                   _isSubmitting ? 'Submitting...' : 'Submit',
//                                 ),
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor:
//                                       _isFormValid && !_isSubmitting
//                                       ? Colors.green.shade600
//                                       : Colors.grey.shade400,
//                                   foregroundColor: Colors.white,
//                                   padding: const EdgeInsets.symmetric(
//                                     vertical: 18,
//                                   ),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                 ),
//                               )
//                             : ElevatedButton.icon(
//                                 onPressed: () {
//                                   FocusScope.of(context).unfocus();
//                                   _nextStep();
//                                 },
//                                 icon: const Icon(Icons.arrow_forward, size: 18),
//                                 label: const Text('Next'),
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.orange.shade600,
//                                   foregroundColor: Colors.white,
//                                   padding: const EdgeInsets.symmetric(
//                                     vertical: 18,
//                                   ),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                 ),
//                               ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class AddressSearchPage extends StatefulWidget {
//   const AddressSearchPage({super.key});

//   @override
//   State<AddressSearchPage> createState() => _AddressSearchPageState();
// }

// class _AddressSearchPageState extends State<AddressSearchPage> {
//   final _controller = TextEditingController();
//   List<Map<String, dynamic>> _suggestions = [];
//   String _sessionToken = const Uuid().v4();
//   Timer? _debounce;
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _controller.dispose();
//     _debounce?.cancel();
//     super.dispose();
//   }

//   Future<void> _fetchSuggestions(String input) async {
//     if (input.length < 2) {
//       setState(() => _suggestions = []);
//       return;
//     }

//     setState(() => _isLoading = true);

//     final uri =
//         Uri.https('maps.googleapis.com', '/maps/api/place/autocomplete/json', {
//           'input': input,
//           'key': GOOGLE_MAPS_API_KEY,
//           'sessiontoken': _sessionToken,
//           'components': 'country:in',
//         });

//     try {
//       final response = await http.get(uri);
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['status'] == 'OK') {
//           setState(() {
//             _suggestions = (data['predictions'] as List)
//                 .cast<Map<String, dynamic>>();
//             _isLoading = false;
//           });
//         } else {
//           setState(() => _isLoading = false);
//           print("Places API Error: ${data['error_message']}");
//         }
//       }
//     } catch (e) {
//       setState(() => _isLoading = false);
//       print("Error fetching suggestions: $e");
//     }
//   }

//   Future<void> _getPlaceDetails(String placeId, String description) async {
//     final uri =
//         Uri.https('maps.googleapis.com', '/maps/api/place/details/json', {
//           'place_id': placeId,
//           'fields': 'geometry',
//           'key': GOOGLE_MAPS_API_KEY,
//           'sessiontoken': _sessionToken,
//         });

//     try {
//       final response = await http.get(uri);
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['status'] == 'OK') {
//           final location = data['result']['geometry']['location'];
//           final place = Place(
//             description: description,
//             lat: location['lat'],
//             lng: location['lng'],
//           );
//           if (mounted) Navigator.pop(context, place);
//         }
//       }
//     } catch (e) {
//       print("Error getting place details: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey.shade50,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black87),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Container(
//           decoration: BoxDecoration(
//             color: Colors.grey.shade100,
//             borderRadius: BorderRadius.circular(25),
//           ),
//           child: TextField(
//             controller: _controller,
//             autofocus: true,
//             decoration: InputDecoration(
//               hintText: 'Search for an address...',
//               hintStyle: TextStyle(color: Colors.grey.shade500),
//               prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
//               border: InputBorder.none,
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 20,
//                 vertical: 15,
//               ),
//             ),
//             onChanged: (value) {
//               _debounce?.cancel();
//               _debounce = Timer(const Duration(milliseconds: 300), () {
//                 _fetchSuggestions(value);
//               });
//             },
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           if (_isLoading)
//             Container(
//               padding: const EdgeInsets.all(16),
//               child: const LinearProgressIndicator(
//                 backgroundColor: Colors.transparent,
//                 valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
//               ),
//             ),
//           Expanded(
//             child: ListView.separated(
//               itemCount: _suggestions.length,
//               separatorBuilder: (context, index) => const Divider(height: 1),
//               itemBuilder: (context, index) {
//                 final suggestion = _suggestions[index];
//                 return Container(
//                   color: Colors.white,
//                   child: ListTile(
//                     leading: Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: Colors.orange.shade100,
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Icon(
//                         Icons.location_on,
//                         color: Colors.orange.shade700,
//                       ),
//                     ),
//                     title: Text(
//                       suggestion['structured_formatting']['main_text'] ?? '',
//                       style: const TextStyle(fontWeight: FontWeight.w600),
//                     ),
//                     subtitle: Text(
//                       suggestion['structured_formatting']['secondary_text'] ??
//                           '',
//                       style: TextStyle(color: Colors.grey.shade600),
//                     ),
//                     onTap: () => _getPlaceDetails(
//                       suggestion['place_id'],
//                       suggestion['description'],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Enhanced Map Picker Page
// class MapPickerPage extends StatefulWidget {
//   const MapPickerPage({super.key});

//   @override
//   State<MapPickerPage> createState() => _MapPickerPageState();
// }

// class _MapPickerPageState extends State<MapPickerPage> {
//   static const _initialCameraPosition = CameraPosition(
//     target: LatLng(20.5937, 78.9629),
//     zoom: 5,
//   );

//   LatLng _selectedPosition = _initialCameraPosition.target;
//   bool _isGeocoding = false;
//   GoogleMapController? _mapController;

//   Future<void> _confirmSelection() async {
//     setState(() => _isGeocoding = true);
//     try {
//       final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
//         'latlng':
//             '${_selectedPosition.latitude},${_selectedPosition.longitude}',
//         'key': GOOGLE_MAPS_API_KEY,
//       });
//       final response = await http.get(uri);
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['status'] == 'OK' && data['results'].isNotEmpty) {
//           final description = data['results'][0]['formatted_address'];
//           final place = Place(
//             description: description,
//             lat: _selectedPosition.latitude,
//             lng: _selectedPosition.longitude,
//           );
//           if (mounted) Navigator.pop(context, place);
//         }
//       }
//     } catch (e) {
//       print("Error reverse geocoding: $e");
//     } finally {
//       if (mounted) setState(() => _isGeocoding = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Select Location on Map'),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         foregroundColor: Colors.black87,
//       ),
//       body: Stack(
//         children: [
//           GoogleMap(
//             initialCameraPosition: _initialCameraPosition,
//             onMapCreated: (GoogleMapController controller) {
//               _mapController = controller;
//             },
//             onCameraMove: (position) {
//               _selectedPosition = position.target;
//             },
//             myLocationEnabled: true,
//             myLocationButtonEnabled: true,
//           ),
//           Center(
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(50),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.2),
//                     spreadRadius: 2,
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ],
//               ),
//               child: const Icon(
//                 Icons.location_pin,
//                 size: 50,
//                 color: Colors.red,
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: 30,
//             left: 20,
//             right: 20,
//             child: Container(
//               decoration: BoxDecoration(
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     spreadRadius: 2,
//                     blurRadius: 10,
//                     offset: const Offset(0, 3),
//                   ),
//                 ],
//               ),
//               child: ElevatedButton.icon(
//                 icon: _isGeocoding
//                     ? const SizedBox(
//                         width: 24,
//                         height: 24,
//                         child: CircularProgressIndicator(
//                           color: Colors.white,
//                           strokeWidth: 2,
//                         ),
//                       )
//                     : const Icon(Icons.check),
//                 label: Text(
//                   _isGeocoding ? 'Getting Address...' : 'Confirm Location',
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange.shade600,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 onPressed: _isGeocoding ? null : _confirmSelection,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Enhanced Shipment Preview Page
// class ShipmentPreviewPage extends StatefulWidget {
//   final String shipmentId;

//   const ShipmentPreviewPage({super.key, required this.shipmentId});

//   @override
//   State<ShipmentPreviewPage> createState() => _ShipmentPreviewPageState();
// }

// class _ShipmentPreviewPageState extends State<ShipmentPreviewPage>
//     with TickerProviderStateMixin {
//   Map<String, dynamic>? shipmentData;
//   bool _loading = true;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _initAnimations();
//     _fetchShipmentDetails();
//   }

//   void _initAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );

//     _slideAnimation =
//         Tween<Offset>(begin: const Offset(0.0, 0.3), end: Offset.zero).animate(
//           CurvedAnimation(
//             parent: _animationController,
//             curve: Curves.easeOutCubic,
//           ),
//         );

//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchShipmentDetails() async {
//     try {
//       final res = await Supabase.instance.client
//           .from('shipment')
//           .select()
//           .eq('shipment_id', widget.shipmentId)
//           .single();

//       setState(() {
//         shipmentData = res;
//         _loading = false;
//       });
//     } catch (e) {
//       debugPrint('❌ Error fetching shipment: $e');
//       setState(() {
//         _loading = false;
//       });
//     }
//   }

//   Future<void> _updateShipmentStatus() async {
//     try {
//       await Supabase.instance.client
//           .from('shipment')
//           .update({'booking_status': 'Confirmed'})
//           .eq('shipment_id', widget.shipmentId);

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Row(
//             children: [
//               Icon(Icons.check_circle, color: Colors.white),
//               SizedBox(width: 8),
//               Text("🚚 Shipment confirmed successfully!"),
//             ],
//           ),
//           backgroundColor: Colors.green.shade600,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } catch (e) {
//       print("❌ Error updating status: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Row(
//             children: [
//               Icon(Icons.error, color: Colors.white),
//               SizedBox(width: 8),
//               Text("Failed to update status."),
//             ],
//           ),
//           backgroundColor: Colors.red.shade600,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     }
//   }

//   Widget _buildInfoCard(String title, List<Widget> children) {
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: SlideTransition(
//         position: _slideAnimation,
//         child: Container(
//           margin: const EdgeInsets.only(bottom: 16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.withOpacity(0.1),
//                 spreadRadius: 2,
//                 blurRadius: 10,
//                 offset: const Offset(0, 3),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.orange.shade50,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(16),
//                     topRight: Radius.circular(16),
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: Colors.orange.shade100,
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Icon(
//                         _getIconForTitle(title),
//                         color: Colors.orange.shade700,
//                         size: 20,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Text(
//                       title,
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.orange.shade800,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(children: children),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   IconData _getIconForTitle(String title) {
//     switch (title) {
//       case 'Shipment Overview':
//         return Icons.local_shipping;
//       case 'Item Details':
//         return Icons.inventory;
//       case 'Schedule':
//         return Icons.schedule;
//       case 'Status':
//         return Icons.info;
//       default:
//         return Icons.info;
//     }
//   }

//   Widget _buildInfoRow(
//     IconData icon,
//     String label,
//     String value, {
//     bool highlight = false,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(4),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade100,
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Icon(icon, color: Colors.grey.shade700, size: 16),
//           ),
//           const SizedBox(width: 12),
//           SizedBox(
//             width: 100,
//             child: Text(
//               "$label:",
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black54,
//               ),
//             ),
//           ),
//           Expanded(
//             child: SelectableText(
//               value,
//               style: TextStyle(
//                 color: highlight ? Colors.blue.shade800 : Colors.black87,
//                 fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
//                 fontSize: 15,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget buildShipmentInfo() {
//     if (shipmentData == null) {
//       return const Center(
//         child: Text(
//           "No data available",
//           style: TextStyle(fontSize: 16, color: Colors.grey),
//         ),
//       );
//     }

//     final status = shipmentData!['booking_status'];
//     final statusColor = status == 'Confirmed' ? Colors.green : Colors.orange;

//     return Column(
//       children: [
//         // Success header
//         FadeTransition(
//           opacity: _fadeAnimation,
//           child: Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(24),
//             margin: const EdgeInsets.only(bottom: 20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Colors.green.shade400, Colors.green.shade600],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: Column(
//               children: [
//                 const Icon(Icons.check_circle, color: Colors.white, size: 50),
//                 const SizedBox(height: 12),
//                 const Text(
//                   '✅ Shipment Created Successfully!',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     'ID: ${shipmentData!['shipment_id']}',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),

//         // Shipment details cards
//         _buildInfoCard('Shipment Overview', [
//           _buildInfoRow(
//             Icons.tag,
//             "Shipment ID",
//             shipmentData!['shipment_id'],
//             highlight: true,
//           ),
//           _buildInfoRow(
//             Icons.person,
//             "Shipper ID",
//             shipmentData!['shipper_id'],
//           ),
//           _buildInfoRow(Icons.my_location, "Pickup", shipmentData!['pickup']),
//           _buildInfoRow(
//             Icons.location_on,
//             "Destination",
//             shipmentData!['drop'],
//           ),
//         ]),

//         _buildInfoCard('Item Details', [
//           _buildInfoRow(Icons.category, "Item", shipmentData!['shipping_item']),
//           _buildInfoRow(
//             Icons.monitor_weight,
//             "Weight",
//             "${shipmentData!['weight']} Ton",
//           ),
//           _buildInfoRow(
//             Icons.precision_manufacturing,
//             "Material",
//             shipmentData!['material_inside'],
//           ),
//           _buildInfoRow(
//             Icons.local_shipping,
//             "Truck Type",
//             shipmentData!['truck_type'],
//           ),
//         ]),

//         _buildInfoCard('Schedule', [
//           _buildInfoRow(
//             Icons.access_time,
//             "Pickup Time",
//             shipmentData!['pickup_time'],
//           ),
//           _buildInfoRow(
//             Icons.calendar_today,
//             "Delivery Date",
//             DateFormat(
//               'MMM dd, yyyy',
//             ).format(DateTime.parse(shipmentData!['delivery_date'])),
//           ),
//           if ((shipmentData!['notes'] ?? '').toString().trim().isNotEmpty)
//             _buildInfoRow(Icons.note_alt, "Notes", shipmentData!['notes']),
//         ]),

//         _buildInfoCard('Status', [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(4),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: Icon(
//                   Icons.info_outline,
//                   color: Colors.grey.shade700,
//                   size: 16,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               const SizedBox(
//                 width: 100,
//                 child: Text(
//                   "Status:",
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black54,
//                   ),
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 6,
//                 ),
//                 decoration: BoxDecoration(
//                   color: statusColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: statusColor.withOpacity(0.3)),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       status == 'Confirmed'
//                           ? Icons.check_circle
//                           : Icons.pending,
//                       size: 16,
//                       color: statusColor,
//                     ),
//                     const SizedBox(width: 6),
//                     Text(
//                       status,
//                       style: TextStyle(
//                         color: statusColor,
//                         fontWeight: FontWeight.bold,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ]),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey.shade50,
//       appBar: AppBar(
//         title: const Text("Shipment Preview"),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         foregroundColor: Colors.black87,
//       ),
//       body: _loading
//           ? const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(color: Colors.orange),
//                   SizedBox(height: 16),
//                   Text(
//                     "Loading shipment details...",
//                     style: TextStyle(color: Colors.grey),
//                   ),
//                 ],
//               ),
//             )
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   buildShipmentInfo(),
//                   const SizedBox(height: 30),

//                   // Payment section
//                   FadeTransition(
//                     opacity: _fadeAnimation,
//                     child: Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.grey.withOpacity(0.1),
//                             spreadRadius: 2,
//                             blurRadius: 10,
//                             offset: const Offset(0, 3),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: Colors.blue.shade100,
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                                 child: Icon(
//                                   Icons.payment,
//                                   color: Colors.blue.shade700,
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Text(
//                                 "Payment Confirmation",
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.blue.shade800,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                           const Text(
//                             "Slide to confirm your shipment and proceed with payment",
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.black54,
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           Container(
//                             height: 60,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(30),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.grey.withOpacity(0.2),
//                                   spreadRadius: 2,
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 3),
//                                 ),
//                               ],
//                             ),
//                             child: SlideAction(
//                               elevation: 0,
//                               innerColor: Colors.white,
//                               outerColor: Colors.green.shade600,
//                               borderRadius: 30,
//                               sliderButtonIcon: Icon(
//                                 Icons.arrow_forward,
//                                 color: Colors.green.shade600,
//                                 size: 20,
//                               ),
//                               text: "Slide to Confirm & Pay",
//                               textStyle: const TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 16,
//                               ),
//                               onSubmit: () async {
//                                 await _updateShipmentStatus();
//                                 return null;
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 30),

//                   // Action buttons
//                   FadeTransition(
//                     opacity: _fadeAnimation,
//                     child: Column(
//                       children: [
//                         SizedBox(
//                           width: double.infinity,
//                           child: OutlinedButton.icon(
//                             onPressed: () {
//                               Navigator.of(
//                                 context,
//                               ).popUntil((route) => route.isFirst);
//                             },
//                             icon: const Icon(Icons.home),
//                             label: const Text("Back to Home"),
//                             style: OutlinedButton.styleFrom(
//                               foregroundColor: Colors.orange.shade600,
//                               side: BorderSide(color: Colors.orange.shade600),
//                               padding: const EdgeInsets.symmetric(vertical: 16),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:healthcare_app/features/verifyphonescreen/presentation/screens/phone_no_form.dart';
// import '../../../core/constants/colors.dart';
// import '../../../verifyphonescreen/presentation/widgets/phone_form.dart';
//
// class WelcomeWidgets extends StatefulWidget {
//   const WelcomeWidgets({super.key});
//
//   @override
//   State<WelcomeWidgets> createState() => _WelcomeWidgetsState();
// }
//
// class _WelcomeWidgetsState extends State<WelcomeWidgets> {
//   // Move colors instance to class level and make it static
//   static final AppColors colors = AppColors();
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         // Logo in center
//         Center(
//           child: Image.asset(
//             'assets/images/logo.png',
//             width: 150,
//             height: 150,
//           ),
//         ),
//         const SizedBox(height: 50),
//
//         // Fixed Swipe-like button with better text rendering
//         GestureDetector(
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => const PhoneForm()),
//             );
//           },
//           child: Container(
//             width: MediaQuery.of(context).size.width * 0.8, // Fixed width
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//             decoration: BoxDecoration(
//               color: colors.button_background_color,
//               borderRadius: BorderRadius.circular(27),
//               boxShadow: [
//                 BoxShadow(
//                   color: colors.button_background_color.withOpacity(0.4),
//                   blurRadius: 10,
//                   offset: const Offset(0, 5),
//                 )
//               ],
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Use Flexible instead of FittedBox to prevent text scaling issues
//                 Flexible(
//                   child: Text(
//                     'Swipe to Register',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 18,
//                       fontWeight: FontWeight.w600,
//                       // Add these properties to ensure consistent rendering
//                       letterSpacing: 0.5,
//                       height: 1.2,
//                     ),
//                     textAlign: TextAlign.center,
//                     // Prevent text from being scaled or cut off
//                     overflow: TextOverflow.visible,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 const Icon(
//                   Icons.arrow_forward,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
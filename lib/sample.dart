// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/connectivity_provider.dart';
//
// class MainScreen extends StatefulWidget {
//   const MainScreen({super.key});
//
//   @override
//   State<MainScreen> createState() => _MainScreenState();
// }
//
// class _MainScreenState extends State<MainScreen> {
//   bool _dialogShown = false;
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final provider = Provider.of<ConnectivityProvider>(context);
//     _handleConnectivity(provider.isOnline);
//   }
//
//   @override
//   void didUpdateWidget(covariant MainScreen oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     final provider = Provider.of<ConnectivityProvider>(context, listen: false);
//     _handleConnectivity(provider.isOnline);
//   }
//
//   void _handleConnectivity(bool isOnline) {
//     if (!isOnline && !_dialogShown) {
//       _dialogShown = true;
//       _showNoInternetDialog();
//     } else if (isOnline && _dialogShown) {
//       Navigator.of(context, rootNavigator: true).pop(); // close dialog
//       _dialogShown = false;
//     }
//   }
//
//   void _showNoInternetDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) {
//         return AlertDialog(
//           backgroundColor: Colors.white,
//           title: const Text('No Internet Connection', style: TextStyle(color: Colors.red)),
//           content: const Text(
//             'Please check your connection and try again.',
//             style: TextStyle(fontSize: 16),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () async {
//                 await Provider.of<ConnectivityProvider>(context, listen: false).retryCheck();
//               },
//               child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Internet Check with Dialog")),
//       body: const Center(child: Text("Main App Content")),
//     );
//   }
// }
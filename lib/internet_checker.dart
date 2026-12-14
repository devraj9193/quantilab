// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/connectivity_provider.dart';
//
// class GlobalConnectivityListener extends StatefulWidget {
//   final Widget child;
//   const GlobalConnectivityListener({super.key, required this.child});
//
//   @override
//   State<GlobalConnectivityListener> createState() => _GlobalConnectivityListenerState();
// }
//
// class _GlobalConnectivityListenerState extends State<GlobalConnectivityListener> {
//   bool _snackbarVisible = false;
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final provider = Provider.of<ConnectivityProvider>(context);
//     provider.addListener(() => _handleConnectivityChange(provider));
//   }
//
//   void _handleConnectivityChange(ConnectivityProvider provider) {
//     if (!provider.isOnline && !_snackbarVisible) {
//       _showNoInternetSnackbar(provider);
//     }
//   }
//
//   void _showNoInternetSnackbar(ConnectivityProvider provider) {
//     _snackbarVisible = true;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: const Text("No Internet Connection"),
//         duration: const Duration(days: 1),
//         action: SnackBarAction(
//           label: "Retry",
//           onPressed: () async {
//             await provider.checkConnectionNow();
//
//             if (!provider.isOnline) {
//               _showNoInternetSnackbar(provider); // Still offline
//             } else {
//               ScaffoldMessenger.of(context).hideCurrentSnackBar();
//               _snackbarVisible = false;
//             }
//           },
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return widget.child;
//   }
//
//   @override
//   void dispose() {
//     final provider = Provider.of<ConnectivityProvider>(context, listen: false);
//     provider.removeListener(() => _handleConnectivityChange(provider));
//     super.dispose();
//   }
// }

import 'package:flutter/material.dart';
import 'package:project_capstone_1/providers/consumed_products_provider.dart';
import 'package:project_capstone_1/providers/product_provider.dart';
import 'package:project_capstone_1/providers/user_auth_provider.dart';
import 'package:project_capstone_1/providers/user_provider.dart';
import 'package:project_capstone_1/screens/home_guest_screen.dart';
import 'package:project_capstone_1/screens/home_user_screen.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase dan Supabase sudah dihapus.
  // Semua backend sekarang via REST API (ApiService).

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserAuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => ConsumedProductProvider()),

        ChangeNotifierProxyProvider<UserAuthProvider, UserProvider>(
          create: (context) => UserProvider(context.read<UserAuthProvider>()),
          update: (context, authProvider, previousUserProvider) =>
              previousUserProvider ?? UserProvider(authProvider),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<UserAuthProvider>(context);

    Widget initialScreen;

    if (authProvider.isCheckingAuth) {
      // Saat app memeriksa token tersimpan
      initialScreen = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (authProvider.isLoggedIn) {
      // Jika sudah login (token valid)
      initialScreen = const HomeUserScreen();
    } else {
      // Jika belum login
      initialScreen = const HomeGuestScreen();
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SadarGizi',
      home: initialScreen,
    );
  }
}
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'utils/theme.dart';
import 'utils/constants.dart';
import 'models/auth_provider.dart';
import 'models/transaction_provider.dart';
import 'models/transaction_model_firebase.dart';
import 'models/product_provider.dart';
import 'models/product_model.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/transactions/add_transaction_screen.dart';
import 'screens/transactions/edit_transaction_screen.dart';
import 'screens/products/add_product_screen.dart';
import 'screens/products/edit_product_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initializeDateFormatting('id_ID', null);
  
  runApp(
    DevicePreview(
      enabled: false,  // Disable untuk hemat memory
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()..fetchTransactions()),
        ChangeNotifierProvider(create: (_) => ProductProvider()..fetchProducts()),
      ],
      child: MaterialApp(
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routes: {
          loginRoute: (context) => const LoginScreen(),
          registerRoute: (context) => const RegisterScreen(),
          homeRoute: (context) => const HomeScreen(),
          addTransactionRoute: (context) => const AddTransactionScreen(),
          editTransactionRoute: (context) {
            final transaction = ModalRoute.of(context)?.settings.arguments as TransactionModel?;
            if (transaction != null) {
              return EditTransactionScreen(transaction: transaction);
            }
            return const AddTransactionScreen();
          },
          addProductRoute: (context) => const AddProductScreen(),
          '/edit-product': (context) {
            final product = ModalRoute.of(context)?.settings.arguments as Product?;
            if (product != null) {
              return const EditProductScreen();
            }
            return const AddProductScreen();
          },
        },
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isLoggedIn) {
              return const HomeScreen();
            } else {
              return const LoginScreen();
            }
          },
        ),
      ),
    );
  }
}

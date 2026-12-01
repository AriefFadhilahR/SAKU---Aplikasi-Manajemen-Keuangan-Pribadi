import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../screens/main_shell.dart';
import '../screens/transactions/add_transaction_screen.dart';
import '../screens/transactions/transaction_detail_screen.dart';

class AddTransactionArgs {
  const AddTransactionArgs({this.editing, this.initialType});

  final TransactionModel? editing;
  final TransactionType? initialType;
}

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String add = '/add';
  static const String detail = '/detail';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case add:
        final args = settings.arguments as AddTransactionArgs?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AddTransactionScreen(
            editing: args?.editing,
            initialType: args?.initialType,
          ),
        );
      case detail:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              TransactionDetailScreen(transactionId: settings.arguments as String),
        );
      case home:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
    }
  }

  static void openAdd(
    BuildContext context, {
    TransactionType? type,
    TransactionModel? edit,
  }) {
    Navigator.of(context).pushNamed(
      add,
      arguments: AddTransactionArgs(editing: edit, initialType: type),
    );
  }

  static void openDetail(BuildContext context, String id) {
    Navigator.of(context).pushNamed(detail, arguments: id);
  }
}

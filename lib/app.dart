import 'package:card_management_screen/core/di/service_locator.dart';
import 'package:card_management_screen/features/bills/domain/repositories/cards_repository.dart';
import 'package:card_management_screen/features/bills/presentation/bloc/bills_bloc.dart';
import 'package:card_management_screen/features/bills/presentation/pages/bills_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BillsApp extends StatelessWidget {
  final CardsRepository? repository;

  const BillsApp({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? sl<CardsRepository>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
      ),
      home: BlocProvider(
        create: (_) => BillsBloc(repo)..add(const BillsLoadRequested()),
        child: const BillsPage(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:pp_11_01/src/database/app_database.dart';
import 'package:pp_11_01/src/pages/login_page.dart';

class SchoolApp extends StatelessWidget {
  const SchoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Учет школьников',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const BootstrapPage(),
    );
  }
}

class BootstrapPage extends StatelessWidget {
  const BootstrapPage({super.key});

  @override
  Widget build(BuildContext context) => const _BootstrapView();
}

class _BootstrapView extends StatefulWidget {
  const _BootstrapView();

  @override
  State<_BootstrapView> createState() => _BootstrapViewState();
}

class _BootstrapViewState extends State<_BootstrapView> {
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = AppDatabase.instance.init();
  }

  void _retryInit() {
    setState(() {
      _initFuture = AppDatabase.instance.init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Ошибка инициализации базы данных',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _retryInit, child: const Text('Повторить')),
                  ],
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return const LoginPage();
      },
    );
  }
}

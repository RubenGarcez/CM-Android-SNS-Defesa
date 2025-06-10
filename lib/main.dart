import 'package:flutter/material.dart';
import 'package:prjectcm/RealLocationModule.dart';
import 'package:prjectcm/connectivity_module.dart';
import 'package:prjectcm/location_module.dart';
import 'package:provider/provider.dart';
import 'RealConnectivityModule.dart';
import 'data/http_sns_datasource.dart';
import 'data/sqflite_sns_datasource.dart';
import 'main_screen.dart';
import 'dart:io' as io;

class _HttpOverrides extends io.HttpOverrides {
  @override
  io.HttpClient createHttpClient(io.SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (io.X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  io.HttpOverrides.global = _HttpOverrides();

  final sqflite = SqfliteSnsDataSource();
  final httpDataSource = HttpSnsDataSource();
  final connectivity = RealConnectivityModule();
  final location = RealLocationModule();

  runApp(
    MultiProvider(
      providers: [
        Provider<HttpSnsDataSource>.value(value: httpDataSource),
        Provider<SqfliteSnsDataSource>.value(value: sqflite),
        Provider<ConnectivityModule>.value(value: connectivity),
        Provider<LocationModule>.value(value: location),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final db = context.read<SqfliteSnsDataSource>();
    var colorScheme = ColorScheme.fromSeed(seedColor: Colors.orange);
    return FutureBuilder(
        future: db.init(),
        builder: (_, snapshot) {
          if(snapshot.connectionState == ConnectionState.done){
            return MaterialApp(
              title: 'SNS HOSPITAL',
              theme: ThemeData(
                  colorScheme: colorScheme,
                  useMaterial3: true,
                  appBarTheme: ThemeData.from(colorScheme: colorScheme)
                      .appBarTheme
                      .copyWith(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.surface)),
              home: const MainPage(),
            );
          }else{
            return const MaterialApp(
              home: Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            );
          }
      }
    );

  }
} // monkey
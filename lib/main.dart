import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'cubit/converter_cubit.dart';
import 'interceptors/api_interceptor.dart';
import 'pages/converter_page.dart';
import 'services/converter_service.dart';

final getIt = GetIt.instance;

void main() {
  setupServices();
  runApp(const MainApp());
}

void setupServices() {
  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.api-ninjas.com/v1/',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    dio.interceptors.add(ApiInterceptor());
    dio.interceptors.add(
      PrettyDioLogger(requestHeader: false, enabled: kDebugMode),
    );

    return dio;
  });

  getIt.registerLazySingleton<ConverterService>(
    () => ConverterService(getIt<Dio>()),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Конвертер величин',
      theme: ThemeData(
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: const Color(0xFF718BA3),
              brightness: Brightness.dark,
            ).copyWith(
              primary: const Color(0xFFAAC0D5),
              surface: const Color(0xFF202830),
              onSurface: const Color(0xFFF3F5F7),
              error: const Color(0xFFFFB4AB),
            ),
        scaffoldBackgroundColor: const Color(0xFF10151A),
        appBarTheme: const AppBarThemeData(
          backgroundColor: Color(0xFF11171D),
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        inputDecorationTheme: const InputDecorationThemeData(
          filled: true,
          fillColor: Color(0xFF202830),
          labelStyle: TextStyle(color: Color(0xFFD4DDE6)),
          floatingLabelStyle: TextStyle(color: Color(0xFFD4DDE6)),
          hintStyle: TextStyle(color: Color(0xFF9AA8B6)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            borderSide: BorderSide(color: Color(0xFF526171)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            borderSide: BorderSide(color: Color(0xFFAAC0D5), width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            borderSide: BorderSide(color: Color(0xFF3B4652)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF354D64),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF273340),
            disabledForegroundColor: const Color(0xFFB2BECA),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF202830),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            side: BorderSide(color: Color(0xFF526171)),
          ),
        ),
      ),
      home: BlocProvider(
        create: (_) => ConverterCubit(getIt<ConverterService>()),
        child: const ConverterPage(),
      ),
    );
  }
}

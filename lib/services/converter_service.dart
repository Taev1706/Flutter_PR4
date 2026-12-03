import 'package:dio/dio.dart';

class ConverterService {
  final Dio dio;

  ConverterService(this.dio);

  Future<double> convert(double amount, String from, String to) async {
    final response = await dio.get<Map<String, dynamic>>(
      'unitconversion',
      queryParameters: {'amount': amount, 'unit': from},
    );

    final conversions = response.data?['conversions'];
    final result = conversions is Map ? conversions[to] : null;

    if (result is! num || !result.isFinite) {
      throw const FormatException('Некорректный ответ сервера');
    }

    return result.toDouble();
  }
}

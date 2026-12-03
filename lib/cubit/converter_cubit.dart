import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/converter_service.dart';
import 'converter_state.dart';

class ConverterCubit extends Cubit<ConverterState> {
  final ConverterService service;

  ConverterCubit(this.service) : super(ConverterInitial());

  void reset() {
    emit(ConverterInitial());
  }

  Future<void> convert(String text, String from, String to) async {
    if (state is ConverterLoading) return;

    final amount = double.tryParse(text.trim().replaceAll(',', '.'));

    if (amount == null || !amount.isFinite) {
      emit(ConverterError('Введите корректное число'));
      return;
    }

    if (amount < 0 && !['celsius', 'fahrenheit', 'kelvin'].contains(from)) {
      emit(ConverterError('Длина и масса не могут быть отрицательными'));
      return;
    }

    emit(ConverterLoading());

    try {
      final result = await service.convert(amount, from, to);
      if (!isClosed) emit(ConverterSuccess(result));
    } on DioException catch (e) {
      String message = 'Не удалось выполнить запрос. Попробуйте ещё раз';

      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        message = 'Проверьте API-ключ и доступ к API';
      } else if (e.response?.statusCode == 429) {
        message = 'Превышен лимит запросов. Попробуйте позже';
      } else if (e.type == DioExceptionType.connectionError) {
        message = 'Проверьте подключение к интернету';
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        message = 'Сервер долго не отвечает. Попробуйте ещё раз';
      }

      if (!isClosed) emit(ConverterError(message));
    } catch (_) {
      if (!isClosed) {
        emit(ConverterError('Не удалось обработать ответ сервера'));
      }
    }
  }
}

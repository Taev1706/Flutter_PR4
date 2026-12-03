abstract class ConverterState {}

class ConverterInitial extends ConverterState {}

class ConverterLoading extends ConverterState {}

class ConverterSuccess extends ConverterState {
  final double result;

  ConverterSuccess(this.result);
}

class ConverterError extends ConverterState {
  final String message;

  ConverterError(this.message);
}

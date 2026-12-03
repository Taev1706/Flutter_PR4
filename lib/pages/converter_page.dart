import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/converter_cubit.dart';
import '../cubit/converter_state.dart';

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _controller = TextEditingController();

  final _units = {
    'Длина': {
      'meter': 'Метры',
      'kilometer': 'Километры',
      'centimeter': 'Сантиметры',
      'millimeter': 'Миллиметры',
      'mile': 'Мили',
      'inch': 'Дюймы',
      'foot': 'Футы',
      'yard': 'Ярды',
    },
    'Масса': {
      'kilogram': 'Килограммы',
      'gram': 'Граммы',
      'pound': 'Фунты',
      'milligram': 'Миллиграммы',
      'metric_ton': 'Тонны',
      'ounce': 'Унции',
    },
    'Температура': {
      'celsius': 'Градусы Цельсия',
      'fahrenheit': 'Градусы Фаренгейта',
      'kelvin': 'Кельвины',
    },
  };

  String _category = 'Длина';
  String _from = 'meter';
  String _to = 'kilometer';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dropdown({
    required String title,
    required String value,
    required Map<String, String> values,
    required ValueChanged<String?>? onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: title,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: const Color(0xFF202830),
          borderRadius: BorderRadius.circular(18),
          style: const TextStyle(color: Color(0xFFF3F5F7), fontSize: 16),
          iconEnabledColor: const Color(0xFFB9C9D8),
          isExpanded: true,
          isDense: true,
          items: values.entries.map((entry) {
            return DropdownMenuItem(value: entry.key, child: Text(entry.value));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер величин'), centerTitle: true),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Fon.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<ConverterCubit, ConverterState>(
            builder: (context, state) {
              final cubit = context.read<ConverterCubit>();
              final loading = state is ConverterLoading;
              final units = _units[_category]!;

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _dropdown(
                    title: 'Категория',
                    value: _category,
                    values: const {
                      'Длина': 'Длина',
                      'Масса': 'Масса',
                      'Температура': 'Температура',
                    },
                    onChanged: loading
                        ? null
                        : (value) {
                            if (value == null) return;
                            setState(() {
                              _category = value;
                              final keys = _units[value]!.keys.toList();
                              _from = keys[0];
                              _to = keys[1];
                            });
                            cubit.reset();
                          },
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _controller,
                    enabled: !loading,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Значение',
                      hintText: 'Например, 12,5',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(18)),
                      ),
                    ),
                    onChanged: (_) => cubit.reset(),
                  ),
                  const SizedBox(height: 20),
                  _dropdown(
                    title: 'Из',
                    value: _from,
                    values: units,
                    onChanged: loading
                        ? null
                        : (value) {
                            if (value == null) return;
                            setState(() => _from = value);
                            cubit.reset();
                          },
                  ),
                  const SizedBox(height: 20),
                  _dropdown(
                    title: 'В',
                    value: _to,
                    values: units,
                    onChanged: loading
                        ? null
                        : (value) {
                            if (value == null) return;
                            setState(() => _to = value);
                            cubit.reset();
                          },
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: loading
                          ? null
                          : () {
                              FocusScope.of(context).unfocus();
                              cubit.convert(_controller.text, _from, _to);
                            },
                      child: const Text('Конвертировать'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (loading) const Center(child: CircularProgressIndicator()),
                  if (state is ConverterSuccess)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Результат: ${state.result}\n${units[_to]}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  if (state is ConverterError)
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

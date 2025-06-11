import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prjectcm/connectivity_module.dart';
import 'package:prjectcm/data/http_sns_datasource.dart';
import 'package:prjectcm/data/sqflite_sns_datasource.dart';
import 'package:prjectcm/models/evaluation_report.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:provider/provider.dart';
import 'package:testable_form_field/testable_form_field.dart';

import '../data/sns_repository.dart';
import '../location_module.dart';

class Avaliacoes_page extends StatefulWidget {
  const Avaliacoes_page({super.key});

  @override
  State<Avaliacoes_page> createState() => _Avaliacoes_pageState();
}
class _Avaliacoes_pageState extends State<Avaliacoes_page> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _avaliacaoController = TextEditingController();
  final TextEditingController _notasController = TextEditingController();

  static int count = 0;

  final TextEditingController _hospitalController = TextEditingController();
  Hospital? _hospital;
  late int _avaliacao;
  DateTime? _dateTime;
  late String _notas;
  late Future<List<Hospital>> _hospitalsFuture;

  @override
  void initState() {
    super.initState();
    _dateTime = null;
    _avaliacao = 0;
    _notas = '';
    final httpClient = context.read<HttpSnsDataSource>();
    final dataBase = context.read<SqfliteSnsDataSource>();
    final connectivity = context.read<ConnectivityModule>();
    final location = context.read<LocationModule>();


    final repository = SnsRepository(httpclient: httpClient, dataBase: dataBase, connectivity: connectivity, location: location);
    _hospitalsFuture = repository.getAllHospitals();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _avaliacaoController.dispose();
    _notasController.dispose();
    _hospitalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Avaliação')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text('Preencha a avaliação'),
              const SizedBox(height: 10),
              buildHospitalField(),
              const SizedBox(height: 10),
              buildAvaliacaoField(),
              const SizedBox(height: 10),
              buildDataHoraField(),
              const SizedBox(height: 10),
              buildNotasField(),
              const SizedBox(height: 10),
              createButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHospitalField() {
    return FutureBuilder<List<Hospital>>(
      future: _hospitalsFuture,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final hospitals = snapshot.data ?? [];

        List<DropdownMenuItem<Hospital?>> items;
        if (isLoading) {
          items = [
            const DropdownMenuItem<Hospital?>(
              value: null,
              enabled: false,
              child: Text(
                'Carregando hospitais...',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ];
        } else if (hospitals.isEmpty) {
          items = [
            const DropdownMenuItem<Hospital?>(
              value: null,
              enabled: false,
              child: Text(
                'Nenhum hospital encontrado',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ];
        } else {
          items = hospitals.map((hospital) {
            return DropdownMenuItem<Hospital?>(
              value: hospital,
              child: Text(
                hospital.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList();
        }

        return TestableFormField<Hospital>(
          key: const Key('evaluation-hospital-selection-field'),
          getValue: () => _hospital!,
          internalSetValue: (state, value) {
            _hospital = value;
            _hospitalController.text = value.name;
            state.didChange(value);
          },
          builder: (FormFieldState<Hospital?> state) {
            return DropdownButtonFormField<Hospital?>(
              decoration: const InputDecoration(
                labelText: 'Selecionar hospital',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              isExpanded: true,
              items: items,
              value: items.any((item) => item.value == _hospital) ? _hospital : null,
              onChanged: isLoading
                  ? null
                  : (Hospital? newValue) {
                setState(() {
                  _hospital = newValue;
                  _hospitalController.text = newValue?.name ?? '';
                });
                state.didChange(newValue);
              },
              menuMaxHeight: 200,
            );
          },
        );
      },
    );
  }

  FormField<int> buildAvaliacaoField() {
    return TestableFormField<int>(
      key: const Key('evaluation-rating-field'),
      getValue: () => _avaliacao,
      internalSetValue: (state, value) {
        _avaliacao = value ;
        _avaliacaoController.text = value.toString();
        state.didChange(value);
      },
      builder: (FormFieldState<int> state) {
        return TextFormField(
          controller: _avaliacaoController,
          decoration: const InputDecoration(
            labelText: 'Avaliação (1-5)',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            final parsed = int.tryParse(value);
            _avaliacao = parsed ?? 0;
            state.didChange(parsed);
          },
        );
      },
    );
  }

  FormField<DateTime> buildDataHoraField() {
    return TestableFormField<DateTime>(
      key: const Key('evaluation-datetime-field'),
      getValue: () => _dateTime!,
      internalSetValue: (state, value) {
        setState(() {
          _dateTime = value;
          _dateController.text = DateFormat('dd/MM/yyyy HH:mm').format(value);
        });
        state.didChange(value);
      },
      validator: (value) {
        if (value == null) return ''; // triggers error state
        return null;
      },
      builder: (FormFieldState<DateTime> state) {
        return GestureDetector(
          onTap: () async {
            final initialDate = _dateTime ?? DateTime.now();
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: initialDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );

            if (pickedDate != null) {
              final initialTime = _dateTime ?? DateTime.now();
              TimeOfDay? pickedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(initialTime),
              );

              if (pickedTime != null) {
                final selectedDateTime = DateTime(
                  pickedDate.year,
                  pickedDate.month,
                  pickedDate.day,
                  pickedTime.hour,
                  pickedTime.minute,
                );

                setState(() {
                  _dateTime = selectedDateTime;
                  _dateController.text =
                      DateFormat('dd/MM/yyyy HH:mm').format(selectedDateTime);
                });
                state.didChange(selectedDateTime);
              }
            }
          },
          child: AbsorbPointer(
            child: TextFormField(
              controller: _dateController,
              decoration: InputDecoration(
                labelText: 'Data e hora',
                border: const OutlineInputBorder(),
                suffixIcon: const Icon(Icons.calendar_today),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: state.hasError ? Colors.red : Colors.blue,
                  ),
                ),
                errorText: state.errorText,
              ),
            ),
          ),
        );
      },
    );
  }

  FormField<String> buildNotasField() {
    return TestableFormField<String>(
      key: const Key('evaluation-comment-field'),
      getValue: () => _notas,
      internalSetValue: (state, value) {
        _notas = value;
        _notasController.text = value;
        state.didChange(value);
      },
      builder: (FormFieldState<String> state) {
        return TextFormField(
          controller: _notasController,
          decoration: const InputDecoration(
            labelText: 'Notas',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
          onChanged: (value) {
            _notas = value;
            state.didChange(value);
          },
        );
      },
    );
  }

  Widget createButton() {
    return OutlinedButton.icon(
      key: const Key('evaluation-form-submit-button'),
      onPressed: () async {
        if (_hospital == null || _avaliacao < 1 || _avaliacao > 5 || _dateTime == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Por favor preenche o formulário'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );

        } else if(_avaliacao < 3 && _notas == ''){
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Por favor preenche o comentário'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
        else {
          count++;
          final httpClient = context.read<HttpSnsDataSource>();
          final dataBase = context.read<SqfliteSnsDataSource>();
          final connectivity = context.read<ConnectivityModule>();
          final location = context.read<LocationModule>();

          await SnsRepository(httpclient: httpClient, dataBase: dataBase, connectivity: connectivity, location: location).attachEvaluation(
            _hospital!.id,
            EvaluationReport(
              id: count,
              avaliacao: _avaliacao,
              dateTime: _dateTime!,
              notas: _notas,
              hospitalId: _hospital!.id,
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Avaliação submetida com sucesso'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      },
      icon: const Icon(Icons.send, color: Colors.brown),
      label: const Text("Submeter", style: TextStyle(color: Colors.brown)),
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }
}


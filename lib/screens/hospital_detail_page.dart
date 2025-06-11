import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prjectcm/data/http_sns_datasource.dart';
import 'package:prjectcm/data/sns_repository.dart';
import 'package:provider/provider.dart';
import '../connectivity_module.dart';
import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';
import '../models/hospital.dart';
import '../models/evaluation_report.dart';

class HospitalDetailPage extends StatefulWidget {
  final Hospital hospital;

  const HospitalDetailPage({required this.hospital, super.key});

  @override
  State<HospitalDetailPage> createState() => _HospitalDetailPageState();
}

class _HospitalDetailPageState extends State<HospitalDetailPage> {
  String _distanceInMeters = "";
  bool _distanceLoaded = false;
  static int count = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_distanceLoaded) {
      _loadDistance();
      _distanceLoaded = true;
    }
  }

  Future<void> _loadDistance() async {
    final location = context.read<LocationModule>();
    final distance = await widget.hospital.getDistance(location);
    setState(() {
      _distanceInMeters = distance;
    });
  }

  Future<List<EvaluationReport>> getReports() async {
    SqfliteSnsDataSource sqf = context.read<SqfliteSnsDataSource>();
    HttpSnsDataSource http = context.read<HttpSnsDataSource>();
    final connectivity = context.read<ConnectivityModule>();
    final location = context.read<LocationModule>();

    Hospital hosp = await SnsRepository(
            httpclient: http,
            dataBase: sqf,
            connectivity: connectivity,
            location: location)
        .getHospitalDetailById(widget.hospital.id);
    return hosp.reports;
  }

  Future<String> getMedia() async {
    List<EvaluationReport> reports = await getReports();
    double media = 0;
    for (int i = 0; i < reports.length; ++i) {
      media += reports[i].avaliacao;
    }
    media /= reports.length;
    if (media.isNaN) {
      return "Indisponivel";
    } else {
      return media.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.hospital.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hospital:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(widget.hospital.name),
                  Text(widget.hospital.address),
                  Text(widget.hospital.district),
                  Text('${widget.hospital.phoneNumber}'),
                  Text(widget.hospital.email),
                  Text(widget.hospital.hasEmergency
                      ? 'Tem urgência'
                      : 'Sem urgência'),
                  Text('${(_distanceInMeters)} metros até este hospital'),
                  FutureBuilder<String>(
                    future: getMedia(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Text('Loading...');
                      } else if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      } else if (snapshot.hasData) {
                        return Text('Média de avaliações: ${snapshot.data!}');
                      } else {
                        return Text('No data');
                      }
                    },
                  ),
                  Text('${widget.hospital.proximidade}'),
                  createButton(widget.hospital.id, count++ , 5, DateTime.now(), "Gostei")
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Text('Avaliações:', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: FutureBuilder<List<EvaluationReport>>(
              future: getReports(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Erro ao carregar avaliações.'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text('Nenhuma avaliação disponível.'));
                }

                final reports = snapshot.data!;

                return ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final avaliacao = reports[index];
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 5),
                      child: ListTile(
                        leading: Icon(Icons.star, color: Colors.amber),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(DateFormat("dd/MM/yyyy HH:mm")
                                .format(avaliacao.dateTime)),
                            Text('${avaliacao.avaliacao}'),
                            Text(avaliacao.notas),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget createButton(
      int hospitalId, int id, int avaliacao, DateTime datetime, String notas) {
    return OutlinedButton.icon(
      key: const Key('evaluation-form-submit-button'),
      onPressed: () async {
        final httpClient = context.read<HttpSnsDataSource>();
        final dataBase = context.read<SqfliteSnsDataSource>();
        final connectivity = context.read<ConnectivityModule>();
        final location = context.read<LocationModule>();

        await SnsRepository(
                httpclient: httpClient,
                dataBase: dataBase,
                connectivity: connectivity,
                location: location)
            .attachEvaluation(
          hospitalId,
          EvaluationReport(
            id: id,
            avaliacao: avaliacao,
            dateTime: datetime,
            notas: notas,
            hospitalId: hospitalId,
          ),
        );
      },
      icon: const Icon(Icons.send, color: Colors.brown),
      label: const Text("Gostei", style: TextStyle(color: Colors.brown)),
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }
}

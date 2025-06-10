import 'package:flutter/material.dart';
import 'package:prjectcm/data/sns_repository.dart';
import 'package:prjectcm/screens/hospital_detail_page.dart';
import 'package:provider/provider.dart';

import '../connectivity_module.dart';
import '../data/http_sns_datasource.dart';
import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';
import '../models/hospital.dart';

class Dashboard_page extends StatefulWidget {
  const Dashboard_page({super.key});

  @override
  State<Dashboard_page> createState() => _Dashboard_pageState();
}

class _Dashboard_pageState extends State<Dashboard_page> {

  Future<Hospital> getBestHosp() async{
    final httpClient = context.read<HttpSnsDataSource>();
    final dataBase = context.read<SqfliteSnsDataSource>();
    final connectivity = context.read<ConnectivityModule>();
    final location = context.read<LocationModule>();
    final repository = SnsRepository(
        httpclient: httpClient,
        dataBase: dataBase,
        connectivity: connectivity,
        location: location);
    final Hospital highest = await repository.getHighestRatedHospital();
    return highest;
  }

  @override
  Widget build(BuildContext context) {

    final httpClient = context.read<HttpSnsDataSource>();
    final dataBase = context.read<SqfliteSnsDataSource>();
    final connectivity = context.read<ConnectivityModule>();
    final location = context.read<LocationModule>();
    final repository = SnsRepository(
        httpclient: httpClient,
        dataBase: dataBase,
        connectivity: connectivity,
        location: location);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Acesso Rápido:',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 40),
            Text('Melhor Avaliado:', style: TextStyle(fontSize: 16)),
            SizedBox(height: 10),

            // Use FutureBuilder for async result
            FutureBuilder<Hospital?>(
              future: getBestHosp(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Erro: ${snapshot.error}');
                } else if (!snapshot.hasData) {
                  return const Text('Nenhum hospital encontrado.');
                }

                final hospital = snapshot.data;
                return _buildHospitalCard(
                    hospital!,
                    const Key('top-hospital-card'),
                    Text('Media: ${snapshot.data?.media}'));
              },
            ),

            SizedBox(height: 20),

            Text('Mais Próximo:'),
            FutureBuilder<Hospital?>(
              future: repository.getClosestHospital(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Erro: ${snapshot.error}');
                } else if (!snapshot.hasData) {
                  return const Text('\nNenhum hospital encontrado.');
                }

                final hospital = snapshot.data!;

                return FutureBuilder<String>(
                  future: hospital.getDistance(location), // assuming this returns Future<double>
                  builder: (context, distanceSnapshot) {
                    if (distanceSnapshot.connectionState == ConnectionState.waiting) {
                      return _buildHospitalCard(
                        hospital,
                        const Key('closest-hospital-card'),
                        const Text('Carregando distância...'),
                      );
                    } else if (distanceSnapshot.hasError) {
                      return _buildHospitalCard(
                        hospital,
                        const Key('closest-hospital-card'),
                        Text('Erro ao calcular distância: ${distanceSnapshot.error}'),
                      );
                    }

                    final distance = distanceSnapshot.data!;
                    return _buildHospitalCard(
                      hospital,
                      const Key('closest-hospital-card'),
                      Text('Distância: $distance'),
                    );
                  },
                );
              },
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHospitalCard(Hospital hospital, Key key, Text info) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HospitalDetailPage(hospital: hospital),
          ),
        );
      },
      child: Card(
        key: key,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(Icons.local_hospital, size: 40, color: Colors.blue),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hospital.name,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Location: ${hospital.district}'),
                    info
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
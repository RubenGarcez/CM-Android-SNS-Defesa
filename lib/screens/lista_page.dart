import 'package:flutter/material.dart';
import 'package:prjectcm/connectivity_module.dart';
import 'package:prjectcm/data/http_sns_datasource.dart';
import 'package:prjectcm/data/sns_repository.dart';
import 'package:prjectcm/data/sqflite_sns_datasource.dart';
import 'package:prjectcm/location_module.dart';
import 'package:provider/provider.dart';
import '../models/hospital.dart';
import 'hospital_detail_page.dart';

class Lista_page extends StatefulWidget {
  const Lista_page({super.key});

  @override
  State<Lista_page> createState() => _Lista_pageState();
}

class _Lista_pageState extends State<Lista_page> {
  final TextEditingController searchController = TextEditingController();
  List<Hospital> allHospitals = [];
  List<Hospital> filteredHospitals = [];
  late Future<List<Hospital>> hospitalsFuture; // 👈 hold the future
  int nrAval = 0;

  @override
  void initState() {
    super.initState();
    hospitalsFuture = _fetchHospitals(); // 👈 only fetched once
    searchController.addListener(_filterHospitals);
  }

  Future<List<Hospital>> _fetchHospitals() async {
    final httpClient = context.read<HttpSnsDataSource>();
    final dataBase = context.read<SqfliteSnsDataSource>();
    final connectivity = context.read<ConnectivityModule>();
    final location = context.read<LocationModule>();

    final repository = SnsRepository(
      httpclient: httpClient,
      dataBase: dataBase,
      connectivity: connectivity,
      location: location,
    );

    List<Hospital> hospitals = await repository.getAllHospitals();
    allHospitals = hospitals;
    filteredHospitals = hospitals;

    return hospitals;
  }

  String getDefesaAppbar(){
    final httpClient = context.read<HttpSnsDataSource>();
    final dataBase = context.read<SqfliteSnsDataSource>();
    final connectivity = context.read<ConnectivityModule>();
    final location = context.read<LocationModule>();

    final repository = SnsRepository(
      httpclient: httpClient,
      dataBase: dataBase,
      connectivity: connectivity,
      location: location,
    );
    repository.getAllAvals();

    return "Hospitais    Avaliacoes: ${nrAval}";
  }
  Color getColour(Hospital hosp){
    if(hosp.proximidade == "Comboio"){
      return Colors.green;
    }else if(hosp.proximidade == "Metro"){
      return Colors.blue;
    }else{
      return Colors.red;
    }
  }

  void _filterHospitals() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredHospitals = allHospitals.where((hospital) {
        return hospital.name.toLowerCase().contains(query) ||
            hospital.district.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(getDefesaAppbar()),),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FutureBuilder<List<Hospital>>(
          future: hospitalsFuture, // 👈 use stored future
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error loading hospitals'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('Não foi possível obter os hospitais. Verifique a conectividade e volte a tentar'));
            }

            return Column(
              children: [
                TextField(
                  key: Key('search-bar'),
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Pesquisar hospitais...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    key: Key('list-view'),
                    itemCount: filteredHospitals.length,
                    itemBuilder: (context, index) {
                      Hospital hospital = filteredHospitals[index];
                      return Card(
                        color: getColour(hospital),
                        margin: EdgeInsets.symmetric(vertical: 5.0),
                        child: ListTile(
                          title: Text(hospital.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Urgency: ${hospital.hasEmergency}'),
                              Text('Location: ${hospital.district}'),
                            ],
                          ),
                          trailing: Icon(Icons.arrow_forward),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    HospitalDetailPage(hospital: hospital),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
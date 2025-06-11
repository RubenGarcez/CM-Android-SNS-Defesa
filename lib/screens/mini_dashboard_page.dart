import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connectivity_module.dart';
import '../data/http_sns_datasource.dart';
import '../data/sns_repository.dart';
import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';
import '../models/hospital.dart';

class Mini_Dashboard_page extends StatefulWidget {
  const Mini_Dashboard_page({super.key});

  @override
  State<Mini_Dashboard_page> createState() => _Mini_Dashboard_pageState();
}

class _Mini_Dashboard_pageState extends State<Mini_Dashboard_page> {
  int northHospitals = 0;
  int southHospitals = 0;


  @override
  void initState() {
    super.initState();
    getNorthSouthHospitals();
  }

  Future<void> getNorthSouthHospitals() async {
    final httpClient = context.read<HttpSnsDataSource>();
    final dataBase = context.read<SqfliteSnsDataSource>();
    final connectivity = context.read<ConnectivityModule>();
    final location = context.read<LocationModule>();
    final repository = SnsRepository(
        httpclient: httpClient,
        dataBase: dataBase,
        connectivity: connectivity,
        location: location);
    List<Hospital> hospitals = await repository.getAllHospitals();

    for(Hospital hosp in hospitals){
      if(hosp.latitude > 38.0){
        northHospitals++;
      }else{
        southHospitals++;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini dashboard',
        style: TextStyle(fontSize: 25),),
        centerTitle: true,

      ),
      body: Column(
        children: [
          Expanded(
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                    'N:$northHospitals',
                textAlign: TextAlign.left,
                style: TextStyle(fontSize: 30,),),
          )),
          Expanded(
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  'dashboard',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 30, color: Colors.blue),),
              )),
          Expanded(
              child: Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  'S:$southHospitals',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 30),),
              )),
        ],
      )
    );
  }
}
/*Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini dashboard'),
        centerTitle: true,

      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Text(
              'dashboard',
          style: TextStyle(fontSize: 30),),
        ),
      )
    );
  }

 */

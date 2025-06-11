import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart';
import 'package:prjectcm/connectivity_module.dart';
import 'package:prjectcm/data/sns_datasource.dart';
import 'package:prjectcm/data/sqflite_sns_datasource.dart';
import 'package:prjectcm/location_module.dart';
import 'package:prjectcm/models/evaluation_report.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:prjectcm/models/waiting_time.dart';
import 'http_sns_datasource.dart';

class SnsRepository extends SnsDataSource {

  final HttpSnsDataSource httpclient;
  final SqfliteSnsDataSource dataBase;
  final ConnectivityModule connectivity;
  final LocationModule location;

  SnsRepository({required this.httpclient, required this.dataBase, required this.connectivity, required this.location});

  @override
  Future<void> insertHospital(Hospital hospital) async {
    throw UnimplementedError('Not Implemented');
  }

  Future<Hospital> getHighestRatedHospital() async {
    List<Hospital> hosps = await dataBase.getAllHospitals();
    double media = 0;
    Hospital highest = Hospital(
        id: 0,
        name: "Sem avaliações",
        latitude: 0,
        longitude: 0,
        address: "address",
        phoneNumber: 0,
        email: "0",
        district: "district",
        hasEmergency: false,
        proximidade: null);

    highest.media = 0;

    List<EvaluationReport> avacs = [];

    for(int i = 0; i < hosps.length; ++i){
      avacs = await dataBase.getEvaluations(hosps[i].id);
      media = 0;
      for(int j = 0; j < avacs.length; ++j){
        media += avacs[j].avaliacao;
      }
      media /= avacs.length;
      if(media > highest.media){
        highest = hosps[i];
        highest.media = media;
      }
    }
    return highest;
  }

  Future<double> getMedia(int id) async{
    List<EvaluationReport> avacs = await dataBase.getEvaluations(id);
    double media = 0;
    for(int j = 0; j < avacs.length; ++j){
      media += avacs[j].avaliacao;
    }
    media /= avacs.length;

    return media;
  }

  Future<Hospital?> getClosestHospital() async {
    final hospitals = await getAllHospitals();

    LocationData locationData = await location.onLocationChanged().first;
    double userLat = locationData.latitude!;
    double userLng = locationData.longitude!;

    Hospital? closest;
    double shortestDistance = double.infinity;

    for (Hospital hospital in hospitals) {
      final distance = Geolocator.distanceBetween(
        userLat,
        userLng,
        hospital.latitude,
        hospital.longitude,
      );

      if (distance < shortestDistance) {
        shortestDistance = distance;
        closest = hospital;
      }
    }

    return closest;
  }

  @override
  Future<void> attachEvaluation(int hospitalId, EvaluationReport report) async {
    await dataBase.attachEvaluation(hospitalId, report);
  }

  @override
  Future<Hospital> getHospitalDetailById(int hospitalId) {
    return dataBase.getHospitalDetailById(hospitalId);
  }

  @override
  Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId) {
    return HttpSnsDataSource().getHospitalWaitingTimes(hospitalId);
  }

  @override
  Future<List<Hospital>> getHospitalsByName(String name) {
    return HttpSnsDataSource().getHospitalsByName(name);
  }

  Future<List<EvaluationReport>> getEvaluations(int id) async{
    return dataBase.getEvaluations(id);
  }

  @override
  Future<List<Hospital>> getAllHospitals() async {
    if(await connectivity.checkConnectivity()){
      List<Hospital> hospitais = await httpclient.getAllHospitals();

      dataBase.deleteAll();
          for(Hospital hospital in hospitais){
        dataBase.insertHospital(hospital);
      }

      return hospitais;
    }else{
      return dataBase.getAllHospitals();
    }
  }

  Future<int> getAllAvals() async{
    return dataBase.getAllAvals();
  }
  @override
  Future<void> insertWaitingTime(int hospitalId, waitingTime) {
    // TODO: implement insertWaitingTime
    throw UnimplementedError();
  }
}

import 'dart:convert';
import 'package:prjectcm/data/sns_datasource.dart';
import 'package:prjectcm/models/evaluation_report.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:prjectcm/models/waiting_time.dart';
import 'package:prjectcm/http/http_client.dart';

class HttpSnsDataSource extends SnsDataSource {

  @override
  Future<void> attachEvaluation(int hospitalId, EvaluationReport report) {
    throw Exception('Cant insert in api');
  }

  @override
  Future<List<Hospital>> getAllHospitals() async {
    final HttpClient _client = HttpClient();
    try{
      final response = await _client.get(
          url: 'https://servicos.min-saude.pt/pds/api/tems/institution');
      //servicos.min-saude.pt/pds/api/tems/standbyTime/
      if (response.statusCode == 200) {
        final responseJSON = jsonDecode(response.body);
        List hospitalsJSON = responseJSON['Result'];
        List<Hospital> hospitals = hospitalsJSON
            .map((hospitalJSON) => Hospital.fromJSON(hospitalJSON))
            .toList();

        hospitals.sort((a, b) => a.name.compareTo(b.name));

        return hospitals;

      } else {
        throw Exception("Status code: ${response.statusCode}");
      }
    }on Exception{
      List<Hospital> list = [];
      return list;
    }

  }

  @override
  Future<Hospital> getHospitalDetailById(int hospitalId) {
    // TODO: implement getHospitalDetailById
    throw UnimplementedError();
  }

  @override
  Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId) {
    // TODO: implement getHospitalWaitingTimes
    throw UnimplementedError();
  }

  @override
  Future<List<Hospital>> getHospitalsByName(String name) {
    // TODO: implement getHospitalsByName
    throw UnimplementedError();
  }

  @override
  Future<void> insertHospital(Hospital hospital) async {
    throw Exception('Cant insert in api');
  }

  @override
  Future<void> insertWaitingTime(int hospitalId, waitingTime) {
    // TODO: implement insertWaitingTime
    throw UnimplementedError();
  }
}
// devem apenas implementar aqui só e apenas os métodos da classe abstrata

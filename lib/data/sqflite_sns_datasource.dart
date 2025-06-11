import 'package:path/path.dart';
import 'package:prjectcm/data/sns_datasource.dart';
import 'package:prjectcm/models/evaluation_report.dart';
import 'package:prjectcm/models/hospital.dart';
import 'package:prjectcm/models/waiting_time.dart';
import 'package:sqflite/sqflite.dart';

class SqfliteSnsDataSource extends SnsDataSource {
  Database? _database;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sns.db');

    final exists = await databaseExists(path);

    if (!exists) {
      print('Database does not exist. Creating...');
      _database = await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
          CREATE TABLE hospital(
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            latitude DOUBLE NOT NULL,
            longitude DOUBLE NOT NULL,
            address TEXT NOT NULL,
            phoneNumber TEXT NOT NULL,
            email TEXT NOT NULL,
            district TEXT NOT NULL,
            hasEmergency BOOL NOT NULL,
            media DOUBLE NOT NULL
          )
        ''');

          await db.execute('''
          CREATE TABLE evaluation_report(
            id INTEGER PRIMARY KEY,
            hospitalId INTEGER NOT NULL,
            avaliacao INTEGER NOT NULL,
            dateTime TEXT NOT NULL,
            notas TEXT NOT NULL,
            FOREIGN KEY (hospitalId) REFERENCES hospital(id) ON DELETE CASCADE
          )
        ''');

          print('Database built success');
        },
      );
    } else {
      print('Database already exists. Skipping creation.');
      _database = await openDatabase(path); // Just open without onCreate
    }
  }

  @override
  Future<void> attachEvaluation(int hospitalId, EvaluationReport report) async {
    if (_database == null) {
      throw Exception('Forgot to Initiate Database?');
    }
    await _database?.insert('evaluation_report', report.toDb());
  }

  Future<List<EvaluationReport>> getEvaluations(int id) async {
    List avacs = [];
    avacs = await _database!.rawQuery(
        "SELECT * FROM evaluation_report WHERE hospitalId=${id.toString()}");
    try {
      return avacs.map((entry) => EvaluationReport.fromDB(entry)).toList();
    } catch (e) {
      print("Mapping error: $e");
      return [];
    }
  }

  @override
  Future<List<Hospital>> getAllHospitals() async {
    if (_database == null) {
      throw Exception('Forgot to Initiate Database?');
    }

    List result = await _database!.rawQuery("SELECT * FROM hospital");
    List<Hospital> hospitals =
        result.map((entry) => Hospital.fromDB(entry)).toList();
    return hospitals;
  }

  Future<int> getAllAvals() async{
    if (_database == null) {
      throw Exception('Forgot to Initiate Database?');
    }
    List result = await _database!.rawQuery("SELECT * FROM evaluation_report");
    List<EvaluationReport> evals =
    result.map((entry) => EvaluationReport.fromDB(entry)).toList();
    return evals.length;
  }

  @override
  Future<Hospital> getHospitalDetailById(int hospitalId) async {
    List avacs = [];
    List result = [];
    avacs = await _database!.rawQuery(
        "SELECT * FROM evaluation_report WHERE hospitalId=${hospitalId.toString()}");
    result = await _database!
        .rawQuery("SELECT * FROM hospital WHERE id=${hospitalId.toString()}");
    try {
      List<Hospital> hosp =
          result.map((entry) => Hospital.fromDB(entry)).toList();
      List<EvaluationReport> reports =
          avacs.map((entry) => EvaluationReport.fromDB(entry)).toList();
      hosp[0].reports = reports;
      return hosp[0];
    } catch (e) {
      print("Mapping error: $e");
      return Hospital(
        id: hospitalId,
        name: "Unknown Hospital",
        latitude: 0.0,
        longitude: 0.0,
        address: "N/A",
        phoneNumber: 0,
        email: "",
        district: "",
        hasEmergency: false,
        proximidade: null,
      );
    }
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
    if (_database == null) {
      throw Exception('Forgot to Initiate Database?');
    }
    await _database?.insert('hospital', hospital.toDb());
  }

  Future<void> deleteAll() async {
    await _database?.rawQuery("DELETE FROM hospital");
  }

  @override
  Future<void> insertWaitingTime(int hospitalId, waitingTime) {
    // TODO: implement insertWaitingTime
    throw UnimplementedError();
  }
}

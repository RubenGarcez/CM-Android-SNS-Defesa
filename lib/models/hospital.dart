import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart';
import 'package:prjectcm/models/evaluation_report.dart';

import '../location_module.dart';

class Hospital {
  int id;
  String name;
  double latitude;
  double longitude;
  String address;
  int phoneNumber;
  String email;
  List<EvaluationReport> reports = [];
  String district;
  bool hasEmergency;
  String? proximidade;
  double media = 0;
  double distancia = 9999999;

  Hospital({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.phoneNumber,
    required this.email,
    required this.district,
    required this.hasEmergency,
    required this.proximidade,
  });

  factory Hospital.fromJSON(Map<String, dynamic> map) {
    return Hospital(
      id: (map['Id'] is int)
          ? map['Id']
          : int.tryParse(map['Id']?.toString() ?? '') ?? 0,
      name: map['Name']?.toString() ?? 'Unknown',
      latitude: (map['Latitude'] is num) ? map['Latitude'].toDouble() : 0.0,
      longitude: (map['Longitude'] is num) ? map['Longitude'].toDouble() : 0.0,
      address: map['Address']?.toString() ?? 'No address',
      phoneNumber: (map['Phone'] is int)
          ? map['Phone']
          : int.tryParse(map['Phone']?.toString() ?? '') ?? 0,
      email: map['Email']?.toString() ?? 'No email',
      district: map['District']?.toString() ?? 'Unknown',
      hasEmergency: (map['HasEmergency'] is bool)
          ? map['HasEmergency']
          : (map['HasEmergency']?.toString().toLowerCase() == 'true'),
      proximidade: map['Proximidade']?.toString() ?? null
    );
  }

  factory Hospital.fromDB(Map<String, dynamic> map) {
    return Hospital(
      id: (map['id'] is int)
          ? map['id']
          : int.tryParse(map['id']?.toString() ?? '') ?? 0,
      name: map['name']?.toString() ?? 'Unknown',
      latitude: (map['latitude'] is num) ? map['latitude'].toDouble() : 0.0,
      longitude: (map['longitude'] is num) ? map['longitude'].toDouble() : 0.0,
      address: map['address']?.toString() ?? 'No address',
      phoneNumber: (map['phone'] is int)
          ? map['phoneNumber']
          : int.tryParse(map['phoneNumber']?.toString() ?? '') ?? 0,
      email: map['email']?.toString() ?? 'No email',
      district: map['district']?.toString() ?? 'Unknown',
      hasEmergency: (map['hasEmergency'] is bool)
          ? map['hasEmergency']
          : (map['hasEmergency']?.toString().toLowerCase() == 'true'),
      proximidade: map['proximidade']?.toString() ?? null,
    );
  }

  Map<String, dynamic> toDb() {
    return {
      'id': id, // only if not null
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'phoneNumber': phoneNumber,
      'email': email,
      'district': district,
      'hasEmergency': (hasEmergency ) ? 1 : 0,
      'proximidade': (proximidade),
      'media': (media)
    };
  }

  Future<String> getDistance(LocationModule locationModule) async {
    LocationData? locationData;
    //If one part is null, fall back to right location
    try {
      locationData = await locationModule.onLocationChanged().first.timeout(
        Duration(milliseconds: 100),
        onTimeout: () async {
          return await locationModule.getCurrentLocation();
        },
      );
    } catch (e) {
      locationData = await locationModule.getCurrentLocation();
    }

    final distanceInMeters = Geolocator.distanceBetween(
      locationData.latitude!,
      locationData.longitude!,
      latitude,
      longitude,
    );

    distancia = distanceInMeters / 1000;

    if (distancia < 1) {
      return "${distanceInMeters.toStringAsFixed(0)} metros";
    } else {
      return "${distancia.toStringAsFixed(1)} quilometros";
    }
  }
}
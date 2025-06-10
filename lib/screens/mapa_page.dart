import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../connectivity_module.dart';
import '../data/http_sns_datasource.dart';
import '../data/sns_repository.dart';
import '../data/sqflite_sns_datasource.dart';
import '../location_module.dart';
import '../models/hospital.dart';
import 'hospital_detail_page.dart';

class Mapa_page extends StatefulWidget {
  const Mapa_page({Key? key}) : super(key: key);

  @override
  State<Mapa_page> createState() => _MapaPageState();
}

class _MapaPageState extends State<Mapa_page> {
  GoogleMapController? _mapController;
  final LatLng _center = const LatLng(38.736946, -9.142685);
  Set<Marker> _markers = {};
  final Map<MarkerId, Hospital> _markerHospitalMap = {};
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    try {
      final httpClient = context.read<HttpSnsDataSource>();
      final dataBase = context.read<SqfliteSnsDataSource>();
      final connectivity = context.read<ConnectivityModule>();
      final location = context.read<LocationModule>();

      final repository = SnsRepository(
        httpclient: httpClient,
        dataBase: dataBase,
        connectivity: connectivity,
        location: location
      );

      final hospitals = await repository.getAllHospitals();

      Set<Marker> newMarkers = {};
      Map<MarkerId, Hospital> hospitalMap = {};

      for (var hospital in hospitals) {
        final markerId = MarkerId(hospital.id.toString());
        newMarkers.add(
          Marker(
            markerId: markerId,
            position: LatLng(hospital.latitude, hospital.longitude),
            infoWindow: InfoWindow(
              title: hospital.name,
              snippet: hospital.address,
            ),
            onTap: () async {
              final updatedHospital =
              await repository.getHospitalDetailById(hospital.id);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HospitalDetailPage(hospital: updatedHospital),
                ),
              );
            },
          ),
        );
        hospitalMap[markerId] = hospital;
      }

      setState(() {
        _markers = newMarkers;
        _markerHospitalMap.clear();
        _markerHospitalMap.addAll(hospitalMap);
        _isLoading = false;
      });
    } catch (e) {
      print('Erro ao carregar hospitais: $e');
      setState(() => _isLoading = false);
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Hospitais'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: CameraPosition(
          target: _center,
          zoom: 12,
        ),
        markers: _markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}

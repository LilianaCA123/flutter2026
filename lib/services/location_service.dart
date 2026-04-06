import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<String> obtenerDireccion() async {
    final servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) {
      return 'Activa el GPS del dispositivo';
    }

    LocationPermission permiso = await Geolocator.checkPermission();

    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }

    if (permiso == LocationPermission.denied) {
      return 'Permiso de ubicación denegado';
    }

    if (permiso == LocationPermission.deniedForever) {
      return 'Permiso denegado permanentemente';
    }

    try {
      final posicion = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final lugares = await placemarkFromCoordinates(
        posicion.latitude,
        posicion.longitude,
      );

      if (lugares.isEmpty) {
        return 'Ubicación obtenida, pero sin dirección disponible';
      }

      final lugar = lugares.first;

      final partes = <String>[
        if ((lugar.street ?? '').trim().isNotEmpty) lugar.street!.trim(),
        if ((lugar.subLocality ?? '').trim().isNotEmpty) lugar.subLocality!.trim(),
        if ((lugar.locality ?? '').trim().isNotEmpty) lugar.locality!.trim(),
        if ((lugar.administrativeArea ?? '').trim().isNotEmpty)
          lugar.administrativeArea!.trim(),
      ];

      if (partes.isEmpty) {
        return 'Ubicación obtenida, pero sin datos de calle/colonia';
      }

      return partes.join(', ');
    } catch (e) {
      return 'Error al obtener ubicación: $e';
    }
  }
}
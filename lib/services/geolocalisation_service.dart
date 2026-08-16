import 'package:geolocator/geolocator.dart';

/// Gère la récupération de la position GPS de l'utilisateur
/// (utilisée pour la demande de collecte et le signalement de dépôts sauvages).
class GeolocalisationService {
  Future<Position> obtenirPositionActuelle() async {
    final serviceActif = await Geolocator.isLocationServiceEnabled();
    if (!serviceActif) {
      throw Exception('Le service de localisation est désactivé.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Permission de localisation refusée.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
          'Permission de localisation refusée définitivement. Activez-la dans les paramètres.');
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  double calculerDistanceMetres(
      double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
}

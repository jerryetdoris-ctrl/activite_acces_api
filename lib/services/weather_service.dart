import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // ⚠️ REMPLACE cette valeur par ta vraie clé API OpenWeather
  static const String _apiKey = '93a798d8125c6b545457ff82e93b383e';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<WeatherModel> fetchWeather(String cityName) async {
    final url = Uri.parse(
        '$_baseUrl?q=$cityName&appid=$_apiKey&units=metric&lang=fr');

    try {
      final response = await http.get(url);

      switch (response.statusCode) {
        case 200:
          // Succès : on parse le JSON et on retourne le modèle
          final Map<String, dynamic> json = jsonDecode(response.body);
          return WeatherModel.fromJson(json);

        case 401:
          throw Exception('Clé API invalide. Vérifiez votre configuration.');

        case 404:
          throw Exception(
              'Ville "$cityName" introuvable. Vérifiez l\'orthographe.');

        case 429:
          throw Exception(
              'Limite de requêtes atteinte. Réessayez plus tard.');

        default:
          throw Exception('Erreur serveur (${response.statusCode}).');
      }
    } catch (e) {
      // Si c'est déjà une Exception qu'on a levée, on la relance telle quelle
      if (e is Exception) rethrow;
      // Sinon c'est une erreur réseau (pas de connexion, DNS, etc.)
      throw Exception(
          'Erreur réseau. Vérifiez votre connexion internet.');
    }
  }
}

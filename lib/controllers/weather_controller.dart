import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

// Tous les états possibles de l'application
enum WeatherStatus { initial, loading, success, error }

class WeatherController extends ChangeNotifier {
  final WeatherService _service = WeatherService();

  // Attributs privés
  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _weather;
  String _errorMessage = '';
  List<String> _searchHistory = [];

  // Getters publics — la vue ne peut lire que ce qu'on expose ici
  WeatherStatus get status => _status;
  WeatherModel? get weather => _weather;
  String get errorMessage => _errorMessage;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);

  // Getters de commodité pour simplifier les conditions dans la vue
  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _status == WeatherStatus.success && _weather != null;
  bool get hasError => _status == WeatherStatus.error;

  Future<void> fetchWeather(String cityName) async {
    if (cityName.trim().isEmpty) return;

    // 1. On passe en état "chargement" et on notifie la vue
    _status = WeatherStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      // 2. On appelle le service pour récupérer les données
      final result = await _service.fetchWeather(cityName.trim());

      // 3. Succès : on stocke les données et on passe à "success"
      _weather = result;
      _status = WeatherStatus.success;

      // On ajoute la ville à l'historique (max 5, sans doublons)
      _searchHistory.remove(cityName.trim());
      _searchHistory.insert(0, cityName.trim());
      if (_searchHistory.length > 5) {
        _searchHistory = _searchHistory.sublist(0, 5);
      }
    } catch (e) {
      // 4. Erreur : on stocke le message et on passe à "error"
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = WeatherStatus.error;
    }

    // 5. Dans tous les cas, on notifie la vue pour qu'elle se rafraîchisse
    notifyListeners();
  }
}

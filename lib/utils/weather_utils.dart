import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherUtils {
  // Constructeur privé : cette classe ne s'instancie pas, on appelle juste ses méthodes statiques
  WeatherUtils._();

  /// Retourne les couleurs du dégradé de fond selon le code icône OpenWeather
  static List<Color> getGradientColors(String iconCode) {
    if (iconCode.contains('n')) {
      // Nuit : bleu marine très foncé
      return [const Color(0xFF0D1B2A), const Color(0xFF1B2A4A)];
    }
    if (iconCode.startsWith('01')) {
      // Soleil : bleu ciel lumineux
      return [const Color(0xFF1E90FF), const Color(0xFF87CEEB)];
    }
    if (iconCode.startsWith('02') || iconCode.startsWith('03')) {
      // Peu nuageux : bleu clair
      return [const Color(0xFF4A90D9), const Color(0xFF87CEEB)];
    }
    if (iconCode.startsWith('04')) {
      // Très nuageux : gris bleuté
      return [const Color(0xFF4A5568), const Color(0xFF718096)];
    }
    if (iconCode.startsWith('09') || iconCode.startsWith('10')) {
      // Pluie : bleu foncé
      return [const Color(0xFF1A365D), const Color(0xFF2A4A7F)];
    }
    if (iconCode.startsWith('11')) {
      // Orage : gris très foncé
      return [const Color(0xFF1A1A2E), const Color(0xFF2D2D44)];
    }
    if (iconCode.startsWith('13')) {
      // Neige : bleu très pâle
      return [const Color(0xFFB0C4DE), const Color(0xFFE0EAF4)];
    }
    // Par défaut : bleu standard
    return [const Color(0xFF2C5F8A), const Color(0xFF4A90D9)];
  }

  /// Retourne l'emoji correspondant au code icône
  static String getWeatherEmoji(String iconCode) {
    if (iconCode.contains('n')) {
      if (iconCode.startsWith('01')) return '🌙';
      if (iconCode.startsWith('02') || iconCode.startsWith('03')) return '🌥️';
      return '☁️';
    }
    if (iconCode.startsWith('01')) return '☀️';
    if (iconCode.startsWith('02')) return '⛅';
    if (iconCode.startsWith('03')) return '🌤️';
    if (iconCode.startsWith('04')) return '☁️';
    if (iconCode.startsWith('09')) return '🌧️';
    if (iconCode.startsWith('10')) return '🌦️';
    if (iconCode.startsWith('11')) return '⛈️';
    if (iconCode.startsWith('13')) return '❄️';
    if (iconCode.startsWith('50')) return '🌫️';
    return '🌡️';
  }

  /// Formate la température : ex. "23°C"
  static String formatTemp(double temp) {
    return '${temp.round()}°C';
  }

  /// Formate l'heure en format HH:mm
  static String formatTime(DateTime dt) {
    return DateFormat('HH:mm').format(dt);
  }

  /// Formate la date en français complet : ex. "mercredi 8 avril 2026"
  static String formatDate(DateTime dt) {
    return DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(dt);
  }

  /// Met en majuscule la première lettre d'une chaîne
  static String capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  /// Convertit un angle en degrés en direction cardinale (N, NE, E, etc.)
  static String degreeToDirection(int degree) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    final index = ((degree + 22.5) / 45).floor() % 8;
    return directions[index];
  }
}

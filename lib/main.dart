import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'controllers/weather_controller.dart';
import 'views/weather_view.dart';

void main() async {
  // Obligatoire avant tout code asynchrone dans main()
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation des locales françaises pour le formatage des dates
  await initializeDateFormatting('fr_FR', null);

  // Forcer l'orientation portrait
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Rendre la barre de statut transparente pour un look moderne
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // On injecte le contrôleur dans tout l'arbre de widgets
      create: (_) => WeatherController(),
      child: MaterialApp(
        title: 'Application Météo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E90FF)),
        ),
        home: const WeatherView(),
      ),
    );
  }
}

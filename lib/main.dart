import 'package:catalogo_esports_app/firebase_options.dart';
import 'package:catalogo_esports_app/views/detalles_juegos_view.dart';
import 'package:catalogo_esports_app/views/home_view.dart';
import 'package:catalogo_esports_app/views/lista_juegos_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catalogo eSports',
      initialRoute: '/home',
      routes: {
        '/': (context) => const ListaJuegosView(),
        '/home': (context) => const HomeView(),
        '/detalles': (context) => const DetallesJuegosView()
      },
    );
  }
}

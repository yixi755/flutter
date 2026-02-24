import 'package:flutter/material.dart';
import 'pantalla_ligas.dart';

void main() => runApp(const MiApp());

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Deportes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PantallaMenuPrincipal(),
    );
  }
}

class OpcionDeporte {
  final String nombre;      // MLB, MLS...
  final String ligaPath;    // mlb, mls... (para /sports/<ligaPath>/<codi>.json)
  final String rutaImagen;  // asset local
  final String archivoJson; // mlb.json, mls.json...

  const OpcionDeporte({
    required this.nombre,
    required this.ligaPath,
    required this.rutaImagen,
    required this.archivoJson,
  });
}

class PantallaMenuPrincipal extends StatelessWidget {
  const PantallaMenuPrincipal({super.key});

  static const List<OpcionDeporte> opciones = [
    OpcionDeporte(nombre: 'MLB', ligaPath: 'mlb', rutaImagen: 'assets/images/mlb.png', archivoJson: 'mlb.json'),
    OpcionDeporte(nombre: 'MLS', ligaPath: 'mls', rutaImagen: 'assets/images/mls.png', archivoJson: 'mls.json'),
    OpcionDeporte(nombre: 'NBA', ligaPath: 'nba', rutaImagen: 'assets/images/nba.png', archivoJson: 'nba.json'),
    OpcionDeporte(nombre: 'NFL', ligaPath: 'nfl', rutaImagen: 'assets/images/nfl.png', archivoJson: 'nfl.json'),
    OpcionDeporte(nombre: 'NHL', ligaPath: 'nhl', rutaImagen: 'assets/images/nhl.png', archivoJson: 'nhl.json'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menú principal')),
      body: GridView.extent(
        padding: const EdgeInsets.all(12),
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
        children: opciones.map((opcion) {
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PantallaLigas(
                    nombreDeporte: opcion.nombre,
                    ligaPath: opcion.ligaPath,
                    archivoJson: opcion.archivoJson,
                  ),
                ),
              );
            },
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset(opcion.rutaImagen, fit: BoxFit.contain),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

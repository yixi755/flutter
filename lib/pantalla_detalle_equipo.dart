import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class DetalleEquipo {
  final String titulos;
  final String estadio;

  const DetalleEquipo({required this.titulos, required this.estadio});

  static String leerString(Map<String, dynamic> json, List<String> posiblesClaves) {
    for (final k in posiblesClaves) {
      final v = json[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString();
      }
    }
    return "";
  }

  factory DetalleEquipo.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> datosReales = {};


    if (json.containsKey('data')) {
      final data = json['data'];
      

      if (data is List && data.isNotEmpty) {
        datosReales = Map<String, dynamic>.from(data[0]);
      }

      else if (data is Map) {
        datosReales = Map<String, dynamic>.from(data);
      }
    } else {

      datosReales = json;
    }

    final tit = leerString(datosReales, const [
      'titles', 'titulos', 'num_titles', 'n_titles', 'championships'
    ]);
    

    final est = leerString(datosReales, const [
      'team_stadium', 'stadium', 'estadio', 'venue', 'field', 'ballpark'
    ]);

    return DetalleEquipo(
      titulos: tit.isEmpty ? "0" : tit, 
      estadio: est
    );
  }
}

class PantallaDetalleEquipo extends StatefulWidget {
  final String ligaPath;     // ej: "mlb"
  final String codigoEquipo; // ej: "ari"
  final String nombreEquipo; // ej: "Arizona Diamondbacks"

  const PantallaDetalleEquipo({
    super.key,
    required this.ligaPath,
    required this.codigoEquipo,
    required this.nombreEquipo,
  });

  @override
  State<PantallaDetalleEquipo> createState() => _PantallaDetalleEquipoState();
}

class _PantallaDetalleEquipoState extends State<PantallaDetalleEquipo> {
  late Future<Map<String, dynamic>> _futuroJson;

  static const String base = 'https://www.vidalibarraquer.net/android/sports';
  static const String proxy = 'https://api.codetabs.com/v1/proxy?quest=';

  @override
  void initState() {
    super.initState();
    _futuroJson = _cargarJsonDetalle();
  }

  Uri _buildUriJson() {
    final destino = '$base/${widget.ligaPath}/${widget.codigoEquipo}.json';
    return Uri.parse('$proxy$destino');
  }

  Uri _buildUriEscudo() {
    final destino = '$base/${widget.ligaPath}/${widget.codigoEquipo}.png';
    return Uri.parse('$proxy$destino');
  }

  Future<void> _asegurarInternet() async {
    final ok = await InternetConnection().hasInternetAccess;
    if (!ok) {
      throw Exception('Sin Internet: revisa WiFi/datos móviles.');
    }
  }

  Future<Map<String, dynamic>> _cargarJsonDetalle() async {
    await _asegurarInternet();
    final uri = _buildUriJson();
    
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }

    final decoded = jsonDecode(res.body);
    if (decoded is! Map) {
      throw Exception('El detalle no es un objeto JSON válido');
    }
    return Map<String, dynamic>.from(decoded);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nombreEquipo)),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futuroJson,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final jsonMap = snapshot.data!;
          final detalle = DetalleEquipo.fromJson(jsonMap);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _buildUriEscudo().toString(),
                          width: 72, height: 72,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const SizedBox(
                            width: 72, height: 72, 
                            child: Center(child: Icon(Icons.broken_image, size: 40, color: Colors.grey)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.nombreEquipo,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text("Código: ${widget.codigoEquipo}",
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 12),

              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  title: const Text("Títulos"),
                  subtitle: Text(detalle.titulos),
                ),
              ),

              const SizedBox(height: 10),

              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  title: const Text("Estadio"),
                  subtitle: Text(detalle.estadio.isNotEmpty ? detalle.estadio : "Sin dato"),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'pantalla_detalle_equipo.dart';

class Equipo {
  final int teamId;
  final String teamName;
  final String teamAbbreviation;

  const Equipo({
    required this.teamId,
    required this.teamName,
    required this.teamAbbreviation,
  });

  String get codigo => teamAbbreviation.toLowerCase(); // CODI_EQUIP_minúscules

  factory Equipo.fromJson(Map<String, dynamic> json) {
    return Equipo(
      teamId: (json['team_id'] as num).toInt(),
      teamName: (json['team_name'] ?? '').toString(),
      teamAbbreviation: (json['team_abbreviation'] ?? '').toString(),
    );
  }
}

class PantallaLigas extends StatefulWidget {
  final String nombreDeporte;
  final String ligaPath;   // mlb, mls, ...
  final String archivoJson;

  const PantallaLigas({
    super.key,
    required this.nombreDeporte,
    required this.ligaPath,
    required this.archivoJson,
  });

  @override
  State<PantallaLigas> createState() => _PantallaLigasState();
}

class _PantallaLigasState extends State<PantallaLigas> {
  late Future<List<Equipo>> _futuro;

  static const String _base = 'https://www.vidalibarraquer.net/android/sports/';
  static const String _proxy = 'https://api.codetabs.com/v1/proxy?quest=';

  @override
  void initState() {
    super.initState();
    _futuro = _cargarEquipos();
  }

  Uri _buildUriListado() {
    final destino = '$_base${widget.archivoJson}';
    return Uri.parse('$_proxy$destino');
  }

  List<dynamic> _extraerLista(dynamic decoded) {
    if (decoded is List) return decoded;

    if (decoded is Map) {
      if (decoded['data'] is List) return decoded['data'] as List;
      for (final entry in decoded.entries) {
        if (entry.value is List) return entry.value as List;
      }
      throw Exception('JSON Map sin lista. Claves: ${decoded.keys.join(", ")}');
    }

    throw Exception('Formato JSON desconocido');
  }

  Future<void> _asegurarInternet() async {
    final ok = await InternetConnection().hasInternetAccess;
    if (!ok) {
      throw Exception('Sin Internet: revisa Wi‑Fi/datos móviles.');
    }
  }

  Future<List<Equipo>> _cargarEquipos() async {
    await _asegurarInternet();

    final res = await http.get(_buildUriListado());
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');

    final decoded = jsonDecode(res.body);
    final lista = _extraerLista(decoded);

    final equipos = lista
        .map((e) => Equipo.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    equipos.sort((a, b) => a.teamName.compareTo(b.teamName));
    return equipos;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nombreDeporte)),
      body: FutureBuilder<List<Equipo>>(
        future: _futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final equipos = snapshot.data!;
          if (equipos.isEmpty) return const Center(child: Text('Sin datos'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: equipos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final e = equipos[i];

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PantallaDetalleEquipo(
                        ligaPath: widget.ligaPath,
                        codigoEquipo: e.codigo, // ej: "ari"
                        nombreEquipo: e.teamName,
                      ),
                    ),
                  );
                },
                child: Card(
                  elevation: 1.5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          child: Text(e.teamAbbreviation.isNotEmpty ? e.teamAbbreviation[0] : '?'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.teamName,
                                style: Theme.of(context).textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text('Código: ${e.codigo}  •  ID: ${e.teamId}',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(e.teamAbbreviation,
                              style: Theme.of(context).textTheme.labelLarge),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

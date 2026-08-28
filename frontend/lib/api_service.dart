import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class SimResult {
  final List<List<double>> data;
  final double K, kEfectivo, fT, fH, fP;
  final double temp, hum, lluv;
  final int dias;
  final double P0;
  final String metodo;
  final Map<String, double> coefs;

  SimResult({
    required this.data, required this.K, required this.kEfectivo,
    required this.fT, required this.fH, required this.fP,
    this.coefs = const {}, required this.temp, required this.hum,
    required this.lluv, required this.dias, required this.P0,
    this.metodo = 'RK45 (Runge-Kutta 4(5))',
  });

  double get pFinal => data.last[1];
  double get pMax => data.fold(0.0, (m, r) => r[1] > m ? r[1] : m);
  double get porcK => (pFinal / K) * 100;

  int? get diaCritico {
    final umbral = K * 0.5;
    for (var r in data) {
      if (r[1] >= umbral) return r[0].toInt();
    }
    return null;
  }

  factory SimResult.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] as List;
    final data = rawData.map<List<double>>((r) =>
      [(r[0] as num).toDouble(), (r[1] as num).toDouble()]
    ).toList();
    
    Map<String, double> parsedCoefs = {};
    if (json['coefs'] != null && json['coefs'] is Map) {
      parsedCoefs = (json['coefs'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      );
    }
    
    return SimResult(
      data: data, K: (json['K'] as num).toDouble(),
      kEfectivo: (json['kEfectivo'] as num).toDouble(),
      fT: (json['fT'] as num).toDouble(),
      fH: (json['fH'] as num).toDouble(),
      fP: (json['fP'] as num).toDouble(),
      coefs: parsedCoefs,
      temp: (json['temp'] as num).toDouble(),
      hum: (json['hum'] as num).toDouble(),
      lluv: (json['lluv'] as num).toDouble(),
      dias: json['dias'] as int,
      P0: (json['P0'] as num).toDouble(),
      metodo: json['metodo'] as String? ?? 'Integrador Numérico RK45 (Runge-Kutta 4(5))',
    );
  }
}

class ApiService {
  static String get _base {
    if (kIsWeb) {
      final baseUri = Uri.base;
      // En modo desarrollo de Flutter (ej. puerto 50000+), conectar con Flask en puerto 5000
      if ((baseUri.host == 'localhost' || baseUri.host == '127.0.0.1') && baseUri.port != 5000) {
        return 'http://127.0.0.1:5000';
      }
      return '${baseUri.scheme}://${baseUri.host}:${baseUri.port}';
    }
    return 'http://127.0.0.1:5000';
  }

  static Future<SimResult> simularBarrenador({
    required double temp, required double hum, required double lluv,
    required double P0, required double K, required int dias,
  }) async {
    final response = await http.post(
      Uri.parse('$_base/api/barrenador_rk45'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'temp': temp, 'hum': hum, 'lluv': lluv,
        'P0': P0, 'K': K, 'dias': dias,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return SimResult.fromJson(data);
      }
      throw Exception(data['error'] ?? 'Error desconocido');
    }
    throw Exception('Error de servidor: ${response.statusCode}');
  }
}

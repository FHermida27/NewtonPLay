class Simulacion {
  final int idEscenario;
  final double? fuerza;
  final double? masa;
  final double? aceleracion;
  final double? coefFriccion;
  final String? resultado;
  final double? velocidad;
  final String fechaIso;

  Simulacion({
    required this.idEscenario,
    this.fuerza,
    this.masa,
    this.aceleracion,
    this.coefFriccion,
    this.resultado,
    this.velocidad,
    String? fechaIso,
  }) : fechaIso = fechaIso ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() {
    return {
      // ✅ usa camelCase (igual que en el backend)
      'idEscenario': idEscenario,
      'fuerza': fuerza,
      'masa': masa,
      'aceleracion': aceleracion,
      'coefFriccion': coefFriccion,
      'resultado': resultado,
      'velocidad': velocidad,
      'fecha': fechaIso,
    };
  }
}

// lib/src/models/escenario.dart
class Escenario {
  final int idEscenario;
  final String nombre;
  final String descripcion;
  final String tipo;
  final int estado;

  Escenario({
    required this.idEscenario,
    required this.nombre,
    required this.descripcion,
    required this.tipo,
    required this.estado,
  });

  factory Escenario.fromJson(Map<String, dynamic> json) {
    return Escenario(
      idEscenario:
          json['id_escenario'] is int
              ? json['id_escenario']
              : int.parse(json['id_escenario'].toString()),
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      tipo: json['tipo'] ?? '',
      estado:
          json['estado'] is int
              ? json['estado']
              : int.parse(json['estado'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'idEscenario': idEscenario,
    'nombre': nombre,
    'descripcion': descripcion,
    'tipo': tipo,
    'estado': estado,
  };
}

class RegistroCarga {
  final DateTime data;
  final double cargaKg;

  RegistroCarga({required this.data, required this.cargaKg});

  Map<String, dynamic> toMap() => {
        'data': data.toIso8601String(),
        'cargaKg': cargaKg,
      };

  factory RegistroCarga.fromMap(Map<String, dynamic> map) => RegistroCarga(
        data: DateTime.tryParse(map['data'] ?? '') ?? DateTime.now(),
        cargaKg: (map['cargaKg'] as num?)?.toDouble() ?? 0.0,
      );
}

class Exercicio {
  final String id;
  final String nome;
  final int series;
  final int repeticoes;
  double cargaKg;
  bool concluido;
  final List<RegistroCarga> historicoCargas;

  Exercicio({
    required this.id,
    required this.nome,
    required this.series,
    required this.repeticoes,
    required this.cargaKg,
    this.concluido = false,
    List<RegistroCarga>? historicoCargas,
  }) : historicoCargas = historicoCargas ??
            [RegistroCarga(data: DateTime.now(), cargaKg: cargaKg)];

  // Atualiza a carga atual e registra o novo ponto para o gráfico
  void registrarNovaCarga(double novaCarga) {
    cargaKg = novaCarga;
    historicoCargas.add(RegistroCarga(data: DateTime.now(), cargaKg: novaCarga));
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'series': series,
      'repeticoes': repeticoes,
      'cargaKg': cargaKg,
      'concluido': concluido,
      'historicoCargas': historicoCargas.map((h) => h.toMap()).toList(),
    };
  }

  factory Exercicio.fromMap(Map<String, dynamic> map) {
    final carga = (map['cargaKg'] as num?)?.toDouble() ?? 0.0;
    return Exercicio(
      id: map['id'] ?? '',
      nome: map['nome'] ?? '',
      series: map['series']?.toInt() ?? 0,
      repeticoes: map['repeticoes']?.toInt() ?? 0,
      cargaKg: carga,
      concluido: map['concluido'] ?? false,
      historicoCargas: (map['historicoCargas'] as List<dynamic>?)
              ?.map((item) => RegistroCarga.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [RegistroCarga(data: DateTime.now(), cargaKg: carga)],
    );
  }
}
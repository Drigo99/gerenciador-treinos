class Exercicio {
  final String id;
  final String nome;
  final int series;
  final int repeticoes;
  final double cargaKg;
  bool concluido;

  Exercicio({
    required this.id,
    required this.nome,
    required this.series,
    required this.repeticoes,
    required this.cargaKg,
    this.concluido = false,
  });

  // Converte o objeto Dart para Map (usado para salvar como JSON)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'series': series,
      'repeticoes': repeticoes,
      'cargaKg': cargaKg,
      'concluido': concluido,
    };
  }

  // Reconstrói o objeto Dart a partir de um Map lido do armazenamento
  factory Exercicio.fromMap(Map<String, dynamic> map) {
    return Exercicio(
      id: map['id'] ?? '',
      nome: map['nome'] ?? '',
      series: map['series']?.toInt() ?? 0,
      repeticoes: map['repeticoes']?.toInt() ?? 0,
      cargaKg: (map['cargaKg'] as num?)?.toDouble() ?? 0.0,
      concluido: map['concluido'] ?? false,
    );
  }
}
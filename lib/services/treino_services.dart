import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/treino.dart';

class TreinoService {
  // Chave única usada para armazenar a lista de treinos no dispositivo
  static const String _storageKey = 'lista_treinos_v1';

  // READ: Carrega todos os treinos salvos localmente
  Future<List<Treino>> listarTreinos() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dadosJson = prefs.getString(_storageKey);

    if (dadosJson == null || dadosJson.isEmpty) {
      return [];
    }

    final List<dynamic> listaDecodificada = jsonDecode(dadosJson);
    return listaDecodificada
        .map((item) => Treino.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  // Método interno privado para persistir a lista atualizada no disco
  Future<void> _salvarLista(List<Treino> treinos) async {
    final prefs = await SharedPreferences.getInstance();
    final List> listaMapas =
        treinos.map((treino) => treino.toMap()).toList();
    await prefs.setString(_storageKey, jsonEncode(listaMapas));
  }

  // CREATE: Adiciona um novo treino no início da lista
  Future<void> adicionarTreino(Treino novoTreino) async {
    final treinos = await listarTreinos();
    treinos.insert(0, novoTreino);
    await _salvarLista(treinos);
  }

  // UPDATE: Atualiza um treino existente (edição de dados ou status concluído)
  Future<void> atualizarTreino(Treino treinoAtualizado) async {
    final treinos = await listarTreinos();
    final index = treinos.indexWhere((t) => t.id == treinoAtualizado.id);

    if (index != -1) {
      treinos[index] = treinoAtualizado;
      await _salvarLista(treinos);
    }
  }

  // DELETE: Remove um treino pelo seu identificador
  Future<void> removerTreino(String id) async {
    final treinos = await listarTreinos();
    treinos.removeWhere((t) => t.id == id);
    await _salvarLista(treinos);
  }
}
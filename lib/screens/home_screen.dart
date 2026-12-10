import 'package:flutter/material.dart';
import '../models/treino.dart';
import '../services/treino_service.dart';
import '../widgets/treino_card.dart';
import 'evolucao_grafico_screen.dart';
import 'treino_execucao_screen.dart';
import 'treino_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _treinoService = TreinoService();
  final _buscaController = TextEditingController();

  List<Treino> _todosTreinos = [];
  String _grupoFiltro = 'Todos';
  String _termoBusca = '';
  bool _carregando = true;

  final List<String> _filtrosDisponiveis = [
    'Todos',
    'Peito',
    'Costas',
    'Pernas',
    'Ombros',
    'Braços',
    'Full Body',
  ];

  @override
  void initState() {
    super.initState();
    _carregarTreinos();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregarTreinos() async {
    setState(() => _carregando = true);
    try {
      final lista = await _treinoService.listarTreinos();
      if (!mounted) return;
      setState(() {
        _todosTreinos = lista;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao carregar treinos: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  List<Treino> get _treinosFiltrados {
    return _todosTreinos.where((treino) {
      final bateGrupo =
          _grupoFiltro == 'Todos' || treino.grupoMuscular == _grupoFiltro;
      final bateBusca = treino.titulo
          .toLowerCase()
          .contains(_termoBusca.trim().toLowerCase());
      return bateGrupo && bateBusca;
    }).toList();
  }

  Future<void> _confirmarExclusao(Treino treino) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Treino'),
        content: Text('Deseja realmente excluir "${treino.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _treinoService.removerTreino(treino.id);
      await _carregarTreinos();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Treino excluído com sucesso.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final listaExibida = _treinosFiltrados;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Treinos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.show_chart),
            tooltip: 'Gráfico de Evolução',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      EvolucaoGraficoScreen(treinos: _todosTreinos),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _buscaController,
              decoration: InputDecoration(
                hintText: 'Pesquisar treino por nome...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _termoBusca.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _buscaController.clear();
                          setState(() => _termoBusca = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (valor) => setState(() => _termoBusca = valor),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _filtrosDisponiveis.length,
              itemBuilder: (context, index) {
                final grupo = _filtrosDisponiveis[index];
                final selecionado = grupo == _grupoFiltro;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(grupo),
                    selected: selecionado,
                    onSelected: (_) => setState(() => _grupoFiltro = grupo),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : listaExibida.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Nenhum treino encontrado.\nToque no botão + para criar seu primeiro treino!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: listaExibida.length,
                        itemBuilder: (context, index) {
                          final treino = listaExibida[index];
                          return TreinoCard(
                            treino: treino,
                            onTap: () async {
                              final mudou = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TreinoExecucaoScreen(treino: treino),
                                ),
                              );
                              if (mudou == true) _carregarTreinos();
                            },
                            onEditar: () async {
                              final editou = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TreinoFormScreen(
                                      treinoParaEditar: treino),
                                ),
                              );
                              if (editou == true) _carregarTreinos();
                            },
                            onExcluir: () => _confirmarExclusao(treino),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final criou = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const TreinoFormScreen()),
          );
          if (criou == true) _carregarTreinos();
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo Treino'),
      ),
    );
  }
}
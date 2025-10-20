import 'dart:convert';
import 'dart:io';

// Classe que representa uma tarefa
class Tarefa {
  int id;
  String titulo;
  String descricao;
  bool concluida;

  Tarefa({
    required this.id,
    required this.titulo,
    this.descricao = '',
    this.concluida = false,
  });

  // Converter tarefa para mapa (para salvar em JSON)
  Map<String, dynamic> toMap() => {
        'id': id,
        'titulo': titulo,
        'descricao': descricao,
        'concluida': concluida,
      };

  // Criar tarefa a partir de um mapa JSON
  factory Tarefa.fromMap(Map<String, dynamic> map) {
    return Tarefa(
      id: map['id'],
      titulo: map['titulo'],
      descricao: map['descricao'] ?? '',
      concluida: map['concluida'] ?? false,
    );
  }
}

// Classe que gerencia todas as tarefas
class GerenciadorDeTarefas {
  List<Tarefa> tarefas = [];
  final String arquivo = 'tarefas.json';

  GerenciadorDeTarefas() {
    carregar();
  }

  void carregar() {
    try {
      final file = File(arquivo);
      if (file.existsSync()) {
        final conteudo = file.readAsStringSync();
        final dados = jsonDecode(conteudo) as List;
        tarefas = dados.map((d) => Tarefa.fromMap(d)).toList();
      }
    } catch (e) {
      stderr.writeln('Erro ao carregar tarefas: $e');
    }
  }

  void salvar() {
    try {
      final file = File(arquivo);
      final conteudo = jsonEncode(tarefas.map((t) => t.toMap()).toList());
      file.writeAsStringSync(conteudo);
    } catch (e) {
      stderr.writeln('Erro ao salvar tarefas: $e');
    }
  }

  void adicionar(String titulo, String descricao) {
    final id = tarefas.isEmpty ? 1 : tarefas.last.id + 1;
    final tarefa = Tarefa(id: id, titulo: titulo, descricao: descricao);
    tarefas.add(tarefa);
    salvar();
  }

  void listar() {
    if (tarefas.isEmpty) {
      print('Nenhuma tarefa cadastrada.');
      return;
    }

    for (var t in tarefas) {
      print(
          '[${t.id}] ${t.concluida ? "(✔)" : "( )"} ${t.titulo} — ${t.descricao}');
    }
  }

  bool editar(int id, {String? titulo, String? descricao}) {
    final tarefa = tarefas.firstWhere(
      (t) => t.id == id,
      orElse: () => Tarefa(id: -1, titulo: ''),
    );

    if (tarefa.id == -1) return false;

    if (titulo != null && titulo.isNotEmpty) tarefa.titulo = titulo;
    if (descricao != null) tarefa.descricao = descricao;
    salvar();
    return true;
  }

  bool excluir(int id) {
    final inicial = tarefas.length;
    tarefas.removeWhere((t) => t.id == id);
    salvar();
    return tarefas.length < inicial;
  }

  bool alternarConcluida(int id) {
    final tarefa = tarefas.firstWhere(
      (t) => t.id == id,
      orElse: () => Tarefa(id: -1, titulo: ''),
    );
    if (tarefa.id == -1) return false;
    tarefa.concluida = !tarefa.concluida;
    salvar();
    return true;
  }
}

void imprimirAjuda() {
  print('''
Uso: dart run task_manager.dart <comando> [argumentos]
Comandos:
  add "titulo" "descricao opcional"  - Adiciona nova tarefa
  list                              - Lista todas as tarefas
  edit <id> "novo titulo" "nova desc" - Edita uma tarefa
  delete <id>                       - Exclui tarefa
  toggle <id>                       - Marca/desmarca como concluída
  help                              - Mostra esta ajuda
''');
}

void main(List<String> args) {
  final ger = GerenciadorDeTarefas();

  if (args.isEmpty) {
    imprimirAjuda();
    exit(0);
  }

  switch (args[0]) {
    case 'add':
      if (args.length < 2) {
        stderr.writeln('Uso: add "titulo" "descricao opcional"');
        exit(1);
      }
      final titulo = args[1];
      final desc = args.length > 2 ? args.sublist(2).join(' ') : '';
      ger.adicionar(titulo, desc);
      print('Tarefa adicionada com sucesso!');
      break;

    case 'list':
      ger.listar();
      break;

    case 'edit':
      if (args.length < 3) {
        stderr.writeln('Uso: edit <id> "Novo título" "Nova descrição opcional"');
        exit(1);
      }
      final id = int.tryParse(args[1]);
      if (id == null) {
        stderr.writeln('ID inválido.');
        exit(1);
      }
      final novoTitulo = args[2] == '-' ? null : args[2];
      final novaDesc = args.length >= 4 ? (args[3] == '-' ? null : args.sublist(3).join(' ')) : null;
      final ok = ger.editar(id, titulo: novoTitulo, descricao: novaDesc);
      if (ok) print('Tarefa $id atualizada.');
      else stderr.writeln('Tarefa $id não encontrada.');
      break;

    case 'delete':
      if (args.length < 2) {
        stderr.writeln('Uso: delete <id>');
        exit(1);
      }
      final idDel = int.tryParse(args[1]);
      if (idDel == null) {
        stderr.writeln('ID inválido.');
        exit(1);
      }
      final removed = ger.excluir(idDel);
      if (removed) print('Tarefa $idDel excluída.');
      else stderr.writeln('Tarefa $idDel não encontrada.');
      break;

    case 'toggle':
      if (args.length < 2) {
        stderr.writeln('Uso: toggle <id>');
        exit(1);
      }
      final idT = int.tryParse(args[1]);
      if (idT == null) {
        stderr.writeln('ID inválido.');
        exit(1);
      }
      final ok = ger.alternarConcluida(idT);
      if (ok) print('Tarefa $idT alternada.');
      else stderr.writeln('Tarefa $idT não encontrada.');
      break;

    case 'help':
    default:
      imprimirAjuda();
  }
}

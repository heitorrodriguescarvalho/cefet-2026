import 'package:flutter/foundation.dart';

class JogoViewModel extends ChangeNotifier {
  static const List<List<int>> _combinacoesVencedoras = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  final List<String> _tabuleiro = List.filled(9, '');
  int _jogadorAtual = 1;
  int? _vencedor;
  bool _ehEmpate = false;

  List<String> get tabuleiro => List.unmodifiable(_tabuleiro);
  int get jogadorAtual => _jogadorAtual;
  String get simboloAtual => _jogadorAtual == 1 ? 'X' : 'O';
  int? get vencedor => _vencedor;
  bool get ehEmpate => _ehEmpate;
  bool get ehFimDeJogo => _vencedor != null || _ehEmpate;

  String get mensagemStatus {
    if (_vencedor != null) {
      return 'Jogador $_vencedor (${_jogadorAtual == 1 ? 'X' : 'O'}) Ganhou!';
    }
    if (_ehEmpate) {
      return 'Empate!';
    }
    return 'Jogador $_jogadorAtual ($simboloAtual)';
  }

  void jogar(int indice) {
    if (indice < 0 || indice >= _tabuleiro.length) return;
    if (ehFimDeJogo || _tabuleiro[indice].isNotEmpty) return;

    _tabuleiro[indice] = simboloAtual;

    if (_verificarVencedor(simboloAtual)) {
      _vencedor = _jogadorAtual;
    } else if (!_tabuleiro.contains('')) {
      _ehEmpate = true;
    } else {
      _jogadorAtual = _jogadorAtual == 1 ? 2 : 1;
    }

    notifyListeners();
  }

  void reiniciarJogo() {
    if (!ehFimDeJogo) return;

    _tabuleiro.fillRange(0, _tabuleiro.length, '');
    _jogadorAtual = 1;
    _vencedor = null;
    _ehEmpate = false;
    notifyListeners();
  }

  bool _verificarVencedor(String simbolo) {
    for (final combinacao in _combinacoesVencedoras) {
      if (_tabuleiro[combinacao[0]] == simbolo &&
          _tabuleiro[combinacao[1]] == simbolo &&
          _tabuleiro[combinacao[2]] == simbolo) {
        return true;
      }
    }
    return false;
  }
}

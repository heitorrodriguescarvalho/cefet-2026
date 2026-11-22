import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe/src/core/app.dart';
import 'package:tic_tac_toe/src/ui/views/jogo/widgets/celula_tabuleiro.dart';

void main() {
  testWidgets('Teste de fluxo do jogo da velha e tratamento de erros', (
    WidgetTester testador,
  ) async {
    await testador.pumpWidget(const App());

    expect(find.text('Jogador 1 (X)'), findsOneWidget);
    expect(find.text('Novo Jogo'), findsNothing);

    final celulas = find.byType(CelulaTabuleiroWidget);
    expect(celulas, findsNWidgets(9));

    // Jogador 1 joga na posição 0
    await testador.tap(celulas.at(0));
    await testador.pump();
    expect(find.text('Jogador 2 (O)'), findsOneWidget);

    // Erro do jogador: Jogador 2 tenta jogar na posição 0 (já ocupada)
    await testador.tap(celulas.at(0));
    await testador.pump();
    expect(find.text('Jogador 2 (O)'), findsOneWidget);

    // Jogador 2 joga na posição 3
    await testador.tap(celulas.at(3));
    await testador.pump();
    expect(find.text('Jogador 1 (X)'), findsOneWidget);

    // Jogador 1 joga na posição 1
    await testador.tap(celulas.at(1));
    await testador.pump();

    // Jogador 2 joga na posição 4
    await testador.tap(celulas.at(4));
    await testador.pump();

    // Jogador 1 joga na posição 2 e vence (0, 1, 2)
    await testador.tap(celulas.at(2));
    await testador.pump();

    expect(find.text('Jogador 1 (X) Ganhou!'), findsOneWidget);
    expect(find.text('Novo Jogo'), findsOneWidget);

    // Erro do jogador: Tentar jogar após o fim de jogo
    await testador.tap(celulas.at(5));
    await testador.pump();
    expect(find.text('Jogador 1 (X) Ganhou!'), findsOneWidget);

    // Iniciar um novo jogo
    await testador.tap(find.text('Novo Jogo'));
    await testador.pump();
    expect(find.text('Jogador 1 (X)'), findsOneWidget);
    expect(find.text('Novo Jogo'), findsNothing);
  });
}

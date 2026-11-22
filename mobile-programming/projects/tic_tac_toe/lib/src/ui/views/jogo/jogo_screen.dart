import 'package:flutter/material.dart';
import 'package:tic_tac_toe/src/ui/view_models/jogo_view_model.dart';
import 'package:tic_tac_toe/src/ui/views/jogo/widgets/celula_tabuleiro.dart';

class JogoScreen extends StatelessWidget {
  final JogoViewModel viewModel;

  const JogoScreen({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jogo da Velha'),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (contexto, _) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  viewModel.mensagemStatus,
                  style: Theme.of(contexto).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 9,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemBuilder: (contexto, indice) {
                        return CelulaTabuleiroWidget(
                          simbolo: viewModel.tabuleiro[indice],
                          aoClicar: () => viewModel.jogar(indice),
                        );
                      },
                    ),
                  ),
                ),
                if (viewModel.ehFimDeJogo)
                  ElevatedButton(
                    onPressed: viewModel.reiniciarJogo,
                    child: const Text('Novo Jogo'),
                  )
                else
                  const SizedBox(width: double.infinity, height: 50),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:tic_tac_toe/src/core/theme.dart';
import 'package:tic_tac_toe/src/ui/view_models/jogo_view_model.dart';
import 'package:tic_tac_toe/src/ui/views/jogo/jogo_screen.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final JogoViewModel _jogoViewModel;

  @override
  void initState() {
    super.initState();
    _jogoViewModel = JogoViewModel();
  }

  @override
  void dispose() {
    _jogoViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jogo da Velha',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.temaClaro,
      home: JogoScreen(viewModel: _jogoViewModel),
    );
  }
}

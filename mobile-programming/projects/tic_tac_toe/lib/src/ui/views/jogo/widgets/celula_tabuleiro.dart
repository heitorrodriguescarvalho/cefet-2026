import 'package:flutter/material.dart';
import 'package:tic_tac_toe/src/core/app_colors.dart';

class CelulaTabuleiroWidget extends StatelessWidget {
  final String simbolo;
  final VoidCallback aoClicar;

  const CelulaTabuleiroWidget({
    super.key,
    required this.simbolo,
    required this.aoClicar,
  });

  @override
  Widget build(BuildContext context) {
    final cor = simbolo == 'X' ? AppColors.jogadorUm : AppColors.jogadorDois;

    return InkWell(
      onTap: aoClicar,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.superficieBranca,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.bordaCinza, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          simbolo,
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: cor,
          ),
        ),
      ),
    );
  }
}

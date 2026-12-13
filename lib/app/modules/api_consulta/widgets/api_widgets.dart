import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projeto_atual/app/core/theme/app_colors.dart';
import 'package:projeto_atual/app/data/services/api_client.dart';

/// Rótulos em português para os valores que a API devolve.
String rotuloVinculo(String? valor) {
  switch (valor) {
    case 'mae':
      return 'Mãe';
    case 'pai':
      return 'Pai';
    case 'avo_f':
      return 'Avó';
    case 'avo_m':
      return 'Avô';
    case 'baba':
      return 'Babá';
    case 'tio_a':
      return 'Tio(a)';
    case 'outro':
      return 'Outro';
    default:
      return valor ?? '-';
  }
}

String rotuloAcesso(String? valor) {
  switch (valor) {
    case 'admin':
      return 'administrador';
    case 'editor':
      return 'editor';
    case 'viewer':
      return 'só visualiza';
    default:
      return valor ?? '-';
  }
}

/// Mostra o erro real da API: mensagem, código HTTP e URL chamada.
class ApiErroCard extends StatelessWidget {
  final ApiException erro;
  final VoidCallback onTentarDeNovo;

  const ApiErroCard({
    super.key,
    required this.erro,
    required this.onTentarDeNovo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.red),
              const SizedBox(width: 8),
              Text(
                erro.statusCode == null
                    ? 'Sem conexão'
                    : 'Erro ${erro.statusCode}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(erro.mensagem, style: GoogleFonts.poppins(fontSize: 14)),
          const SizedBox(height: 8),
          SelectableText(
            erro.url,
            style: GoogleFonts.robotoMono(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              onPressed: onTentarDeNovo,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar de novo'),
            ),
          ),
        ],
      ),
    );
  }
}

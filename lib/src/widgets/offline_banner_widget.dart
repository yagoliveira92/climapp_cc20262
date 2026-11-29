import 'package:flutter/material.dart';

/// Aviso exibido quando a tela mostra dados salvos localmente (modo offline).
class OfflineBannerWidget extends StatelessWidget {
  const OfflineBannerWidget({
    required this.lastSync,
    this.onRefresh,
    super.key,
  });

  final DateTime? lastSync;
  final VoidCallback? onRefresh;

  String _formatDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)} às ${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final DateTime? sync = lastSync;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.orangeAccent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: Colors.orangeAccent,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Modo offline',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  sync != null
                      ? 'Dados salvos em ${_formatDate(sync)}'
                      : 'Exibindo dados salvos neste aparelho',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          if (onRefresh != null)
            TextButton.icon(
              onPressed: onRefresh,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF7693FF),
              ),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Atualizar'),
            ),
        ],
      ),
    );
  }
}

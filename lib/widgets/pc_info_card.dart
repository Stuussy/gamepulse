import 'package:flutter/material.dart';
import '../models/user.dart';

class PcInfoCard extends StatelessWidget {
  final PcSpecs? pcSpecs;
  final VoidCallback? onEdit;

  const PcInfoCard({
    super.key,
    required this.pcSpecs,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (pcSpecs == null || (pcSpecs!.cpu.isEmpty && pcSpecs!.gpu.isEmpty)) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                Icons.computer,
                size: 64,
                color: colorScheme.primary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Характеристики ПК не заполнены',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Заполните характеристики для получения рекомендаций',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (onEdit != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Заполнить'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Мой ПК',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: onEdit,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSpecRow(
              context,
              icon: Icons.memory,
              label: 'CPU',
              value: pcSpecs!.cpu,
            ),
            const Divider(),
            _buildSpecRow(
              context,
              icon: Icons.videogame_asset,
              label: 'GPU',
              value: pcSpecs!.gpu,
            ),
            const Divider(),
            _buildSpecRow(
              context,
              icon: Icons.sd_storage,
              label: 'RAM',
              value: '${pcSpecs!.ram} GB',
            ),
            const Divider(),
            _buildSpecRow(
              context,
              icon: Icons.storage,
              label: 'Storage',
              value: pcSpecs!.storage,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: colorScheme.onPrimaryContainer,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? 'Не указано' : value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

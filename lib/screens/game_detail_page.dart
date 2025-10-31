import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/auth_provider.dart';
import '../models/game.dart';

class GameDetailPage extends StatefulWidget {
  final String gameId;

  const GameDetailPage({
    super.key,
    required this.gameId,
  });

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  Game? _game;
  GameCompatibility? _compatibility;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadGame();
  }

  Future<void> _loadGame() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final result = await authProvider.apiService.getGameById(widget.gameId);

    if (mounted) {
      if (result['success']) {
        setState(() {
          _game = result['game'];
          _compatibility = result['compatibility'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_game == null) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isFavorite = authProvider.isFavorite(_game!.id);

    final success = isFavorite
        ? await authProvider.removeFromFavorites(_game!.id)
        : await authProvider.addToFavorites(_game!.id);

    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite ? 'Удалено из избранного' : 'Добавлено в избранное',
          ),
        ),
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: colorScheme.error),
                      const SizedBox(height: 16),
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _loadGame,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : CustomScrollView(
                  slivers: [
                    // Шапка с изображением
                    SliverAppBar(
                      expandedHeight: 300,
                      pinned: true,
                      flexibleSpace: FlexibleSpaceBar(
                        title: Text(
                          _game!.title,
                          style: const TextStyle(
                            shadows: [
                              Shadow(
                                blurRadius: 10.0,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                        background: CachedNetworkImage(
                          imageUrl: _game!.image,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: colorScheme.surfaceVariant,
                          ),
                        ),
                      ),
                      actions: [
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            final isFavorite = authProvider.isFavorite(_game!.id);
                            return IconButton(
                              icon: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                              ),
                              onPressed: _toggleFavorite,
                            );
                          },
                        ),
                      ],
                    ),

                    // Контент
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Информация
                            _buildInfoRow(context),
                            const SizedBox(height: 16),

                            // Совместимость
                            if (_compatibility != null) ...[
                              _buildCompatibilityCard(context),
                              const SizedBox(height: 16),
                            ],

                            // Жанры
                            _buildGenresSection(context),
                            const SizedBox(height: 16),

                            // Описание
                            _buildDescriptionSection(context),
                            const SizedBox(height: 16),

                            // Системные требования
                            _buildRequirementsSection(context),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildInfoRow(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.star, color: Colors.amber, size: 20),
        const SizedBox(width: 4),
        Text(
          _game!.rating.toStringAsFixed(1),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(width: 16),
        Icon(Icons.business, size: 20),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            _game!.publisher,
            style: Theme.of(context).textTheme.bodyMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          _game!.releaseYear.toString(),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildCompatibilityCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    Color statusColor;
    IconData statusIcon;

    switch (_compatibility!.status) {
      case 'recommended':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'minimum':
        statusColor = Colors.orange;
        statusIcon = Icons.warning;
        break;
      default:
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
    }

    return Card(
      color: statusColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(statusIcon, color: statusColor, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _compatibility!.message,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (_compatibility!.canRun)
                        Text(
                          'Ожидаемый FPS: ${_compatibility!.estimatedFps}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenresSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Жанры',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _game!.genre.map((genre) {
            return Chip(label: Text(genre));
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Описание',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          _game!.description,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildRequirementsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Системные требования',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildRequirementCard(
                context,
                'Минимальные',
                _game!.requirements.min,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildRequirementCard(
                context,
                'Рекомендованные',
                _game!.requirements.rec,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRequirementCard(
    BuildContext context,
    String title,
    GameRequirements requirements,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            _buildReqRow('CPU', requirements.cpu),
            _buildReqRow('GPU', requirements.gpu),
            _buildReqRow('RAM', '${requirements.ram} GB'),
            _buildReqRow('Storage', requirements.storage),
          ],
        ),
      ),
    );
  }

  Widget _buildReqRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

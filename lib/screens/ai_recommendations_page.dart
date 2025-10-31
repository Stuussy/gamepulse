import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/game.dart';
import '../widgets/recommendation_tile.dart';
import 'game_detail_page.dart';

class AiRecommendationsPage extends StatefulWidget {
  const AiRecommendationsPage({super.key});

  @override
  State<AiRecommendationsPage> createState() => _AiRecommendationsPageState();
}

class _AiRecommendationsPageState extends State<AiRecommendationsPage> {
  List<Map<String, dynamic>> _recommendations = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final result = await authProvider.apiService.getAiRecommendations(limit: 10);

    if (mounted) {
      if (result['success']) {
        setState(() {
          _recommendations = List<Map<String, dynamic>>.from(result['recommendations']);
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

  Future<void> _getRandomRecommendation() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final result = await authProvider.apiService.getRandomRecommendation();

    if (mounted) {
      if (result['success']) {
        final game = result['game'] as Game;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => GameDetailPage(gameId: game.id),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Ошибка'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleLike(Game game) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final result = await authProvider.apiService.likeGame(game.id);

    if (mounted) {
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Добавлено в понравившиеся')),
        );
        // Перезагружаем рекомендации для обновления
        _loadRecommendations();
      }
    }
  }

  Future<void> _handleDislike(Game game) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final result = await authProvider.apiService.dislikeGame(game.id);

    if (mounted) {
      if (result['success']) {
        setState(() {
          _recommendations.removeWhere(
            (rec) => (rec['game'] as Game).id == game.id,
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Игра скрыта из рекомендаций')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ИИ-рекомендации'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRecommendations,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildError()
              : _buildRecommendations(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _getRandomRecommendation,
        icon: const Icon(Icons.shuffle),
        label: const Text('Случайная игра'),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loadRecommendations,
              child: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendations() {
    if (_recommendations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.auto_awesome,
                size: 64,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Рекомендации пока недоступны',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Добавьте игры в избранное, чтобы получить персональные рекомендации',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _getRandomRecommendation,
                icon: const Icon(Icons.shuffle),
                label: const Text('Случайная игра'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRecommendations,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _recommendations.length,
        itemBuilder: (context, index) {
          final recommendation = _recommendations[index];
          final game = recommendation['game'] as Game;
          final score = recommendation['score'] as int?;
          final reason = recommendation['reason'] as String?;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: RecommendationTile(
              game: game,
              score: score,
              reason: reason,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => GameDetailPage(gameId: game.id),
                  ),
                );
              },
              onLike: () => _handleLike(game),
              onDislike: () => _handleDislike(game),
            ),
          );
        },
      ),
    );
  }
}

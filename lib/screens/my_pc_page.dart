import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user.dart';
import '../widgets/pc_info_card.dart';
import 'upgrade_page.dart';

class MyPcPage extends StatefulWidget {
  const MyPcPage({super.key});

  @override
  State<MyPcPage> createState() => _MyPcPageState();
}

class _MyPcPageState extends State<MyPcPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _cpuController;
  late TextEditingController _gpuController;
  late TextEditingController _ramController;
  late TextEditingController _storageController;

  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final pcSpecs = authProvider.user?.pcSpecs;

    _cpuController = TextEditingController(text: pcSpecs?.cpu ?? '');
    _gpuController = TextEditingController(text: pcSpecs?.gpu ?? '');
    _ramController = TextEditingController(text: pcSpecs?.ram.toString() ?? '8');
    _storageController = TextEditingController(text: pcSpecs?.storage ?? '256GB SSD');
  }

  @override
  void dispose() {
    _cpuController.dispose();
    _gpuController.dispose();
    _ramController.dispose();
    _storageController.dispose();
    super.dispose();
  }

  Future<void> _saveSpecs() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final specs = PcSpecs(
      cpu: _cpuController.text.trim(),
      gpu: _gpuController.text.trim(),
      ram: int.tryParse(_ramController.text.trim()) ?? 8,
      storage: _storageController.text.trim(),
    );

    final success = await authProvider.updatePcSpecs(specs);

    if (mounted) {
      setState(() {
        _isSaving = false;
        _isEditing = false;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Характеристики сохранены')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ошибка сохранения'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мой ПК'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final pcSpecs = authProvider.user?.pcSpecs;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_isEditing) ...[
                  // Отображение характеристик
                  PcInfoCard(
                    pcSpecs: pcSpecs,
                    onEdit: () {
                      setState(() {
                        _isEditing = true;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Кнопки действий
                  if (pcSpecs != null && pcSpecs.gpu.isNotEmpty) ...[
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const UpgradePage()),
                        );
                      },
                      icon: const Icon(Icons.upgrade),
                      label: const Text('Рекомендовать апгрейд'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: _loadCompatibleGames,
                      icon: const Icon(Icons.games),
                      label: const Text('Проверить совместимые игры'),
                    ),
                  ],
                ] else ...[
                  // Форма редактирования
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Характеристики ПК',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 16),

                            // CPU
                            TextFormField(
                              controller: _cpuController,
                              decoration: const InputDecoration(
                                labelText: 'CPU',
                                hintText: 'Например: Intel Core i5-10400',
                                prefixIcon: Icon(Icons.memory),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Введите процессор';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // GPU
                            TextFormField(
                              controller: _gpuController,
                              decoration: const InputDecoration(
                                labelText: 'GPU',
                                hintText: 'Например: NVIDIA GTX 1060',
                                prefixIcon: Icon(Icons.videogame_asset),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Введите видеокарту';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // RAM
                            TextFormField(
                              controller: _ramController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'RAM (GB)',
                                hintText: '8, 16, 32...',
                                prefixIcon: Icon(Icons.sd_storage),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Введите объем RAM';
                                }
                                final ram = int.tryParse(value);
                                if (ram == null || ram <= 0) {
                                  return 'Введите корректное число';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Storage
                            TextFormField(
                              controller: _storageController,
                              decoration: const InputDecoration(
                                labelText: 'Storage',
                                hintText: 'Например: 512GB SSD',
                                prefixIcon: Icon(Icons.storage),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Введите накопитель';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            // Кнопки
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _isSaving
                                        ? null
                                        : () {
                                            setState(() {
                                              _isEditing = false;
                                            });
                                          },
                                    child: const Text('Отмена'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: FilledButton(
                                    onPressed: _isSaving ? null : _saveSpecs,
                                    child: _isSaving
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text('Сохранить'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _loadCompatibleGames() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final result = await authProvider.apiService.getCompatibleGames();

    if (mounted) {
      if (result['success']) {
        final games = result['games'];
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Совместимые игры'),
            content: Text('Найдено ${games.length} совместимых игр'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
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
}

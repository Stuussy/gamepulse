const Game = require('../models/Game');
const User = require('../models/User');

// Функция для оценки производительности GPU (упрощенная)
const getGpuScore = (gpu) => {
  const gpuScores = {
    // NVIDIA
    'GTX 1050': 50,
    'GTX 1050 Ti': 55,
    'GTX 1060': 65,
    'GTX 1070': 75,
    'GTX 1080': 85,
    'RTX 2060': 90,
    'RTX 2070': 95,
    'RTX 2080': 100,
    'RTX 3060': 105,
    'RTX 3070': 115,
    'RTX 3080': 125,
    'RTX 3090': 135,
    'RTX 4060': 110,
    'RTX 4070': 120,
    'RTX 4080': 130,
    'RTX 4090': 145,
    // AMD
    'RX 580': 60,
    'RX 5700': 85,
    'RX 6600': 95,
    'RX 6700': 105,
    'RX 6800': 115,
    'RX 6900': 125,
    'RX 7600': 100,
    'RX 7700': 110,
    'RX 7800': 120,
    'RX 7900': 130
  };

  // Поиск по части строки
  for (const [key, value] of Object.entries(gpuScores)) {
    if (gpu.toUpperCase().includes(key.toUpperCase())) {
      return value;
    }
  }

  return 40; // Базовое значение для неизвестной GPU
};

// Функция для оценки производительности CPU (упрощенная)
const getCpuScore = (cpu) => {
  const cpuScores = {
    'i3': 40,
    'i5': 60,
    'i7': 80,
    'i9': 95,
    'Ryzen 3': 45,
    'Ryzen 5': 65,
    'Ryzen 7': 85,
    'Ryzen 9': 100
  };

  for (const [key, value] of Object.entries(cpuScores)) {
    if (cpu.includes(key)) {
      return value;
    }
  }

  return 35; // Базовое значение для неизвестного CPU
};

// Расчет совместимости и ожидаемого FPS
const calculateCompatibility = (userSpecs, gameRequirements) => {
  const userGpuScore = getGpuScore(userSpecs.gpu || '');
  const userCpuScore = getCpuScore(userSpecs.cpu || '');
  const userRam = userSpecs.ram || 8;

  const minGpuScore = getGpuScore(gameRequirements.min.gpu);
  const minCpuScore = getCpuScore(gameRequirements.min.cpu);
  const minRam = gameRequirements.min.ram;

  const recGpuScore = getGpuScore(gameRequirements.rec.gpu);
  const recCpuScore = getCpuScore(gameRequirements.rec.cpu);
  const recRam = gameRequirements.rec.ram;

  // Проверка соответствия минимальным требованиям
  if (userGpuScore < minGpuScore || userCpuScore < minCpuScore || userRam < minRam) {
    return {
      status: 'not_compatible',
      message: 'Не идёт',
      estimatedFps: 0,
      quality: 'unplayable'
    };
  }

  // Проверка соответствия рекомендованным требованиям
  if (userGpuScore >= recGpuScore && userCpuScore >= recCpuScore && userRam >= recRam) {
    return {
      status: 'recommended',
      message: 'Идёт на вашем ПК',
      estimatedFps: 80,
      quality: 'high'
    };
  }

  // Частичная совместимость
  return {
    status: 'minimum',
    message: 'Можно запустить на низких настройках',
    estimatedFps: 35,
    quality: 'low'
  };
};

// Получить все игры
exports.getAllGames = async (req, res) => {
  try {
    const { search, genre, limit = 50, skip = 0 } = req.query;
    const query = {};

    // Поиск по тексту
    if (search) {
      query.$or = [
        { title: { $regex: search, $options: 'i' } },
        { tags: { $regex: search, $options: 'i' } }
      ];
    }

    // Фильтр по жанру
    if (genre) {
      query.genre = { $in: [genre] };
    }

    const games = await Game.find(query)
      .limit(parseInt(limit))
      .skip(parseInt(skip))
      .sort({ rating: -1, createdAt: -1 });

    const total = await Game.countDocuments(query);

    res.json({
      success: true,
      games,
      total,
      hasMore: total > parseInt(skip) + games.length
    });
  } catch (error) {
    console.error('Ошибка получения игр:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Получить игру по ID
exports.getGameById = async (req, res) => {
  try {
    const { id } = req.params;
    const game = await Game.findById(id);

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Игра не найдена'
      });
    }

    // Если пользователь авторизован, проверяем совместимость
    let compatibility = null;
    if (req.userId) {
      const user = await User.findById(req.userId);
      if (user && user.pcSpecs) {
        compatibility = calculateCompatibility(user.pcSpecs, game.requirements);
      }
    }

    res.json({
      success: true,
      game,
      compatibility
    });
  } catch (error) {
    console.error('Ошибка получения игры:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Получить совместимые игры
exports.getCompatibleGames = async (req, res) => {
  try {
    const user = await User.findById(req.userId);
    if (!user || !user.pcSpecs || !user.pcSpecs.gpu) {
      return res.status(400).json({
        success: false,
        message: 'Сначала заполните характеристики ПК'
      });
    }

    const allGames = await Game.find();
    const compatibleGames = [];

    for (const game of allGames) {
      const compatibility = calculateCompatibility(user.pcSpecs, game.requirements);
      if (compatibility.status !== 'not_compatible') {
        compatibleGames.push({
          ...game.toObject(),
          compatibility
        });
      }
    }

    // Сортировка по рейтингу
    compatibleGames.sort((a, b) => b.rating - a.rating);

    res.json({
      success: true,
      games: compatibleGames,
      total: compatibleGames.length
    });
  } catch (error) {
    console.error('Ошибка получения совместимых игр:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Создать игру (для тестирования / админки в будущем)
exports.createGame = async (req, res) => {
  try {
    const gameData = req.body;
    const game = new Game(gameData);
    await game.save();

    res.status(201).json({
      success: true,
      message: 'Игра создана',
      game
    });
  } catch (error) {
    console.error('Ошибка создания игры:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

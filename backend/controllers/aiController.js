const Game = require('../models/Game');
const User = require('../models/User');

// Функция для расчета оценки совместимости (0-100)
const calculateCompatibilityScore = (userSpecs, gameRequirements) => {
  const getGpuScore = (gpu) => {
    const scores = {
      'GTX 1050': 50, 'GTX 1060': 65, 'GTX 1070': 75, 'GTX 1080': 85,
      'RTX 2060': 90, 'RTX 2070': 95, 'RTX 2080': 100,
      'RTX 3060': 105, 'RTX 3070': 115, 'RTX 3080': 125, 'RTX 3090': 135,
      'RTX 4060': 110, 'RTX 4070': 120, 'RTX 4080': 130, 'RTX 4090': 145,
      'RX 580': 60, 'RX 5700': 85, 'RX 6600': 95, 'RX 6700': 105,
      'RX 6800': 115, 'RX 6900': 125, 'RX 7600': 100, 'RX 7700': 110,
      'RX 7800': 120, 'RX 7900': 130
    };
    for (const [key, value] of Object.entries(scores)) {
      if (gpu.toUpperCase().includes(key.toUpperCase())) return value;
    }
    return 40;
  };

  const userGpuScore = getGpuScore(userSpecs.gpu || '');
  const reqGpuScore = getGpuScore(gameRequirements.rec.gpu);
  const userRam = userSpecs.ram || 8;
  const reqRam = gameRequirements.rec.ram;

  const gpuRatio = userGpuScore / reqGpuScore;
  const ramRatio = userRam / reqRam;

  return Math.min(100, ((gpuRatio + ramRatio) / 2) * 100);
};

// Получить ИИ-рекомендации игр
exports.getAiRecommendations = async (req, res) => {
  try {
    const user = await User.findById(req.userId)
      .populate('preferences.likedGames', 'genre tags')
      .populate('preferences.dislikedGames', 'genre tags')
      .populate('favorites', 'genre tags');

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    // Сбор предпочтений пользователя
    const likedGenres = new Set();
    const dislikedGenres = new Set();

    // Анализ избранных игр
    if (user.favorites && user.favorites.length > 0) {
      user.favorites.forEach(game => {
        if (game.genre) {
          game.genre.forEach(g => likedGenres.add(g));
        }
      });
    }

    // Анализ лайкнутых игр
    if (user.preferences.likedGames) {
      user.preferences.likedGames.forEach(game => {
        if (game.genre) {
          game.genre.forEach(g => likedGenres.add(g));
        }
      });
    }

    // Анализ дизлайкнутых игр
    if (user.preferences.dislikedGames) {
      user.preferences.dislikedGames.forEach(game => {
        if (game.genre) {
          game.genre.forEach(g => dislikedGenres.add(g));
        }
      });
    }

    // Получение всех игр
    const allGames = await Game.find();
    const recommendedGames = [];

    for (const game of allGames) {
      // Пропускаем игры, которые уже в избранном
      if (user.favorites.some(fav => fav._id.toString() === game._id.toString())) {
        continue;
      }

      // Пропускаем дизлайкнутые игры
      if (user.preferences.dislikedGames &&
          user.preferences.dislikedGames.some(d => d._id.toString() === game._id.toString())) {
        continue;
      }

      let score = game.rating * 10; // Базовый рейтинг игры

      // Бонус за совпадение жанров
      if (game.genre) {
        game.genre.forEach(g => {
          if (likedGenres.has(g)) score += 20;
          if (dislikedGenres.has(g)) score -= 30;
        });
      }

      // Бонус за совместимость с ПК
      if (user.pcSpecs && user.pcSpecs.gpu) {
        const compatibilityScore = calculateCompatibilityScore(user.pcSpecs, game.requirements);
        score += compatibilityScore * 0.3;
      }

      // Бонус за новые игры
      const yearsSinceRelease = new Date().getFullYear() - game.releaseYear;
      if (yearsSinceRelease <= 1) score += 10;
      else if (yearsSinceRelease <= 3) score += 5;

      if (score > 50) {
        recommendedGames.push({
          game,
          score: Math.round(score),
          reason: generateRecommendationReason(game, user, likedGenres)
        });
      }
    }

    // Сортировка по оценке
    recommendedGames.sort((a, b) => b.score - a.score);

    // Ограничение количества рекомендаций
    const limit = parseInt(req.query.limit) || 10;
    const recommendations = recommendedGames.slice(0, limit);

    res.json({
      success: true,
      recommendations,
      total: recommendations.length
    });
  } catch (error) {
    console.error('Ошибка получения ИИ-рекомендаций:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Генерация причины рекомендации
function generateRecommendationReason(game, user, likedGenres) {
  const reasons = [];

  // Проверка жанров
  if (game.genre) {
    const matchingGenres = game.genre.filter(g => likedGenres.has(g));
    if (matchingGenres.length > 0) {
      reasons.push(`Вам нравится жанр ${matchingGenres.join(', ')}`);
    }
  }

  // Проверка рейтинга
  if (game.rating >= 8.5) {
    reasons.push('Высокий рейтинг');
  }

  // Проверка новизны
  const currentYear = new Date().getFullYear();
  if (game.releaseYear === currentYear) {
    reasons.push('Новинка этого года');
  } else if (game.releaseYear === currentYear - 1) {
    reasons.push('Недавний релиз');
  }

  // Проверка совместимости
  if (user.pcSpecs && user.pcSpecs.gpu) {
    const compatScore = calculateCompatibilityScore(user.pcSpecs, game.requirements);
    if (compatScore >= 80) {
      reasons.push('Идёт на вашем ПК');
    }
  }

  return reasons.length > 0 ? reasons.join(' • ') : 'Рекомендовано для вас';
}

// Получить случайную рекомендацию
exports.getRandomRecommendation = async (req, res) => {
  try {
    const user = await User.findById(req.userId);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    // Получаем все игры, исключая уже избранные
    const excludeIds = user.favorites || [];
    const games = await Game.find({
      _id: { $nin: excludeIds }
    });

    if (games.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Нет доступных игр для рекомендации'
      });
    }

    // Выбираем случайную игру
    const randomGame = games[Math.floor(Math.random() * games.length)];

    // Расчет совместимости, если заполнены характеристики ПК
    let compatibility = null;
    if (user.pcSpecs && user.pcSpecs.gpu) {
      const compatScore = calculateCompatibilityScore(user.pcSpecs, randomGame.requirements);
      compatibility = {
        score: compatScore,
        canRun: compatScore >= 60
      };
    }

    res.json({
      success: true,
      game: randomGame,
      compatibility
    });
  } catch (error) {
    console.error('Ошибка получения случайной рекомендации:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Лайкнуть игру
exports.likeGame = async (req, res) => {
  try {
    const { gameId } = req.body;

    const user = await User.findById(req.userId);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    // Проверка существования игры
    const game = await Game.findById(gameId);
    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Игра не найдена'
      });
    }

    // Удаление из дизлайков, если там есть
    user.preferences.dislikedGames = user.preferences.dislikedGames.filter(
      id => id.toString() !== gameId
    );

    // Добавление в лайки, если еще нет
    if (!user.preferences.likedGames.includes(gameId)) {
      user.preferences.likedGames.push(gameId);
    }

    await user.save();

    res.json({
      success: true,
      message: 'Игра добавлена в понравившиеся'
    });
  } catch (error) {
    console.error('Ошибка лайка игры:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Дизлайкнуть игру
exports.dislikeGame = async (req, res) => {
  try {
    const { gameId } = req.body;

    const user = await User.findById(req.userId);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    // Проверка существования игры
    const game = await Game.findById(gameId);
    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Игра не найдена'
      });
    }

    // Удаление из лайков, если там есть
    user.preferences.likedGames = user.preferences.likedGames.filter(
      id => id.toString() !== gameId
    );

    // Добавление в дизлайки, если еще нет
    if (!user.preferences.dislikedGames.includes(gameId)) {
      user.preferences.dislikedGames.push(gameId);
    }

    await user.save();

    res.json({
      success: true,
      message: 'Игра добавлена в непонравившиеся'
    });
  } catch (error) {
    console.error('Ошибка дизлайка игры:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

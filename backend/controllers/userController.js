const User = require('../models/User');
const Game = require('../models/Game');

// Получить профиль текущего пользователя
exports.getProfile = async (req, res) => {
  try {
    const user = await User.findById(req.userId)
      .populate('favorites', 'title image genre rating')
      .populate('viewHistory.gameId', 'title image genre');

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    res.json({
      success: true,
      user: user.toJSON()
    });
  } catch (error) {
    console.error('Ошибка получения профиля:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Обновить профиль пользователя
exports.updateProfile = async (req, res) => {
  try {
    const { name, avatar } = req.body;
    const updates = {};

    if (name) updates.name = name;
    if (avatar) updates.avatar = avatar;

    const user = await User.findByIdAndUpdate(
      req.userId,
      { $set: updates },
      { new: true, runValidators: true }
    );

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    res.json({
      success: true,
      message: 'Профиль обновлен',
      user: user.toJSON()
    });
  } catch (error) {
    console.error('Ошибка обновления профиля:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Сохранить или обновить конфигурацию ПК
exports.updatePcSpecs = async (req, res) => {
  try {
    const { cpu, gpu, ram, storage } = req.body;

    const user = await User.findByIdAndUpdate(
      req.userId,
      {
        $set: {
          'pcSpecs.cpu': cpu || '',
          'pcSpecs.gpu': gpu || '',
          'pcSpecs.ram': ram || 8,
          'pcSpecs.storage': storage || '256GB SSD'
        }
      },
      { new: true, runValidators: true }
    );

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    res.json({
      success: true,
      message: 'Характеристики ПК обновлены',
      pcSpecs: user.pcSpecs
    });
  } catch (error) {
    console.error('Ошибка обновления характеристик ПК:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Добавить игру в избранное
exports.addToFavorites = async (req, res) => {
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

    // Проверка, что игра еще не в избранном
    if (user.favorites.includes(gameId)) {
      return res.status(400).json({
        success: false,
        message: 'Игра уже в избранном'
      });
    }

    user.favorites.push(gameId);
    await user.save();

    res.json({
      success: true,
      message: 'Игра добавлена в избранное',
      favorites: user.favorites
    });
  } catch (error) {
    console.error('Ошибка добавления в избранное:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Удалить игру из избранного
exports.removeFromFavorites = async (req, res) => {
  try {
    const { gameId } = req.params;

    const user = await User.findByIdAndUpdate(
      req.userId,
      { $pull: { favorites: gameId } },
      { new: true }
    );

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    res.json({
      success: true,
      message: 'Игра удалена из избранного',
      favorites: user.favorites
    });
  } catch (error) {
    console.error('Ошибка удаления из избранного:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Добавить игру в историю просмотров
exports.addToViewHistory = async (req, res) => {
  try {
    const { gameId } = req.body;

    const user = await User.findById(req.userId);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    // Удаление старой записи о просмотре этой игры (если есть)
    user.viewHistory = user.viewHistory.filter(
      item => item.gameId.toString() !== gameId
    );

    // Добавление новой записи в начало
    user.viewHistory.unshift({
      gameId,
      viewedAt: new Date()
    });

    // Ограничение истории просмотров (последние 50 игр)
    if (user.viewHistory.length > 50) {
      user.viewHistory = user.viewHistory.slice(0, 50);
    }

    await user.save();

    res.json({
      success: true,
      message: 'История просмотров обновлена'
    });
  } catch (error) {
    console.error('Ошибка обновления истории просмотров:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Обновить тему
exports.updateTheme = async (req, res) => {
  try {
    const { theme } = req.body;

    if (!['light', 'dark'].includes(theme)) {
      return res.status(400).json({
        success: false,
        message: 'Неверное значение темы'
      });
    }

    const user = await User.findByIdAndUpdate(
      req.userId,
      { $set: { 'preferences.theme': theme } },
      { new: true }
    );

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Пользователь не найден'
      });
    }

    res.json({
      success: true,
      message: 'Тема обновлена',
      theme: user.preferences.theme
    });
  } catch (error) {
    console.error('Ошибка обновления темы:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

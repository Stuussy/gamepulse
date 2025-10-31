const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');
const { authMiddleware } = require('../middlewares/authMiddleware');

// Все маршруты требуют авторизации
router.use(authMiddleware);

// GET /api/users/me - Получить профиль
router.get('/me', userController.getProfile);

// PUT /api/users/profile - Обновить профиль
router.put('/profile', userController.updateProfile);

// PUT /api/users/pc - Обновить характеристики ПК
router.put('/pc', userController.updatePcSpecs);

// POST /api/users/favorites - Добавить в избранное
router.post('/favorites', userController.addToFavorites);

// DELETE /api/users/favorites/:gameId - Удалить из избранного
router.delete('/favorites/:gameId', userController.removeFromFavorites);

// POST /api/users/view-history - Добавить в историю просмотров
router.post('/view-history', userController.addToViewHistory);

// PUT /api/users/theme - Обновить тему
router.put('/theme', userController.updateTheme);

module.exports = router;

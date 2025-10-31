const express = require('express');
const router = express.Router();
const gameController = require('../controllers/gameController');
const { authMiddleware, optionalAuthMiddleware } = require('../middlewares/authMiddleware');

// GET /api/games - Получить все игры (с опциональной авторизацией)
router.get('/', optionalAuthMiddleware, gameController.getAllGames);

// GET /api/games/compatible - Получить совместимые игры (требует авторизации)
router.get('/compatible', authMiddleware, gameController.getCompatibleGames);

// GET /api/games/:id - Получить игру по ID (с опциональной авторизацией)
router.get('/:id', optionalAuthMiddleware, gameController.getGameById);

// POST /api/games - Создать игру (для тестирования)
router.post('/', gameController.createGame);

module.exports = router;

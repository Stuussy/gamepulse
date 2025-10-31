const express = require('express');
const router = express.Router();
const aiController = require('../controllers/aiController');
const { authMiddleware } = require('../middlewares/authMiddleware');

// Все маршруты требуют авторизации
router.use(authMiddleware);

// POST /api/ai/recommendations - Получить ИИ-рекомендации
router.post('/recommendations', aiController.getAiRecommendations);

// GET /api/ai/random - Получить случайную рекомендацию
router.get('/random', aiController.getRandomRecommendation);

// POST /api/ai/like - Лайкнуть игру
router.post('/like', aiController.likeGame);

// POST /api/ai/dislike - Дизлайкнуть игру
router.post('/dislike', aiController.dislikeGame);

module.exports = router;

const express = require('express');
const router = express.Router();
const upgradeController = require('../controllers/upgradeController');
const { authMiddleware } = require('../middlewares/authMiddleware');

// Все маршруты требуют авторизации
router.use(authMiddleware);

// GET /api/upgrades/analysis - Получить полный анализ системы
router.get('/analysis', upgradeController.getSystemAnalysis);

// GET /api/upgrades/:component - Получить рекомендации для компонента (CPU/GPU/RAM/STORAGE)
router.get('/:component', upgradeController.getUpgradeRecommendation);

// POST /api/upgrades - Создать рекомендацию (для админки в будущем)
router.post('/', upgradeController.createUpgradeRecommendation);

module.exports = router;

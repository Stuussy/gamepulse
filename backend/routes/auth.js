const express = require('express');
const router = express.Router();
const { body } = require('express-validator');
const authController = require('../controllers/authController');
const { authMiddleware } = require('../middlewares/authMiddleware');

// Валидация для регистрации
const registerValidation = [
  body('name').trim().notEmpty().withMessage('Имя обязательно'),
  body('email').isEmail().withMessage('Неверный формат email'),
  body('password')
    .isLength({ min: 6 })
    .withMessage('Пароль должен содержать минимум 6 символов')
];

// Валидация для входа
const loginValidation = [
  body('email').isEmail().withMessage('Неверный формат email'),
  body('password').notEmpty().withMessage('Пароль обязателен')
];

// POST /api/auth/register - Регистрация
router.post('/register', registerValidation, authController.register);

// POST /api/auth/login - Вход
router.post('/login', loginValidation, authController.login);

// GET /api/auth/verify - Проверка токена
router.get('/verify', authMiddleware, authController.verifyToken);

module.exports = router;

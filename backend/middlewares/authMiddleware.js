const jwt = require('jsonwebtoken');

// Middleware для проверки JWT токена
const authMiddleware = (req, res, next) => {
  try {
    // Получение токена из заголовка
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        success: false,
        message: 'Токен не предоставлен'
      });
    }

    const token = authHeader.substring(7); // Убираем "Bearer "

    // Проверка токена
    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'default_secret');
    req.userId = decoded.userId;
    req.userEmail = decoded.email;

    next();
  } catch (error) {
    if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({
        success: false,
        message: 'Неверный токен'
      });
    }
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({
        success: false,
        message: 'Токен истек'
      });
    }
    return res.status(500).json({
      success: false,
      message: 'Ошибка проверки токена'
    });
  }
};

// Опциональный middleware - не требует авторизации, но добавляет userId если есть токен
const optionalAuthMiddleware = (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;

    if (authHeader && authHeader.startsWith('Bearer ')) {
      const token = authHeader.substring(7);
      const decoded = jwt.verify(token, process.env.JWT_SECRET || 'default_secret');
      req.userId = decoded.userId;
      req.userEmail = decoded.email;
    }
  } catch (error) {
    // Игнорируем ошибки - это опциональная авторизация
  }

  next();
};

module.exports = { authMiddleware, optionalAuthMiddleware };

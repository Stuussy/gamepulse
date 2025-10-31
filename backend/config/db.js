const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    const mongoURI = process.env.MONGODB_URI || 'mongodb://localhost:27017/gamepulse';

    await mongoose.connect(mongoURI, {
      useNewUrlParser: true,
      useUnifiedTopology: true
    });

    console.log('✅ MongoDB подключена успешно');
    console.log(`📊 База данных: ${mongoose.connection.name}`);
  } catch (error) {
    console.error('❌ Ошибка подключения к MongoDB:', error.message);
    process.exit(1);
  }
};

// Обработка событий подключения
mongoose.connection.on('connected', () => {
  console.log('🔗 Mongoose подключен к MongoDB');
});

mongoose.connection.on('error', (err) => {
  console.error('❌ Ошибка Mongoose:', err);
});

mongoose.connection.on('disconnected', () => {
  console.log('🔌 Mongoose отключен от MongoDB');
});

// Graceful shutdown
process.on('SIGINT', async () => {
  await mongoose.connection.close();
  console.log('🛑 MongoDB соединение закрыто через завершение приложения');
  process.exit(0);
});

module.exports = connectDB;

require('dotenv').config();
const mongoose = require('mongoose');
const Game = require('./models/Game');
const UpgradeRecommendation = require('./models/UpgradeRecommendation');

const connectDB = async () => {
  try {
    await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/gamepulse');
    console.log('✅ MongoDB подключена');
  } catch (error) {
    console.error('❌ Ошибка подключения:', error.message);
    process.exit(1);
  }
};

const gamesData = [
  {
    title: 'Cyberpunk 2077',
    genre: ['RPG', 'Action', 'Open World'],
    publisher: 'CD Projekt Red',
    releaseYear: 2020,
    description: 'Киберпанк 2077 - это ролевая игра с открытым миром, действие которой происходит в Найт-Сити, мегаполисе, жители которого одержимы властью, гламуром и модификацией тела.',
    image: 'https://via.placeholder.com/400x600/e60073/fff?text=Cyberpunk+2077',
    trailerUrl: 'https://www.youtube.com/watch?v=8X2kIfS6fb8',
    requirements: {
      min: { cpu: 'Intel Core i5-3570K', gpu: 'GTX 780', ram: 8, storage: '70GB' },
      rec: { cpu: 'Intel Core i7-4790', gpu: 'GTX 1060', ram: 12, storage: '70GB SSD' }
    },
    avgFps: { low: 35, medium: 55, high: 90 },
    rating: 8.1,
    tags: ['RPG', 'Sci-fi', 'Open World', 'Story Rich']
  },
  {
    title: 'The Witcher 3: Wild Hunt',
    genre: ['RPG', 'Action', 'Fantasy'],
    publisher: 'CD Projekt Red',
    releaseYear: 2015,
    description: 'Погрузитесь в эпическое фэнтези с открытым миром. Станьте профессиональным охотником на чудовищ.',
    image: 'https://via.placeholder.com/400x600/8b0000/fff?text=Witcher+3',
    trailerUrl: 'https://www.youtube.com/watch?v=c0i88t0Kacs',
    requirements: {
      min: { cpu: 'Intel Core i5-2500K', gpu: 'GTX 660', ram: 6, storage: '50GB' },
      rec: { cpu: 'Intel Core i7-3770', gpu: 'GTX 770', ram: 8, storage: '50GB' }
    },
    avgFps: { low: 45, medium: 70, high: 120 },
    rating: 9.8,
    tags: ['RPG', 'Fantasy', 'Story Rich', 'Open World']
  },
  {
    title: 'Red Dead Redemption 2',
    genre: ['Action', 'Adventure', 'Open World'],
    publisher: 'Rockstar Games',
    releaseYear: 2019,
    description: 'Америка, 1899 год. Эра дикого запада близится к закату. После неудачного ограбления в городе Блэкуотер банда Датча Ван дер Линде вынуждена бежать.',
    image: 'https://via.placeholder.com/400x600/8b4513/fff?text=RDR2',
    trailerUrl: 'https://www.youtube.com/watch?v=gmA6MrX81z4',
    requirements: {
      min: { cpu: 'Intel Core i5-2500K', gpu: 'GTX 770', ram: 8, storage: '150GB' },
      rec: { cpu: 'Intel Core i7-4770K', gpu: 'GTX 1060', ram: 12, storage: '150GB' }
    },
    avgFps: { low: 30, medium: 50, high: 85 },
    rating: 9.7,
    tags: ['Western', 'Open World', 'Story Rich', 'Action']
  },
  {
    title: 'Elden Ring',
    genre: ['RPG', 'Action', 'Dark Fantasy'],
    publisher: 'FromSoftware',
    releaseYear: 2022,
    description: 'Новая фэнтези action-RPG. Встань, погасший, и да направит тебя благодать, дабы ты узрел силу Кольца Элден и стал Владыкой Элдена в Междуземье.',
    image: 'https://via.placeholder.com/400x600/2f4f4f/fff?text=Elden+Ring',
    trailerUrl: 'https://www.youtube.com/watch?v=E3Huy2cdih0',
    requirements: {
      min: { cpu: 'Intel Core i5-8400', gpu: 'GTX 1060', ram: 12, storage: '60GB' },
      rec: { cpu: 'Intel Core i7-8700K', gpu: 'GTX 1070', ram: 16, storage: '60GB' }
    },
    avgFps: { low: 40, medium: 60, high: 90 },
    rating: 9.5,
    tags: ['Souls-like', 'Fantasy', 'Difficult', 'Open World']
  },
  {
    title: 'Counter-Strike 2',
    genre: ['FPS', 'Multiplayer', 'Tactical'],
    publisher: 'Valve',
    releaseYear: 2023,
    description: 'Легендарный многопользовательский шутер от первого лица возвращается с новой графикой и улучшенной физикой.',
    image: 'https://via.placeholder.com/400x600/ff8c00/000?text=CS2',
    trailerUrl: 'https://www.youtube.com/watch?v=uF-9T5arHvY',
    requirements: {
      min: { cpu: 'Intel Core i5-2500K', gpu: 'GTX 960', ram: 8, storage: '85GB' },
      rec: { cpu: 'Intel Core i7-9700K', gpu: 'RTX 2070', ram: 16, storage: '85GB SSD' }
    },
    avgFps: { low: 80, medium: 140, high: 240 },
    rating: 8.9,
    tags: ['FPS', 'Competitive', 'Multiplayer', 'Tactical']
  },
  {
    title: 'Baldurs Gate 3',
    genre: ['RPG', 'Strategy', 'Turn-Based'],
    publisher: 'Larian Studios',
    releaseYear: 2023,
    description: 'Соберите отряд и вернитесь в Забытые Королевства — там вас ждёт история о дружбе и предательстве, выживании и самопожертвовании, о сладости власти и цене её обретения.',
    image: 'https://via.placeholder.com/400x600/4b0082/fff?text=BG3',
    trailerUrl: 'https://www.youtube.com/watch?v=OcP0WdH7rTs',
    requirements: {
      min: { cpu: 'Intel Core i5-4690', gpu: 'GTX 970', ram: 8, storage: '150GB' },
      rec: { cpu: 'Intel Core i7-8700K', gpu: 'RTX 2060', ram: 16, storage: '150GB SSD' }
    },
    avgFps: { low: 35, medium: 60, high: 100 },
    rating: 9.6,
    tags: ['RPG', 'D&D', 'Turn-Based', 'Story Rich']
  },
  {
    title: 'Valorant',
    genre: ['FPS', 'Tactical', 'Hero Shooter'],
    publisher: 'Riot Games',
    releaseYear: 2020,
    description: '5 на 5 — тактический шутер с персонажами. Создайте идеальную команду, используя уникальные навыки агентов.',
    image: 'https://via.placeholder.com/400x600/ff4655/fff?text=Valorant',
    trailerUrl: 'https://www.youtube.com/watch?v=e_E9W2vsRbQ',
    requirements: {
      min: { cpu: 'Intel Core i3-370M', gpu: 'Intel HD 3000', ram: 4, storage: '30GB' },
      rec: { cpu: 'Intel Core i5-4460', gpu: 'GTX 1050 Ti', ram: 8, storage: '30GB' }
    },
    avgFps: { low: 100, medium: 180, high: 300 },
    rating: 8.3,
    tags: ['FPS', 'Tactical', 'Competitive', 'Free-to-Play']
  },
  {
    title: 'Starfield',
    genre: ['RPG', 'Space', 'Exploration'],
    publisher: 'Bethesda Game Studios',
    releaseYear: 2023,
    description: 'Отправьтесь в эпическое путешествие по галактике. Создайте своего персонажа и исследуйте бесконечные просторы космоса.',
    image: 'https://via.placeholder.com/400x600/000080/fff?text=Starfield',
    trailerUrl: 'https://www.youtube.com/watch?v=zmb2FJGvnAw',
    requirements: {
      min: { cpu: 'AMD Ryzen 5 2600X', gpu: 'AMD Radeon RX 5700', ram: 16, storage: '125GB SSD' },
      rec: { cpu: 'AMD Ryzen 5 3600X', gpu: 'AMD Radeon RX 6800 XT', ram: 16, storage: '125GB SSD' }
    },
    avgFps: { low: 30, medium: 50, high: 80 },
    rating: 7.8,
    tags: ['Space', 'RPG', 'Exploration', 'Sci-fi']
  },
  {
    title: 'Hogwarts Legacy',
    genre: ['Action', 'RPG', 'Magic'],
    publisher: 'Warner Bros. Games',
    releaseYear: 2023,
    description: 'Наследие Хогвартса — это захватывающая ролевая игра с открытым миром, действие которой разворачивается в мире книг о Гарри Поттере.',
    image: 'https://via.placeholder.com/400x600/800020/fff?text=Hogwarts',
    trailerUrl: 'https://www.youtube.com/watch?v=1O6Qstncpnc',
    requirements: {
      min: { cpu: 'Intel Core i5-6600', gpu: 'GTX 960', ram: 16, storage: '85GB' },
      rec: { cpu: 'Intel Core i7-8700', gpu: 'RTX 2070', ram: 16, storage: '85GB SSD' }
    },
    avgFps: { low: 35, medium: 60, high: 100 },
    rating: 8.5,
    tags: ['Magic', 'Open World', 'RPG', 'Harry Potter']
  },
  {
    title: 'League of Legends',
    genre: ['MOBA', 'Strategy', 'Multiplayer'],
    publisher: 'Riot Games',
    releaseYear: 2009,
    description: 'Присоединяйтесь к более чем 140 миллионам игроков в самой популярной MOBA в мире. Выберите чемпиона и отправляйтесь в бой!',
    image: 'https://via.placeholder.com/400x600/1e90ff/fff?text=LoL',
    trailerUrl: 'https://www.youtube.com/watch?v=aR-KAldshAE',
    requirements: {
      min: { cpu: 'Intel Core i3-530', gpu: 'Intel HD 3000', ram: 2, storage: '16GB' },
      rec: { cpu: 'Intel Core i5-3300', gpu: 'GTX 560', ram: 4, storage: '16GB' }
    },
    avgFps: { low: 100, medium: 150, high: 250 },
    rating: 8.7,
    tags: ['MOBA', 'Strategy', 'Competitive', 'Free-to-Play']
  }
];

const upgradeRecommendationsData = [
  {
    componentType: 'GPU',
    oldModel: 'GTX 1050',
    newModel: 'RTX 3060',
    gainPercent: 80,
    price: 350,
    priceRange: 'mid',
    description: 'Значительный прирост производительности для 1080p gaming',
    link: ''
  },
  {
    componentType: 'GPU',
    oldModel: 'GTX 1050',
    newModel: 'RTX 4070',
    gainPercent: 150,
    price: 600,
    priceRange: 'high',
    description: 'Превосходная производительность для 1440p и 4K',
    link: ''
  },
  {
    componentType: 'GPU',
    oldModel: 'GTX 1060',
    newModel: 'RTX 3070',
    gainPercent: 90,
    price: 500,
    priceRange: 'high',
    description: 'Отличный выбор для high-end gaming',
    link: ''
  },
  {
    componentType: 'CPU',
    oldModel: 'i5',
    newModel: 'Intel Core i5-13600K',
    gainPercent: 60,
    price: 300,
    priceRange: 'mid',
    description: 'Современный процессор с отличной производительностью',
    link: ''
  },
  {
    componentType: 'CPU',
    oldModel: 'i5',
    newModel: 'AMD Ryzen 7 7800X3D',
    gainPercent: 100,
    price: 450,
    priceRange: 'high',
    description: 'Лучший игровой процессор 2024 года',
    link: ''
  },
  {
    componentType: 'RAM',
    oldModel: '8',
    newModel: '16GB DDR4 3200MHz',
    gainPercent: 40,
    price: 60,
    priceRange: 'budget',
    description: 'Минимум для комфортного gaming',
    link: ''
  },
  {
    componentType: 'RAM',
    oldModel: '8',
    newModel: '32GB DDR4 3600MHz',
    gainPercent: 70,
    price: 120,
    priceRange: 'mid',
    description: 'Оптимально для gaming и многозадачности',
    link: ''
  },
  {
    componentType: 'STORAGE',
    oldModel: 'HDD',
    newModel: '1TB NVMe SSD',
    gainPercent: 200,
    price: 80,
    priceRange: 'mid',
    description: 'Кардинальное ускорение загрузки игр',
    link: ''
  }
];

const seedDatabase = async () => {
  try {
    await connectDB();

    // Очистка существующих данных
    console.log('🗑️  Очистка существующих данных...');
    await Game.deleteMany({});
    await UpgradeRecommendation.deleteMany({});

    // Добавление игр
    console.log('🎮 Добавление игр...');
    const games = await Game.insertMany(gamesData);
    console.log(`✅ Добавлено ${games.length} игр`);

    // Добавление рекомендаций апгрейда
    console.log('⚙️  Добавление рекомендаций апгрейда...');
    const upgrades = await UpgradeRecommendation.insertMany(upgradeRecommendationsData);
    console.log(`✅ Добавлено ${upgrades.length} рекомендаций`);

    console.log('\n✨ База данных успешно заполнена тестовыми данными!\n');
    process.exit(0);
  } catch (error) {
    console.error('❌ Ошибка заполнения базы данных:', error);
    process.exit(1);
  }
};

seedDatabase();

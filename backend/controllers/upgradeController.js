const UpgradeRecommendation = require('../models/UpgradeRecommendation');
const User = require('../models/User');

// Определение уровня компонента
const getComponentLevel = (component, type) => {
  if (!component) return 0;

  const levels = {
    GPU: {
      'GTX 1050': 1,
      'GTX 1060': 2,
      'GTX 1070': 3,
      'GTX 1080': 4,
      'RTX 2060': 5,
      'RTX 2070': 6,
      'RTX 2080': 7,
      'RTX 3060': 8,
      'RTX 3070': 9,
      'RTX 3080': 10,
      'RTX 3090': 11,
      'RTX 4060': 9,
      'RTX 4070': 10,
      'RTX 4080': 11,
      'RTX 4090': 12,
      'RX 580': 2,
      'RX 5700': 4,
      'RX 6600': 6,
      'RX 6700': 7,
      'RX 6800': 8,
      'RX 6900': 9,
      'RX 7600': 7,
      'RX 7700': 8,
      'RX 7800': 9,
      'RX 7900': 10
    },
    CPU: {
      'i3': 2,
      'i5': 4,
      'i7': 6,
      'i9': 8,
      'Ryzen 3': 3,
      'Ryzen 5': 5,
      'Ryzen 7': 7,
      'Ryzen 9': 9
    },
    RAM: {
      '4': 1,
      '8': 2,
      '16': 4,
      '32': 6,
      '64': 8
    }
  };

  if (type === 'RAM') {
    return levels.RAM[component.toString()] || 0;
  }

  const componentLevels = levels[type] || {};
  for (const [key, value] of Object.entries(componentLevels)) {
    if (component.toUpperCase().includes(key.toUpperCase())) {
      return value;
    }
  }

  return 0;
};

// Получить рекомендации по апгрейду для конкретного компонента
exports.getUpgradeRecommendation = async (req, res) => {
  try {
    const { component } = req.params; // CPU, GPU, RAM, STORAGE
    const user = await User.findById(req.userId);

    if (!user || !user.pcSpecs) {
      return res.status(400).json({
        success: false,
        message: 'Сначала заполните характеристики ПК'
      });
    }

    const componentType = component.toUpperCase();
    let currentComponent = '';

    switch (componentType) {
      case 'CPU':
        currentComponent = user.pcSpecs.cpu;
        break;
      case 'GPU':
        currentComponent = user.pcSpecs.gpu;
        break;
      case 'RAM':
        currentComponent = user.pcSpecs.ram.toString();
        break;
      case 'STORAGE':
        currentComponent = user.pcSpecs.storage;
        break;
      default:
        return res.status(400).json({
          success: false,
          message: 'Неверный тип компонента'
        });
    }

    // Поиск существующих рекомендаций
    let recommendations = await UpgradeRecommendation.find({
      componentType,
      oldModel: { $regex: currentComponent, $options: 'i' }
    }).sort({ gainPercent: -1 });

    // Если нет готовых рекомендаций, генерируем базовые
    if (recommendations.length === 0) {
      recommendations = generateDefaultRecommendations(componentType, currentComponent);
    }

    res.json({
      success: true,
      currentComponent,
      recommendations
    });
  } catch (error) {
    console.error('Ошибка получения рекомендаций:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Получить полный анализ системы и рекомендации
exports.getSystemAnalysis = async (req, res) => {
  try {
    const user = await User.findById(req.userId);

    if (!user || !user.pcSpecs) {
      return res.status(400).json({
        success: false,
        message: 'Сначала заполните характеристики ПК'
      });
    }

    const pcSpecs = user.pcSpecs;
    const analysis = {
      cpu: {
        current: pcSpecs.cpu,
        level: getComponentLevel(pcSpecs.cpu, 'CPU'),
        needsUpgrade: false,
        priority: 0
      },
      gpu: {
        current: pcSpecs.gpu,
        level: getComponentLevel(pcSpecs.gpu, 'GPU'),
        needsUpgrade: false,
        priority: 0
      },
      ram: {
        current: pcSpecs.ram,
        level: getComponentLevel(pcSpecs.ram, 'RAM'),
        needsUpgrade: false,
        priority: 0
      },
      storage: {
        current: pcSpecs.storage,
        needsUpgrade: false,
        priority: 0
      }
    };

    // Определение слабых мест
    const avgLevel = (analysis.cpu.level + analysis.gpu.level + analysis.ram.level) / 3;

    if (analysis.gpu.level < avgLevel - 1) {
      analysis.gpu.needsUpgrade = true;
      analysis.gpu.priority = 1; // Высокий приоритет
    }
    if (analysis.cpu.level < avgLevel - 1) {
      analysis.cpu.needsUpgrade = true;
      analysis.cpu.priority = 2; // Средний приоритет
    }
    if (analysis.ram.level < 3) {
      analysis.ram.needsUpgrade = true;
      analysis.ram.priority = analysis.ram.level < 2 ? 1 : 3; // Высокий/Низкий
    }

    // Получение рекомендаций для компонентов, требующих апгрейда
    const weakComponents = [];
    if (analysis.gpu.needsUpgrade) weakComponents.push('GPU');
    if (analysis.cpu.needsUpgrade) weakComponents.push('CPU');
    if (analysis.ram.needsUpgrade) weakComponents.push('RAM');

    const recommendations = {};
    for (const component of weakComponents) {
      const recs = await UpgradeRecommendation.find({
        componentType: component
      }).limit(3).sort({ gainPercent: -1 });

      if (recs.length === 0) {
        recommendations[component] = generateDefaultRecommendations(
          component,
          pcSpecs[component.toLowerCase()]
        );
      } else {
        recommendations[component] = recs;
      }
    }

    res.json({
      success: true,
      analysis,
      recommendations,
      weakestComponent: weakComponents[0] || null
    });
  } catch (error) {
    console.error('Ошибка анализа системы:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

// Генерация базовых рекомендаций
function generateDefaultRecommendations(componentType, currentModel) {
  const recommendations = [];

  switch (componentType) {
    case 'GPU':
      recommendations.push(
        {
          componentType: 'GPU',
          oldModel: currentModel,
          newModel: 'RTX 3060',
          gainPercent: 60,
          price: 350,
          priceRange: 'mid',
          description: 'Отличный выбор для 1080p и 1440p gaming',
          link: ''
        },
        {
          componentType: 'GPU',
          oldModel: currentModel,
          newModel: 'RTX 4070',
          gainPercent: 120,
          price: 600,
          priceRange: 'high',
          description: 'Высокая производительность для 4K gaming',
          link: ''
        }
      );
      break;
    case 'CPU':
      recommendations.push(
        {
          componentType: 'CPU',
          oldModel: currentModel,
          newModel: 'Intel Core i5-13600K',
          gainPercent: 50,
          price: 300,
          priceRange: 'mid',
          description: 'Отличная производительность в играх и многозадачности',
          link: ''
        },
        {
          componentType: 'CPU',
          oldModel: currentModel,
          newModel: 'AMD Ryzen 7 7800X3D',
          gainPercent: 80,
          price: 450,
          priceRange: 'high',
          description: 'Лучший игровой процессор на рынке',
          link: ''
        }
      );
      break;
    case 'RAM':
      recommendations.push(
        {
          componentType: 'RAM',
          oldModel: currentModel + 'GB',
          newModel: '16GB DDR4 3200MHz',
          gainPercent: 30,
          price: 60,
          priceRange: 'budget',
          description: 'Минимум для современных игр',
          link: ''
        },
        {
          componentType: 'RAM',
          oldModel: currentModel + 'GB',
          newModel: '32GB DDR4 3600MHz',
          gainPercent: 50,
          price: 120,
          priceRange: 'mid',
          description: 'Оптимально для gaming и стриминга',
          link: ''
        }
      );
      break;
    case 'STORAGE':
      recommendations.push(
        {
          componentType: 'STORAGE',
          oldModel: currentModel,
          newModel: '1TB NVMe SSD',
          gainPercent: 100,
          price: 80,
          priceRange: 'mid',
          description: 'Быстрая загрузка игр и системы',
          link: ''
        }
      );
      break;
  }

  return recommendations;
}

// Создать рекомендацию апгрейда (для админки в будущем)
exports.createUpgradeRecommendation = async (req, res) => {
  try {
    const recommendation = new UpgradeRecommendation(req.body);
    await recommendation.save();

    res.status(201).json({
      success: true,
      message: 'Рекомендация создана',
      recommendation
    });
  } catch (error) {
    console.error('Ошибка создания рекомендации:', error);
    res.status(500).json({
      success: false,
      message: 'Ошибка сервера'
    });
  }
};

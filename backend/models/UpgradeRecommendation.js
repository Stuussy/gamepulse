const mongoose = require('mongoose');

const upgradeRecommendationSchema = new mongoose.Schema({
  componentType: {
    type: String,
    enum: ['CPU', 'GPU', 'RAM', 'STORAGE'],
    required: true
  },
  oldModel: {
    type: String,
    required: true
  },
  newModel: {
    type: String,
    required: true
  },
  gainPercent: {
    type: Number,
    required: true,
    min: 0,
    max: 200
  },
  price: {
    type: Number,
    required: true
  },
  priceRange: {
    type: String,
    enum: ['budget', 'mid', 'high', 'premium'],
    default: 'mid'
  },
  link: {
    type: String,
    default: ''
  },
  description: {
    type: String,
    default: ''
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});

// Индекс для быстрого поиска по компоненту и старой модели
upgradeRecommendationSchema.index({ componentType: 1, oldModel: 1 });

module.exports = mongoose.model('UpgradeRecommendation', upgradeRecommendationSchema);

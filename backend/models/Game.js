const mongoose = require('mongoose');

const gameSchema = new mongoose.Schema({
  title: {
    type: String,
    required: true,
    trim: true
  },
  genre: {
    type: [String],
    required: true
  },
  publisher: {
    type: String,
    required: true
  },
  releaseYear: {
    type: Number,
    required: true
  },
  description: {
    type: String,
    required: true
  },
  image: {
    type: String,
    default: 'https://via.placeholder.com/400x600/1a1a2e/eee?text=Game'
  },
  trailerUrl: {
    type: String,
    default: ''
  },
  requirements: {
    min: {
      cpu: {
        type: String,
        required: true
      },
      gpu: {
        type: String,
        required: true
      },
      ram: {
        type: Number,
        required: true
      },
      storage: {
        type: String,
        default: '50GB'
      }
    },
    rec: {
      cpu: {
        type: String,
        required: true
      },
      gpu: {
        type: String,
        required: true
      },
      ram: {
        type: Number,
        required: true
      },
      storage: {
        type: String,
        default: '50GB'
      }
    }
  },
  avgFps: {
    low: {
      type: Number,
      default: 30
    },
    medium: {
      type: Number,
      default: 60
    },
    high: {
      type: Number,
      default: 120
    }
  },
  rating: {
    type: Number,
    min: 0,
    max: 10,
    default: 7.5
  },
  tags: [String],
  createdAt: {
    type: Date,
    default: Date.now
  }
});

// Индекс для поиска по названию и жанру
gameSchema.index({ title: 'text', genre: 'text', tags: 'text' });

module.exports = mongoose.model('Game', gameSchema);

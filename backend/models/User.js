const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true,
    trim: true
  },
  email: {
    type: String,
    required: true,
    unique: true,
    lowercase: true,
    trim: true
  },
  passwordHash: {
    type: String,
    required: true
  },
  avatar: {
    type: String,
    default: 'https://ui-avatars.com/api/?name=User&background=random'
  },
  pcSpecs: {
    cpu: {
      type: String,
      default: ''
    },
    gpu: {
      type: String,
      default: ''
    },
    ram: {
      type: Number,
      default: 8
    },
    storage: {
      type: String,
      default: '256GB SSD'
    }
  },
  favorites: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Game'
  }],
  viewHistory: [{
    gameId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Game'
    },
    viewedAt: {
      type: Date,
      default: Date.now
    }
  }],
  preferences: {
    theme: {
      type: String,
      enum: ['light', 'dark'],
      default: 'light'
    },
    favoriteGenres: [String],
    dislikedGames: [{
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Game'
    }],
    likedGames: [{
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Game'
    }]
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});

// Метод для скрытия конфиденциальных данных
userSchema.methods.toJSON = function() {
  const user = this.toObject();
  delete user.passwordHash;
  delete user.__v;
  return user;
};

module.exports = mongoose.model('User', userSchema);

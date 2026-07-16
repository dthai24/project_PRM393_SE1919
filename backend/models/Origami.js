const mongoose = require('mongoose');

const OrigamiSchema = new mongoose.Schema({
  title: {
    type: String,
    required: true,
    trim: true
  },
  difficulty: {
    type: String,
    required: true
  },
  image: {
    type: String,
    required: true
  },
  level: {
    type: String,
    required: true,
    enum: ['Easy', 'Medium', 'Hard', 'Expert']
  },
  stepImages: {
    type: [String],
    default: []
  },
  stepDescriptions: {
    type: [String],
    default: []
  },
  createdAt: {
    type: Date,
    default: Date.now
  },
  // Tự động cập nhật khi admin sửa model (thêm/xóa bước)
  updatedAt: {
    type: Date,
    default: Date.now
  }
});

// Tự động cập nhật updatedAt mỗi khi lưu
OrigamiSchema.pre('findOneAndUpdate', function () {
  this.set({ updatedAt: new Date() });
});

module.exports = mongoose.model('Origami', OrigamiSchema);


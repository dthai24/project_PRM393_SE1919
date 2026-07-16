const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const UserSchema = new mongoose.Schema({
  email: {
    type: String,
    required: true,
    unique: true,
    trim: true,
    lowercase: true
  },
  username: {
    type: String,
    trim: true,
    default: ''
  },
  password: {
    type: String,
    required: true
  },
  role: {
    type: String,
    enum: ['user', 'admin'],
    default: 'user'
  },
  completedOrigami: {
    // Lưu { origamiId, stepCount } để phát hiện khi model được thêm bước mới
    type: [{
      origamiId: { type: String, required: true },
      stepCount: { type: Number, required: true }
    }],
    default: []
  },
  galleryPhotos: {
    type: [String], // Array of base64 image strings
    default: []
  },
  points: {
    type: Number,
    default: 0
  },
  streak: {
    type: Number,
    default: 0
  },
  lastFoldedAt: {
    type: Date,
    default: null
  },
  avatar: {
    type: String,
    default: ""
  },
  purchasedFrames: {
    type: [String],
    default: ["none"]
  },
  activeFrame: {
    type: String,
    default: "none"
  },
  purchasedThemes: {
    type: [String],
    default: ["default"]
  },
  activeTheme: {
    type: String,
    default: "default"
  },
  purchasedPaperSkins: {
    type: [String],
    default: ["default"]
  },
  activePaperSkin: {
    type: String,
    default: "default"
  },
  isLocked: {
    type: Boolean,
    default: false
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});

// Pre-save hook to hash password (Async/Await signature without next)
UserSchema.pre('save', async function () {
  const user = this;
  if (!user.isModified('password')) return;
  const salt = await bcrypt.genSalt(10);
  const hash = await bcrypt.hash(user.password, salt);
  user.password = hash;
});

// Method to check password
UserSchema.methods.comparePassword = async function (candidatePassword) {
  return bcrypt.compare(candidatePassword, this.password);
};

module.exports = mongoose.model('User', UserSchema);
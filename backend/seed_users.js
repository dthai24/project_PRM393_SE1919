const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const dotenv = require('dotenv');
const User = require('./models/User');

dotenv.config();

const usersData = [
  { username: 'Lâm Origami', email: 'lam@gmail.com', password: '123', points: 2500, streak: 18, role: 'user' },
  { username: 'Minh Hạc', email: 'minh@gmail.com', password: '123', points: 1900, streak: 12, role: 'user' },
  { username: 'Vy Hoa Ly', email: 'vy@gmail.com', password: '123', points: 1400, streak: 9, role: 'user' },
  { username: 'Khánh Rồng', email: 'khanh@gmail.com', password: '123', points: 1100, streak: 6, role: 'user' },
  { username: 'Hoàng Ếch', email: 'hoang@gmail.com', password: '123', points: 800, streak: 4, role: 'user' },
  { username: 'Tuấn Bướm', email: 'tuan@gmail.com', password: '123', points: 400, streak: 2, role: 'user' },
  { username: 'User test', email: 'user@gmail.com', password: '123', points: 300, streak: 1, role: 'user' }
];

async function seed() {
  try {
    await mongoose.connect(process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/origami_db');
    console.log('Connected to MongoDB!');

    // Delete existing users except admin and main user
    await User.deleteMany({ email: { $nin: ['admin@gmail.com', 'user@gmail.com'] } });
    console.log('Cleared old test users.');

    // Save user@gmail.com update
    const defaultUser = await User.findOne({ email: 'user@gmail.com' });
    if (defaultUser) {
      defaultUser.points = 300;
      defaultUser.streak = 1;
      await defaultUser.save();
      console.log('Updated default user stats.');
    }

    for (const u of usersData) {
      if (u.email === 'user@gmail.com') continue;
      
      const newUser = new User({
        username: u.username,
        email: u.email,
        password: u.password,
        points: u.points,
        streak: u.streak,
        role: u.role
      });
      await newUser.save();
      console.log(`Seeded user: ${u.username}`);
    }

    console.log('Seeding completed successfully!');
    process.exit(0);
  } catch (error) {
    console.error('Error seeding users:', error);
    process.exit(1);
  }
}

seed();

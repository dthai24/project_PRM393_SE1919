const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const User = require('./models/User'); // Import model vừa tạo ở Bước 1

const app = express();
app.use(express.json());
app.use(cors());

// Kết nối MongoDB
mongoose.connect('mongodb://127.0.0.1:27017/origami_db')
  .then(() => console.log('✅ Đã kết nối thành công MongoDB!'))
  .catch(err => console.error('❌ Lỗi kết nối MongoDB:', err));

// API ĐĂNG KÝ (SIGN UP)
app.post('/api/register', async (req, res) => {
  try {
    const { email, password } = req.body;

    // Kiểm tra xem email trùng không
    const userExists = await User.findOne({ email });
    if (userExists) {
      return res.status(400).json({ message: 'Email này đã được đăng ký!' });
    }

    // Lưu User mới vào bảng
    const newUser = new User({ email, password });
    await newUser.save();

    res.status(201).json({ message: 'Đăng ký tài khoản thành công!' });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server khi đăng ký!', error: error.message });
  }
});

// API ĐĂNG NHẬP (LOG IN)
app.post('/api/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    const user = await User.findOne({ email });
    if (!user) {
      return res.status(400).json({ message: 'Tài khoản không tồn tại!' });
    }

    if (user.password !== password) {
      return res.status(400).json({ message: 'Sai mật khẩu!' });
    }

    res.status(200).json({
      message: 'Đăng nhập thành công!',
      role: user.role, // Trả về 'user' hoặc 'admin' để Flutter phân quyền
      token: "mock-jwt-token"
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server khi đăng nhập!', error: error.message });
  }
});


const PORT = process.env.PORT || 5000;


app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server is running on port ${PORT}`);
});
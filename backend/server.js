require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const nodemailer = require('nodemailer');
const crypto = require('crypto');

const User = require('./models/User');
const Origami = require('./models/Origami');
const Post = require('./models/Post');
const Notification = require('./models/Notification');
const Report = require('./models/Report');

const app = express();
app.use(express.json({ limit: '10mb' })); // support file uploads
app.use(cors());

const PORT = process.env.PORT || 5000;
const JWT_SECRET = process.env.JWT_SECRET || 'ryugami_super_secret_key_12345';
const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/origami_db';

// Connect MongoDB
mongoose.connect(MONGODB_URI)
  .then(() => console.log('✅ Đã kết nối thành công MongoDB!'))
  .catch(err => console.error('❌ Lỗi kết nối MongoDB:', err));

// Configure Nodemailer
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: process.env.EMAIL_USER || '',
    pass: process.env.EMAIL_PASS || ''
  }
});

// Middleware: Authenticate Token
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];
  
  if (!token) return res.status(401).json({ message: 'Không tìm thấy token xác thực!' });

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) return res.status(403).json({ message: 'Token hết hạn hoặc không hợp lệ!' });
    req.user = user;
    next();
  });
};

// API: ĐĂNG KÝ (SIGN UP)
app.post('/api/register', async (req, res) => {
  try {
    const { email, password, username } = req.body;

    const userExists = await User.findOne({ email: email.toLowerCase() });
    if (userExists) {
      return res.status(400).json({ message: 'Email này đã được đăng ký!' });
    }

    const newUser = new User({ 
      email: email.toLowerCase(), 
      password,
      username: username || email.split('@')[0]
    });
    await newUser.save();

    res.status(201).json({ message: 'Đăng ký tài khoản thành công!' });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server khi đăng ký!', error: error.message });
  }
});

// API: ĐĂNG NHẬP (LOG IN)
app.post('/api/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    const user = await User.findOne({ email: email.toLowerCase() });
    if (!user) {
      return res.status(400).json({ message: 'Tài khoản không tồn tại!' });
    }

    if (user.isLocked) {
      return res.status(403).json({ message: 'Tài khoản của bạn đã bị khoá bởi Admin!' });
    }

    const isMatch = await user.comparePassword(password);
    if (!isMatch) {
      return res.status(400).json({ message: 'Sai mật khẩu!' });
    }

    const token = jwt.sign(
      { id: user._id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.status(200).json({
      message: 'Đăng nhập thành công!',
      role: user.role,
      token,
      user: {
        id: user._id,
        email: user.email,
        username: user.username,
        completedOrigami: user.completedOrigami
      }
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server khi đăng nhập!', error: error.message });
  }
});

// API: QUÊN MẬT KHẨU (FORGOT PASSWORD)
app.post('/api/forgot-password', async (req, res) => {
  try {
    const { email } = req.body;
    const user = await User.findOne({ email: email.toLowerCase() });
    if (!user) {
      return res.status(404).json({ message: 'Không tìm thấy tài khoản với email này!' });
    }

    // Generate new random password
    const newPassword = crypto.randomBytes(4).toString('hex'); // 8 characters
    user.password = newPassword; // Pre-save hook will hash it automatically
    await user.save();

    const mailOptions = {
      from: process.env.EMAIL_USER || 'Ryugami App',
      to: user.email,
      subject: '🔑 Khôi phục mật khẩu Ryugami Origami',
      text: `Xin chào ${user.username || 'User'},\n\nMật khẩu khôi phục mới của bạn là: ${newPassword}\n\nHãy đăng nhập lại bằng mật khẩu này và đổi lại mật khẩu mới trong phần cài đặt tài khoản.\n\nTrân trọng,\nĐội ngũ Ryugami.`
    };

    console.log(`[FORGOT PASSWORD] New password for ${email}: ${newPassword}`);

    // Attempt to send email, catch if SMTP details are missing/invalid
    if (process.env.EMAIL_USER && process.env.EMAIL_PASS) {
      transporter.sendMail(mailOptions, (error, info) => {
        if (error) {
          console.error('SMTP Error:', error);
          return res.status(200).json({ 
            message: 'Đã tạo mật khẩu mới nhưng không gửi được email (Lỗi SMTP). Vui lòng kiểm tra console log server.',
            devPassword: newPassword // Trả về password trong dev mode để test dễ hơn
          });
        }
        res.status(200).json({ message: 'Mật khẩu mới đã được gửi về email của bạn!' });
      });
    } else {
      res.status(200).json({ 
        message: 'Mật khẩu mới đã được tạo (Chưa thiết lập SMTP email). Xem console log server.',
        devPassword: newPassword 
      });
    }
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server khôi phục mật khẩu!', error: error.message });
  }
});

// ================= ORIGAMI MODELS API =================

// GET: Lấy toàn bộ mẫu Origami
app.get('/api/origami', async (req, res) => {
  try {
    const models = await Origami.find().sort({ createdAt: -1 });
    res.status(200).json(models);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy danh sách origami!', error: error.message });
  }
});

// GET: Lấy chi tiết mẫu
app.get('/api/origami/:id', async (req, res) => {
  try {
    const model = await Origami.findById(req.params.id);
    if (!model) return res.status(404).json({ message: 'Không tìm thấy mẫu Origami này!' });
    res.status(200).json(model);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy chi tiết origami!', error: error.message });
  }
});

// POST: Tạo mẫu mới (Admin)
app.post('/api/origami', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ message: 'Từ chối truy cập! Chỉ Admin có quyền này.' });

    const newModel = new Origami(req.body);
    await newModel.save();
    res.status(201).json({ message: 'Tạo mẫu Origami thành công!', data: newModel });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server tạo origami!', error: error.message });
  }
});

// PUT: Cập nhật mẫu (Admin)
app.put('/api/origami/:id', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ message: 'Từ chối truy cập! Chỉ Admin có quyền này.' });

    // Tự động cập nhật updatedAt khi admin sửa model
    const updateData = { ...req.body, updatedAt: new Date() };
    const updatedModel = await Origami.findByIdAndUpdate(req.params.id, updateData, { new: true });
    if (!updatedModel) return res.status(404).json({ message: 'Không tìm thấy mẫu!' });
    res.status(200).json({ message: 'Cập nhật Origami thành công!', data: updatedModel });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server cập nhật origami!', error: error.message });
  }
});

// DELETE: Xoá mẫu (Admin)
app.delete('/api/origami/:id', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ message: 'Từ chối truy cập! Chỉ Admin có quyền này.' });

    const deleted = await Origami.findByIdAndDelete(req.params.id);
    if (!deleted) return res.status(404).json({ message: 'Không tìm thấy mẫu!' });
    res.status(200).json({ message: 'Xoá mẫu Origami thành công!' });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server xoá origami!', error: error.message });
  }
});


// ================= COMMUNITY SPACE API =================

// GET: Lấy tất cả bài đăng
app.get('/api/posts', authenticateToken, async (req, res) => {
  try {
    const posts = await Post.find().sort({ createdAt: -1 });
    
    // Map to community screen format
    const formatted = posts.map(post => ({
      id: post._id,
      author: post.authorName,
      content: post.content,
      postImage: post.postImage,
      isAsset: false,
      likes: post.likes.length,
      isLiked: post.likes.includes(req.user.id),
      time: new Date(post.createdAt).toLocaleDateString('vi-VN'),
      comments: post.comments.map(c => ({ user: c.user, text: c.text }))
    }));

    res.status(200).json(formatted);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy danh sách bài viết!', error: error.message });
  }
});

// POST: Tạo bài viết mới
app.post('/api/posts', authenticateToken, async (req, res) => {
  try {
    const { content, postImage } = req.body;
    
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    const newPost = new Post({
      author: req.user.id,
      authorName: user.username || user.email.split('@')[0],
      content,
      postImage: postImage || null
    });

    await newPost.save();
    res.status(201).json({ message: 'Đăng bài viết thành công!', data: newPost });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server tạo bài viết!', error: error.message });
  }
});

// PUT: Thả tim/Bỏ thả tim bài viết
app.put('/api/posts/:id/like', authenticateToken, async (req, res) => {
  try {
    const post = await Post.findById(req.params.id);
    if (!post) return res.status(404).json({ message: 'Bài đăng không tồn tại!' });

    const userId = req.user.id;
    const index = post.likes.indexOf(userId);

    if (index === -1) {
      post.likes.push(userId); // Like
      // Create notification
      if (post.author.toString() !== userId) {
        const senderUser = await User.findById(userId);
        const senderName = senderUser ? (senderUser.username || senderUser.email.split('@')[0]) : 'Ai đó';
        await Notification.create({
          recipient: post.author,
          sender: userId,
          senderName,
          type: 'like',
          postId: post._id
        });
      }
    } else {
      post.likes.splice(index, 1); // Unlike
      // Remove notification
      await Notification.deleteMany({
        recipient: post.author,
        sender: userId,
        type: 'like',
        postId: post._id
      });
    }

    await post.save();
    res.status(200).json({ 
      likesCount: post.likes.length, 
      isLiked: post.likes.includes(userId) 
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server tương tác bài viết!', error: error.message });
  }
});

// POST: Thêm bình luận
app.post('/api/posts/:id/comment', authenticateToken, async (req, res) => {
  try {
    const { text } = req.body;
    if (!text) return res.status(400).json({ message: 'Nội dung bình luận không được để trống!' });

    const post = await Post.findById(req.params.id);
    if (!post) return res.status(404).json({ message: 'Bài viết không tồn tại!' });

    const user = await User.findById(req.user.id);
    const username = user ? (user.username || user.email.split('@')[0]) : 'User';

    post.comments.push({
      user: username,
      text
    });

    await post.save();

    // Create notification
    if (post.author.toString() !== req.user.id) {
      await Notification.create({
        recipient: post.author,
        sender: req.user.id,
        senderName: username,
        type: 'comment',
        postId: post._id
      });
    }

    res.status(200).json({ comments: post.comments.map(c => ({ user: c.user, text: c.text })) });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server thêm bình luận!', error: error.message });
  }
});


// ================= USER PROFILE API =================

// GET: Lấy thông tin cá nhân
app.get('/api/user/profile', authenticateToken, async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password');
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });
    res.status(200).json(user);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy profile!', error: error.message });
  }
});

// PUT: Cập nhật thông tin cá nhân (Sửa hồ sơ)
app.put('/api/user/profile', authenticateToken, async (req, res) => {
  try {
    const { username, email } = req.body;
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    if (email && email.toLowerCase() !== user.email) {
      const emailExists = await User.findOne({ email: email.toLowerCase() });
      if (emailExists) return res.status(400).json({ message: 'Email này đã được sử dụng!' });
      user.email = email.toLowerCase();
    }

    if (username) user.username = username;
    await user.save();

    res.status(200).json({
      message: 'Cập nhật hồ sơ thành công!',
      user: {
        id: user._id,
        email: user.email,
        username: user.username,
        completedOrigami: user.completedOrigami
      }
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server cập nhật hồ sơ!', error: error.message });
  }
});

// PUT: Cập nhật ảnh đại diện (Avatar)
app.put('/api/user/avatar', authenticateToken, async (req, res) => {
  try {
    const { avatar } = req.body;
    if (avatar === undefined) return res.status(400).json({ message: 'Ảnh đại diện không được để trống!' });

    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    user.avatar = avatar;
    await user.save();

    res.status(200).json({
      message: 'Cập nhật ảnh đại diện thành công!',
      avatar: user.avatar
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server cập nhật ảnh đại diện!', error: error.message });
  }
});

// ================= NOTIFICATIONS API =================

// GET: Lấy toàn bộ thông báo của người dùng
app.get('/api/notifications', authenticateToken, async (req, res) => {
  try {
    const notifications = await Notification.find({ recipient: req.user.id })
      .sort({ createdAt: -1 })
      .limit(30);
    res.status(200).json(notifications);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy thông báo!', error: error.message });
  }
});

// GET: Lấy số lượng thông báo chưa đọc (Unread Count)
app.get('/api/notifications/unread-count', authenticateToken, async (req, res) => {
  try {
    const count = await Notification.countDocuments({ recipient: req.user.id, isRead: false });
    res.status(200).json({ unreadCount: count });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy số lượng thông báo chưa đọc!', error: error.message });
  }
});

// PUT: Đánh dấu tất cả thông báo là đã đọc
app.put('/api/notifications/read-all', authenticateToken, async (req, res) => {
  try {
    await Notification.updateMany({ recipient: req.user.id, isRead: false }, { isRead: true });
    res.status(200).json({ message: 'Đã đánh dấu đọc tất cả thông báo!' });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server đánh dấu đọc thông báo!', error: error.message });
  }
});

// ================= REPORTS (TO CAO) API =================

// POST: Gửi tố cáo bài viết
app.post('/api/reports', authenticateToken, async (req, res) => {
  try {
    const { postId, reasons, description } = req.body;
    if (!postId || !reasons || !Array.isArray(reasons) || reasons.length === 0) {
      return res.status(400).json({ message: 'Thông tin tố cáo không hợp lệ!' });
    }

    const post = await Post.findById(postId);
    if (!post) return res.status(404).json({ message: 'Bài viết không tồn tại!' });

    // Check if reporter is reporting their own post
    if (post.author.toString() === req.user.id) {
      return res.status(400).json({ message: 'Bạn không thể tố cáo bài viết của chính mình!' });
    }

    const report = new Report({
      reporter: req.user.id,
      reportedUser: post.author,
      post: postId,
      reasons,
      description: description || ""
    });

    await report.save();

    res.status(201).json({
      message: 'Gửi tố cáo thành công! Admin sẽ xem xét bài viết này.',
      report
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server gửi tố cáo!', error: error.message });
  }
});

// GET: Lấy toàn bộ tố cáo (Dành cho Admin)
app.get('/api/admin/reports', authenticateToken, async (req, res) => {
  try {
    // Verify admin role
    if (req.user.role !== 'admin') {
      return res.status(403).json({ message: 'Bạn không có quyền truy cập chức năng này!' });
    }

    const reports = await Report.find({})
      .populate('reporter', 'username email')
      .populate('reportedUser', 'username email isLocked')
      .populate('post', 'content postImage authorName')
      .sort({ createdAt: -1 });

    res.status(200).json(reports);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy danh sách tố cáo!', error: error.message });
  }
});

// DELETE: Xóa/Giải quyết một tố cáo (Dành cho Admin)
app.delete('/api/admin/reports/:id', authenticateToken, async (req, res) => {
  try {
    // Verify admin role
    if (req.user.role !== 'admin') {
      return res.status(403).json({ message: 'Bạn không có quyền truy cập chức năng này!' });
    }

    const report = await Report.findByIdAndDelete(req.params.id);
    if (!report) return res.status(404).json({ message: 'Yêu cầu tố cáo không tồn tại!' });

    res.status(200).json({ message: 'Đã giải quyết yêu cầu tố cáo!' });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server giải quyết tố cáo!', error: error.message });
  }
});

// ================= SHOP (REDEEM POINTS) API =================

const SHOP_ITEMS = [
  // Avatar Frames
  { id: 'gold_frame', category: 'frame', name: 'Khung Hoàng Kim', cost: 300, description: 'Khung vàng hoàng gia lấp lánh sang trọng' },
  { id: 'sakura_frame', category: 'frame', name: 'Khung Anh Đào', cost: 200, description: 'Khung hồng lãng mạn cánh hoa anh đào' },
  { id: 'neon_frame', category: 'frame', name: 'Khung Neon Tím', cost: 250, description: 'Khung neon phản quang sắc tím huyền ảo' },
  { id: 'rainbow_fire_frame', category: 'frame', name: 'Khung Lửa Cầu Vồng', cost: 800, description: 'Khung cầu vồng chuyển màu rực lửa cực độc đáo' },
  { id: 'galaxy_star_frame', category: 'frame', name: 'Khung Tinh Vân Thiên Hà', cost: 1000, description: 'Khung huyền bí chứa tinh vân lấp lánh của vũ trụ' },
  { id: 'cyberpunk_neon_frame', category: 'frame', name: 'Khung Cyberpunk Neon', cost: 1200, description: 'Khung tương lai hòa quyện sắc xanh lam và hồng neon cực chất' },
  { id: 'emerald_royal_frame', category: 'frame', name: 'Khung Lục Bảo Hoàng Gia', cost: 1500, description: 'Khung ngọc lục bảo quý hiếm với hào quang vàng kim quý phái' },
  
  // Themes
  { id: 'sakura_theme', category: 'theme', name: 'Chủ Đề Hoa Anh Đào', cost: 500, description: 'Đổi hình nền ứng dụng thành màu hồng Sakura lãng mạn' },
  { id: 'forest_theme', category: 'theme', name: 'Chủ Đề Rừng Xanh', cost: 400, description: 'Đổi hình nền ứng dụng thành màu xanh ngọc Forest thanh lịch' },
  { id: 'dark_theme', category: 'theme', name: 'Chủ Đề Bóng Đêm', cost: 300, description: 'Đổi hình nền ứng dụng thành màu đen xám vũ trụ huyền bí' }
];

// GET: Lấy danh sách vật phẩm cửa hàng
app.get('/api/shop/items', authenticateToken, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    res.status(200).json({
      items: SHOP_ITEMS,
      userPoints: user.points || 0,
      purchasedFrames: user.purchasedFrames || ["none"],
      activeFrame: user.activeFrame || "none",
      purchasedThemes: user.purchasedThemes || ["default"],
      activeTheme: user.activeTheme || "default",
      purchasedPaperSkins: user.purchasedPaperSkins || ["default"],
      activePaperSkin: user.activePaperSkin || "default"
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy thông tin cửa hàng!', error: error.message });
  }
});

// POST: Mua vật phẩm cửa hàng
app.post('/api/shop/buy', authenticateToken, async (req, res) => {
  try {
    const { itemId } = req.body;
    const item = SHOP_ITEMS.find(i => i.id === itemId);
    if (!item) return res.status(400).json({ message: 'Vật phẩm không hợp lệ!' });

    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    // Check if already purchased
    let isAlreadyPurchased = false;
    if (item.category === 'frame' && user.purchasedFrames.includes(itemId)) isAlreadyPurchased = true;
    if (item.category === 'theme' && user.purchasedThemes.includes(itemId)) isAlreadyPurchased = true;
    if (item.category === 'paperskin' && user.purchasedPaperSkins.includes(itemId)) isAlreadyPurchased = true;

    if (isAlreadyPurchased) {
      return res.status(400).json({ message: 'Bạn đã sở hữu vật phẩm này rồi!' });
    }

    // Check points
    if ((user.points || 0) < item.cost) {
      return res.status(400).json({ message: 'Bạn không đủ điểm thưởng để đổi vật phẩm này!' });
    }

    // Deduct points and save
    user.points -= item.cost;
    if (item.category === 'frame') user.purchasedFrames.push(itemId);
    if (item.category === 'theme') user.purchasedThemes.push(itemId);
    if (item.category === 'paperskin') user.purchasedPaperSkins.push(itemId);

    await user.save();

    res.status(200).json({
      message: `Chúc mừng! Bạn đã đổi thành công ${item.name}!`,
      userPoints: user.points,
      purchasedFrames: user.purchasedFrames,
      purchasedThemes: user.purchasedThemes,
      purchasedPaperSkins: user.purchasedPaperSkins
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server đổi điểm thưởng!', error: error.message });
  }
});

// POST: Kích hoạt vật phẩm
app.post('/api/shop/activate', authenticateToken, async (req, res) => {
  try {
    const { category, itemId } = req.body;
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    // Validate ownership
    let hasOwnership = false;
    if (category === 'frame') {
      if (itemId === 'none' || user.purchasedFrames.includes(itemId)) hasOwnership = true;
    }
    if (category === 'theme') {
      if (itemId === 'default' || user.purchasedThemes.includes(itemId)) hasOwnership = true;
    }
    if (category === 'paperskin') {
      if (itemId === 'default' || user.purchasedPaperSkins.includes(itemId)) hasOwnership = true;
    }

    if (!hasOwnership) {
      return res.status(400).json({ message: 'Bạn chưa sở hữu vật phẩm này!' });
    }

    // Activate
    if (category === 'frame') user.activeFrame = itemId;
    if (category === 'theme') user.activeTheme = itemId;
    if (category === 'paperskin') user.activePaperSkin = itemId;

    await user.save();

    res.status(200).json({
      message: 'Kích hoạt vật phẩm thành công!',
      activeFrame: user.activeFrame,
      activeTheme: user.activeTheme,
      activePaperSkin: user.activePaperSkin
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server kích hoạt vật phẩm!', error: error.message });
  }
});

// POST: Đánh dấu đã hoàn thành mẫu Origami
app.post('/api/user/complete/:origamiId', authenticateToken, async (req, res) => {
  try {
    const { origamiId } = req.params;
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    // Lấy origami hiện tại để biết số bước
    const origami = await Origami.findById(origamiId);
    if (!origami) return res.status(404).json({ message: 'Không tìm thấy mẫu Origami!' });
    const currentStepCount = origami.stepImages.length;

    // Tìm xem đã hoàn thành chưa (theo origamiId)
    const existingEntry = user.completedOrigami.find(c => c.origamiId === origamiId);

    if (!existingEntry) {
      // Lần đầu hoàn thành: lưu origamiId + số bước hiện tại
      user.completedOrigami.push({ origamiId, stepCount: currentStepCount });
      user.points = (user.points || 0) + 100;
      
      // Cập nhật streak
      const now = new Date();
      const lastFold = user.lastFoldedAt;
      if (!lastFold) {
        user.streak = 1;
      } else {
        const lastFoldDate = new Date(lastFold).toDateString();
        const nowDate = now.toDateString();
        if (lastFoldDate !== nowDate) {
          const yesterday = new Date();
          yesterday.setDate(yesterday.getDate() - 1);
          if (new Date(lastFold).toDateString() === yesterday.toDateString()) {
            user.streak = (user.streak || 0) + 1;
          } else {
            user.streak = 1;
          }
        }
      }
      user.lastFoldedAt = new Date();
      await user.save();

      return res.status(200).json({
        message: 'Chúc mừng bạn đã hoàn thành và nhận được 100 điểm thưởng! 🎉',
        completedOrigami: user.completedOrigami,
        points: user.points,
        streak: user.streak,
        awarded: true
      });
    }

    // Đã hoàn thành trước đó → kiểm tra số bước có thay đổi không
    const hasNewStep = currentStepCount > existingEntry.stepCount;
    if (hasNewStep) {
      // Cập nhật stepCount mới nhất sau khi user gấp lại
      existingEntry.stepCount = currentStepCount;
      await user.save();
    }

    res.status(200).json({
      message: 'Bạn đã hoàn thành mẫu này trước đó, có thể xem lại các bước nhưng không tích lũy thêm điểm thưởng.',
      completedOrigami: user.completedOrigami,
      points: user.points,
      streak: user.streak,
      awarded: false
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lưu tiến độ!', error: error.message });
  }
});

// GET: Kiểm tra mẫu Origami có bước mới so với lần hoàn thành cuối không
app.get('/api/user/check-new-steps/:origamiId', authenticateToken, async (req, res) => {
  try {
    const { origamiId } = req.params;
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    const origami = await Origami.findById(origamiId);
    if (!origami) return res.status(404).json({ message: 'Không tìm thấy mẫu Origami!' });

    const existingEntry = user.completedOrigami.find(c => c.origamiId === origamiId);

    if (!existingEntry) {
      // Chưa hoàn thành lần nào
      return res.status(200).json({ isCompleted: false, hasNewStep: false, currentStepCount: origami.stepImages.length });
    }

    const hasNewStep = origami.stepImages.length > existingEntry.stepCount;
    return res.status(200).json({
      isCompleted: true,
      hasNewStep,
      currentStepCount: origami.stepImages.length,
      completedStepCount: existingEntry.stepCount
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server kiểm tra bước mới!', error: error.message });
  }
});

// POST: Tải ảnh mới lên thư viện cá nhân
app.post('/api/user/gallery', authenticateToken, async (req, res) => {
  try {
    const { photo } = req.body;
    if (!photo) return res.status(400).json({ message: 'Ảnh không được để trống!' });

    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: 'Người dùng không tồn tại!' });

    user.galleryPhotos.push(photo);
    await user.save();

    res.status(200).json({
      message: 'Đã tải ảnh lên thư viện thành công!',
      galleryPhotos: user.galleryPhotos
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server tải ảnh lên thư viện!', error: error.message });
  }
});


// GET: Lấy bảng xếp hạng điểm số và chuỗi ngày gấp (Leaderboard)
app.get('/api/users/leaderboard', authenticateToken, async (req, res) => {
  try {
    const topUsers = await User.find({ role: { $ne: 'admin' } })
      .select('username email points streak avatar activeFrame')
      .sort({ points: -1, streak: -1 })
      .limit(10);
      
    const formatted = topUsers.map((u, idx) => ({
      rank: idx + 1,
      name: u.username || u.email.split('@')[0],
      email: u.email,
      points: u.points || 0,
      streak: u.streak || 0,
      avatar: u.avatar || "",
      activeFrame: u.activeFrame || "none"
    }));
    
    res.status(200).json(formatted);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy bảng xếp hạng!', error: error.message });
  }
});


// ================= ADMIN DASHBOARD API =================

// GET: Lấy toàn bộ tài khoản (Admin)
app.get('/api/users', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ message: 'Từ chối truy cập! Chỉ Admin có quyền này.' });

    const users = await User.find().select('-password').sort({ createdAt: -1 });
    res.status(200).json(users);
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server lấy danh sách người dùng!', error: error.message });
  }
});

// PUT: Khoá/Mở khoá tài khoản (Admin)
app.put('/api/users/:id/toggle-lock', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ message: 'Từ chối truy cập! Chỉ Admin có quyền này.' });

    const user = await User.findById(req.params.id);
    if (!user) return res.status(404).json({ message: 'Không tìm thấy người dùng!' });

    if (user.role === 'admin') return res.status(400).json({ message: 'Không thể khoá tài khoản Admin!' });

    user.isLocked = !user.isLocked;
    await user.save();

    res.status(200).json({ 
      message: `${user.isLocked ? 'Khoá' : 'Mở khoá'} tài khoản thành công!`, 
      user 
    });
  } catch (error) {
    res.status(500).json({ message: 'Lỗi server khoá người dùng!', error: error.message });
  }
});


// Start server
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server is running on port ${PORT}`);
});
const mongoose = require('mongoose');
const Origami = require('./models/Origami');

const uri = 'mongodb://127.0.0.1:27017/origami_db';

const origamiData = [
  {
    title: 'Cáo Origami',
    difficulty: '★☆☆☆☆',
    image: 'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-00-1320x1320.jpg',
    level: 'Easy',
    stepImages: [
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-01.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-02.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-03.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-04.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-05.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-06.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-07.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-08.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-09.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-10.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-11.jpg',
      'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-12.jpg'
    ],
    stepDescriptions: [
      'Đây là mặt trước của giấy gấp, chú cáo của chúng ta sẽ có màu này.',
      'Đây là mặt sau của giấy, mặt này sẽ không lộ ra ngoài.',
      'Gấp đôi tờ giấy theo đường chéo từ góc dưới lên góc trên. Miết nếp gấp thật phẳng.',
      'Gấp góc dưới bên phải lên trùng với góc trên cùng.',
      'Gấp góc dưới bên trái lên trùng với góc trên cùng.',
      'Lật ngược tờ giấy từ phải sang trái.',
      'Gấp đôi tờ giấy bằng cách gập góc bên phải đè lên góc bên trái.',
      'Xoay tờ giấy ngược chiều kim đồng hồ một chút sao cho các góc mở hướng lên trên.',
      'Gấp mép bên trái chéo nhẹ sang bên phải (gập tất cả các lớp giấy).',
      'Mở các lớp giấy ở giữa hướng ngược lại sang bên trái. Bạn sẽ thấy hình chú cáo dần hiện ra.',
      'Gấp phần mũi/mặt của chú cáo đi xuống.',
      'Nhấc chú cáo lên và điều chỉnh hai chân trước để chú cáo có thể tự đứng vững. Bạn có thể vẽ thêm mắt mũi nếu thích!'
    ]
  },
  {
    title: 'Rùa Origami',
    difficulty: '★★★☆☆',
    image: 'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-00-1320x1320.jpg',
    level: 'Medium',
    stepImages: [
      'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-01.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-02.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-03.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-04.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-05.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-06.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-07.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-08.jpg'
    ],
    stepDescriptions: [
      'Đây là mặt trước của giấy gấp, chú rùa sẽ có màu này.',
      'Đây là mặt sau của giấy (thường là màu trắng). Bắt đầu với mặt này hướng lên trên.',
      'Gấp đôi tờ giấy theo đường chéo để tạo thành hình tam giác.',
      'Gấp góc dưới bên phải lên trùng với góc trên cùng.',
      'Gấp góc dưới bên trái lên trùng với góc trên cùng.',
      'Gấp cả hai góc vừa gấp đi ngược xuống góc dưới cùng.',
      'Gấp hai góc dưới chéo hướng ra ngoài để tạo thành chân rùa như hình.',
      'Lật ngược tờ giấy lại và chú rùa của bạn đã hoàn thành!'
    ]
  },
  {
    title: 'Cá Voi Origami',
    difficulty: '★☆☆☆☆',
    image: 'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-00-1320x1320.jpg',
    level: 'Easy',
    stepImages: [
      'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-01.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-02.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-03.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-04.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-05.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-06.jpg',
      'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-07.jpg'
    ],
    stepDescriptions: [
      'Đây là mặt trước của giấy gấp, thân cá voi sẽ có màu này.',
      'Đây là mặt sau của giấy, mặt này sẽ không lộ ra ngoài. Bắt đầu với mặt này hướng lên trên.',
      'Đặt tờ giấy theo hướng hình kim cương, gấp đôi từ góc bên phải sang góc bên trái.',
      'Mở tờ giấy ra. Bây giờ bạn có một đường nếp gấp dọc ở giữa.',
      'Gấp mép dưới bên trái và mép dưới bên phải trùng vào đường nếp gấp dọc ở giữa.',
      'Lật ngược tờ giấy ra mặt sau và xoay ngược chiều kim đồng hồ một chút.',
      'Gấp đôi tờ giấy từ dưới lên trên sao cho mép dưới trùng với mép trên, sau đó gập nhẹ phần đuôi lên để hoàn thành cá voi.'
    ]
  },
  {
    title: 'Thỏ Origami',
    difficulty: '★☆☆☆☆',
    image: 'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-00-1320x1320.jpg',
    level: 'Easy',
    stepImages: [
      'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-01.jpg',
      'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-02.jpg',
      'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-03.jpg',
      'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-04.jpg',
      'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-05.jpg',
      'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-06.jpg',
      'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-07.jpg',
      'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-08.jpg'
    ],
    stepDescriptions: [
      'Đây là mặt trước của giấy gấp.',
      'Đây là mặt sau của giấy gấp, tai và mắt chú thỏ sẽ có màu này.',
      'Gấp đôi tờ giấy từ góc dưới lên góc trên để tạo hình tam giác.',
      'Tiếp theo, gấp góc bên phải chéo lên góc trên cùng.',
      'Gấp góc bên trái chéo lên góc trên cùng.',
      'Lật ngược tờ giấy sang mặt bên kia, giữ cho phần đầu mở hướng ở phía trên.',
      'Gấp một lớp giấy từ phía trên đi xuống dưới.',
      'Gấp góc dưới cùng của lớp giấy phía trước lên để tạo hình mũi và khuôn mặt chú thỏ.'
    ]
  },
  {
    title: 'Hoa Sen Origami',
    difficulty: '★★☆☆☆',
    image: 'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-00.jpg',
    level: 'Easy',
    stepImages: [
      'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-01-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-02-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-03-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-04-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-05-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-06-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-07-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-08-825x550.jpg'
    ],
    stepDescriptions: [
      'Đây là mặt sau của giấy gấp (thường là màu trắng).',
      'Gấp đôi tờ giấy từ dưới lên trên.',
      'Mở tờ giấy ra để tạo nếp gấp nằm ngang ở giữa.',
      'Gấp đôi tờ giấy từ phải sang trái.',
      'Mở tờ giấy ra để tạo nếp gấp dọc ở giữa.',
      'Gấp góc dưới bên phải vào đúng tâm điểm của tờ giấy.',
      'Tiếp tục gấp ba góc còn lại vào tâm điểm của tờ giấy.',
      'Xoay nhẹ tờ giấy và chuẩn bị cho các bước tiếp theo để tạo cánh hoa sen.'
    ]
  },
  {
    title: 'Hoa Ly Origami',
    difficulty: '★★★☆☆',
    image: 'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-00-1320x1320.jpg',
    level: 'Medium',
    stepImages: [
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-33-768x512.jpg',
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-01-1.jpg',
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-02-1.jpg',
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-03-1.jpg',
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-04-1.jpg',
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-05-1.jpg',
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-06-1.jpg',
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-07-1.jpg',
      'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-08-1.jpg'
    ],
    stepDescriptions: [
      'Đây là mặt trước của giấy gấp, hoa ly của bạn sẽ có màu này.',
      'Đây là mặt sau của giấy, bạn sẽ thấy màu này ở phía trong bông hoa.',
      'Bắt đầu bằng cách gấp đôi tờ giấy từ góc dưới lên góc trên.',
      'Mở nếp gấp vừa thực hiện.',
      'Gấp đôi tờ giấy từ góc bên phải sang góc bên trái.',
      'Mở nếp gấp dọc vừa thực hiện.',
      'Lật ngược tờ giấy sang mặt bên kia và xoay thẳng lại.',
      'Gấp mép dưới lên mép trên cùng.',
      'Tạo nếp gấp chéo và ấn nhẹ để tạo thành hình bông hoa ly cơ bản.'
    ]
  },
  {
    title: 'Bướm Origami',
    difficulty: '★★★☆☆',
    image: 'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-00-1320x1320.jpg',
    level: 'Medium',
    stepImages: [
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-01-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-02-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-03-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-04-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-05-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-06-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-07-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-08-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-09-825x550.jpg'
    ],
    stepDescriptions: [
      'Đây là mặt trước của giấy gấp, chú bướm sẽ có màu này.',
      'Đây là mặt sau của giấy gấp.',
      'Gấp chéo tờ giấy từ góc trên bên trái xuống góc dưới bên phải.',
      'Mở nếp gấp chéo vừa thực hiện.',
      'Gấp chéo tờ giấy từ góc trên bên phải xuống góc dưới bên trái.',
      'Mở nếp gấp chéo vừa thực hiện.',
      'Lật ngược tờ giấy sang mặt bên kia.',
      'Gấp đôi tờ giấy từ dưới lên trên.',
      'Mở tờ giấy ra để hoàn thành các nếp gấp cơ bản chuẩn bị tạo hình cánh bướm.'
    ]
  },
  {
    title: 'Hoa Đơn Giản',
    difficulty: '★☆☆☆☆',
    image: 'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-00.jpg',
    level: 'Easy',
    stepImages: [
      'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-01-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-02-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-03-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-04-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-05-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-06-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-07-825x550.jpg',
      'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-08-825x550.jpg'
    ],
    stepDescriptions: [
      'Đây là mặt sau của tờ giấy gấp (thường là màu trắng).',
      'Gấp góc dưới lên góc trên và miết chặt nếp gấp.',
      'Gấp góc bên phải sang bên trái, ấn nhẹ ở mép dưới để đánh dấu điểm chính giữa.',
      'Mở nếp gấp vừa thực hiện.',
      'Gấp góc bên phải hướng lên trên xiên một góc bắt đầu từ điểm chính giữa vừa đánh dấu.',
      'Làm tương tự với góc bên trái hướng lên trên để tạo thành cánh hoa đơn giản.',
      'Tiếp theo chúng ta sẽ làm cành hoa. Chuẩn bị tờ giấy xanh, mặt sau hướng lên trên.',
      'Gấp góc dưới lên góc trên để tạo cành nâng đỡ bông hoa.'
    ]
  }
];

mongoose.connect(uri)
  .then(async () => {
    console.log('Connected to MongoDB for seeding...');
    await Origami.deleteMany({});
    console.log('Deleted existing Origami models.');
    await Origami.insertMany(origamiData);
    console.log('Successfully seeded 8 Origami models.');
    process.exit(0);
  })
  .catch(err => {
    console.error('Seeding error:', err);
    process.exit(1);
  });

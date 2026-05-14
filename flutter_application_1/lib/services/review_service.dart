class ReviewService {
  static final ReviewService _instance = ReviewService._internal();

  factory ReviewService() => _instance;

  ReviewService._internal();

  // Dummy reviews data - List<Map<String, dynamic>>
  final List<Map<String, dynamic>> _reviews = [
    {
      'productId': '1',
      'customer': 'Siti Nurhaliza',
      'rating': 5,
      'comment': 'Bunga sangat segar dan indah! Packaging rapi sekali.',
      'date': '2024-12-08',
      'verified': true,
    },
    {
      'productId': '1',
      'customer': 'Budi Santoso',
      'rating': 4,
      'comment': 'Bagus, tapi ada sedikit kerusakan di petal',
      'date': '2024-12-07',
      'verified': true,
    },
    {
      'productId': '1',
      'customer': 'Ani Wijaya',
      'rating': 5,
      'comment': 'Sempurna untuk hadiah! Recommended!',
      'date': '2024-12-06',
      'verified': true,
    },
    {
      'productId': '2',
      'customer': 'Rina Kusuma',
      'rating': 5,
      'comment': 'Tulip kuning cantik dan tahan lama',
      'date': '2024-12-05',
      'verified': true,
    },
    {
      'productId': '2',
      'customer': 'Hendra Wijaya',
      'rating': 4,
      'comment': 'Cukup memuaskan',
      'date': '2024-12-04',
      'verified': true,
    },
    {
      'productId': '3',
      'customer': 'Dewi Lestari',
      'rating': 5,
      'comment': 'Matahari yang cerah dan menyenangkan!',
      'date': '2024-12-03',
      'verified': true,
    },
    {
      'productId': '3',
      'customer': 'Rendi Pratama',
      'rating': 5,
      'comment': 'Warna cerah, tahan lama, sangat puas!',
      'date': '2024-12-02',
      'verified': true,
    },
    {
      'productId': '4',
      'customer': 'Sinta Kusuma',
      'rating': 5,
      'comment': 'Sakura yang indah, terbaik untuk hadiah spesial',
      'date': '2024-12-01',
      'verified': true,
    },
    {
      'productId': '5',
      'customer': 'Bambang Setiawan',
      'rating': 5,
      'comment': 'Anggrek putih yang elegan dan tahan lama',
      'date': '2024-11-30',
      'verified': true,
    },
    {
      'productId': '6',
      'customer': 'Lisa Manobal',
      'rating': 5,
      'comment': 'Bouquet yang sangat cantik dan warna-warni!',
      'date': '2024-11-29',
      'verified': true,
    },
  ];

  List<Map<String, dynamic>> getReviewsByProductId(String productId) {
    return _reviews.where((review) => review['productId'] == productId).toList();
  }

  double getAverageRating(String productId) {
    final reviews = getReviewsByProductId(productId);
    if (reviews.isEmpty) return 0;
    final sum = reviews.fold<double>(0, (sum, review) => sum + (review['rating'] as int).toDouble());
    return sum / reviews.length;
  }

  // Tambah review untuk produk
  void addReview(String productId, String customer, int rating, String comment) {
    _reviews.add({
      'productId': productId,
      'customer': customer,
      'rating': rating,
      'comment': comment,
      'date': DateTime.now().toString().split(' ')[0],
      'verified': true,
    });
  }
}

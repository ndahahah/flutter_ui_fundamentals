class Course {
  final String code;
  final String title;
  final int credits;
  final String status;
  final String category;

  Course({
    required this.code,
    required this.title,
    required this.credits,
    required this.status,
    this.category = 'Umum',
  });

  String get statusLabel {
    if (status == 'done') return 'Selesai';
    if (status == 'active') return 'Berjalan';
    return 'Belum';
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      code: json['code'] as String,
      title: json['title'] as String,
      credits: (json['credits'] as num).toInt(),
      status: json['status'] as String,
      category: json['category'] as String? ?? 'Umum',
    );
  }
}

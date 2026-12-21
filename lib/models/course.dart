class Course {
  final int? id;
  final String code;
  final String title;
  final int credits;
  final String status;
  final String category;

  const Course({
    this.id,
    required this.code,
    required this.title,
    required this.credits,
    this.status = 'planned',
    this.category = 'Umum',
  });

  String get statusLabel {
    if (status == 'done') return 'Selesai';
    if (status == 'active') return 'Berjalan';
    return 'Belum';
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: (json['id'] as num?)?.toInt(),
      code: json['code'] as String,
      title: json['title'] as String,
      credits: (json['credits'] as num).toInt(),
      status: (json['status'] as String?) ?? 'planned',
      category: (json['category'] as String?) ?? 'Umum',
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'title': title,
    'credits': credits,
    'status': status,
  };
}

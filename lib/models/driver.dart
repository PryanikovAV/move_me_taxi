class Driver {
  final String id;
  final String name;
  final String carModel;
  final String carNumber;
  final double rating;

  Driver({
    required this.id,
    required this.name,
    required this.carModel,
    required this.carNumber,
    required this.rating,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'carModel': carModel,
      'carNumber': carNumber,
      'rating': rating,
    };
  }

  factory Driver.fromMap(Map<String, dynamic> map, String documentId) {
    return Driver(
      id: documentId,
      name: map['name'] ?? 'Неизвестный',
      carModel: map['carModel'] ?? '',
      carNumber: map['carNumber'] ?? '',
      rating: (map['rating'] ?? 5.0).toDouble(),
    );
  }
}

class TransactionModel {
  final String id;
  final String title;
  final String type;
  final String category;
  final int amount;
  final int date; // TIMESTAMP
  final String note;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.title,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    required this.note,
    required this.createdAt,
  });

  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(date * 1000);

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      title: json['title'],
      type: json['type'],
      category: json['category'],
      amount: json['amount'],
      date: json['date'],
      note: json['note'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "type": type,
      "category": category,
      "amount": amount,
      "date": date,
      "note": note,
      "createdAt": createdAt.toIso8601String(),
    };
  }
}

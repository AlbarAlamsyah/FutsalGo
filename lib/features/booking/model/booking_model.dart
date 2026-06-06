class BookingModel {
  final String id;
  final String userId;
  final String userName;
  final String fieldId;
  final String fieldName;
  final String bookingDate;
  final String startTime;
  final String endTime;
  final int duration;
  final int totalPrice;
  final String paymentMethod;
  final String paymentStatus;
  final String bookingStatus;
  final String createdAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.fieldId,
    required this.fieldName,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.totalPrice,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.bookingStatus,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'fieldId': fieldId,
      'fieldName': fieldName,
      'bookingDate': bookingDate,
      'startTime': startTime,
      'endTime': endTime,
      'duration': duration,
      'totalPrice': totalPrice,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'bookingStatus': bookingStatus,
      'createdAt': createdAt,
    };
  }

  factory BookingModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return BookingModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      fieldId: map['fieldId'] ?? '',
      fieldName: map['fieldName'] ?? '',
      bookingDate: map['bookingDate'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      duration: map['duration'] ?? 1,
      totalPrice: map['totalPrice'] ?? 0,
      paymentMethod: map['paymentMethod'] ?? '',
      paymentStatus: map['paymentStatus'] ?? '',
      bookingStatus: map['bookingStatus'] ?? '',
      createdAt: map['createdAt'] ?? '',
    );
  }
}

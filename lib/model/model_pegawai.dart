class ModelListData {
  final bool isSuccess;
  final String message;
  final List<Datum> data;

  ModelListData({
    required this.isSuccess,
    required this.message,
    required this.data,
  });

  factory ModelListData.fromJson(Map<String, dynamic> json) {
    return ModelListData(
      isSuccess: json['isSuccess'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? List<Datum>.from(json['data'].map((x) => Datum.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
        "isSuccess": isSuccess,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class Datum {
  final String id;
  final String name;
  final String position;
  final String phone;
  final String email;
  final String address;

  Datum({
    required this.id,
    required this.name,
    required this.position,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json['id'].toString(),
        name: json['name'] ?? '',
        position: json['position'] ?? '',
        phone: json['phone'] ?? '',
        email: json['email'] ?? '',
        address: json['address'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "position": position,
        "phone": phone,
        "email": email,
        "address": address,
      };
}

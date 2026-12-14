class TransportRouteModel {
  final String id;
  final String routeName;
  final String vehicleNo;
  final String driverName;
  final String driverPhone;
  final String stops;
  final int capacity;
  final String status;

  const TransportRouteModel({
    required this.id,
    required this.routeName,
    required this.vehicleNo,
    required this.driverName,
    required this.driverPhone,
    required this.stops,
    this.capacity = 40,
    this.status = 'Active',
  });

  factory TransportRouteModel.fromJson(Map<String, dynamic> json) {
    return TransportRouteModel(
      id: json['id']?.toString() ?? '',
      routeName: json['routeName']?.toString() ?? '',
      vehicleNo: json['vehicleNo']?.toString() ?? '',
      driverName: json['driverName']?.toString() ?? '',
      driverPhone: json['driverPhone']?.toString() ?? '',
      stops: json['stops']?.toString() ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 40,
      status: json['status']?.toString() ?? 'Active',
    );
  }
}

class AddressModel {
  final int id;
  final String label;
  final String recipientName;
  final String phone;
  final String fullAddress;
  final String city;
  final String postalCode;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.fullAddress,
    required this.city,
    required this.postalCode,
    this.isDefault = false,
  });

  String get formattedSummary => '$fullAddress, $city $postalCode';

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: json['label']?.toString() ?? 'Rumah',
      recipientName: json['recipientName']?.toString() ??
          json['recipient_name']?.toString() ??
          '',
      phone: json['phone']?.toString() ?? '',
      fullAddress: json['fullAddress']?.toString() ??
          json['full_address']?.toString() ??
          '',
      city: json['city']?.toString() ?? '',
      postalCode: json['postalCode']?.toString() ??
          json['postal_code']?.toString() ??
          '',
      isDefault: json['isDefault'] == true || json['is_default'] == true,
    );
  }

  Map<String, dynamic> toPayload() => {
        'label': label.trim(),
        'recipientName': recipientName.trim(),
        'phone': phone.trim(),
        'fullAddress': fullAddress.trim(),
        'city': city.trim(),
        'postalCode': postalCode.trim(),
        'isDefault': isDefault,
      };
}

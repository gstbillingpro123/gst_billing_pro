class CustomerModel {
  final int? id;
  final String name;
  final String phone;
  final String? gstin;
  final String state;
  final String? address;

  CustomerModel({
    this.id,
    required this.name,
    required this.phone,
    this.gstin,
    required this.state,
    this.address,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'gstin': gstin,
      'state': state,
      'address': address,
    };
  }

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      gstin: map['gstin'],
      state: map['state'],
      address: map['address'],
    );
  }
}

class ProductModel {
  final int? id;
  final String name;
  final String hsnCode;
  final double price;
  final double gstRate;
  final String unit;

  ProductModel({
    this.id,
    required this.name,
    required this.hsnCode,
    required this.price,
    required this.gstRate,
    required this.unit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'hsnCode': hsnCode,
      'price': price,
      'gstRate': gstRate,
      'unit': unit,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      name: map['name'],
      hsnCode: map['hsnCode'],
      price: (map['price'] as num).toDouble(),
      gstRate: (map['gstRate'] as num).toDouble(),
      unit: map['unit'],
    );
  }
}

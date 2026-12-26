import 'dart:convert';

class InvoiceItem {
  final String name;
  final String hsnCode;
  final double price;
  final int quantity;
  final double gstRate;
  final String unit;

  InvoiceItem({
    required this.name,
    required this.hsnCode,
    required this.price,
    required this.quantity,
    required this.gstRate,
    required this.unit,
  });

  double get taxableAmount => price * quantity;
  double get taxAmount => (taxableAmount * gstRate) / 100;
  double get totalAmount => taxableAmount + taxAmount;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'hsnCode': hsnCode,
      'price': price,
      'quantity': quantity,
      'gstRate': gstRate,
      'unit': unit,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      name: map['name'],
      hsnCode: map['hsnCode'],
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'],
      gstRate: (map['gstRate'] as num).toDouble(),
      unit: map['unit'],
    );
  }
}

class InvoiceModel {
  final int? id;
  final String invoiceNumber;
  final String date;
  final String customerName;
  final String customerPhone;
  final String? customerGstin;
  final String customerState;
  final bool isInterState;
  final double subtotal;
  final double totalTax;
  final double grandTotal;
  final List<InvoiceItem> items;

  InvoiceModel({
    this.id,
    required this.invoiceNumber,
    required this.date,
    required this.customerName,
    required this.customerPhone,
    this.customerGstin,
    required this.customerState,
    required this.isInterState,
    required this.subtotal,
    required this.totalTax,
    required this.grandTotal,
    required this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'date': date,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerGstin': customerGstin,
      'customerState': customerState,
      'isInterState': isInterState ? 1 : 0,
      'subtotal': subtotal,
      'totalTax': totalTax,
      'grandTotal': grandTotal,
      'itemsJson': jsonEncode(items.map((e) => e.toMap()).toList()),
    };
  }

  factory InvoiceModel.fromMap(Map<String, dynamic> map) {
    final List<dynamic> decodedItems = jsonDecode(map['itemsJson']);
    return InvoiceModel(
      id: map['id'],
      invoiceNumber: map['invoiceNumber'],
      date: map['date'],
      customerName: map['customerName'],
      customerPhone: map['customerPhone'],
      customerGstin: map['customerGstin'],
      customerState: map['customerState'],
      isInterState: map['isInterState'] == 1,
      subtotal: (map['subtotal'] as num).toDouble(),
      totalTax: (map['totalTax'] as num).toDouble(),
      grandTotal: (map['grandTotal'] as num).toDouble(),
      items: decodedItems.map((e) => InvoiceItem.fromMap(e)).toList(),
    );
  }
}

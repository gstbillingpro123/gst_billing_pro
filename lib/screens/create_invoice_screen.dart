import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../database/db_helper.dart';
import '../models/customer_model.dart';
import '../models/invoice_model.dart';
import '../models/product_model.dart';
import '../services/auth_subscription_service.dart';
import '../utils/pdf_invoice_generator.dart';
import 'subscription_plan_screen.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _customerNameCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();
  final _customerGstinCtrl = TextEditingController();
  String _selectedState = 'Assam (18)';
  String _bizState = 'Assam (18)';

  List<ProductModel> _availableProducts = [];
  List<CustomerModel> _availableCustomers = [];
  final List<InvoiceItem> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final products = await DBHelper.instance.getAllProducts();
    final customers = await DBHelper.instance.getAllCustomers();
    final biz = await AuthSubscriptionService.getBusinessProfile();
    if (!mounted) return;
    setState(() {
      _availableProducts = products;
      _availableCustomers = customers;
      _bizState = biz['state'] ?? 'Assam (18)';
      _selectedState = _bizState;
    });
  }

  bool get _isInterState => _selectedState != _bizState;

  double get _subtotal =>
      _cartItems.fold(0.0, (sum, item) => sum + item.taxableAmount);

  double get _totalTax =>
      _cartItems.fold(0.0, (sum, item) => sum + item.taxAmount);

  double get _grandTotal => _subtotal + _totalTax;

  void _addCustomItemDialog() {
    final nameCtrl = TextEditingController();
    final hsnCtrl = TextEditingController(text: '9983');
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    double gstRate = 18.0;
    String unit = 'PCS';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Item to Bill'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_availableProducts.isNotEmpty)
                  DropdownButtonFormField<ProductModel>(
                    decoration: const InputDecoration(
                      labelText: 'Select Saved Product (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    items: _availableProducts
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text('${p.name} (₹${p.price})'),
                            ))
                        .toList(),
                    onChanged: (prod) {
                      if (prod != null) {
                        setDialogState(() {
                          nameCtrl.text = prod.name;
                          hsnCtrl.text = prod.hsnCode;
                          priceCtrl.text = prod.price.toString();
                          gstRate = prod.gstRate;
                          unit = prod.unit;
                        });
                      }
                    },
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Item Name *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hsnCtrl,
                        decoration: const InputDecoration(
                          labelText: 'HSN/SAC',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Qty *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Rate (₹) *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<double>(
                        value: gstRate,
                        decoration: const InputDecoration(
                          labelText: 'GST %',
                          border: OutlineInputBorder(),
                        ),
                        items: AppConstants.gstRates
                            .map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text('${r.toInt()}%'),
                                ))
                            .toList(),
                        onChanged: (val) =>
                            setDialogState(() => gstRate = val ?? 18.0),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final price = double.tryParse(priceCtrl.text) ?? 0.0;
                final qty = int.tryParse(qtyCtrl.text) ?? 1;
                if (name.isEmpty || price <= 0 || qty <= 0) return;

                setState(() {
                  _cartItems.add(InvoiceItem(
                    name: name,
                    hsnCode: hsnCtrl.text.trim().isEmpty
                        ? 'N/A'
                        : hsnCtrl.text.trim(),
                    price: price,
                    quantity: qty,
                    gstRate: gstRate,
                    unit: unit,
                  ));
                });
                Navigator.pop(ctx);
              },
              child: const Text('Add Item'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveAndGenerateInvoice() async {
    final canCreate = await AuthSubscriptionService.canCreateInvoice();
    if (!canCreate) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Free Limit Reached'),
          content: const Text(
            'You have reached the limit of ${AppConstants.freeInvoiceLimit} free invoices. Upgrade to Pro for unlimited GST bills without watermark!',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionPlanScreen(),
                  ),
                );
              },
              child: const Text('Upgrade Now'),
            ),
          ],
        ),
      );
      return;
    }

    if (_customerNameCtrl.text.trim().isEmpty || _cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter customer name and add at least 1 item.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final invNumber =
        'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final dateStr = DateFormat('dd-MM-yyyy').format(DateTime.now());

    final invoice = InvoiceModel(
      invoiceNumber: invNumber,
      date: dateStr,
      customerName: _customerNameCtrl.text.trim(),
      customerPhone: _customerPhoneCtrl.text.trim(),
      customerGstin: _customerGstinCtrl.text.trim(),
      customerState: _selectedState,
      isInterState: _isInterState,
      subtotal: _subtotal,
      totalTax: _totalTax,
      grandTotal: _grandTotal,
      items: _cartItems,
    );

    await DBHelper.instance.insertInvoice(invoice);
    final isPro = await AuthSubscriptionService.isProActive();
    final bizProfile = await AuthSubscriptionService.getBusinessProfile();

    if (!mounted) return;
    await PdfInvoiceGenerator.generateAndPreview(
      invoice: invoice,
      bizProfile: bizProfile,
      isProUser: isPro,
    );

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _customerGstinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create GST Invoice')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Customer Details',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_availableCustomers.isNotEmpty) ...[
                    DropdownButtonFormField<CustomerModel>(
                      decoration: const InputDecoration(
                        labelText: 'Quick Select Saved Client',
                        border: OutlineInputBorder(),
                      ),
                      items: _availableCustomers
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c.name),
                              ))
                          .toList(),
                      onChanged: (client) {
                        if (client != null) {
                          setState(() {
                            _customerNameCtrl.text = client.name;
                            _customerPhoneCtrl.text = client.phone;
                            _customerGstinCtrl.text = client.gstin ?? '';
                            _selectedState = client.state;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: _customerNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Customer / Party Name *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _customerPhoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Mobile Number',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _customerGstinCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            labelText: 'Customer GSTIN',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: AppConstants.indianStates.contains(_selectedState)
                        ? _selectedState
                        : AppConstants.indianStates.first,
                    decoration: const InputDecoration(
                      labelText: 'Place of Supply (State)',
                      border: OutlineInputBorder(),
                    ),
                    items: AppConstants.indianStates
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedState = val);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isInterState
                        ? 'Tax Mode: IGST (Inter-State Supply)'
                        : 'Tax Mode: CGST + SGST (Intra-State Supply)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: _isInterState ? Colors.deepOrange : Colors.teal,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Items Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Invoice Items',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _addCustomItemDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (_cartItems.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text('No items added yet. Tap "+ Add Item".'),
                ),
              ),
            )
          else
            ..._cartItems.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              return Card(
                child: ListTile(
                  title: Text(item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${item.quantity} ${item.unit} x ₹${item.price} | GST ${item.gstRate.toInt()}%'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₹${item.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            setState(() => _cartItems.removeAt(idx)),
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 16),

          // GST Summary Box
          Card(
            color: AppTheme.primaryColor.withOpacity(0.06),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _summaryRow('Taxable Subtotal', _subtotal),
                  if (_isInterState)
                    _summaryRow('IGST Total', _totalTax)
                  else ...[
                    _summaryRow('CGST Total', _totalTax / 2),
                    _summaryRow('SGST Total', _totalTax / 2),
                  ],
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Grand Total',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${AppConstants.currencySymbol}${_grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: _saveAndGenerateInvoice,
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: const Text(
              'Save & Generate GST PDF Bill',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text('${AppConstants.currencySymbol}${amount.toStringAsFixed(2)}'),
        ],
      ),
    );
  }
}

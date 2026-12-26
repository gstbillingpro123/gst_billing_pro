import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../database/db_helper.dart';
import '../models/product_model.dart';
import '../widgets/empty_state_widget.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  List<ProductModel> _products = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final list = await DBHelper.instance.getAllProducts();
    if (!mounted) return;
    setState(() => _products = list);
  }

  void _showAddProductDialog() {
    final nameCtrl = TextEditingController();
    final hsnCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    double selectedGst = 18.0;
    String selectedUnit = 'PCS';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New Product / Service'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Product Name *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hsnCtrl,
                  decoration: const InputDecoration(
                    labelText: 'HSN / SAC Code',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Selling Price (₹) *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<double>(
                        value: selectedGst,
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
                            setDialogState(() => selectedGst = val ?? 18.0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedUnit,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          border: OutlineInputBorder(),
                        ),
                        items: AppConstants.units
                            .map((u) =>
                                DropdownMenuItem(value: u, child: Text(u)))
                            .toList(),
                        onChanged: (val) =>
                            setDialogState(() => selectedUnit = val ?? 'PCS'),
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
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final price = double.tryParse(priceCtrl.text) ?? 0.0;
                if (name.isEmpty || price <= 0) return;

                await DBHelper.instance.insertProduct(ProductModel(
                  name: name,
                  hsnCode:
                      hsnCtrl.text.trim().isEmpty ? '9983' : hsnCtrl.text.trim(),
                  price: price,
                  gstRate: selectedGst,
                  unit: selectedUnit,
                ));
                if (!mounted) return;
                Navigator.pop(ctx);
                _loadProducts();
              },
              child: const Text('Save Item'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _products.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              title: 'No Products Added',
              subtitle: 'Save your products with HSN & GST rates for fast billing.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final item = _products[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.accentTeal.withOpacity(0.15),
                      child: const Icon(Icons.shopping_bag,
                          color: AppTheme.accentTeal),
                    ),
                    title: Text(item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        'HSN: ${item.hsnCode} • GST: ${item.gstRate.toInt()}% • Unit: ${item.unit}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${AppConstants.currencySymbol}${item.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await DBHelper.instance.deleteProduct(item.id!);
                            _loadProducts();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 58),
        child: FloatingActionButton.small(
          heroTag: 'add_prod',
          onPressed: _showAddProductDialog,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class AddProductScreen extends StatelessWidget {
  const AddProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () {
                // TODO: Use image_picker to pick an image
              },
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.5)),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo, size: 40),
                      SizedBox(height: 8),
                      Text('Upload Product Image'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const TextField(decoration: InputDecoration(labelText: 'Product Name')),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'SKU/Product Code')),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            const TextField(
              decoration: InputDecoration(labelText: 'Description'),
              maxLines: 4,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                // TODO: Save product to API
              },
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('Save Product'),
            ),
          ],
        ),
      ),
    );
  }
}

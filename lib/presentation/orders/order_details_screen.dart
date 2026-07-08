import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  Future<void> _printOrder() async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('STORE ADMIN - ORDER SLIP'),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Order ID: $orderId', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
              pw.SizedBox(height: 10),
              pw.Text('Customer Name: John Doe'),
              pw.Text('Phone Number: +1 555-1234'),
              pw.Text('Delivery Address: 123 Main St, Cityville'),
              pw.SizedBox(height: 20),
              pw.Text('Products:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Bullet(text: '1x Blue T-Shirt (Size: M, Color: Blue) - \$25.00'),
              pw.Bullet(text: '2x Black Jeans (Size: 32, Color: Black) - \$120.00'),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.Text('Total Amount: \$145.00', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
              pw.Text('Payment Method: Cash on Delivery'),
              pw.Text('Date: ${DateTime.now().toString().split('.')[0]}'),
            ],
          );
        },
      ),
    );

    // This explicitly triggers printing ONLY on manual tap.
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Order_$orderId',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order Details ($orderId)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Customer Info', style: Theme.of(context).textTheme.titleLarge),
                    const Divider(),
                    const Text('Name: John Doe'),
                    const Text('Phone: +1 555-1234'),
                    const Text('Address: 123 Main St, Cityville'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Items', style: Theme.of(context).textTheme.titleLarge),
                    const Divider(),
                    const ListTile(
                      title: Text('Blue T-Shirt'),
                      subtitle: Text('Size: M, Color: Blue\nQty: 1'),
                      trailing: Text('\$25.00'),
                    ),
                    const ListTile(
                      title: Text('Black Jeans'),
                      subtitle: Text('Size: 32, Color: Black\nQty: 2'),
                      trailing: Text('\$120.00'),
                    ),
                    const Divider(),
                    const ListTile(
                      title: Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Text('\$145.00', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _printOrder,
              icon: const Icon(Icons.print),
              label: const Text('Print Order Slip'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blueAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'order_provider.dart';

class OrderDetailsScreen extends ConsumerWidget {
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
              pw.Bullet(text: '1x Blue T-Shirt (Size: M, Color: Blue) - Rs. 25.00'),
              pw.Bullet(text: '2x Black Jeans (Size: 32, Color: Black) - Rs. 120.00'),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.Text('Total Amount: Rs. 145.00', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => OrderModel(id: orderId, status: 'Unknown', totalAmount: 145.00),
    );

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Customer Info', style: Theme.of(context).textTheme.titleLarge),
                        Chip(
                          label: Text(order.status),
                          backgroundColor: order.status == 'Confirmed' ? Colors.green.shade100 : Colors.orange.shade100,
                        ),
                      ],
                    ),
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
                      trailing: Text('₹25.00'),
                    ),
                    const ListTile(
                      title: Text('Black Jeans'),
                      subtitle: Text('Size: 32, Color: Black\nQty: 2'),
                      trailing: Text('₹120.00'),
                    ),
                    const Divider(),
                    const ListTile(
                      title: Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Text('₹145.00', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ref.read(ordersProvider.notifier).rejectOrder(orderId);
                      if (context.canPop()) {
                        context.pop();
                      }
                    },
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Reject', style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: order.status == 'Confirmed' ? null : () {
                      ref.read(ordersProvider.notifier).acceptOrder(orderId);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Accept'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _printOrder,
                    icon: const Icon(Icons.print),
                    label: const Text('Print'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blueAccent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

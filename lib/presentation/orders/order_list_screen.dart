import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OrderListScreen extends StatelessWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
      ),
      body: ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) {
          final orderId = 'ORD-${1000 + index}';
          return ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.shopping_bag),
            ),
            title: Text('Order $orderId'),
            subtitle: const Text('Status: Pending\nTotal: \$150.00'),
            trailing: const Icon(Icons.chevron_right),
            isThreeLine: true,
            onTap: () {
              context.go('/orders/$orderId');
            },
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 2,
        onDestinationSelected: (index) {
          if (index == 0) context.go('/dashboard');
          if (index == 1) context.go('/inventory');
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.inventory), label: 'Inventory'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Orders'),
        ],
      ),
    );
  }
}

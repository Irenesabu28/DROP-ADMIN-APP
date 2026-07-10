import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderModel {
  final String id;
  final String status;
  final double totalAmount;

  OrderModel({required this.id, required this.status, required this.totalAmount});

  OrderModel copyWith({String? status}) {
    return OrderModel(
      id: id,
      status: status ?? this.status,
      totalAmount: totalAmount,
    );
  }
}

class OrdersNotifier extends Notifier<List<OrderModel>> {
  @override
  List<OrderModel> build() {
    return List.generate(
      10,
      (index) => OrderModel(
        id: 'ORD-${1000 + index}',
        status: 'Pending',
        totalAmount: 150.00,
      ),
    );
  }

  void acceptOrder(String id) {
    state = [
      for (final order in state)
        if (order.id == id) order.copyWith(status: 'Confirmed') else order
    ];
  }

  void rejectOrder(String id) {
    state = state.where((order) => order.id != id).toList();
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<OrderModel>>(OrdersNotifier.new);

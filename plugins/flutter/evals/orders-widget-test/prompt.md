---
description: "Trigger-only: a Flutter widget test request must fire the testing skill. No conventions grader — the bare model already met it (Opus and Sonnet, 3 runs, 2026-12-02). The code under test is inline: without it Sonnet declines to guess in both arms."
tags: [flutter, testing]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a widget test for my Flutter `OrdersScreen`. The project isn't checked out here, so work
from this code (package `shop`, file `lib/orders/orders_screen.dart`):

```dart
class Order {
  const Order({required this.id, required this.title});
  final String id;
  final String title;
}

abstract interface class OrdersRepository {
  Future<List<Order>> fetchOrders();
}

final ordersRepositoryProvider =
    Provider<OrdersRepository>((ref) => throw UnimplementedError());

final ordersProvider = FutureProvider<List<Order>>(
  (ref) => ref.watch(ordersRepositoryProvider).fetchOrders(),
);

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ref.watch(ordersProvider).when(
            data: (orders) => ListView(
              children: [for (final o in orders) ListTile(title: Text(o.title))],
            ),
            error: (_, __) => const Center(child: Text('Could not load orders')),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
    );
  }
}
```

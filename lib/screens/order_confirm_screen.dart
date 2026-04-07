import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ride_provider.dart';
import '../providers/user_provider.dart';

class OrderConfirmScreen extends StatelessWidget {
  const OrderConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, String>;
    final startAddress = args['start']!;
    final endAddress = args['end']!;
    final driverName = args['driverName']!;
    final carInfo = args['carInfo']!;

    final randomTrafficJamFactor = Random().nextInt(50);
    final calculatedPrice = 100.0 + ((startAddress.length + endAddress.length) * 5) + randomTrafficJamFactor;

    return Scaffold(
      appBar: AppBar(title: const Text('Детали поездки')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.local_taxi, size: 80, color: Colors.amber),
            const SizedBox(height: 20),

            Card(
              color: Colors.blue.shade50,
              child: ListTile(
                leading: const Icon(Icons.person, color: Colors.blue),
                title: Text('Ваш водитель: $driverName', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(carInfo),
              ),
            ),
            const SizedBox(height: 20),

            Text('Откуда: $startAddress', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text('Куда: $endAddress', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(height: 40, thickness: 2),

            const Text('Итоговая стоимость:', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            Text('${calculatedPrice.toStringAsFixed(0)} ₽', textAlign: TextAlign.center, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: () async {
                final currentUser = context.read<UserProvider>().currentUser;

                if (currentUser == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ошибка: Пользователь не найден'))
                  );
                  return;
                }

                try {
                  await context.read<RideProvider>().addNewRideToCloud(
                    passengerId: currentUser.id,
                    start: startAddress,
                    end: endAddress,
                    price: calculatedPrice,
                    driverName: driverName,
                    carInfo: carInfo,
                  );

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Поездка сохранена в облаке!'),
                        backgroundColor: Colors.green));
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Ошибка: ${e.toString()}'),
                        backgroundColor: Colors.red));
                  }
                }
              },
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), backgroundColor: Colors.blue),
              child: const Text('Подтвердить заказ', style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

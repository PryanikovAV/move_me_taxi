import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ride_provider.dart';
import '../models/ride.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  void _showRatingDialog(BuildContext context, Ride ride) {
    int currentRating = 5;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Оцените поездку', textAlign: TextAlign.center),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Водитель: ${ride.driverName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < currentRating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 40,
                          ),
                          onPressed: () {
                            setState(() => currentRating = index + 1);
                          },
                        );
                      }),
                    ),

                    const SizedBox(height: 10),
                    TextField(
                      controller: commentController,
                      decoration: const InputDecoration(
                        labelText: 'Комментарий (необязательно)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Отмена', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    try {
                      await context.read<RideProvider>().submitRating(
                        rideId: ride.id,
                        driverName: ride.driverName ?? 'Неизвестно',
                        score: currentRating,
                        comment: commentController.text.trim(),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Спасибо за оценку!'), backgroundColor: Colors.green)
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                      }
                    }
                  },
                  child: const Text('Отправить'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final rides = context.watch<RideProvider>().rides;

    return Scaffold(
      appBar: AppBar(title: const Text('История поездок')),
      body: rides.isEmpty
          ? const Center(child: Text('У вас пока нет поездок.'))
          : ListView.builder(
        itemCount: rides.length,
        itemBuilder: (context, index) {
          final ride = rides[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: const Icon(Icons.local_taxi, color: Colors.amber, size: 40),
              title: Text('${ride.startLocation} ➔ ${ride.endLocation}'),
              subtitle: Text('Водитель: ${ride.driverName}\nДата: ${ride.createdAt.day}.${ride.createdAt.month}.${ride.createdAt.year}'),
              isThreeLine: true,

              trailing: ride.isRated
                  ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: Colors.amber),
                  Text('Оценено: ${ride.ratingScore ?? 5}', style: TextStyle(fontSize: 10, color: Colors.grey))
                ],
              )
                  : ElevatedButton(
                onPressed: () => _showRatingDialog(context, ride),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                child: const Text('Оценить'),
              ),
            ),
          );
        },
      ),
    );
  }
}

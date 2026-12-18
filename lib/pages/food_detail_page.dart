import 'package:flutter/material.dart';
import '../models/food.dart';

class FoodDetailPage extends StatelessWidget {
  final Food food;
  const FoodDetailPage({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      appBar: AppBar(
        title: const Text('Detail Resep'),
        backgroundColor: const Color(0xFFFAF7F0),
        foregroundColor: const Color(0xFF68452C),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 170,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEFE4D5),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                size: 72,
                color: Color(0xFF68452C),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              food.title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF68452C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${food.category} • ${food.minutes} menit',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Text(
              food.summary.isEmpty
                  ? 'Deskripsi belum tersedia.'
                  : food.summary,
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 20),
            const Text(
              'Bahan-bahan',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (food.ingredients.isEmpty)
              const Text('Data bahan belum tersedia.'),
            ...food.ingredients.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Langkah memasak',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (food.steps.isEmpty)
              const Text('Langkah memasak belum tersedia.'),
            ...food.steps.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: const Color(0xFFEFE4D5),
                      child: Text(
                        '${entry.key + 1}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF68452C),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(child: Text(entry.value)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

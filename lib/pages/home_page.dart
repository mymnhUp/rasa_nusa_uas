
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import 'food_list_page.dart';
import 'review_page.dart';
import 'profile_page.dart';
import 'trash_page.dart';
import 'activity_page.dart';

const Color brown = Color(0xFF68452C);
const Color cream = Color(0xFFFAF7F0);

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final HomeController controller = Get.put(HomeController());

  final List<Widget> pages = [
    HomeContent(),
    FoodListPage(),
    ReviewPage(),
    ProfilePage(),
    TrashPage(),
    ActivityPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Scaffold(
        backgroundColor: cream,

        // AppBar dengan ikon profil di samping tulisan RasaNusa
        appBar: AppBar(
          backgroundColor: cream,
          elevation: 0,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'RasaNusa',
                style: TextStyle(
                  color: brown,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'Profil',
                onPressed: () {
                  controller.changePage(3);
                },
                icon: const Icon(
                  Icons.account_circle_outlined,
                  color: brown,
                  size: 28,
                ),
              ),
            ],
          ),
        ),

        // Konten halaman
        body: IndexedStack(
          index: controller.selectedIndex.value,
          children: pages,
        ),

        // Navigasi bawah tanpa ikon profil
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.selectedIndex.value == 3
              ? 0
              : controller.selectedIndex.value > 3
              ? controller.selectedIndex.value - 1
              : controller.selectedIndex.value,
          onTap: (index) {
            const pageIndexes = [0, 1, 2, 4, 5];
            controller.changePage(pageIndexes[index]);
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: brown,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu),
              label: 'Resep',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.rate_review_outlined),
              label: 'Review',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.delete_outline),
              label: 'Sampah',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'Riwayat',
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// HALAMAN BERANDA
// ==========================================

class HomeContent extends StatelessWidget {
  HomeContent({super.key});

  final HomeController controller = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner utama
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: brown,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.restaurant,
                  color: Colors.white,
                  size: 40,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Jelajahi Kekayaan Rasa Indonesia',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Temukan berbagai resep Nusantara dan bagikan pengalaman kulinermu bersama RasaNusa.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Judul kategori
          const Text(
            'Jelajahi RasaNusa',
            style: TextStyle(
              color: brown,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          // Kategori resep dan review
          Row(
            children: [
              Expanded(
                child: _buildCategoryCard(
                  icon: Icons.menu_book,
                  title: 'Resep Nusantara',
                  description: 'Temukan berbagai resep makanan.',
                  onTap: () => controller.changePage(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCategoryCard(
                  icon: Icons.rate_review,
                  title: 'Review Kuliner',
                  description: 'Lihat dan bagikan ulasan.',
                  onTap: () => controller.changePage(2),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Kategori sampah dan riwayat
          Row(
            children: [
              Expanded(
                child: _buildCategoryCard(
                  icon: Icons.delete_outline,
                  title: 'Tempat Sampah',
                  description: 'Kelola data yang dihapus.',
                  onTap: () => controller.changePage(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCategoryCard(
                  icon: Icons.history,
                  title: 'Riwayat Aktivitas',
                  description: 'Lihat aktivitas aplikasi.',
                  onTap: () => controller.changePage(5),
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Tentang RasaNusa
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: brown.withOpacity(0.15),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tentang RasaNusa',
                  style: TextStyle(
                    color: brown,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'RasaNusa merupakan aplikasi yang menghadirkan berbagai resep kuliner Nusantara. Pengguna dapat menjelajahi resep, membaca ulasan, dan berbagi pengalaman kuliner.',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Widget kartu kategori
  Widget _buildCategoryCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 155,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: brown.withOpacity(0.15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: brown,
              size: 30,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: brown,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              description,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
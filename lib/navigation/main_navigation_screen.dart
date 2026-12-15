import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../features/home/presentation/screens/home_screen.dart';
import '../features/locations/presentation/screens/map_screen.dart';
import '../features/locations/presentation/screens/saved_locations_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  LatLng? _selectedLocation;

  // Harita ekranını yeniden oluşturmak için kullanılır.
  int _mapScreenVersion = 0;

  static const Color _primaryColor = Color(0xFF7655D9);
  static const Color _backgroundColor = Color(0xFFF7F5FC);

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;

    setState(() {
      // Harita sekmesinden başka bir sekmeye geçiliyorsa
      // geçici seçim ve arama ekranı sıfırlansın.
      if (_selectedIndex == 1 && index != 1) {
        _selectedLocation = null;
        _mapScreenVersion++;
      }

      _selectedIndex = index;
    });
  }

  void _onSavedLocationSelected(LatLng location) {
    setState(() {
      _selectedLocation = location;
      _selectedIndex = 1;
    });
  }

  List<Widget> get _screens => [
        HomeScreen(
          onNavigate: _onItemTapped,
        ),
        MapScreen(
          key: ValueKey(_mapScreenVersion),
          selectedLocation: _selectedLocation,
        ),
        SavedLocationsScreen(
          onLocationSelected: _onSavedLocationSelected,
        ),
        const ProfileScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              _navigationItem(
                index: 0,
                icon: Icons.home_rounded,
                label: 'Ana Sayfa',
              ),
              _navigationItem(
                index: 1,
                icon: Icons.map_rounded,
                label: 'Harita',
              ),
              _navigationItem(
                index: 2,
                icon: Icons.bookmark_rounded,
                label: 'Konumlarım',
              ),
              _navigationItem(
                index: 3,
                icon: Icons.person_rounded,
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navigationItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: 9,
            horizontal: 3,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? _primaryColor.withValues(alpha: 0.11)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 23,
                color: isSelected
                    ? _primaryColor
                    : Colors.grey.shade500,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isSelected
                      ? _primaryColor
                      : Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/providers/globalProvider.dart';
import 'package:shop_app/screens/bags_screen.dart';
import 'package:shop_app/screens/favorite_screen.dart';
import 'package:shop_app/screens/profile_screen.dart';
import 'package:shop_app/screens/shop_screen.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  List<Widget> Pages = [
    const ShopPage(),
    BagsPage(),
    const FavoritePage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<Global_provider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: Pages[provider.currentIdx],
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: provider.currentIdx,
            onTap: provider.changeCurrentIdx,
            selectedItemColor: Color(0xFF8E24AA),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.shop),
                label: 'Shop',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.shopping_basket),
                label: 'Bag',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.favorite),
                label: 'Favorite',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

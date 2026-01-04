import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_france/pages/account_page.dart';
import 'package:my_france/pages/home_page.dart';
import 'package:my_france/pages/travel_page.dart';
import 'package:my_france/providers/user_provider.dart';

void main() {
  runApp(const MainApp());
  Get.put<UserProvider>(UserProvider());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int selectedField = 1;
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      home: Scaffold(
        body: Row(
          children: [
            sideBar(),
            Expanded(child: selectedView()),
          ],
        ),
      ),
    );
  }

  SizedBox sideBar() {
    return SizedBox(
      width: 150,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  selectedField = 0;
                });
              },
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  color: selectedField == 0 ? Colors.grey.shade200 : null,
                  border: Border.all(
                    color: selectedField == 0
                        ? Colors.blue
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      foregroundImage: AssetImage(
                        "assets/location_image/art_icon_la_tour_eiffel.png",
                      ),
                    ),
                    Text("My France"),
                  ],
                ),
              ),
            ),

            sideBarTile(1, "Home", Icons.home),
            sideBarTile(2, "Travel", Icons.map),
            sideBarTile(3, "Account", Icons.account_circle),
          ],
        ),
      ),
    );
  }

  InkWell sideBarTile(int index, String data, IconData icon) {
    return InkWell(
      onTap: () {
        setState(() {
          selectedField = index;
        });
      },
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: selectedField == index ? Colors.grey.shade200 : null,
          border: Border.all(
            color: selectedField == index ? Colors.blue : Colors.transparent,
          ),
        ),
        child: Row(children: [Icon(icon), Text(data)]),
      ),
    );
  }

  Widget selectedView() {
    if (selectedField == 0) return HomePage();
    if (selectedField == 1) return HomePage();
    if (selectedField == 2) return TravelPage();
    if (selectedField == 3) return AccountPage();
    return HomePage();
  }
}

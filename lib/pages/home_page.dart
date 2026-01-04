import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_france/providers/user_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Widget? leftWidget;
  Widget? rightWidget;
  int seletedCard = -1;
  final UserProvider userProvider = Get.find<UserProvider>();

  @override
  void initState() {
    super.initState();
    leftWidget = Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Diaries",
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 0,
                runSpacing: 0,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [for (int i = 0; i < 11; i++) homepageCard(i)],
              ),
            ),
          ),
        ],
      ),
    );
    rightWidget = Stack(
      children: [
        Align(
          alignment: Alignment.center,
          child: SizedBox(
            height: 200,
            width: 200,
            child: Image.asset(
              "assets/location_image/art_icon_arc_de_triomphe.png",
            ),
          ),
        ),

        Align(
          alignment: Alignment.center + Alignment(.3, -.2),
          child: SizedBox(
            height: 200,
            width: 200,
            child: Image.asset(
              "assets/location_image/art_icon_la_tour_eiffel.png",
              opacity: AlwaysStoppedAnimation(.6),
            ),
          ),
        ),

        Align(
          alignment: Alignment.center + Alignment(0, .3),
          child: Text(
            "Welcome to France",
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget highLightRightWidget(int index) {
    return Column(
      children: [
        Flexible(
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  "assets/location_image/scene_${(index) % 11 + 1}.jpg",
                  fit: BoxFit.cover,
                  width: double.maxFinite,
                ),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  onPressed: () {
                    setState(() {
                      rightWidget = null;
                      seletedCard = -1;
                    });
                  },
                  icon: Icon(Icons.close),
                ),
              ),

              Align(
                alignment: Alignment.topRight,
                child: Obx(
                  () => IconButton(
                    onPressed: () {
                      if (userProvider.isLoggedIn.value) {
                        userProvider.toggleFavorite(index);
                        Get.snackbar(
                          userProvider.isFavorite(index)
                              ? "Added to favorites"
                              : "Removed from favorites",
                          "Nice trip in paris $index",
                        );
                      } else {
                        Get.snackbar("Please sign in", "");
                      }
                    },
                    icon: Icon(
                      userProvider.isFavorite(index)
                          ? Icons.star
                          : Icons.star_outline,
                      color: userProvider.isFavorite(index)
                          ? Colors.amber
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Flexible(
          flex: 2,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Text("Nice trip in paris $index"),
                      Text("Nice trip in paris description $index"),
                    ],
                  ),
                  IconButton(
                    onPressed: () async {
                      final data = ClipboardData(
                        text: "Nice trip in paris $index",
                      );
                      await Clipboard.setData(data);
                      Get.snackbar(
                        "copy succesful",
                        "Nice trip in paris $index",
                      );
                    },
                    icon: Icon(Icons.copy),
                  ),
                ],
              ),
              Text(
                DateFormat("MMM d, y HH:mm a").format(DateTime(2026, 1, index)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget homepageCard(int i) {
    return InkWell(
      onTap: () {
        setState(() {
          seletedCard = i;
          rightWidget = highLightRightWidget(i);
        });
      },
      child: SizedBox(
        width: 200,
        child: Card(
          margin: EdgeInsets.zero,
          color: seletedCard == i ? Colors.blue[100] : null,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Image.asset("assets/location_image/scene_${(i) % 11 + 1}.jpg"),
                Text("Nice trip in paris $i"),
                Text("Nice trip in paris description $i"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void swapWidgets() {
    setState(() {
      final temp = leftWidget;
      leftWidget = rightWidget;
      rightWidget = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: DragTarget<String>(
            onAcceptWithDetails: (data) {
              if (data.data == 'right') {
                swapWidgets();
              }
            },
            builder: (context, candidateData, rejectedData) {
              return Draggable<String>(
                data: 'left',
                feedback: SizedBox(
                  width: MediaQuery.of(context).size.width / 2,
                  height: MediaQuery.of(context).size.height,
                  child: Material(
                    color: Colors.transparent,
                    child: Opacity(
                      opacity: 0.7,
                      child: leftWidget ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
                childWhenDragging: Container(color: Colors.grey[300]),
                child: leftWidget ?? const SizedBox.shrink(),
              );
            },
          ),
        ),
        Flexible(
          child: DragTarget<String>(
            onAcceptWithDetails: (data) {
              if (data.data == 'left') {
                swapWidgets();
              }
            },
            builder: (context, candidateData, rejectedData) {
              return Draggable<String>(
                data: 'right',
                feedback: SizedBox(
                  width: MediaQuery.of(context).size.width / 2,
                  height: MediaQuery.of(context).size.height,
                  child: Material(
                    color: Colors.transparent,
                    child: Opacity(
                      opacity: 0.7,
                      child: rightWidget ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
                childWhenDragging: Container(color: Colors.grey[300]),
                child: rightWidget ?? const SizedBox.shrink(),
              );
            },
          ),
        ),
      ],
    );
  }
}

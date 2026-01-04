import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/route_manager.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:my_france/services/json_reader.dart';
import 'package:screenshot/screenshot.dart';
import 'package:url_launcher/url_launcher_string.dart';

class TravelPage extends StatefulWidget {
  const TravelPage({super.key});

  @override
  State<TravelPage> createState() => _TravelPageState();
}

class _TravelPageState extends State<TravelPage> {
  late Future<List> markers;
  final TransformationController controller = TransformationController();
  bool ispainting = false;
  final List<Offset> drawnPoints = [];
  final ScreenshotController screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    markers = JsonReader.readJson("assets/data/markers.json");
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: markers,
      builder: (context, asyncSnapshot) {
        if (asyncSnapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        return Stack(
          children: [
            Positioned.fill(
              child: Screenshot(
                controller: screenshotController,
                child: InteractiveViewer(
                  transformationController: controller,
                  boundaryMargin: EdgeInsets.all(double.infinity),
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Stack(
                    children: [
                      Image.asset(
                        "assets/location_image/map_paris_city.jpg",
                        fit: BoxFit.contain,
                      ),

                      for (final marker in asyncSnapshot.data!)
                        Positioned(
                          left:
                              marker["location_mark_x_y_of_map_image"][0]
                                  .toDouble() *
                              .4,
                          top:
                              marker["location_mark_x_y_of_map_image"][1]
                                  .toDouble() *
                              .3,
                          child: IconButton(
                            onPressed: () {
                              Get.dialog(markerDialog(marker));
                            },
                            icon: Icon(
                              Icons.location_pin,
                              size: 48,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      if (ispainting)
                        Positioned.fill(
                          child: GestureDetector(
                            onPanUpdate: (details) {
                              setState(() {
                                drawnPoints.add(details.localPosition);
                              });
                            },
                          ),
                        ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: DrawnLine(drawnPoints: drawnPoints),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Align(
              alignment: Alignment(-.95, -.9),
              child: Text(
                "Populiar Locations",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32),
              ),
            ),

            Align(
              alignment: Alignment(.95, .9),
              child: IconButton.filled(
                onPressed: () {
                  _saveMapImage();
                },
                icon: Icon(Icons.download, size: 48),
              ),
            ),

            Align(
              alignment: Alignment(.95, .7),
              child: IconButton.filled(
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    ispainting ? Colors.blue : Colors.grey,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    ispainting = !ispainting;
                  });
                },
                icon: Icon(Icons.draw, size: 48),
              ),
            ),
          ],
        );
      },
    );
  }

  Dialog markerDialog(marker) {
    return Dialog(
      child: SizedBox(
        width: Get.width / 3 * 2,
        height: Get.height / 5 * 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      marker["location_name"],
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Text(marker["location_introduction"]),
                            SizedBox(height: 16),
                            TextButton(
                              onPressed: () async {
                                final url =
                                    "geo:0,0?q=${Uri.encodeComponent(marker["location_name"])}";
                                final canLaunch = await canLaunchUrlString(url);
                                if (canLaunch) {
                                  await launchUrlString(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } else {
                                  await launchUrlString(
                                    "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(marker["location_name"])}",
                                  );
                                }
                              },
                              child: Text("Go Now!"),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Image.asset(
                              width: double.maxFinite,
                              "assets/location_image/${marker["location_scene_image"]}",
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(height: 8),
                          Expanded(
                            child: Image.asset(
                              "assets/location_image/${marker["location_map_image"]}",
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveMapImage() async {
    final image = await screenshotController.capture();
    if (image != null) {
      final result = await ImageGallerySaverPlus.saveImage(
        Uint8List.fromList(image),
      );
      print(result);
      if (result["isSuccess"]) {
        Get.snackbar("succes", result.toString());
      } else {
        Get.snackbar("something went wrong", "result", colorText: Colors.red);
      }
    }
  }
}

class DrawnLine extends CustomPainter {
  final List<Offset> drawnPoints;

  DrawnLine({super.repaint, required this.drawnPoints});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    ;
    final Path path = Path();
    for (var offset in drawnPoints) {
      path.lineTo(offset.dx, offset.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

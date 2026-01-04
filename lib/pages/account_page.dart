import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:my_france/providers/user_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool isHidden = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formkey = GlobalKey();
  final AudioPlayer player = AudioPlayer();
  final UserProvider userProvider = Get.find<UserProvider>();

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  void dispose() {
    super.dispose();
    player.dispose();
  }

  void init() async {
    try {
      await player.setAsset("assets/audio/sign_in_succes.mp3");
      await player.load();
    } catch (e) {
      print("Error loading audio source: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    var data =
        """Lorem ipsum dolor sit amet, consectetur adipiscing elit. Pellentesque aliquet diam non nisi pellentesque aliquet. Suspendisse semper tortor quis risus sagittis ultrices. Pellentesque facilisis finibus lobortis. Suspendisse potenti. Vestibulum sed cursus magna, ut bibendum nulla. Proin maximus fermentum augue a lobortis. Fusce vel massa nec eros consectetur ornare. Nunc eu rutrum risus. Maecenas ac felis a turpis fermentum tempor eu non justo. Pellentesque consequat quam at molestie aliquam. Cras at iaculis erat. Morbi lobortis in erat a volutpat. Pellentesque purus quam, imperdiet id nunc eget, rutrum commodo mi.

Sed sed urna id purus porta suscipit. Etiam id vestibulum justo. Maecenas vel purus convallis, auctor enim eget, molestie dui. Nunc porttitor malesuada molestie. Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia curae; Donec eu eros leo. Nullam molestie mattis turpis, a vehicula arcu lacinia vel.

Vivamus quis nisl eget purus gravida tincidunt sit amet vitae est. Vivamus urna risus, posuere in placerat ac, luctus vitae libero. Sed sodales volutpat nisi sed ullamcorper. Nullam vehicula luctus lacus, eu venenatis tellus lobortis vel. Nullam ex felis, consectetur ac vulputate ac, maximus sed metus. Pellentesque condimentum massa nulla, tincidunt pretium odio pretium quis. Fusce consequat non ligula ut luctus. Curabitur sagittis quis est non molestie. Integer hendrerit finibus nulla, id mollis elit aliquam sed. Vestibulum iaculis consectetur elit, et sollicitudin mi rhoncus id. Vestibulum in placerat justo. Duis nec dapibus neque. Duis ac diam porta tortor rhoncus fringilla.

Interdum et malesuada fames ac ante ipsum primis in faucibus. Donec eget elementum nisi. Nunc eget elit nec lacus imperdiet mattis. Aenean euismod et felis et venenatis. Nunc auctor luctus lectus, sed cursus risus consectetur feugiat. Donec porttitor odio eget sapien viverra, in egestas nisl tincidunt. Pellentesque habitant morbi tristique senectus et netus et malesuada fames ac turpis egestas. Aliquam semper nisi at felis semper porttitor. Integer pulvinar ipsum euismod erat imperdiet, in cursus metus eleifend.

""";
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: userProvider.isLoggedIn.value
                ? endLogingLeft()
                : startLoginLeft(),
          ),
          Expanded(
            child: userProvider.isLoggedIn.value
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "My Favorites",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Obx(
                          () => userProvider.favorites.isEmpty
                              ? Center(
                                  child: Text(
                                    "No favorites yet. Go to Diaries to add some!",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                )
                              : SingleChildScrollView(
                                  child: Column(
                                    spacing: 12,
                                    children: [
                                      for (int index in userProvider.favorites)
                                        SizedBox(
                                          height: 200,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text("Nice trip to paris $index"),
                                              Row(
                                                spacing: 12,
                                                children: [
                                                  Text("Liam"),
                                                  Text(
                                                    DateFormat(
                                                      "MMM d, y HH:mm a",
                                                    ).format(
                                                      DateTime(2026, 1, index),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      data,
                                                      maxLines: 4,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  Image.asset(
                                                    "assets/location_image/scene_${(index) % 11 + 1}.jpg",
                                                    fit: BoxFit.cover,
                                                    width: 100,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                    ],
                  )
                : startLoginRight(),
          ),
        ],
      ),
    );
  }

  Widget endLogingLeft() {
    return Container(
      color: Colors.grey.shade200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 16,
        children: [
          Icon(Icons.account_circle_outlined),
          Obx(() => Text(userProvider.username.value)),
          ElevatedButton(
            onPressed: () {
              userProvider.logout();
            },
            child: Text("Sign out"),
          ),
          Text("to change the other account"),
          Obx(
            () => Container(
              width: 100,
              height: 100,
              color: Colors.blue,
              child: Center(
                child: Column(
                  spacing: 12,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "${userProvider.favorites.length}",
                      style: TextStyle(color: Colors.white, fontSize: 24),
                    ),
                    Text("Favorites", style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Form startLoginRight() {
    return Form(
      autovalidateMode: AutovalidateMode.always,
      key: formkey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 16,
        children: [
          Text(
            "Sign in/up",
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          TextFormField(
            controller: emailController,
            validator: (value) {
              if (value == null) {
                return "Invalid Email";
              }
              if (!GetUtils.isEmail(value)) {
                return "Invalid Email";
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: "Your Email Address",
              hint: Text("Your Email Address"),
            ),
          ),
          TextFormField(
            controller: passwordController,
            obscureText: isHidden,
            validator: (value) {
              if (value == null) return "Invalid Password";
              if (value.length <= 6 && !value.contains(RegExp(r'[0-9]'))) {
                return "Invalid Password";
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: "Your Password",
              hint: Text("Your Email Address"),
              suffixIcon: IconButton.filled(
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(Colors.black),
                  foregroundColor: WidgetStatePropertyAll(Colors.white),
                ),
                onPressed: () {
                  setState(() {
                    isHidden = !isHidden;
                  });
                },
                icon: Icon(Icons.visibility),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formkey.currentState?.validate() ?? false) {
                await player.play();
                print("playing");
                userProvider.login(emailController.text);
              }
            },
            child: Text("Sign in/up"),
          ),
          TextButton(
            onPressed: () async {
              try {
                final WebViewController webViewController = WebViewController()
                  ..setJavaScriptMode(JavaScriptMode.unrestricted)
                  ..setBackgroundColor(const Color(0x00000000))
                  ..setNavigationDelegate(
                    NavigationDelegate(
                      onProgress: (int progress) {},
                      onPageStarted: (String url) {},
                      onPageFinished: (String url) {},
                      onWebResourceError: (WebResourceError error) {
                        print('WebView error: ${error.description}');
                      },
                    ),
                  )
                  ..loadRequest(
                    Uri.http("152.70.59.133:3000", "/api/user-agreement"),
                  );

                Get.dialog(
                  Dialog(
                    child: SizedBox(
                      height: Get.height / 2,
                      width: Get.width / 3 * 2,
                      child: WebViewWidget(controller: webViewController),
                    ),
                  ),
                );
              } catch (e) {
                print('Error loading WebView: $e');
                Get.snackbar(
                  'Error',
                  'Unable to load user agreement. Please try again.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            },
            child: Text(
              "READ USER AGREEMENT",
              style: TextStyle(
                color: Colors.blue,
                decorationThickness: 3,
                decorationStyle: TextDecorationStyle.solid,
                decoration: TextDecoration.underline,
                decorationColor: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Column startLoginLeft() {
    return Column(
      spacing: 16,
      children: [
        Icon(Icons.account_circle, size: 100),
        TextButton(
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(Colors.blue),
            foregroundColor: WidgetStatePropertyAll(Colors.white),
          ),
          onPressed: () {},
          child: Text("Join us now"),
        ),
        Text("to discover more sights of France"),
      ],
    );
  }
}

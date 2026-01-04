import 'package:get/get.dart';

class UserProvider extends GetxController {
  RxBool isLoggedIn = false.obs;
  RxString email = "".obs;
  RxString username = "".obs;
  RxInt favoritesCount = 10.obs;
  RxList<int> favorites = <int>[].obs;

  void login(String userEmail) {
    email.value = userEmail;
    username.value = userEmail.split('@')[0];
    isLoggedIn.value = true;
  }

  void logout() {
    email.value = "";
    username.value = "";
    isLoggedIn.value = false;
    favorites.clear();
  }

  void toggleFavorite(int index) {
    if (favorites.contains(index)) {
      favorites.remove(index);
    } else {
      favorites.add(index);
    }
  }

  bool isFavorite(int index) {
    return favorites.contains(index);
  }
}

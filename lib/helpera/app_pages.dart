import 'package:get/get.dart';
import 'package:todo_api/controllers/todo_controller.dart';
import 'package:todo_api/screens/todo_list_screen.dart';
import 'routes.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_screen.dart';
import '../controllers/auth_controller.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.MAIN,
      page: () => const MainScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => const TodoListScreen());
        Get.lazyPut(() => TodoController());
      }),
    ),
    GetPage(
      name: AppRoutes.TODO,
      page: () => const TodoListScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => TodoController());
      }),
    ),
  ];
}

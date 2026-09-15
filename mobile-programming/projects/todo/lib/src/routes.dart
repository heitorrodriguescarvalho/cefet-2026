import 'package:flutter/material.dart';
import 'package:todo/src/ui/views/home/home_page.dart';
import 'package:todo/src/ui/views/new_task/new_task_page.dart';

class Routes {
  static String homePage = "/";
  static String newTaskPage = "/new-task";

  static Map<String, Widget Function(BuildContext)> paths = {
    homePage: (context) => const HomePage(),
    newTaskPage: (context) => const NewTaskPage(),
  };
}

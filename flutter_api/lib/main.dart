import 'package:flutter/material.dart';
import 'package:flutter_api/providers/todo_provider.dart';
import 'package:flutter_api/screens/homepage.dart';
import 'package:provider/provider.dart';

void main() => (runApp(MyApp()));

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TodoProvider>(
          create: (context) => TodoProvider(),
        ),
      ],
      child: MaterialApp(home: HomePage(), debugShowCheckedModeBanner: false),
    );
  }
}

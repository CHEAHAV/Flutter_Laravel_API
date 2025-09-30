import 'package:flutter/material.dart';
import 'package:flutter_api/models/todo.dart';
import 'package:flutter_api/providers/todo_provider.dart';
import 'package:flutter_api/screens/create_screens.dart';
import 'package:flutter_api/screens/update_screen.dart';
import 'package:jiffy/jiffy.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        Provider.of<TodoProvider>(context, listen: false).getTodoList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const FlutterLogo(size: 40),
            const SizedBox(width: 50),
            const Text(
              "Data store API",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blue,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          Provider.of<TodoProvider>(context, listen: false).getTodoList();
        },
        child: Consumer<TodoProvider>(
          builder: (BuildContext context, TodoProvider todoProvider, Widget? widget) {
            // Check if todos list is empty before building the ListView
            if (todoProvider.todos.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView.builder(
              itemCount: todoProvider.todos.length,
              itemBuilder: (BuildContext context, int index) {
                Todo todo = todoProvider.todos[index];
                return Card(
                  elevation: 2,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.25,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.grey,
                        ),
                        child: Image.network(
                          "http://10.0.2.2:8000${todo.pathName}",
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.62,
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              todo.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black,
                              ),
                              maxLines: 1,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              todo.description ?? "",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "${todo.createdBy} ● ${Jiffy.parseFromDateTime(todo.createdAt).fromNow().replaceFirst(RegExp(r'(^an)|(^a)'), "1")}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.10,
                        alignment: Alignment.center,
                        child: PopupMenuButton<void Function()>(
                          itemBuilder: (context) {
                            return [
                              PopupMenuItem(
                                onTap: () {
                                  Future.delayed(Duration(milliseconds: 300), () {
                                    Navigator.push(
                                      // ignore: use_build_context_synchronously
                                      context,
                                      PageTransition(
                                        type: PageTransitionType.rightToLeft,
                                        duration: Duration(microseconds: 700),
                                        child: UpdateScreen(todo: todo),
                                      ),
                                    );
                                  });
                                },
                                child: const ListTile(
                                  leading: Icon(
                                    Icons.edit,
                                    size: 24,
                                    color: Colors.black,
                                  ),
                                  title: Text("Update"),
                                ),
                              ),
                              PopupMenuItem(
                                onTap: () {
                                  _onDelete(todo.id);
                                },
                                child: const ListTile(
                                  leading: Icon(
                                    Icons.delete,
                                    size: 24,
                                    color: Colors.red,
                                  ),
                                  title: Text("Delete"),
                                ),
                              ),
                            ];
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Future.delayed(Duration(milliseconds: 300), () {
            Navigator.push(
              // ignore: use_build_context_synchronously
              context,
              PageTransition(
                type: PageTransitionType.bottomToTop,
                duration: Duration(microseconds: 700),
                child: CreateScreen(),
              ),
            );
          });
        },
        tooltip: 'Increment',
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(100)),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _onDelete(int id) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('AlertDialog Title'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('This is a demo alert dialog.'),
                Text('Would you like to approve of this message?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text("Cancel", style: TextStyle(fontSize: 18)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text(
                "Delete",
                style: TextStyle(fontSize: 18, color: Colors.red),
              ),
              onPressed: () {
                context.read<TodoProvider>().deleteTodoList(id).whenComplete(
                  () {
                    // ignore: use_build_context_synchronously
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}

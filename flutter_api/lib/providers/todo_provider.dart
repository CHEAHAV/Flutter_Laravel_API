import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_api/models/todo.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class TodoProvider extends ChangeNotifier {
  List<Todo> todos = [];

  Future<void> getTodoList() async {
    Uri url = Uri.parse("http://10.0.2.2:8000/api/todo");

    try {
      http.Response response = await http.get(url);
      if (response.statusCode == 200) {
        Map<String, dynamic> result = json.decode(response.body);
        todos = List<Todo>.from(
          result["data"].map((value) => Todo.fromjson(value)),
        );
      } else {
        throw Exception("Error");
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    notifyListeners();
  }

  Future<void> createTodoList({
    required String title,
    required String createBy,
    required String description,
    required XFile imageFile,
  }) async {
    Uri url = Uri.parse("http://10.0.2.2:8000/api/todo");

    try {
      File file = File(imageFile.path);
      Uint8List byte = await file.readAsBytes();

      http.MultipartRequest request = http.MultipartRequest("POST", url)
        ..fields["title"] = title
        ..fields["created_by"] = createBy
        ..fields["description"] = description
        ..files.add(
          http.MultipartFile.fromBytes(
            "imageFile",
            byte,
            filename: imageFile.name,
          ),
        );
      http.StreamedResponse response = await request.send();
      if (response.statusCode == 200) {
        String responseStream = await response.stream.bytesToString();
        todos.insert(0, Todo.fromjson(json.decode(responseStream)["data"]));
      } else {
        throw Exception("Error");
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    notifyListeners();
  }

  Future<void> updateTodoList({
    required int id,
    required String title,
    required String createBy,
    required String description,
    XFile? imageFile,
  }) async {
    Uri url = Uri.parse("http://10.0.2.2:8000/api/todo/$id");

    try {
      http.MultipartRequest request = http.MultipartRequest("POST", url)
        ..fields["title"] = title
        ..fields["created_by"] = createBy
        ..fields["description"] = description;

      if (imageFile != null) {
        File file = File(imageFile.path);
        Uint8List byte = await file.readAsBytes();

        request.files.add(
          http.MultipartFile.fromBytes(
            "imageFile",
            byte,
            filename: imageFile.name,
          ),
        );
      }
      http.StreamedResponse response = await request.send();
      if (response.statusCode == 200) {
        String responseStream = await response.stream.bytesToString();

        int indexOfTodo = todos.indexWhere((todo) => todo.id == id);
        todos[indexOfTodo] = Todo.fromjson(json.decode(responseStream)["data"]);
      } else {
        throw Exception("Error");
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    notifyListeners();
  }

  Future<void> deleteTodoList(int id) async {
    Uri url = Uri.parse("http://10.0.2.2:8000/api/todo/$id");

    try {
      http.Response response = await http.delete(url);
      if (response.statusCode == 200) {
        int indexOfTodo = todos.indexWhere((todo) => todo.id == id);
        todos.removeAt(indexOfTodo);
      } else {
        throw Exception("Error");
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    notifyListeners();
  }
}

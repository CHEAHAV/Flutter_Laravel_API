import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_api/models/todo.dart';
import 'package:flutter_api/providers/todo_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class UpdateScreen extends StatefulWidget {
  const UpdateScreen({super.key, required this.todo});

  final Todo todo;

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  final _formkey = GlobalKey<FormState>();
  String _title = "";
  String _createdBy = "";
  String _description = "";
  String _pathName = "";
  XFile? _imageFile;
  bool _loading = false;

  @override
  void initState() {
    setState(() {
      _title = widget.todo.title;
      _createdBy = widget.todo.createdBy;
      _description = widget.todo.description ?? "";
      _pathName = widget.todo.pathName ?? "";
    });
    super.initState();
  }

  void _pickImage() async {
    XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageFile = image;
      });
    }
  }

  void _onEdit() async {
    if (_formkey.currentState!.validate()) {
      setState(() {
        _loading = true;
      });
      _formkey.currentState!.save();

      await context
          .read<TodoProvider>()
          .updateTodoList(
            id: widget.todo.id,
            title: _title,
            createBy: _createdBy,
            description: _description,
            imageFile: _imageFile,
          )
          .whenComplete(() {
            setState(() {
              _loading = false;
            });
            // ignore: use_build_context_synchronously
            Navigator.pop(context);
          });
    }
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
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              child: Form(
                key: _formkey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_imageFile != null)
                      Container(
                        alignment: Alignment.center,
                        width: MediaQuery.of(context).size.width * 1,
                        margin: EdgeInsets.only(bottom: 8),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.4,
                          child: Card(
                            child: Image.file(
                              File(_imageFile!.path),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        alignment: Alignment.center,
                        width: MediaQuery.of(context).size.width * 1,
                        margin: EdgeInsets.only(bottom: 8),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.4,
                          child: Card(
                            child: Image.network(
                              "http://10.0.2.2:8000$_pathName",
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    TextFormField(
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.grey, width: 2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.blue, width: 2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                        prefixIcon: Icon(
                          Icons.book_rounded,
                          size: 24,
                          color: Colors.blue,
                        ),
                        hintText: "Title",
                      ),
                      initialValue: _title,
                      onSaved: (value) {
                        _title = value ?? "";
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please input title...!";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.grey, width: 2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.blue, width: 2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                        prefixIcon: Icon(
                          Icons.person,
                          size: 24,
                          color: Colors.blue,
                        ),
                        hintText: "Created by",
                      ),
                      initialValue: _createdBy,
                      onSaved: (value) {
                        _createdBy = value ?? "";
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please input Created by...!";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.grey, width: 2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                          borderSide: BorderSide(color: Colors.blue, width: 2),
                        ),
                        hintText: "Description",
                      ),
                      initialValue: _description,
                      onSaved: (value) {
                        _description = value ?? "";
                      },
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        FilledButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          onPressed: _onEdit,
                          child: Text(
                            "Update",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        FilledButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          onPressed: _pickImage,
                          child: Text(
                            "Change picture",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_loading) Positioned(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}

<?php

namespace App\Http\Controllers;

use App\Models\Todo;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Storage;
use ErlandMuchasaj\LaravelFileUploader\FileUploader;

class TodoController extends Controller
{
    //response data from database
    public function index()
    {
        return response(["data" => Todo::orderBy("created_at", "ASC")->get()], 200)->header("content-Type", "application/json");
    }

    //upload data to database
    public function store(Request $request)
    {
        try {
            $validator = Validator::make($request->all(), [
                "title" => "required",
                "created_by" => "required",
                "imageFile" => "required|mimes:pgn,jpg,jpeg",
            ]);

            if (!$validator->fails()) {

                $response = FileUploader::store($request->file("imageFile"), ["disk" => "public"]);
                $path_name = "/storage/" . $response["path"];

                $todo = Todo::create([
                    "title" => $request->title,
                    "created_by" => $request->created_by,
                    "description" => $request->description,
                    "path_name" => $path_name,
                ]);
                return response(["data" => $todo], 200)->header("content-Type", "application/json");
            } else {
                return response(["message" => $validator->errors()], 400)->header("content-Type", "application/json");
            }
        } catch (\Throwable $th) {
            return response(["message" => $validator->errors()], 500)->header("content-Type", "application/json");
        }
    }

    //update data
    public function update(Request $request, Todo $todo)
    {
        try {
            $validator = Validator::make($request->all(), [
                "title" => "required",
                "created_by" => "required",
            ]);

            if (!$validator->fails()) {

                if ($request->hasFile("imageFile")) {
                    $path_name = substr($todo->path_name, 9);
                    Storage::disk("public")->delete($path_name);

                    $response = FileUploader::store($request->file("imageFile"), ["disk" => "public"]);
                    $path_name = "/storage/" . $response["path"];
                    $todo->path_name = $path_name;
                }

                $todo->title = $request->title;
                $todo->created_by = $request->created_by;
                $todo->description = $request->description;
                $todo->save();

                return response(["data" => $todo], 200)->header("content-Type", "application/json");
            } else {
                return response(["message" => $validator->errors()], 400)->header("content-Type", "application/json");
            }
        } catch (\Throwable $th) {
            return response(["message" => $th], 500)->header("content-Type", "application/json");
        }
    }

    //delete data
    public function destroy(Todo $todo)
    {
        try {

            $path_name = substr($todo->path_name, 9);
            Storage::disk("public")->delete($path_name);
            $todo->delete();
            return response(["data" => $todo], 200)->header("content-Type", "application/json");
        } catch (\Throwable $th) {
            return response(["message" => $th], 500)->header("content-Type", "application/json");
        }
    }
}

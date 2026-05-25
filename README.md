# daily_tasks

This simple app help user to manage daily tasks.
It's connected to API to save data and update it.

## Features

- View current tasks in `FutureBuilder`.
- Adding task via `Dialog` window.
- Update task status using `CheckBox` form task completed or incomplete.
- Error handling in case of connection interruption.

## Used technology
- Interfaces and logic **Flutter & Dart**
- API to connect to server **HTTP Package**.
- For data storage **REST API / JSON**.

## How to run
1. Install json-server
2. Run:  
json-server db.json --host 0.0.0.0 --port 5000
3. Update API URL in `taskService.dart` 
4. Run the Flutter app.
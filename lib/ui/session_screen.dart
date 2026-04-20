import 'package:flutter/material.dart';

class SessionScreen extends StatelessWidget {
  final String method;
  const SessionScreen({super.key, required this.method});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text('Session: $method')));
}

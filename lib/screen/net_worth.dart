import 'package:flutter/material.dart';

class NetWorth extends StatefulWidget {
  const NetWorth({super.key});

  @override
  State<NetWorth> createState() => _NetWorth();
}

class _NetWorth extends State<NetWorth> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
        body: Center(
            child: Text('NetWorth screen')
        )
    );
  }
}

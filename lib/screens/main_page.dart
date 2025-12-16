import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 120,
            child: Padding(
              padding: EdgeInsetsGeometry.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset('assets/icons/CUperation.svg'),
                  SizedBox(width: 30),
                  Text(
                    "CUperation",
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 60,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(),
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsetsGeometry.all(30),
              child: Row(
                children: [
                  Column(
                    children: [
                      RoomCard(title: "test", identity: "sans", person: "juni"),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  final String title;
  final String person;
  final String identity;

  const RoomCard({
    super.key,
    required this.title,
    required this.identity,
    required this.person,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: SizedBox(
        width: 300,
        height: 250,
        child: Padding(
          padding: EdgeInsetsGeometry.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 30,
                ),
              ),
              Divider(),
              Text(
                person,
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

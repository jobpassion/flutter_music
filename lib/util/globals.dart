import 'dart:ui';

import 'package:flutter/material.dart';

// var httpHost = "http://localhost:25321";
var httpHost = "https://app1.chaokuai.site";

// const titleBarColor = Color(0xff424191);
const topTitleBarColor = Color.fromRGBO(87, 137, 60, 1);
const lightButtonColor = Color.fromRGBO(63, 121, 30, 1.0);
// const buttonSelected = Color.fromRGBO(1, 140, 77, 1.0);
const buttonSelected = Color.fromRGBO(1, 140, 140, 1.0);
const bottomTitleBarColor = Color.fromRGBO(115, 175, 84, 1.0);
// const backgroundColor = Color(0xff26255e);
const backgroundColor = Color.fromRGBO(11, 28, 36, 1.0);
// final buttonColor = Colors.deepPurple.shade600;
final buttonColor = Color(0xff514588);
const colorPrimary = bottomTitleBarColor;
List<List<int>> cardColor = [
  [0xff441DFC,0xff4E81EB],
  [0xffFC67A7,0xffF6815B],
  [0xff5e32e1,0xff8e7cc3],
  [0xff3bb805,0xffd6d936],
  [0xff1763dd,0xff17d4dd],
  [0xffff00ff,0xff5c91e5],
  [0xfffd6d1e,0xffe3df50],
  [0xff3d41c6,0xff3d85c6],
  [0xffd9234b,0xffc27ba0],
  [0xff2743db,0xff674ea7],
];
final darkTheme = ThemeData.dark().copyWith(
  scaffoldBackgroundColor: backgroundColor,
  textTheme: TextTheme(titleMedium: TextStyle(fontSize: 18), bodyMedium: TextStyle(fontSize: 18,),),
  iconTheme: IconThemeData(size: 22),
  focusColor: Colors.transparent,
  textButtonTheme: TextButtonThemeData(style: ButtonStyle(textStyle: MaterialStatePropertyAll(TextStyle(fontWeight: FontWeight.bold,fontSize: 20,)),
    padding: MaterialStatePropertyAll(EdgeInsets.only(left: 35,right: 35,top: 12,bottom: 12)),
    overlayColor: MaterialStatePropertyAll(Colors.transparent),
    // minimumSize: MaterialStatePropertyAll(Size(80, 40)),
  ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(style: ButtonStyle(backgroundColor: MaterialStateProperty.all(buttonSelected),
    textStyle: MaterialStateProperty.all(TextStyle(fontSize: 25)),
    minimumSize: MaterialStatePropertyAll(Size(120, 40)),
  ),),
  inputDecorationTheme:  InputDecorationTheme(
    focusedBorder: InputBorder.none,
  //   UnderlineInputBorder(
  //   borderSide: BorderSide(
  //     style: BorderStyle.solid,
  //     color: titleBarColor,
  //   ),
  // ),
  ),
);

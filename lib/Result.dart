import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_music/util/AnyFocus.dart';
import 'package:flutter_music/util/util.dart';

import 'path.dart';

class Result extends AnyStatefulWidget{
  var corr = 0;
  var unCorr = 0;
  var unCorrArr = [];
  var perfectSound = "assets/perfectSound.mp3";
  var goodSound = "assets/goodSound.mp3";
  var okSound = "assets/okSound.mp3";
  var failSound = "assets/failSound.mp3";
  var player = AudioPlayer();
  var image = "assets/perfectImage.jpg";
  Timer? timer;


  @override
  void init() async{
    if(unCorr == 0){
      player.play(DeviceFileSource('${executablePath}${perfectSound}'));
      image = "assets/perfectImage.jpg";
    }else if(unCorr <= 3){
      player.play(DeviceFileSource('${executablePath}${goodSound}'));
      image = "assets/goodImage.jpg";
    }else if(unCorr <= 6){
      player.play(DeviceFileSource('${executablePath}${okSound}'));
      image = "assets/okImage.jpg";
    }else{
      player.play(DeviceFileSource('${executablePath}${failSound}'));
      image = "assets/failImage.jpg";
    }
    setState(() { });
    super.init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: AnyFocus((state, context) => Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly,children: [
      Text('结果统计', style: TextStyle(fontSize: 50),),
      Text('正确:${corr}', style: TextStyle(fontSize: 50),),
      Text('错误:${unCorr}', style: TextStyle(fontSize: 50),),
      Text('正确率:${corr+unCorr > 0 ? (100 * corr / (corr + unCorr)).toInt():0}%', style: TextStyle(fontSize: 50),),
      ElevatedButton(onPressed: () {
        var str = unCorrArr.join('\n');
        Util.alert(content: str);
      },
        child: Text('点击这里查看错误单词'),),
      SizedBox(height: 200, child: Image.file(File('${executablePath}${image}'), fit: BoxFit.contain,),),
    ],),scale: false,autofocus: true,onAllKey: (node, event) {
      if(event is RawKeyUpEvent){
        return KeyEventResult.ignored;
      }
      int keyCode;
      if(event.data is RawKeyEventDataWindows){
        keyCode = (event.data as RawKeyEventDataWindows).keyCode;
      }else if(event.data is RawKeyEventDataMacOs){
        keyCode = (event.data as RawKeyEventDataMacOs).keyCode;
      }else{
        return KeyEventResult.ignored;
      }
      if(Platform.isWindows && (keyCode == 27)){
        Navigator.pop(context);
        return KeyEventResult.handled;
      }
      if(Platform.isWindows && (keyCode == 13 || keyCode == 34 || keyCode == 40) || (Platform.isMacOS && (keyCode == 36))){
        //true, enter
        if(null != timer){
          timer?.cancel();
          timer = null;
          Navigator.pop(context);
        }else{
          timer = Timer(Duration(milliseconds: 500), () async{
            timer = null;
          },);
        }
      }
      print(keyCode);
      return KeyEventResult.handled;
    },) ,) ,) ;
  }
}
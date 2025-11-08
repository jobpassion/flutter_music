import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_music/util/AnyFocus.dart';
import 'package:flutter_music/util/util.dart';
import 'package:image/image.dart' as image1;

import 'util/globals.dart';

double _cropScale = 30;
class MusicView extends AnyStatefulWidget{
  var musicList = [];
  var control = false;
  var isPlay = false;
  late Map music;
  final scrollController = ScrollController();
  final scrollController2 = ScrollController();
  Timer? _timer;
  final scrollValue = TextEditingController();
  final longPressValue = TextEditingController();
  final List<Line> _lines = [];
  final List<Line> _lines2 = [];
  Offset? _mousePosition;
  int _lineCounter = 1;
  double lastTap = 0;
  Timer? lastTapTimer;
  Timer? lineTimer;
  var isPressed = false;
  var column = 1;
  List<int> _cropValues = [0, 0, 0, 0]; // [top, bottom, left, right]
  // var imageList = [];
  FocusNode focusNode = FocusNode();
  double imageWidth = 0;
  double imageScale = 0;

  MusicView(this.music){
    musicList = music['list'];
    column = music['column'] ?? 1;
    _cropValues = List<int>.from(music['cropValues'] ?? [0,0,0,0]);
    scrollValue.text = '${music['scroll']??'1.5'}';
    longPressValue.text = '${music['longPress']??'100'}';
    imageWidth = musicList.map((e) => double.parse('${e['width']}')).min;
    imageScale = musicList.map((e) => double.tryParse('${e['scale']}') ?? 0.6).min;
    if(null != music['lines']){
      _lines.addAll(music['lines'].map<Line>((e) => Line(position: Offset(0, e['pos']), id: e['id'])).toList());
    }
    if(null != music['lines2']){
      _lines2.addAll(music['lines2'].map<Line>((e) => Line(position: Offset(0, e['pos']), id: e['id'])).toList());
    }
    Future.delayed(Duration(seconds: 1)).then((value) {
      if(scrollController2.hasClients){
        if(null != music['scrollPos2']){
          scrollController2.jumpTo(music['scrollPos2']);
        }
      }
    });
    // toImageList().then((value) => setState(() { }));
  }
  @override
  void init() {
    // TODO: implement init
    super.init();
    Timer.periodic(Duration(seconds: 1), (timer) {
      if(null == FocusScope.of(context).focusedChild){
        focusNode.requestFocus();
      }
    });
  }

  // Future toImageList()async{
  //   imageList.clear();
  //   musicList.forEachIndexed((i, e)async => imageList.insert(i, Image.memory(
  //       Uint8List.fromList(image1.encodePng(image1.copyCrop(image1.decodeImage((await File(e['path']).readAsBytes()))!, _cropValues[2] * _cropScale.toInt(), _cropValues[0] * _cropScale.toInt(), int.parse( '${e['width']}') - (_cropValues[2] + _cropValues[3]) * _cropScale.toInt(), int.parse( '${e['height']}') - (_cropValues[0] + _cropValues[1]) * _cropScale.toInt())))
  //   )));
  // }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      // appBar: AppBar(
      //   title: Text(music['name']),
      //   // leadingWidth: 1,
      //   // leading: FittedBox(child: Row(children: [
      //
      //   // ],)),
      //   leading: IconButton(onPressed: () {
      //     Navigator.pop(context);
      //   }, icon: Icon(Icons.close)),
      // ),
      body: AnyFocus((state, context) => Stack(alignment: Alignment.topCenter,children: [Container(height: double.maxFinite,child: Padding(padding: EdgeInsets.all(20), child:
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,children: [getScrollView(scrollController, _lines, musicList),
        if(column > 1)getScrollView(scrollController2, _lines2, musicList)],)
        ,),),
        Positioned(top: 50,child: MouseRegion(onExit: (event) {
          setState(() {control = false;});
        },onEnter: (event) {
          setState(() {control = true;});
        },child: Opacity(opacity: control?1:0,child: Container(color: Colors.white,child: Row(mainAxisAlignment: MainAxisAlignment.center,children: [Container(decoration: BoxDecoration(color: Colors.white,border: Border.all(color: lightButtonColor,)),child: Padding(padding: EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.center,children: [
          IconButton(onPressed: () {
            store();
            Navigator.pop(context);
          }, icon: Icon(Icons.arrow_back_ios_new)),
          SizedBox(width: 30,),
          Text('滚动速度:'),
          SizedBox(width: 30,child: TextField(decoration: InputDecoration(hintText: '1'),controller: scrollValue,onSubmitted: (value) {
            if(double.tryParse(value) != null){
              music['scroll'] = double.parse(value);
            }
            if(isPlay){
              // stop();
              // start();
              return;
            }
            isPlay = !isPlay;
            if(isPlay){
              start();
            }
            setState(() { });
          },),) ,
          IconButton(onPressed: () {
            // if(null == music['scroll']){
            //   return;
            // }
            isPlay = !isPlay;
            if(isPlay){
              start();
            }else{
              stop();
            }
            setState(() { });
          }, icon: Icon(isPlay?Icons.stop:Icons.play_arrow)),
          IconButton(onPressed: () {
            // var scale = musicList[0]['scale'] ?? 1.0;
            imageScale -= 0.05;
            musicList.forEach((element) {
              element['scale'] = imageScale;
            });
            setState(() { });
          }, icon: Icon(Icons.zoom_out)),
          IconButton(onPressed: () {
            // var scale = musicList[0]['scale'] ?? 1.0;
            imageScale += 0.05;
            musicList.forEach((element) {
              element['scale'] = imageScale;
            });
            setState(() { });
          }, icon: Icon(Icons.zoom_in)),
          TextButton(onPressed: () {
            if(column > 1){
              column = 1;
            }else{
              column += 1;
            }
            store();
            setState(() { });
          }, child: Text('列:${column > 1?'2>>1':'1>>2'}')),
          Text('长按滚动:'),
          SizedBox(width: 30,child: TextField(decoration: InputDecoration(hintText: '1'),controller: longPressValue,onSubmitted: (value) {},),) ,
          iconButtonWithBadge(_cropValues[0], Icons.keyboard_double_arrow_down, () {
            _cropValues[0]++;
            if(_cropValues[0] >= 6){
              _cropValues[0] = 0;
            }
            // toImageList().then((value) => setState(() { }));
            setState(() { });
          }),
          iconButtonWithBadge(_cropValues[1], Icons.keyboard_double_arrow_up, () {
            _cropValues[1]++;
            if(_cropValues[1] >= 6){
              _cropValues[1] = 0;
            }
            setState(() { });
          }),
          iconButtonWithBadge(_cropValues[2], Icons.keyboard_double_arrow_right, () {
            _cropValues[2]++;
            if(_cropValues[2] >= 6){
              _cropValues[2] = 0;
            }
            setState(() { });
          }),
          iconButtonWithBadge(_cropValues[3], Icons.keyboard_double_arrow_left, () {
            _cropValues[3]++;
            if(_cropValues[3] >= 6){
              _cropValues[3] = 0;
            }
            setState(() { });
          }),
        ],),) ,)],),),) ,)  )  ,
      ],), autofocus: true,scale: false,onAllKey: (node, event) {
        if(event is RawKeyDownEvent && (13 == event.logicalKey.keyId || 'Enter' == event.logicalKey.keyLabel)){
          isPlay = !isPlay;
          if(isPlay){
            start();
          }else{
            stop();
          }
          setState(() { });
        }
        if(event is RawKeyDownEvent && 32 == event.logicalKey.keyId){
          // if(lastTapTimer?.isActive ?? false){
          //   //双击
          //   lastTapTimer?.cancel();
          //   scrollController.animateTo(scrollController.offset + 500, duration: Duration(milliseconds: 100), curve: Curves.linear);
          //   return KeyEventResult.handled;
          // }

          print('pressed');
          if(lastTapTimer?.isActive ?? false){

          }else{
            lastTapTimer?.cancel();
            lastTapTimer = Timer.periodic(Duration(milliseconds: 1000), (Timer timer) {
              double maxScrollExtent = scrollController.position.maxScrollExtent;
              double curr = scrollController.offset;
              if(curr < maxScrollExtent){
                scrollController.animateTo(curr + (music['longPress']??100), duration: Duration(milliseconds: 500), curve: Curves.linearToEaseOut);
              }
              if(scrollController2.hasClients){
                double maxScrollExtent = scrollController2.position.maxScrollExtent;
                double curr = scrollController2.offset;
                if(curr < maxScrollExtent) {
                  scrollController2.animateTo(
                      curr + (music['longPress'] ?? 100),
                      duration: Duration(milliseconds: 500),
                      curve: Curves.linearToEaseOut);
                }
              }
            });
          }
          return KeyEventResult.handled;
        }
        if(event is RawKeyUpEvent && 32 == event.logicalKey.keyId){
          if(lastTapTimer?.isActive ?? false){
            if(_lines.length > 0 && lastTapTimer?.tick == 0){
              scrollController.position.hold(() { });
              scrollController.animateTo(_lines.first.position.dy, duration: Duration(milliseconds: 100), curve: Curves.linear);
            }
            if(scrollController2.hasClients){
              if(_lines2.length > 0 && lastTapTimer?.tick == 0){
                scrollController2.position.hold(() { });
                scrollController2.animateTo(_lines2.first.position.dy, duration: Duration(milliseconds: 100), curve: Curves.linear);
              }
            }
            if(!isPlay){
              start();
            }
            lastTapTimer?.cancel();
          }

        }
        return KeyEventResult.ignored;
      },)..focusNode = focusNode,
    );
  }

  SingleChildScrollView getScrollView(ScrollController scrollController, List<Line> _lines, List musicList){
    return SingleChildScrollView(controller: scrollController,child: MouseRegion(
      onHover: (event) {
        setState(() {
          _mousePosition = event.localPosition;
        });
        lineTimer?.cancel();
        lineTimer = Timer.periodic(Duration(milliseconds: 3000), (Timer timer) {
          lineTimer?.cancel();
          _mousePosition = null;
          setState(() { });
        });
      },
      child: GestureDetector(
        onDoubleTap: () {
          if (_mousePosition != null) {
            var exist = _lines.where((element) => 20 > (_mousePosition!.dy - element.position.dy).abs()).firstOrNull;
            if(null != exist){
              _lines.remove(exist);
              setState(() { });
              // _mousePosition = null; // Clear the mouse position after adding line
              return;
            }
            _lines.clear();
            setState(() {
              _lines.add(Line(position: _mousePosition!, id: _lineCounter));
              _lineCounter++;
              // _mousePosition = null; // Clear the mouse position after adding line
            });
          }
        },
        child: Stack(
          children: [
            Column(
              // spacing: 20,runSpacing: 10,
                children: musicList.map((e) => [SizedBox(
                  height: ((imageWidth / double.parse( '${e['width']}')) * double.parse( '${e['height']}')-(_cropValues[0] + _cropValues[1]) * _cropScale) * imageScale,
                  width: (imageWidth - (_cropValues[2] + _cropValues[3]) * _cropScale) * imageScale,
                   child: FittedBox(fit: BoxFit.contain,child: SizedBox(
                     height: ((imageWidth / double.parse( '${e['width']}')) * double.parse( '${e['height']}')-(_cropValues[0] + _cropValues[1]) * _cropScale),
                     width: (imageWidth - (_cropValues[2] + _cropValues[3]) * _cropScale),
                     child: UnconstrainedBox(clipBehavior: Clip.hardEdge,alignment: Alignment.topLeft,child: Transform.translate(offset: Offset(-1*_cropValues[2] * _cropScale, -1*_cropValues[0] * _cropScale), child: Image.file(File(e['path']),fit: BoxFit.cover,),) ,),
                   ),)
                   // imageList.length>index? imageList[index]:SizedBox()
                   ,),
                  Container(
                    height: 3,
                    width: 100,
                    color: Colors.orangeAccent,
                  )]
                ).flattened.toList()..removeLast()..insert(0, SizedBox(height: 150,))),
            // 动态添加固定的横线
            for (var line in _lines)
              Positioned(
                top: line.position.dy,
                left: 0,
                right: 0,
                child: GestureDetector(
                  onDoubleTap: () {
                    setState(() {
                      _lines.remove(line);
                    });
                  },
                  child: Row(children: [
                    // Text(
                    //   line.id.toString(),
                    //   style: TextStyle(
                    //       color: Colors.red, backgroundColor: Colors.white),
                    // ),
                    Expanded(child: Container(
                      height: 1,
                      color: Colors.red,
                    )),
                  ],) ,
                ),
              ),
            // 鼠标移动时的指示线
            if (_mousePosition != null)
              Positioned(
                top: _mousePosition!.dy,
                left: 0,
                right: 0,
                child: Container(
                  height: 1,
                  color: Colors.grey.shade300,
                ),
              ),
          ],
        ),
      ),
    ),);
  }
  
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _timer?.cancel();
    scrollController.dispose();
  }

  void start(){
    isPlay = true;
    _timer?.cancel();
    store();
    _scroll();
    _timer = Timer.periodic(Duration(milliseconds: 1000), (Timer timer) {
      _scroll();
    });
  }
  void store(){
    if(double.tryParse(scrollValue.text) != null){
      music['scroll'] = double.parse(scrollValue.text);
    }
    if(double.tryParse(longPressValue.text) != null){
      music['longPress'] = double.parse(longPressValue.text);
    }
    music['column'] = column;
    if(scrollController2.hasClients){
      music['scrollPos2'] = scrollController2.offset;
    }
    music['lines'] = _lines.map((e) => {'id':e.id,'pos':e.position.dy}).toList();
    music['lines2'] = _lines2.map((e) => {'id':e.id,'pos':e.position.dy}).toList();
    music['cropValues'] = _cropValues;
    var store = storage.getItem('musicList') ?? [];
    var exist = store.where((element)=>element['id'] == music['id']).first;
    store.remove(exist);
    store.insert(0, music);
    storage.setItem('musicList', store);
  }
  void _scroll(){
    if (scrollController.hasClients) {
      double maxScrollExtent = scrollController.position.maxScrollExtent;
      double currentScrollPosition = scrollController.offset;

      if (currentScrollPosition >= maxScrollExtent) {
        // 停止定时器
        // _timer?.cancel();
        // isPlay = !isPlay;
        // stop();
        // setState(() { });
      } else {
        // 滚动1个单位
        scrollController.animateTo(
          currentScrollPosition + 30 * 0.2*(music['scroll']??1), // 滚动1个单位
          duration: Duration(milliseconds: 1000), // 过渡时间
          curve: Curves.linear,
        );
      }
    }
    if (scrollController2.hasClients) {
      double maxScrollExtent = scrollController2.position.maxScrollExtent;
      double currentScrollPosition = scrollController2.offset;

      if (currentScrollPosition >= maxScrollExtent) {
        // 停止定时器
        // _timer?.cancel();
        // isPlay = !isPlay;
        // stop();
        // setState(() { });
      } else {
        // 滚动1个单位
        scrollController2.animateTo(
          currentScrollPosition + 30 * 0.2*(music['scroll']??1), // 滚动1个单位
          duration: Duration(milliseconds: 1000), // 过渡时间
          curve: Curves.linear,
        );
      }
    }
  }
  
  void stop(){
    isPlay = false;
    scrollController.position.hold(() { });
    _timer?.cancel();
  }
  Widget _buildArrowButton({required bool show, required IconData icon, required VoidCallback onPressed}) {
    if (!show) return SizedBox.shrink();
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        alignment: Alignment.center,
        color: Colors.black.withOpacity(0.5),
        child: Icon(icon, color: Colors.white),
        height: 50,
        width: 50,
      ),
    );
  }

  Stack iconButtonWithBadge(int badgeCount, IconData icon, VoidCallback? onPressed){
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon),
          onPressed: onPressed,
        ),
        if (badgeCount > 0)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              // padding: EdgeInsets.all(6),
              // decoration: BoxDecoration(
              //   color: Colors.red,
              //   borderRadius: BorderRadius.circular(12),
              // ),
              constraints: BoxConstraints(
                minWidth: 10,
                minHeight: 10,
              ),
              child: Center(
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
class Line {
  final Offset position;
  final int id;

  Line({required this.position, required this.id});
}
class CustomRectClipper extends CustomClipper<Rect> {
  final List<int> cropValues;

  CustomRectClipper(this.cropValues);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(
      cropValues[2] * _cropScale, // left
      cropValues[0] * _cropScale, // top
      size.width - cropValues[3] * _cropScale, // right
      size.height - cropValues[1] * _cropScale, // bottom
    );
  }

  @override
  bool shouldReclip(CustomRectClipper oldClipper) {
    return oldClipper.cropValues != cropValues;
  }
}
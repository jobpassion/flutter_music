import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_music/MusicView.dart';
import 'package:flutter_music/util/util.dart';
import 'package:reorderables/reorderables.dart';

import 'PictDownload.dart';

class MusicList extends AnyStatefulWidget{

  var musicList = [];

  @override
  void init() async{
    loadChatList();
    super.init();
  }


  Future loadChatList()async{
    musicList = storage.getItem('musicList') ?? [];
    setState(() { });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        title: Text('曲谱库'),

        // leadingWidth: 1,
        // leading: FittedBox(child: Row(children: [

        // ],)),
        // leading: IconButton(onPressed: () {
        //   Navigator.pop(context);
        // }, icon: Icon(Icons.close)),
        // actions: [TextButton(
        //   child: const Text('完成'),
        //   onPressed: () => {
        //     if(_key.currentState?.validate() ?? false){
        //
        //     }
        //   },
        // )],
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     Navigator.push(context, MaterialPageRoute(builder: (context) {
      //       return PictDownload();
      //     })).then((_){
      //       if(null != _){
      //         // Navigator.pop(context, _);
      //         musicList.remove(_);
      //         musicList.insert(0, _);
      //         storage.setItem('musicList', musicList);
      //       }
      //     });
      //   },
      //   tooltip: 'Increment',
      //   child: const Icon(Icons.add),
      // ), // This trailing comma makes auto-formatting nicer for build methods.
      body: Padding(padding: EdgeInsets.all(20), child:
      ReorderableWrap(spacing: 20,runSpacing: 10,
          needsLongPressDraggable: false,
          onReorder: (oldIndex, newIndex) {
            // setState(() {
            //   final old = musicList.removeAt(oldIndex);
            //   musicList.insert(newIndex, old);
            // });
          },
          children: musicList.mapIndexed((index, e) => Ink(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.indigo.shade300),
            ),child: InkWell(onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) {
              return MusicView(e);
            }));
            },child:
          Stack(children: [
            // null != mimeType && mimeType.startsWith('image') ?
            // File('${appDocPath}/tmp_${e.split('_').last.split('.').first}.jpg').existsSync() ? Image.file(File('${appDocPath}/tmp_${e.split('_').last.split('.').first}.jpg'), fit: BoxFit.cover,)
            //     : Center(child: Text(e.split('_').last.split('.').first),) ,
            Image.file(File(e['list'][0]['path']), fit: BoxFit.contain,),
            Container(color: Colors.black26, child: Align(alignment: Alignment.bottomCenter,child: FittedBox(fit: BoxFit.contain,child: Row(children: [
              // IconButton(onPressed: (){
              //   // play(e);
              // }, icon: Icon(Icons.remove_red_eye_rounded, color: true ? Colors.white : null,)),
              IconButton(onPressed: (){
                Navigator.push(context, MaterialPageRoute(builder: (context) {
                  return PictDownload(e);
                })).then((_){
                  if(null != _){
                    // Navigator.pop(context, _);
                    musicList.remove(_);
                    musicList.insert(0, _);
                    storage.setItem('musicList', musicList);
                  }
                });
              }, icon: Icon(Icons.edit, color: Colors.white,)),
              IconButton(onPressed: (){
                Util.alert(content: '确认删除?', title: '警告', actions: [
                  {'title':'取消'},
                  {'title':'确认', 'onPressed':(ctx)async{
                    Navigator.pop(ctx);
                    // File(e['path']).deleteSync();
                    musicList.removeAt(index);
                    setState(() { });
                    // getMovies();
                  }},
                ]);
              }, icon: Icon(Icons.delete_forever_rounded, color: true ? Colors.white : null,)),
            ],mainAxisAlignment: MainAxisAlignment.spaceEvenly,),) ,),),
            Center(child: Text(e['name'],),),

          ],fit: StackFit.expand,),
          ),)).toList()..insert(0, Ink(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.indigo.shade300),
            ),child: InkWell(onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) {
              return PictDownload();
            })).then((_){
              if(null != _){
                // Navigator.pop(context, _);
                musicList.remove(_);
                musicList.insert(0, _);
                storage.setItem('musicList', musicList);
              }
            });
          },child:
          Stack(children: [
            Container(color: Colors.white,),
            Center(child: Icon(Icons.add_box),),
          ],fit: StackFit.expand,),
            // onTap: ()async{
            //   // if(select){
            //   //   Navigator.pop(context, e);
            //   // }else{
            //   //   play(e);
            //   // }
            // },
          ),)))
        ,) ,
    );
  }
}
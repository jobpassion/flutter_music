import 'dart:io';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flash/flash.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'parentState.dart';

Future<List<Map<String,String>>> onPickFile({bool allowMultiple = false, bool fromFile = false, FileType? type})async{
  FilePickerResult? result = await FilePicker.platform.pickFiles(type: type ?? (Platform.isIOS && fromFile ? FileType.any: FileType.video), allowMultiple:allowMultiple);
  if (result != null) {
    return result.paths.map((e) {
      String fileId = DateFormat('yyyyMMddHHmmss').format(DateTime.now()) + Random().nextInt(1000).toString();
      return {'fileId':fileId, 'path':e!};
    }).toList();
// File file = File(result!.files.single.path!);
//     String fileId = 'tmp_' + DateFormat('yyyyMMddHHmmss').format(DateTime.now());
    // print(fileId);
    // print(result!.files.single.path!);
    // return [{'fileId':fileId, 'path':result!.files.single.path!}];
// files.add({'fileId':fileId, 'path':result!.files.single.path!});
// state?.setState(() {
// });
  }
  return [];
}
Future<List<Map<String, String>>> selectFile({bool allowMultiple = false,FileType? type, bool fromWeb = false})async{
  if(Platform.isMacOS){
    return onPickFile(allowMultiple:allowMultiple, type: type);
  }
  var library = false;
  var web = false;
  var result = await ParentState.navigatorKey.currentContext!.showFlash<List<Map<String,String>>>(
    barrierColor: Colors.black54,
    barrierBlur: 16,
    barrierDismissible: true,
    builder: (context, controller) => FlashBar(
      controller: controller,
      // indicatorColor: Colors.red,
      behavior: FlashBehavior.floating,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        // side: BorderSide(
        //   color: Colors.yellow,
        //   strokeAlign: BorderSide.strokeAlignInside,
        // ),
      ),
      // icon: Icon(Icons.tips_and_updates_outlined),
      margin: const EdgeInsets.all(32.0),
      // title: Text('请选择'),
      content: Column(children: [
        InkWell(child:Container(
          alignment: Alignment.center,
          width: double.infinity,
          height: 38,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 12),
              const Icon(
                Icons.add_a_photo_rounded,
                color: Colors.grey,
              ),
              const SizedBox(width: 12),
              Text('选择相册'),
            ],
          ),
        ), onTap: ()async{
          controller.dismiss(await onPickFile(allowMultiple:allowMultiple, type:type));
          // final ImagePicker picker = ImagePicker();
          // if(allowMultiple){
          //   final files = await picker.pickMultipleMedia();
          //   var result = files.map((file) {
          //     String fileId = DateFormat('yyyyMMddHHmmss').format(DateTime.now());
          //     return {'fileId':fileId, 'path':file.path};
          //   }).toList();
          //   controller.dismiss(result);
          // }else{
          // // final file = await picker.pickVideo(source: ImageSource.gallery);
          //   FilePickerResult? file = await FilePicker.platform.pickFiles(type: FileType.video, allowMultiple:allowMultiple);
          // if(null != file){
          //   String fileId = DateFormat('yyyyMMddHHmmss').format(DateTime.now());
          //   // files.add({'fileId':fileId, 'path':file.path});
          //   // state?.setState(() {
          //   // });
          //   controller.dismiss([{'fileId':fileId, 'path':file!.paths.first!}]);
          // }else{
          //   controller.dismiss();
          // }
          // }
        },),
        const Divider(),
        InkWell(child:Container(
          alignment: Alignment.center,
          width: double.infinity,
          height: 38,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 12),
              const Icon(
                Icons.file_open,
                color: Colors.grey,
              ),
              const SizedBox(width: 12),
              Text('选择文件'),
            ],
          ),
        ), onTap: ()async{
          controller.dismiss(await onPickFile(allowMultiple:allowMultiple, fromFile: true, type: type));
        },),
        if(fromWeb) const Divider(),
        if(fromWeb) InkWell(child:Container(
          alignment: Alignment.center,
          width: double.infinity,
          height: 38,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 12),
              const Icon(
                Icons.file_open,
                color: Colors.grey,
              ),
              const SizedBox(width: 12),
              Text('从网页下载'),
            ],
          ),
        ), onTap: ()async{
          web = true;
          controller.dismiss();
        },),
        if(fromWeb) const Divider(),
        if(fromWeb) InkWell(child:Container(
          alignment: Alignment.center,
          width: double.infinity,
          height: 38,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 12),
              const Icon(
                Icons.file_open,
                color: Colors.grey,
              ),
              const SizedBox(width: 12),
              Text('从视频库选择'),
            ],
          ),
        ), onTap: ()async{
          library = true;
          controller.dismiss();
        },),
      ],),
      // actions: [
      //   TextButton(onPressed: controller.dismiss, child: Text('Cancel')),
      //   TextButton(onPressed: () => controller.dismiss(true), child: Text('Ok'))
      // ],
    ),
  );
  // if(web){
  //   var filePath = await Navigator.push(ParentState.navigatorKey.currentContext!, MaterialPageRoute(builder: (context) {
  //     return VideoDownload();
  //   }));
  //   if(null == filePath){
  //     return [];
  //   }
  //   var fileId = filePath.substring('video_'.length).split('.')[0]!;
  //   return [{'fileId':fileId, 'path':'${appDocPath}/${filePath}'}];
  // }
  // if(library){
  //   var filePath = await Navigator.push(ParentState.navigatorKey.currentContext!, MaterialPageRoute(builder: (context) {
  //     return MyHomePage(title: '视频库', select: true,);
  //   }));
  //   if(null == filePath){
  //     return [];
  //   }
  //   var fileId = filePath.split('/').last;
  //   fileId = fileId.substring('video_'.length).split('.')[0]!;
  //   return [{'fileId':fileId, 'path':filePath}];
  // }
  return result ?? [];
}
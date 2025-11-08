import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flash/flash.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_music/util/file.dart';
import 'package:flutter_music/util/util.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:reorderables/reorderables.dart';



late PictDownload _this;
class PictDownload extends AnyStatefulWidget{
  // late String href;
  Map map = {};
  String title = '';
  bool canBack = false;
  bool canForward = false;
  FocusNode focusNode = FocusNode();
  // late String appDocDir;
  // Map<String, String> map = {};
  //webview
  final GlobalKey webViewKey = GlobalKey();
  InAppWebViewController? webViewController;
  // InAppWebViewSettings settings = InAppWebViewSettings(
  //     useShouldOverrideUrlLoading: true,
  //     mediaPlaybackRequiresUserGesture: false,
  //     allowsInlineMediaPlayback: true,
  //     iframeAllow: "camera; microphone",
  //     iframeAllowFullscreen: true,
  //   isInspectable: true,
  // );
  final urlController = TextEditingController();
  final nameController = TextEditingController();
  var musicList = <Map<String,dynamic>>[];
  var extensionList = ['png','gif','jpg'];
  RefreshController _refreshController = RefreshController();
  final GlobalKey<FormState> _key = GlobalKey();

  // AudioDownload(this.href, this.appDocDir, this.title);
  PictDownload([Map? m]){
    map = m ?? {};
  }

  @override
  void setState(VoidCallback fn) async{
    canBack = await webViewController?.canGoBack() ?? false;
    canForward = await webViewController?.canGoForward() ?? false;
    super.setState(fn);
  }
  final browser = _MyBrowser();

  @override
  void init() {
    super.init();
    _this = this;
    // urlController.text = storage.getItem('browser_url') ?? '';
    nameController.text = map['name'] ?? '';
    musicList = List<Map<String,dynamic>>.from(map['list'] ?? []);
    setState(() { });
    // browser.openUrlRequest(urlRequest: URLRequest(url: WebUri(storage.getItem('browser_url') ?? "https://www.jitabang.com/jiaoxue/3430.html")),
    //     settings: InAppBrowserClassSettings(browserSettings: InAppBrowserSettings(presentationStyle: ModalPresentationStyle.FORM_SHEET),
    //   webViewSettings: InAppWebViewSettings(useOnLoadResource: true),
    // ));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        // leadingWidth: 1,
        // leading: FittedBox(child: Row(children: [

        // ],)),
        leading: IconButton(onPressed: () {
          Navigator.pop(context);
        }, icon: Icon(Icons.close)),
        actions: [TextButton(
          child: const Text('保存'),
          onPressed: ()  {
            if(_key.currentState?.validate() ?? false){
              if(musicList.isEmpty){
                Util.alert(content: '请先添加曲谱后保存');
                return;
              }
              map['name'] = nameController.text;
              map['list'] = musicList;
              if(null == map['id']){
                String fileId = DateFormat('yyyyMMddHHmmss').format(DateTime.now()) + Random().nextInt(1000).toString();
                map['id'] = fileId;
              }
              Navigator.pop(context, map);
            }
          },
        )],
      ),
      body: Form(
        key: _key,
        autovalidateMode: AutovalidateMode.disabled,
        child: Container(height: double.maxFinite,child: Padding(padding: EdgeInsets.all(20), child:
        Column(children: [
          Row(children: [Text('曲谱名:'),
            Expanded(child: TextFormField(
              // focusNode: focusNode,
              // decoration: InputDecoration(prefixIcon: Icon(Icons.search)),
              controller: nameController,
              // keyboardType: TextInputType.url,
              validator: validateRequired,
              onFieldSubmitted: (value) async{
              },
            ))
          ],),
          Row(children: [Text('网址:'),
            Expanded(child: TextField(
              focusNode: focusNode,
              // decoration: InputDecoration(prefixIcon: Icon(Icons.search)),
              controller: urlController,
              keyboardType: TextInputType.url,
              onSubmitted: (value) async{
                var url = WebUri(value);
                if (url.scheme.isEmpty) {
                  url = WebUri('https://www.baidu.com/s?wd=${value}');
                }
                storage.setItem('browser_url', url.toString());
                webViewController?.loadUrl(urlRequest: URLRequest(url: url));
                if(browser.isOpened()){
                  await browser.close();
                }
                browser.openUrlRequest(urlRequest: URLRequest(url: url),
                    settings: InAppBrowserClassSettings(
                      browserSettings: InAppBrowserSettings(presentationStyle: ModalPresentationStyle.FORM_SHEET),
                      webViewSettings: InAppWebViewSettings(useOnLoadResource: true, isInspectable: true,),
                    ));
              },
            ))
          ],),
          Row(children: [Text('手动上传:'),
            IconButton(onPressed: ()async{
              var files = await selectFile(type: FileType.image, allowMultiple: true);
              if(files.length > 0){
                files.forEach((file) async{
                  String fileId = DateFormat('yyyyMMddHHmmss').format(DateTime.now()) + Random().nextInt(1000).toString();
                  var fileName = file['path']!.split('/').where((element) {
                    for (var value in _this.extensionList) {
                      bool c = element.contains('.${value}');
                      if(c){
                        return c;
                      }
                    }
                    return false;
                  }).first.split('?')[0];
                  final image = await decodeImageFromList(await File(file['path']!).readAsBytes());
                  var filePath = '$appDocPath/$fileId.${fileName.split('.')[1]}';
                  File(file['path']!).copySync(filePath);
                  Map? downloaded = {'path':filePath, 'width':image.width, 'height':image.height};
                  _this.setState(() {
                    _this.musicList.add({'fileId':fileId, ...downloaded});
                  });
                });
              }
            }, icon: Icon(Icons.add_box))
          ],),
          Expanded(child: ReorderableWrap(spacing: 20,runSpacing: 10,
              needsLongPressDraggable: false,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  final old = musicList.removeAt(oldIndex);
                  musicList.insert(newIndex, old);
                });
              },
              children: musicList.mapIndexed((index, e) => Ink(
                width: 300,
                height: 500,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.indigo.shade300),
                ),child: InkWell(child:
              Stack(children: [
                // null != mimeType && mimeType.startsWith('image') ?
                // File('${appDocPath}/tmp_${e.split('_').last.split('.').first}.jpg').existsSync() ? Image.file(File('${appDocPath}/tmp_${e.split('_').last.split('.').first}.jpg'), fit: BoxFit.cover,)
                //     : Center(child: Text(e.split('_').last.split('.').first),) ,
                Image.file(File(e['path']), fit: BoxFit.contain,),
                Container(color: Colors.black26, child: Align(alignment: Alignment.bottomCenter,child: FittedBox(fit: BoxFit.contain,child: Row(children: [
                  // IconButton(onPressed: (){
                  //   // play(e);
                  // }, icon: Icon(Icons.remove_red_eye_rounded, color: true ? Colors.white : null,)),
                  // IconButton(onPressed: (){
                  //   // download(e);
                  // }, icon: Icon(Icons.download, color: true ? Colors.white : null,)),
                  IconButton(onPressed: (){
                    Util.alert(content: '确认删除?', title: '警告', actions: [
                      {'title':'取消'},
                      {'title':'确认', 'onPressed':(ctx)async{
                        Navigator.pop(ctx);
                        File(e['path']).delete();
                        musicList.removeAt(index);
                        setState(() { });
                        // getMovies();
                      }},
                    ]);
                  }, icon: Icon(Icons.delete_forever_rounded, color: true ? Colors.white : null,)),
                ],mainAxisAlignment: MainAxisAlignment.spaceEvenly,),) ,),),

              ],fit: StackFit.expand,),
                // onTap: ()async{
                //   // if(select){
                //   //   Navigator.pop(context, e);
                //   // }else{
                //   //   play(e);
                //   // }
                // },
              ),)).toList())) ,
        ],)
          ,),) ,
      ) ,
    );
  }

  @override
  void dispose() async{
    // TODO: implement dispose
    super.dispose();
    if(browser.isOpened()){
      await browser.close();
    }
  }
}
Future<Map?> downloadFile(String url, String fileName, String dir) async {
  HttpClient httpClient = new HttpClient();
  File file;
  String filePath = '';
  String myUrl = '';

  myUrl = url;
  var request = await httpClient.getUrl(Uri.parse(myUrl));
  var response = await request.close();
  if(response.statusCode < 300) {
    var bytes = await consolidateHttpClientResponseBytes(response);
    final image = await decodeImageFromList(bytes);
    if(image.width < 500
        // || image.height < 700
    ){
      return null;
    }

    filePath = '$dir/$fileName';
    file = File(filePath);
    await file.writeAsBytes(bytes);
    return {'path':filePath, 'width':image.width, 'height':image.height};
  }
  else{
    // filePath = 'Error code: '+response.statusCode.toString();
    var error = 'Error code: '+response.statusCode.toString();
    throw ErrorDescription(error);
  }
  return null;
}

class _MyBrowser extends InAppBrowser {

  @override
  void onLoadResource(LoadedResource resource) async{
    // TODO: implement onLoadResource
    super.onLoadResource(resource);

    for (var value in _this.extensionList) {
      if(resource.url!.toString().contains('.${value}')){
        // Execute JavaScript to get image dimensions
      //   String script = """
      //   new Promise((resolve) => {
      //     let img = new Image();
      //     img.src = '${resource.url}';
      //     img.onload = function() {
      //       alert(1);
      //       resolve({width: 100});
      //     };
      //   })
      // """;
      //   var result = await webViewController?.evaluateJavascript(source: script);
      //   if (result != null && result is Map) {
      //     int width = result["width"];
      //     int height = result["height"];
      //
      //     if (width > 200 && height > 200) {
      //       // await downloadAndSaveImage(resource.url!);
      //       _this.setState(() {
      //         String fileId = DateFormat('yyyyMMddHHmmss').format(DateTime.now()) + Random().nextInt(1000).toString();
      //         _this.musicList.insert(0, {'fileId':fileId, 'url':resource.url!.toString()});
      //       });
      //     }
      //   }
        if(_this.musicList.where((element) => element['url'] == resource.url!.toString()).length > 0){
          return;
        }

        String fileId = DateFormat('yyyyMMddHHmmss').format(DateTime.now()) + Random().nextInt(1000).toString();
        var fileName = resource.url.toString().split('/').where((element) {
          for (var value in _this.extensionList) {
            bool c = element.contains('.${value}');
            if(c){
              return c;
            }
          }
          return false;
        }).first.split('?')[0];
        Map? downloaded = await downloadFile(resource.url.toString(), 'pic_${fileId}.${fileName.split('.')[1]}', appDocPath);
        if(null != downloaded){
          _this.setState(() {
            _this.musicList.add({'fileId':fileId, 'url':resource.url!.toString(), ...downloaded});
          });
        }
        // print(resource.url!.toString());
        // if(_this.musicList.where((element) => element['url'] == resource.url!.toString()).length > 0){
        //   return;
        // }
        // _this.setState(() {
        //   String fileId = DateFormat('yyyyMMddHHmmss').format(DateTime.now()) + Random().nextInt(1000).toString();
        //   _this.musicList.insert(0, {'fileId':fileId, 'url':resource.url!.toString()});
        // });
      }
    }
    // if (resource.mimeType?.startsWith("image/") == true) {
    // }
  }
}
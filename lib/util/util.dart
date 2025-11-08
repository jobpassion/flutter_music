import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:enough_convert/enough_convert.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart';
import 'package:localstorage/localstorage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:random_password_generator/random_password_generator.dart';
import 'package:xxtea/xxtea.dart';
// import 'globals.dart';
import 'AnyFocus.dart';
import 'globals.dart';
import 'parentState.dart';
import 'package:http/http.dart' as http;
import 'dart:ui' as ui show Color, Gradient, Image, ImageFilter;
import 'package:image/image.dart' as img;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http_parser/http_parser.dart';
import 'package:async/async.dart';

class Util extends AlertDialog{
  static Future alert( {
    context,
    icon,
    iconPadding,
    iconColor,
    title,
    titlePadding,
    titleTextStyle,
    content,
    contentOrigin,
    contentPadding,
    contentTextStyle,
    actions,
    actionsPadding,
    actionsAlignment,
    actionsOverflowAlignment,
    actionsOverflowDirection,
    actionsOverflowButtonSpacing,
    buttonPadding,
    backgroundColor,
    elevation,
    shadowColor,
    surfaceTintColor,
    semanticLabel,
    clipBehavior = Clip.none,
    shape,
    alignment,
    barrierDismissible,
    scrollable = false,
  }){
    return showDialog<void>(
      context: context ?? ParentState.navigatorKey.currentContext!,
      barrierDismissible: barrierDismissible ?? true, // user must tap button!
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: Text(title ?? '提醒', style: const TextStyle(color: Colors.white),),
          backgroundColor: topTitleBarColor,
          content: contentOrigin ?? SelectableText(content, style: const TextStyle(fontSize: 18, color: Colors.white),),
          actions: (actions?.map<Widget>((e)=>AnyFocus((state, context) {
            return ElevatedButton(
              child: Text(e['title']),
              style: ElevatedButton.styleFrom(textStyle: const TextStyle(fontSize: 16), backgroundColor: Colors.white, foregroundColor: topTitleBarColor),
              onPressed: ()=>(e['onPressed']??((ctx)=>Navigator.of(ctx).pop())).call(ctx),
            );
          }, autofocus: true, onKey: (_,_1){
            (e['onPressed']??((ctx)=>Navigator.of(ctx).pop())).call(ctx);
            return KeyEventResult.handled;
          },)).toList())??<Widget>[
            AnyFocus((state, context) {
              return ElevatedButton(
                child: Text('好的'),
                style: ElevatedButton.styleFrom(textStyle: const TextStyle(fontSize: 16), backgroundColor: Colors.white, foregroundColor: topTitleBarColor),
                onPressed: ()=>Navigator.of(ctx).pop(),
              );
            }, autofocus: true, onKey: (_,_1){
              Navigator.of(ctx).pop();
              return KeyEventResult.handled;
            },)
          ],
        );
      },
    );
  }

  static Future popup(Widget Function(BuildContext ctx) fun, {ui.Color? barrierColor, barrierDismissible = false, autoDismiss = 0}){
    return showDialog<void>(
      context: ParentState.navigatorKey.currentContext!,
      barrierDismissible: barrierDismissible, // user must tap button!
      // barrierColor: Colors.white12,
      barrierColor: barrierColor ?? Colors.black54,
      builder: (BuildContext ctx) {
        RestartableTimer? timer;
        if(autoDismiss > 0){
          timer = RestartableTimer(Duration(seconds: autoDismiss), () {
            if(ctx.mounted){
              Navigator.of(ctx).pop();
            }
          },);
        }

        return Listener(child: AnyFocus((state, context) => fun.call(ctx), onAllKey: (node, event) {
          timer?.reset();
          return KeyEventResult.ignored;
        },scale: false),onPointerDown: (event) {
          timer?.reset();
        },);
      },
    );
  }


  // static void showDropDownMenu(Widget child) {
  //   showCupertinoModalPopup<void>(
  //       context: ParentState.ctx!,
  //       builder: (BuildContext context) => Container(
  //         height: 216,
  //         padding: const EdgeInsets.only(top: 6.0),
  //         margin: EdgeInsets.only(
  //           bottom: MediaQuery.of(context).viewInsets.bottom,
  //         ),
  //         color: CupertinoColors.systemBackground.resolveFrom(context),
  //         child: SafeArea(
  //           top: false,
  //           child: child,
  //         ),
  //       ));
  // }
}

class AnyStatefulWidget extends StatefulWidget {
  var _init = false;
  late AnyViewState state;
  late BuildContext context;
  Function? willDisplay1;
  AnyStatefulWidget([this.fBuild, key]):super(key: key);

  Widget Function(AnyViewState state, BuildContext context)? fBuild;

  @override
  State<StatefulWidget> createState() {
    state = AnyViewState();
    state.fBuild = (context) {
      // ParentState.ctx = context;
      this.context = context;
      if(null != fBuild){
        return fBuild!(state, context);
      }else{
        return build(context);
      }
    };
    Future.delayed(Duration.zero, () async {
      if(!_init){
        init();
        _init = true;
      }
      (willDisplay1 ?? willDisplay).call();
    });
    state._dispose = dispose;
    state._willDisplay = willDisplay1 ?? willDisplay;
    return state;
  }
  Widget build(BuildContext context) {
    throw Error();
  }

  void setState(VoidCallback fn){
    if(state.mounted){
      state.setState(fn);
    }
  }

  void init(){

  }
  void willDisplay(){

  }
  void dispose(){

  }

}
class AnyViewState<T extends StatefulWidget> extends ParentState<T> {
  dynamic data;
  Function? _dispose;
  Function? _willDisplay;
  // AnyViewState(Widget f(BuildContext)):fBuild = f;

  late Widget Function(BuildContext) fBuild;

  @override
  Widget build(BuildContext context) {
    return fBuild(context);
  }
  @override
  void dispose() {
    // TODO: implement dispose
    _dispose!();
    _dispose = null;
    _willDisplay = null;
    super.dispose();
  }
  @override
  void didPopNext() {
    // ParentState.ctx = context;
    Future.delayed(Duration.zero, () async {
      if(null != _willDisplay)
        _willDisplay!();
    });
    super.didPopNext();
  }
}
String getSessionToken(){
  final sessionToken = storage.getItem('sessionToken');
  if(null != sessionToken){
    return sessionToken;
    // if(url.contains('?')){
    //   url = url + '&sessionToken=$sessionToken';
    // }else{
    //   url = url + '?sessionToken=$sessionToken';
    // }
  }else{
    var tmp_user = storage.getItem('tmp_user');
    if(null == tmp_user){
      final passwordGenerator = RandomPasswordGenerator();
      tmp_user = passwordGenerator.randomPassword(numbers: true, passwordLength: 12);
      storage.setItem('tmp_user', tmp_user);
    }
    var encrypted = xxtea.encryptToString('tmp_'+tmp_user, 'xxxx123456');
    return 'tmp_${encrypted}';
  }
}

// final storage = LocalStorage('store_mqerw');
// final storage = LocalStorage('store_cnys');
late LocalStorage storage;
//https://www.mqerw.com/
final mqerw = false;
final cnys = false;

Future<void> storageSetItem(key, value)async{
  storage.setItem(key, value, write: false);
  // var data = storage.getData();
  await compute(_storageSetItem, {'key':key,'value':value,'path':appDocPath});
}
_storageSetItem(Map map)async{
  var path = map['path'];
  var key = map['key'];
  var value = map['value'];
  final storage = LocalStorage('store_2023', path);
  await storage.ready;
  storage.setItem(key, value);
}


saveJson(Map<String,dynamic> config) async{
  final map = await request('saveJson', {'json':jsonEncode(config)}, true) as Map;
  map.forEach((key, value) {
    if(value != storage.getItem(key)){
      storage.setItem(key, value);
    }
  });
}

var adLZ;
var adFF;
var adLZCheck;
var adLZCheck2;
var adFFCheck;
var adFFCheck2;
var adLZ2;
var adLZ3;
var appDocPath;

Future globalInit()async{
  if(Platform.isMacOS || Platform.isWindows){
    appDocPath = (await getApplicationSupportDirectory()).path;
  }else{
    appDocPath = (await getApplicationDocumentsDirectory()).path;
  }
  storage = LocalStorage('store_2023', appDocPath);
  await storage.ready;
  final sessionToken = storage.getItem('sessionToken');
  if(null == sessionToken){
    return;
  }
  return request('currentUser', null, true).then((user) {
    jsonDecode(user['json'] ?? '{}').forEach((key, value) {
      if(value != storage.getItem(key)){
        storage.setItem(key, value);
      }
    });
  });
}

Future<dynamic> request(String url, [Map? request, noWait, timeout = 10])async{
  if(null == request){
    request = {};
  }
  if(null == noWait) {
    ParentState.setLoading();
  }
  await storage.ready;
  request['sessionToken'] = getSessionToken();
  // final sessionToken = storage.getItem('sessionToken');
  // if(null != sessionToken){
  //   request['sessionToken'] = sessionToken;
  //   // if(url.contains('?')){
  //   //   url = url + '&sessionToken=$sessionToken';
  //   // }else{
  //   //   url = url + '?sessionToken=$sessionToken';
  //   // }
  // }
  final response = await http.post(Uri.parse(httpHost + '/' + url), headers: <String, String>{
    'Content-Type': 'application/json; charset=UTF-8',
  },body: jsonEncode(request))
       .timeout(Duration(seconds: timeout))
      .catchError((onError)async {
    if(null == noWait) {
      Util.alert(content: '网络出错').then((_){
        ParentState.complete();
      });
    }
  });
  // final response = await http.get(Uri.parse(httpHost + '/' + url));
  if(null == noWait) {
    await ParentState.complete();
  }
  if(response.statusCode >= 300){
    if(null != response.body){
      final json = jsonDecode(response.body) as Map;
      if(null != json['error']){
        if(null == noWait) {
          Util.alert(content: json['error']);
        }
        return Future.error(json['error']);
      }
    }
    if(null == noWait) {
      // Util.alert(content: '请重试');
    }
    return Future.error('请重试');
  }else{
    try{
      final json = jsonDecode(response.body) as Map;
      return json['data'];
    }catch(e){
      return response.bodyBytes;
    }
  }
}
Future<String> requestGet(String url, [noWait, timeout = 8, test = 0, String? post])async{
  if(null == noWait) {
    ParentState.setLoading();
  }
  var headers = {
    'User-Agent':'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/113.0.0.0 Safari/537.36',
    // 'Referer':mqerw?'https://www.mqerw.com/':'https://cnys.tv',
    'Referer':'https://kan.2345.com/',
    // 'cf_clearance':'ly1m3ytNvjjoVhAohChnTiLH4NqKOVE804LhMvzGCO0-1686544554-0-160',
    'Accept':'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7',
    // 'Accept-Encoding':'gzip, deflate, br',
    // 'Accept-Language':'zh-CN,zh;q=0.9',
    // 'Cache-Control':'no-cache',
    // 'Cookie':storage.getItem('cf_clearance') != null?'cf_clearance=' + storage.getItem('cf_clearance'):'',
    'Cookie':'letmein=someRandomValuerwqfdsafdsa',
    // 'Cookie':'cf_clearance=OBU1bxIEpdsHUIwV_KEbQk.3Py__j_utL_kcGOkksR4-1686555865-0-160',
    // 'Pragma':'no-cache',
    // 'Sec-Ch-Ua':'"Google Chrome";v="113", "Chromium";v="113", "Not-A.Brand";v="24"',
    // 'Sec-Ch-Ua-Mobile':'?0',
    // 'Sec-Ch-Ua-Platform':'"macOS"',
    // 'Sec-Fetch-Dest':'document',
    // 'Sec-Fetch-Mode':'navigate',
    // 'Sec-Fetch-Site':'none',
    // 'Upgrade-Insecure-Requests':'1',
  };
  final response = await (null != post? (http.post(Uri.parse(url),headers: {...headers, "Content-Type": "application/x-www-form-urlencoded",},
    body: {'submit':'','wd':Uri.encodeComponent(post!)}
  )):(http.get(Uri.parse(url),headers: headers))
      .timeout(Duration(seconds: timeout))
      .catchError((onError)async {
        print(url);
        print(onError);
    if(null == noWait) {
      // await Util.alert(content: '网络出错');
      ParentState.complete();
    }
  }));
  // final response = await http.get(Uri.parse(httpHost + '/' + url));
  if(null == noWait) {
    await ParentState.complete();
  }
  if(response.statusCode >= 300){
    // if(null != response.body){
    //   final json = jsonDecode(response.body) as Map;
    //   if(null != json['error']){
    //     Util.alert(content: json['error']);
    //     return Future.error(json['error']);
    //   }
    // }
    if(response.statusCode >= 400 && test == 0){
      // var cookie = await Browser.bypass();
      // if(cookie.isNotEmpty){
      //   await storage.setItem('cf_clearance', cookie);
      //   return requestGet(url, noWait, timeout, 1);
      // }
    }


    // Util.alert(content: '请重试');
    return Future.error('请重试');
  }else{
    // final json = jsonDecode(response.body) as Map;
    // return json['data'];
    // final decoded_data = GZipCodec().decode(response.bodyBytes);
    // return utf8.decode(decoded_data, allowMalformed: true);
    // utf8.decode(response.bodyBytes)
    // Encoding.getByName('gb2312')!.decode(response.bodyBytes)
    // response.bodyBytes
    var contentType = response.headers['content-type'];
    if(url.split('?')[0].contains('2345')){
      return GbkDecoder().convert(response.bodyBytes);
    }
    if (contentType != null) {
      var c = MediaType.parse(contentType).parameters['charset'];
      if(null != c && c!.contains('gb')){
        return GbkDecoder().convert(response.bodyBytes);
      }
    };
    return response.body;
  }
}
class ListView1 extends ListView{
  ListView1({
    super.key,
    super.scrollDirection,
    super.reverse,
    super.controller,
    super.primary,
    super.physics,
    super.shrinkWrap,
    super.padding,
    super.itemExtent,
    super.prototypeItem,
    super.addAutomaticKeepAlives,
    super.addRepaintBoundaries = true,
    super.addSemanticIndexes = true,
    super.cacheExtent,
    super.children = const <Widget>[],
    super.semanticChildCount,
    super.dragStartBehavior,
    super.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.onDrag,
    super.restorationId,
    super.clipBehavior,
  });
}

var takeScreenRunning = false;
FToast fToast = FToast();
// var adThresh = 0.01;
var adThresh = 0.65;
double getAdThresh(String channel){
  if(channel == 'LZ'){
    return 0.4;
  }
  return 0.65;
}

String? validateRequired(String? value) {
  if ((value ?? '').trim() == '') {
    return '请填写';
  } else {
    return null;
  }
}
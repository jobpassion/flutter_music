import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'util.dart';

class ParentState<T extends StatefulWidget> extends State<T> with RouteAware, SingleTickerProviderStateMixin{
  static BuildContext? ctx;
  static final GlobalKey<NavigatorState> navigatorKey = new GlobalKey<NavigatorState>();
  static final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
  static late State state;
  static int loading = 0;

  @override
  Widget build(BuildContext context) {
    throw UnimplementedError();
  }
  setContext(BuildContext context){
    ParentState.ctx = context;
  }

  // @override
  // void didPushNext() {
  //   ctx = null;
  //   super.didPushNext();
  // }
  @override
  void didChangeDependencies() {
    if(null != ModalRoute.of(context) && ModalRoute.of(context) is PageRoute)
      routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
    super.didChangeDependencies();
  }
  // @override
  // void dispose() {
  //   routeObserver.unsubscribe(this);
  //   super.dispose();
  // }
  // @override
  // void didPopNext() {
  //   // TODO: implement didPopNext
  //   super.didPopNext();
  // }


  static setLoading({Widget? child}){
    // if(null == ctx){
    //   return;
    // }
    // if(!ctx!.mounted){
    //   return;
    // }
    if(ParentState.loading == 0){
      showDialog(
          context: navigatorKey.currentContext!,
        // context: ctx!,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return WillPopScope(
              onWillPop: () async => false,
              child: Material(color: Colors.transparent,child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CupertinoActivityIndicator(),
                    if(null != child) SizedBox(height: 30,),
                    if(null != child) child,
                    // SizedBox(height: 6),
                    // Material(
                    //   color: Colors.transparent,
                    //   child: Text(
                    //     'LOADING',
                    //     style: TextStyle(fontSize: 22, color: Colors.white),
                    //   ),
                    // )
                  ],
                ),
              ),) ,
            );
      },
      );
    }
    ParentState.loading++;
  }
  static complete(){
    // if(null == ctx){
    //   return;
    // }
    if(ParentState.loading > 0) {
      ParentState.loading--;
      if (ParentState.loading == 0) {
        // return Navigator.pop(ParentState.ctx!);
        return Navigator.pop(navigatorKey.currentContext!);
      }
    }
  }

  static error(message)async{
    if(null == ctx){
      return;
    }
    await Util.alert(content: message);
    // await showDialog<void>(
    //   context: ctx!,
    //   barrierDismissible: false, // user must tap button!
    //   builder: (BuildContext context) {
    //     return AlertDialog(
    //       title: const Text('消息'.intl()),
    //       content: Text(message, style: const TextStyle(fontSize: 28, color: Colors.red),),
    //       actions: <Widget>[
    //         TextButton(
    //           child: const Text('OK'),
    //           onPressed: () {
    //             Navigator.of(context).pop();
    //           },
    //         ),
    //       ],
    //     );
    //   },
    // );
  }

  // Widget buildParent(Widget widget){
  //   con
  //   if(loading){
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (BuildContext context) {
  //         return Platform.isAndroid
  //             ? Center(child: SizedBox(height: 40, width: 40, child: Center(child: ProgressIndicatorLight())))
  //             : Center(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               CupertinoActivityIndicator(),
  //               SizedBox(height: 6),
  //               Material(
  //                 color: Colors.transparent,
  //                 child: Text(
  //                   'LOADING',
  //                   style: TextStyle(fontSize: kLoadingFontSize),
  //                 ),
  //               )
  //             ],
  //           ),
  //         );
  //       },
  //     );
  //     return CupertinoActivityIndicator();
  //   }else{
  //     return widget;
  //   }
  // }
}
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'MyPlatform.dart';
import 'globals.dart';
import 'parentState.dart';
import 'util.dart';
import 'extensions.dart';

class AnyFocus extends AnyStatefulWidget{
  FocusNode focusNode = FocusNode();

  late dynamic buildResult;
  var isFocused = false;
  bool autofocus;
  // FocusOnKeyCallback? onKey;
  FocusOnKeyCallback? onKey;
  FocusOnKeyCallback? onAllKey;
  VoidCallback? onFocus;
  dynamic Function(AnyViewState state, BuildContext context)? fBuild1;
  // dynamic Function(AnyViewState, BuildContext, FocusNode)? fBuild2;
  var scale = true;
  var focusBorder = false;
  var canRequestFocus = false;

  AnyFocus(this.fBuild1, {this.autofocus = false, this.onKey, this.onFocus, this.onAllKey,key,this.scale = true,this.focusBorder = false, this.canRequestFocus = false, }):super(null,key);

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    // return super.build(context);
    // if(null == state.data){
    //   state.data = false;
    // }
    return Focus(
      autofocus: autofocus,
      focusNode: focusNode,
      canRequestFocus: autofocus || false || canRequestFocus,
      //   canRequestFocus: true,
      onFocusChange: (value) {
        isFocused = value;
        state.setState(() {
        });
        // _FocusChain.add((){
        // });
        // setState(() {
        //   // state.data = isFocused;
        // });
        // if(value){
        //   if(null != fBuild2){
        //     focusNode!.requestFocus();
        //   }
        // }
        if(value && null != onFocus){
          onFocus!();
        }
        // parentState.setState(() {
        // });
      },
      onKey: (_, event){
        if(event is RawKeyDownEvent && event.logicalKey.keyLabel == 'Arrow Up' && null == onAllKey){
          // Focus.of(ParentState.navigatorKey.currentContext!).focusInDirection(TraversalDirection.up);
          FocusScope.of(context).focusInDirection(TraversalDirection.up);
          return KeyEventResult.handled;
        }
        if(event is RawKeyDownEvent && event.logicalKey.keyLabel == 'Arrow Right' && null == onAllKey){
          FocusScope.of(context).focusInDirection(TraversalDirection.right);
          return KeyEventResult.handled;
        }
        if(event is RawKeyDownEvent && event.logicalKey.keyLabel == 'Arrow Down' && null == onAllKey){
          if(buildResult is TextFormField){
            FocusScope.of(context).focusInDirection(TraversalDirection.down);
          }else{
            // Focus.of(ParentState.navigatorKey.currentContext!).focusInDirection(TraversalDirection.down);
            FocusScope.of(context).focusInDirection(TraversalDirection.down);
          }
          return KeyEventResult.handled;
        }
        if(null != onAllKey){
          var han = onAllKey!(_,event);
          if(han == KeyEventResult.handled){
            return han;
          }
        }
        if (event.hasSubmitIntent) {
          try {
            if (null != this.onKey) {
              this.onKey!(_,event);
              return KeyEventResult.handled;
            }
          } catch(e){

          }
          try {
            if (null != buildResult.onPressed) {
              buildResult.onPressed!();
              return KeyEventResult.handled;
            }
          } catch(e){

          }
          try {
            if (null != buildResult.onTap) {
              buildResult.onTap!();
              return KeyEventResult.handled;
            }
          } catch(e){

          }
        }
        return KeyEventResult.ignored;
      } ,
      // onKey: (_, event) {
      //   if (widget.onTap != null && event.hasSubmitIntent) {
      //     widget.onTap!();
      //     _incrementCounter();
      //     return KeyEventResult.handled;
      //   }
      //   return KeyEventResult.ignored;
      // },
      child:AnimatedScale(duration: Duration(milliseconds: 150),scale: isFocused&&scale?1.2:1.0,child: (){
          if(null != this.fBuild1){
            if((MyPlatform.isTv || Platform.isMacOS || Platform.isWindows)){
              state.data = isFocused;
            }
            buildResult = (this.fBuild1)!(state, context);
            if(focusBorder){
              return DecoratedBox(
                      decoration: BoxDecoration(
                        border: isFocused && (MyPlatform.isTv || Platform.isMacOS || Platform.isWindows)? Border.all(
                          color: bottomTitleBarColor,
                          width: 1,
                        ):null,
                      ),
                      child: buildResult,
                  );
            }
            return buildResult;
          }

          // else{
          //   if(MyPlatform.isTv){
          //     state.data = isFocused;
          //   }
          //   buildResult = (this.fBuild2)!(state, context, focusNode);
          //   return buildResult;
          // }
        }(),)
      // child: DecoratedBox(
      //     decoration: BoxDecoration(
      //       border: isFocused && MyPlatform.isTv? Border.all(
      //         color: Colors.red,
      //         width: 2,
      //       ):null,
      //     ),
      //     child: Padding(padding: EdgeInsets.all(4), child: (){
      //       if(null != this.fBuild1){
      //         if(MyPlatform.isTv){
      //           state.data = isFocused;
      //         }
      //         buildResult = (this.fBuild1)!(state, context);
      //         return buildResult;
      //       }else{
      //         if(MyPlatform.isTv){
      //           state.data = isFocused;
      //         }
      //         buildResult = (this.fBuild2)!(state, context, focusNode);
      //         return buildResult;
      //       }
      //     }(),)
      // )  ,
    );
  }
}

class _FocusChain{
  static List<Function> funs = [];
  static Timer? timer;

  static add(Function f){
    funs.add(f);
    if(null == timer){
      timer = Timer(Duration(milliseconds: 500), () {
       funs.forEach((element) {element.call();}) ;
       funs = [];
       timer = null;
      });
    }
  }
}
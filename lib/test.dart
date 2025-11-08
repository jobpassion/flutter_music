import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('Mouse Interaction Example'),
        ),
        body: ScrollableColumnWithLines(),
      ),
    );
  }
}

class ScrollableColumnWithLines extends StatefulWidget {
  @override
  _ScrollableColumnWithLinesState createState() =>
      _ScrollableColumnWithLinesState();
}

class _ScrollableColumnWithLinesState extends State<ScrollableColumnWithLines> {
  final ScrollController _scrollController = ScrollController();
  final List<Line> _lines = [];
  Offset? _mousePosition;
  int _lineCounter = 1;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: MouseRegion(
        onHover: (event) {
          setState(() {
            _mousePosition = event.localPosition;
          });
        },
        child: GestureDetector(
          onDoubleTap: () {
            if (_mousePosition != null) {
              setState(() {
                _lines.add(Line(position: _mousePosition!, id: _lineCounter));
                _lineCounter++;
                _mousePosition = null; // Clear the mouse position after adding line
              });
            }
          },
          child: Stack(
            children: [
              Column(
                children: List.generate(20, (index) {
                  return Container(
                    height: 100,
                    color: index % 2 == 0 ? Colors.blue : Colors.green,
                    child: Center(
                      child: Text(
                        'Item $index',
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      ),
                    ),
                  );
                }),
              ),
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
                    child: Container(
                      height: 1,
                      color: Colors.red,
                      child: Center(
                        child: Text(
                          line.id.toString(),
                          style: TextStyle(
                              color: Colors.red, backgroundColor: Colors.white),
                        ),
                      ),
                    ),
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
                    color: Colors.red,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class Line {
  final Offset position;
  final int id;

  Line({required this.position, required this.id});
}

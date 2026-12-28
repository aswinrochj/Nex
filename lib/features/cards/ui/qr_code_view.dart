import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

/// A QR code of [data]. Always dark on white, which scanners need.
class QrCodeView extends StatelessWidget {
  const QrCodeView(this.data, {this.size = 232, super.key});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'QR code with the details on this card',
      child: CustomPaint(size: Size.square(size), painter: _QrPainter(data)),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data)
    : _image = QrImage(QrCode(payload: QrPayload.fromString(data)));

  /// Empty modules around the code. The standard asks for four.
  static const _margin = 4;

  final String data;
  final QrImage _image;

  @override
  void paint(Canvas canvas, Size size) {
    final count = _image.moduleCount;
    final module = size.width / (count + 2 * _margin);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    // Without anti-aliasing, or hairlines appear between the modules.
    final ink = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var row = 0; row < count; row++) {
      for (var column = 0; column < count; column++) {
        if (!_image.isDark(row, column)) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            (column + _margin) * module,
            (row + _margin) * module,
            module,
            module,
          ),
          ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}

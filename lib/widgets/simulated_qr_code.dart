import 'dart:math';

import 'package:flutter/material.dart';

/// Widget QR code simulasi berbasis pola matriks QR Version 3 (29x29)
/// yang menghasilkan pola unik acak setiap kali [data] berubah.
class SimulatedQrCode extends StatelessWidget {
  final String data;
  final double size;

  const SimulatedQrCode({
    super.key,
    required this.data,
    this.size = 210,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size + 24,
      height: size + 24,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _QrMatrixPainter(seed: _hashData(data)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.blue.shade700, width: 1.5),
            ),
            child: Text(
              'QRIS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                color: Colors.blue.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static int _hashData(String input) {
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}

class _QrMatrixPainter extends CustomPainter {
  final int seed;

  _QrMatrixPainter({required this.seed});

  static const int _modules = 29;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _modules;
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final reserved = List.generate(
      _modules,
      (_) => List<bool>.filled(_modules, false),
    );
    final matrix = List.generate(
      _modules,
      (_) => List<bool>.filled(_modules, false),
    );

    void markFinder(int startRow, int startCol) {
      for (var r = -1; r <= 7; r++) {
        for (var c = -1; c <= 7; c++) {
          final rr = startRow + r;
          final cc = startCol + c;
          if (rr < 0 || rr >= _modules || cc < 0 || cc >= _modules) continue;
          reserved[rr][cc] = true;
          final inOuter = r >= 0 && r <= 6 && c >= 0 && c <= 6;
          if (!inOuter) {
            matrix[rr][cc] = false;
          } else {
            final isBorder = r == 0 || r == 6 || c == 0 || c == 6;
            final isCenter = r >= 2 && r <= 4 && c >= 2 && c <= 4;
            matrix[rr][cc] = isBorder || isCenter;
          }
        }
      }
    }

    // 3 Finder patterns
    markFinder(0, 0);
    markFinder(0, _modules - 7);
    markFinder(_modules - 7, 0);

    // Alignment pattern (20..24, 20..24)
    for (var r = 20; r <= 24; r++) {
      for (var c = 20; c <= 24; c++) {
        reserved[r][c] = true;
        final isBorder = r == 20 || r == 24 || c == 20 || c == 24;
        final isCenter = r == 22 && c == 22;
        matrix[r][c] = isBorder || isCenter;
      }
    }

    // Timing patterns
    for (var i = 8; i < _modules - 8; i++) {
      reserved[6][i] = true;
      matrix[6][i] = i.isEven;
      reserved[i][6] = true;
      matrix[i][6] = i.isEven;
    }

    // Random data modules seeded uniquely from QRIS payload
    final rng = Random(seed);
    for (var r = 0; r < _modules; r++) {
      for (var c = 0; c < _modules; c++) {
        if (!reserved[r][c]) {
          matrix[r][c] = rng.nextBool();
        }
      }
    }

    for (var r = 0; r < _modules; r++) {
      for (var c = 0; c < _modules; c++) {
        if (matrix[r][c]) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.35, cell + 0.35),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.seed != seed;
}

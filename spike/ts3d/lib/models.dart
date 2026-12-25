import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

/// The models of the web prototype, exported by export.js (20 bytes per vertex: position, normal, glow, colour or uv).
class Models {
  Models._(this._index, this._data);

  final Map<String, (int, int, bool)> _index;
  final ByteData _data;
  final Map<String, MeshGeometry> _built = {};

  static Future<Models> load() async {
    final List<dynamic> rows = jsonDecode(await rootBundle.loadString('assets/models/models.json')) as List<dynamic>;
    return Models._({
      for (final dynamic r in rows) r[0] as String: (r[1] as int, r[2] as int, r[3] == 1),
    }, await rootBundle.load('assets/models/models.bin'));
  }

  int triangles(String name) => _index[name]!.$2 ~/ 3;

  MeshGeometry operator [](String name) => _built[name] ??= _build(name);

  MeshGeometry _build(String name) {
    final (int off, int n, bool isPath) = _index[name]!;
    final Float32List p = Float32List(n * 3), nr = Float32List(n * 3), uv = Float32List(n * 2), c = Float32List(n * 4);
    for (int i = 0; i < n; i++) {
      final int o = off + i * 20;
      for (int k = 0; k < 3; k++) {
        p[i * 3 + k] = _data.getFloat32(o + k * 4, Endian.little);
        nr[i * 3 + k] = _data.getInt8(o + 12 + k) / 127;
        final double q = _data.getUint8(o + 16 + k) / 255;
        c[i * 4 + k] = isPath ? 1 : q * q;
      }
      c[i * 4 + 3] = 1;
      uv[i * 2] = isPath ? _data.getUint16(o + 16, Endian.little) / 65535 : _data.getUint8(o + 15) / 255;
      uv[i * 2 + 1] = isPath ? _data.getUint16(o + 18, Endian.little) / 1000 : 0;
    }
    return MeshGeometry.fromArrays(positions: p, normals: nr, texCoords: uv, colors: c, retainCpuData: false);
  }
}

/// A flat grid in the xz plane, facing up, white.
MeshGeometry gridGeometry(double w, double d, int nx, int nz, {Vector3? color, double glow = 0, bool uv = false}) {
  final int n = (nx + 1) * (nz + 1);
  final Float32List p = Float32List(n * 3), nr = Float32List(n * 3), t = Float32List(n * 2), c = Float32List(n * 4);
  final Vector3 col = color ?? Vector3.all(1);
  for (int j = 0, i = 0; j <= nz; j++) {
    for (int k = 0; k <= nx; k++, i++) {
      p[i * 3] = (k / nx - 0.5) * w;
      p[i * 3 + 2] = (j / nz - 0.5) * d;
      nr[i * 3 + 1] = 1;
      t[i * 2] = uv ? k / nx : glow;
      t[i * 2 + 1] = uv ? j / nz : 0;
      c.setAll(i * 4, [col.x, col.y, col.z, 1]);
    }
  }
  final List<int> ix = [];
  for (int j = 0; j < nz; j++) {
    for (int k = 0; k < nx; k++) {
      final int a = j * (nx + 1) + k, b = a + nx + 1;
      ix.addAll([a, b, a + 1, a + 1, b, b + 1]);
    }
  }
  return MeshGeometry.fromArrays(positions: p, normals: nr, texCoords: t, colors: c, indices: ix);
}

/// A 1 x 1 quad in the xy plane, for sprites turned to the camera by their instance matrix.
MeshGeometry spriteGeometry() => MeshGeometry.fromArrays(
  positions: Float32List.fromList([-0.5, -0.5, 0, 0.5, -0.5, 0, 0.5, 0.5, 0, -0.5, 0.5, 0]),
  normals: Float32List.fromList([0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1]),
  texCoords: Float32List.fromList([0, 1, 1, 1, 1, 0, 0, 0]),
  colors: Float32List.fromList(List.filled(16, 1)),
  indices: const [0, 1, 2, 0, 2, 3],
);

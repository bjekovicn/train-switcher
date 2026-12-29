import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart' hide Image;

import '/app/garage/domain/entities/locomotive.dart';
import '/ui/shared/widgets/painting/loco_view_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// A garage locomotive from the side, on a short track; it rolls (wheels, smoke) when it [run]s. A [locked] one keeps its real look,
/// only dimmed and less colourful (Nick 6.12.).
class LocoView extends StatefulWidget {
  const LocoView({
    required this.loco,
    required this.width,
    required this.height,
    required this.scale,
    this.cars = 0,
    this.run = false,
    this.locked = false,
    this.bare = false,
    this.animate = true,
    super.key,
  });

  final Locomotive loco;
  final double width;
  final double height;
  final double scale;
  final int cars;
  final bool run;
  final bool locked;
  final bool bare;

  /// False for a still picture (the leaderboard rows).
  final bool animate;

  @override
  State<LocoView> createState() => _LocoViewState();
}

class _LocoViewState extends State<LocoView> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _t = ValueNotifier(1.5);
  Ticker? _ticker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool on = widget.animate && widget.run && !MediaQuery.disableAnimationsOf(context);
    if (on && _ticker == null) {
      _ticker = createTicker((d) => _t.value = 1.5 + d.inMicroseconds / 1e6)..start();
    } else if (!on && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _shade?.dispose();
    _ticker?.dispose();
    _t.dispose();
    super.dispose();
  }

  // Locked: about half the colour and 62 % of the brightness, so the real look still shows.
  static const List<double> _dim = [
    0.351, 0.244, 0.025, 0, 0, //
    0.072, 0.523, 0.025, 0, 0, //
    0.072, 0.244, 0.304, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  // A locked locomotive is still, so it is dimmed once and kept as a picture. As a filter over the drawing, every locked
  // card of the garage was drawn on a layer of its own in every frame.
  Image? _shade;
  Object? _shadeOf;

  Image _shadeFor(LocoViewPainter painter, double pixels) {
    final Size size = Size(widget.width, widget.height);
    final Object key = (widget.loco, size, widget.scale, widget.cars, widget.bare, pixels, painter.colors);
    if (_shadeOf == key) {
      return _shade!;
    }
    _shade?.dispose();
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder)
      ..scale(pixels)
      ..saveLayer(Offset.zero & size, Paint()..colorFilter = const ColorFilter.matrix(_dim));
    painter.paint(canvas, size);
    canvas.restore();
    final Picture picture = recorder.endRecording();
    final Image made = picture.toImageSync((size.width * pixels).ceil(), (size.height * pixels).ceil());
    picture.dispose();
    _shadeOf = key;
    return _shade = made;
  }

  @override
  Widget build(BuildContext context) {
    final Size size = Size(widget.width, widget.height);
    final LocoViewPainter painter = LocoViewPainter(
      loco: widget.loco,
      colors: ArtPalette.of(context),
      time: _t,
      scale: widget.scale * 0.8,
      cars: widget.cars,
      run: widget.run,
      bare: widget.bare,
    );
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: widget.locked && !widget.run && !size.isEmpty
            // a little sharper than the screen, because the stage of the menus is stretched to fit it
            ? RawImage(
                image: _shadeFor(painter, MediaQuery.devicePixelRatioOf(context) * 1.25),
                width: size.width,
                height: size.height,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              )
            : CustomPaint(size: size, painter: painter),
      ),
    );
  }
}

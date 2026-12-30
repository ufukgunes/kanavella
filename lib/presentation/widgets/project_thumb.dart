import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../domain/project.dart';

/// Projenin küçük resmi. Aynı resim her yeniden çizimde baştan çözülmez.
class ProjectThumb extends StatefulWidget {
  const ProjectThumb({super.key, required this.project, required this.size});
  final Project project;
  final double size;

  @override
  State<ProjectThumb> createState() => _ProjectThumbState();
}

class _ProjectThumbState extends State<ProjectThumb> {
  String? _source;
  MemoryImage? _image;

  @override
  Widget build(BuildContext context) {
    final thumb = widget.project.thumb;
    if (thumb != _source) {
      _source = thumb;
      try {
        _image = thumb == null ? null : MemoryImage(base64Decode(thumb));
      } on FormatException {
        _image = null;
      }
    }
    final empty = Icon(Icons.grid_on, size: widget.size * 0.45, color: Theme.of(context).colorScheme.outline);
    return ExcludeSemantics(
      child: Container(
        width: widget.size,
        height: widget.size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: const Color(0xFFF3EFE6), borderRadius: BorderRadius.circular(8)),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0x33000000)),
        ),
        alignment: Alignment.center,
        child: _image == null
            ? empty
            : Image(
                image: _image!,
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => empty,
              ),
      ),
    );
  }
}

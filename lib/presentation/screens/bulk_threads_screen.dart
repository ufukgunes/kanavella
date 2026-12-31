import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/scope.dart';
import '../../domain/access.dart';
import '../../domain/thread.dart';
import '../../domain/thread_codes.dart';
import '../widgets/color_dialog.dart';
import '../widgets/common.dart';
import '../widgets/paywall.dart';

/// [threads] ipliklerini topluca işaretler; ücretsiz sınır aşılıyorsa önce ödeme ekranını açar.
/// Birden çok iplik değiştiyse bildirimden geri alınabilir. İşaretlenemediyse false döner.
Future<bool> markThreads(BuildContext context, Iterable<ThreadColor> threads, {bool owned = true, bool notify = true}) async {
  final app = AppScope.read(context);
  final list = [...threads];
  var n = await app.setOwned(list, owned: owned);
  if (n == null) {
    if (!context.mounted) return false;
    await showPaywall(context, reasons: const [ProReason.inventory]);
    n = await app.setOwned(list, owned: owned);
    if (n == null) return false;
  }
  if (context.mounted && notify) {
    final text = owned ? context.l.bulkMarked(n) : context.l.bulkUnmarked(n);
    n > 1 ? showUndoSnack(context, text, app.undoBulkChange) : showSnack(context, text);
  }
  return true;
}

/// "Toplu ekle": elindeki iplikleri renge dokunarak ya da kod yazarak işaretleme (şartname §13 E23).
/// Kaydet düğmesi yoktur; her işaret hemen yazılır.
class BulkThreadsScreen extends StatefulWidget {
  const BulkThreadsScreen({super.key});

  @override
  State<BulkThreadsScreen> createState() => _BulkThreadsScreenState();
}

class _BulkThreadsScreenState extends State<BulkThreadsScreen> {
  final _text = TextEditingController();
  String? _picked;

  /// Bu ekranda adı yazılan, henüz ipliği olmayan marka.
  String? _newBrand;
  List<String> _notFound = const [];

  /// Rengi bilinmediği için eklenemeyen kodlar (marka, kod).
  final List<(String, NewCode)> _pending = [];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  List<ThreadColor> _threads(AppController app) => [...app.catalog.threads, ...app.userThreads];

  /// Demo markası başta, kendi markaları ardından.
  List<String> _brands(AppController app) => {app.catalog.info.brand, for (final t in app.userThreads) t.brand, ?_newBrand}.toList();

  /// Seçim yapılmadıysa en çok ipliği olan kendi markası; yoksa demo markası.
  String _brand(AppController app) {
    if (_picked case final b?) return b;
    final counts = <String, int>{};
    for (final t in app.userThreads) {
      counts[t.brand] = (counts[t.brand] ?? 0) + 1;
    }
    if (counts.isEmpty) return app.catalog.info.brand;
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  void _pick(String brand) => setState(() {
    _picked = brand;
    _notFound = const [];
  });

  Future<void> _otherBrand(AppController app) async {
    final name = await showDialog<String>(context: context, builder: (_) => const _BrandDialog());
    if (name == null || !mounted) return;
    // Aynı marka farklı yazılırsa ikinci bir marka oluşmasın.
    final same = _brands(app).where((b) => b.toLowerCase() == name.toLowerCase()).firstOrNull;
    if (same == null) _newBrand = name;
    _pick(same ?? name);
  }

  Future<void> _markCodes(AppController app, String brand, List<ThreadColor> threads) async {
    final byCode = {for (final t in threads) t.code: t};
    final read = readThreadCodes(_text.text, byCode.keys, brand: brand);
    final demo = brand == app.catalog.info.brand;
    final ready = [
      for (final c in read.found) byCode[c]!,
      if (!demo)
        for (final u in read.unknown)
          if (u.rgb case final rgb?) ThreadColor(brand: brand, code: u.code, name: u.name, rgb: rgb),
    ];
    // Sınıra takılırsa yazılanlar kutuda kalır.
    if (ready.isNotEmpty && !await markThreads(context, ready)) return;
    if (!mounted) return;
    setState(() {
      if (demo) {
        _notFound = [for (final u in read.unknown) u.code];
        _text.text = _notFound.join(' ');
      } else {
        // Rengi bu kez yazılan kod artık beklemiyor.
        _pending.removeWhere((p) => p.$1 == brand && ready.any((t) => t.code.toUpperCase() == p.$2.code.toUpperCase()));
        for (final u in read.unknown) {
          if (u.rgb == null && !_pending.any((p) => p.$1 == brand && p.$2.code.toUpperCase() == u.code.toUpperCase())) _pending.add((brand, u));
        }
        _text.clear();
      }
    });
    if (_text.text.isEmpty) FocusScope.of(context).unfocus();
  }

  Future<void> _pickColor((String, NewCode) p) async {
    final (brand, u) = p;
    final rgb = await askColor(context, title: context.l.bulkPickColor(u.code));
    if (rgb == null || !mounted) return;
    if (!await markThreads(context, [ThreadColor(brand: brand, code: u.code, name: u.name, rgb: rgb)]) || !mounted) return;
    setState(() => _pending.remove(p));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = context.l;
    final theme = Theme.of(context).textTheme;
    final brand = _brand(app);
    final demo = brand == app.catalog.info.brand;
    final threads = [
      for (final t in _threads(app))
        if (t.brand == brand) t,
    ]..sort(compareThreads);
    final owned = app.ownedKeys;
    final have = threads.where((t) => owned.contains(t.key)).length;
    final pending = [
      for (final p in _pending)
        if (p.$1 == brand) p,
    ];
    final example = demo ? '${threads[0].code}, ${threads[2].code}, ${threads[4].code}-${threads[9].code}' : 'A1 #1A1A1A, A2 #C0203A';
    final side = math.max(16.0, (MediaQuery.sizeOf(context).width - 960) / 2);
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.bulkTitle),
        actions: [if (app.canUndoBulk) IconButton(tooltip: l.undoImport, onPressed: app.undoBulkChange, icon: const Icon(Icons.undo))],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 8, side, 8),
            sliver: SliverList.list(
              children: [
                Text(l.bulkHint),
                if (app.limits.maxInventory case final max?)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(l.inventoryLimit(app.inventory.length, max), style: theme.bodySmall),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final b in _brands(app)) ChoiceChip(label: Text(b), selected: b == brand, onSelected: (_) => _pick(b)),
                    ActionChip(avatar: const Icon(Icons.add), label: Text(l.bulkOtherBrand), onPressed: () => _otherBrand(app)),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _text,
                  minLines: 1,
                  maxLines: 4,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: l.bulkCodes,
                    helperText: l.bulkExample(example),
                    helperMaxLines: 3,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.playlist_add_check),
                    label: Text(l.bulkMark),
                    onPressed: _text.text.trim().isEmpty ? null : () => _markCodes(app, brand, threads),
                  ),
                ),
                if (_notFound.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Semantics(liveRegion: true, child: NoticeBox(text: '${l.bulkNotFound(_notFound.join(', '))}\n${l.bulkOtherHint}', warning: true)),
                ],
                if (pending.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Semantics(header: true, liveRegion: true, child: Text(l.bulkPending(pending.length), style: theme.titleSmall)),
                  Text(l.bulkPendingHint, style: theme.bodySmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final p in pending)
                        InputChip(
                          avatar: const Icon(Icons.palette_outlined),
                          label: Text(p.$2.code),
                          tooltip: l.bulkPickColor(p.$2.code),
                          deleteButtonTooltipMessage: l.delete,
                          onPressed: () => _pickColor(p),
                          onDeleted: () => setState(() => _pending.remove(p)),
                        ),
                    ],
                  ),
                ],
                if (threads.isNotEmpty) ...[
                  const Divider(height: 32),
                  Semantics(header: true, child: Text(l.bulkCount(have, threads.length), style: theme.titleMedium)),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(onPressed: have == threads.length ? null : () => markThreads(context, threads), child: Text(l.bulkAll)),
                      TextButton(onPressed: have == 0 ? null : () => markThreads(context, threads, owned: false), child: Text(l.bulkNone)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 0, side, 24),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 72 * scale,
                mainAxisExtent: 44 + 24 * scale,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: threads.length,
              itemBuilder: (_, i) => _Cell(thread: threads[i], owned: owned.contains(threads[i].key)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dokunulunca "elimde var" işareti değişen renk; işaret onay simgesiyle de gösterilir.
class _Cell extends StatelessWidget {
  const _Cell({required this.thread, required this.owned});
  final ThreadColor thread;
  final bool owned;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    void toggle() => markThreads(context, [thread], owned: !owned, notify: false);
    return Semantics(
      container: true,
      checked: owned,
      label: '${thread.code} · ${context.threadName(thread)}',
      onTap: toggle,
      excludeSemantics: true,
      child: Tooltip(
        message: context.threadName(thread),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: toggle,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: owned ? cs.primary : Colors.transparent, width: 2),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Color(0xFF000000 | thread.rgb),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0x55000000)),
                    ),
                    child: owned
                        ? DecoratedBox(
                            decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(Icons.check, size: 18, color: cs.onPrimary),
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    thread.code,
                    maxLines: 1,
                    softWrap: false,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: owned ? FontWeight.w700 : null),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Marka adını sorar. "|" kayıt anahtarının ayırıcısıdır; addan çıkarılır.
class _BrandDialog extends StatefulWidget {
  const _BrandDialog();

  @override
  State<_BrandDialog> createState() => _BrandDialogState();
}

class _BrandDialogState extends State<_BrandDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final name = _text.text.replaceAll('|', ' ').trim().replaceAll(RegExp(r'\s+'), ' ');
    void submit() => Navigator.pop(context, name);
    return AlertDialog(
      scrollable: true,
      title: Text(l.bulkOtherBrand),
      content: TextField(
        controller: _text,
        autofocus: true,
        autocorrect: false,
        maxLength: 40,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(labelText: l.bulkBrandName, border: const OutlineInputBorder()),
        onChanged: (_) => setState(() {}),
        onSubmitted: name.isEmpty ? null : (_) => submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: name.isEmpty ? null : submit, child: Text(l.apply)),
      ],
    );
  }
}

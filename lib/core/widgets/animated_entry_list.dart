import 'package:material_ui/material_ui.dart';

/// One row of an [AnimatedEntryList]: a stable [id] and what to show.
class AnimatedEntry {
  const new(this.id, this.child);

  final String id;
  final Widget child;
}

/// A list that animates the entries that come and go (DECISIONS D3): a new
/// entry grows in, a removed one fades and slides out while the rest close
/// up. Entries are told apart by [AnimatedEntry.id]; an entry whose id stays
/// is rebuilt in place, one that changes place is taken out and put back in.
class AnimatedEntryList extends StatefulWidget {
  const new({
    required this.entries,
    this.padding,
    this.insertDuration = const Duration(milliseconds: 300),
    this.removeDuration = const Duration(milliseconds: 400),
    super.key,
  });

  final List<AnimatedEntry> entries;
  final EdgeInsetsGeometry? padding;
  final Duration insertDuration;
  final Duration removeDuration;

  @override
  State<AnimatedEntryList> createState() => _AnimatedEntryListState();
}

class _AnimatedEntryListState extends State<AnimatedEntryList> {
  final _listKey = GlobalKey<AnimatedListState>();
  late final List<AnimatedEntry> _shown = [...widget.entries];

  @override
  void didUpdateWidget(AnimatedEntryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(widget.entries);
  }

  void _sync(List<AnimatedEntry> next) {
    final list = _listKey.currentState;
    final nextIds = {for (final entry in next) entry.id};
    for (var i = _shown.length - 1; i >= 0; i--) {
      if (nextIds.contains(_shown[i].id)) continue;
      final gone = _shown.removeAt(i);
      list?.removeItem(
        i,
        (context, animation) => _exit(gone.child, animation),
        duration: widget.removeDuration,
      );
    }
    for (var j = 0; j < next.length; j++) {
      if (j < _shown.length && _shown[j].id == next[j].id) {
        _shown[j] = next[j];
        continue;
      }
      final from = _shown.indexWhere((e) => e.id == next[j].id, j);
      if (from >= 0) {
        _shown.removeAt(from);
        list?.removeItem(
          from,
          (context, animation) => const SizedBox.shrink(),
          duration: Duration.zero,
        );
      }
      _shown.insert(j, next[j]);
      list?.insertItem(j, duration: widget.insertDuration);
    }
    setState(() {});
  }

  /// Grows and fades in. It clips only while it grows: a `SizeTransition`
  /// clips for good, which cut the shadow of card rows.
  Widget _enter(Widget child, Animation<double> animation) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
    return AnimatedBuilder(
      animation: curved,
      child: FadeTransition(opacity: curved, child: child),
      builder: (context, child) => ClipRect(
        clipBehavior: curved.value < 1 ? Clip.hardEdge : Clip.none,
        child: Align(
          alignment: Alignment.centerLeft,
          heightFactor: curved.value,
          child: child,
        ),
      ),
    );
  }

  Widget _exit(Widget child, Animation<double> animation) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeIn);
    return SizeTransition(
      sizeFactor: curved,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.25, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedList(
    key: _listKey,
    padding: widget.padding,
    initialItemCount: _shown.length,
    itemBuilder: (context, index, animation) {
      final entry = _shown[index];
      return _enter(
        KeyedSubtree(key: ValueKey(entry.id), child: entry.child),
        animation,
      );
    },
  );
}

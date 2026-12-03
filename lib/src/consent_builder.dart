import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';

import 'consents.dart';

/// One kind's filter in one chat, as [ConsentBuilder] gives it: [Consents.allows], [Consents.needsAsk] and
/// [Consents.allowedHere].
typedef ConsentState = ({bool allows, bool needsAsk, bool allowedHere});

/// Shows [kind]'s filter in [room]: opens the chat while on screen ([Consents.open], [Consents.close]) and rebuilds
/// only when its state changes.
class ConsentBuilder extends StatefulWidget {
  /// See each field.
  const ConsentBuilder({required this.room, required this.kind, required this.builder, super.key});

  /// The chat.
  final String room;

  /// The app's name for what is filtered.
  final String kind;

  /// Builds from the filter's state; choices go through [Consents.choose].
  final Widget Function(BuildContext context, ConsentState state) builder;

  @override
  State<ConsentBuilder> createState() => _ConsentBuilderState();
}

class _ConsentBuilderState extends State<ConsentBuilder> {
  late ConsentState _state;

  @override
  void initState() {
    super.initState();
    Consents.i.addListener(_changed);
    _open();
  }

  @override
  void didUpdateWidget(ConsentBuilder old) {
    super.didUpdateWidget(old);
    if (old.room != widget.room) {
      Consents.i.close(old.room);
      _open();
    } else if (old.kind != widget.kind) {
      _state = _read();
    }
  }

  void _open() {
    unawaited(Consents.i.open(widget.room));
    _state = _read();
  }

  ConsentState _read() => (
    allows: Consents.i.allows(widget.room, widget.kind),
    needsAsk: Consents.i.needsAsk(widget.room, widget.kind),
    allowedHere: Consents.i.allowedHere(widget.room, widget.kind),
  );

  void _changed() {
    final now = _read();
    if (now != _state) setState(() => _state = now);
  }

  @override
  void dispose() {
    Consents.i.removeListener(_changed);
    Consents.i.close(widget.room);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _state);
}

/// What a chat lets through, for any app and any backend: [Consents] (the global choice, then each chat's own),
/// [ConsentConfig], [ConsentChoice],
/// [ConsentBuilder] for the screen, and the backend behind [ConsentRemote]. The kinds are the app's own names. See README.md.
library;

export 'src/memory_consent_remote.dart';
export 'src/consents.dart';
export 'src/consent_builder.dart';
export 'src/consent_choice.dart';
export 'src/consent_config.dart';
export 'src/consent_remote.dart';

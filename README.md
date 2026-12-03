# consent_kit

What a chat lets through, for any app and any backend. No external package. The kinds are the app's own names
(photo, video, text, audio…): the package takes any.

- The user's global choice (their settings) comes first: when it lets a kind through, every chat does.
- While it filters, each chat has the user's own choice for that chat only, asked once (`needsAsk`), kept on the
  backend and written by the user alone. Turned off again from the chat (`choose(..., allowed: false)`).
- An open chat still unread is read again when the network comes back (`onlineChanges`); `onChoice` tells each choice.
- A sender's check reads the partner's choice (`partnerAllows`): the chat's own, else their shared global one.

- On screen, `ConsentBuilder` opens and closes the chat itself and rebuilds only when that kind's state changes:
  `ConsentBuilder(room: room, kind: 'photo', builder: (context, state) => ...)` (`allows`, `needsAsk`, `allowedHere`).

```dart
Consents.init(ConsentConfig(remote: myRemote, globalAllows: (kind) => settings.unfiltered(kind), globalChanges: settings));
Consents.i.start(uid);   // signed in
Consents.i.stop();       // logout

await Consents.i.open(room);                             // as the chat opens; Consents.i.close(room) as it goes
if (Consents.i.needsAsk(room, 'photo')) askPopup();      // the app's own popup, for its own kind
await Consents.i.choose(room, 'photo', allowed: true);   // false: refused, and undone
Consents.i.allows(room, 'photo');                        // show it unfiltered
Consents.i.allowedHere(room, 'photo');                   // allowed here only: offer to turn it off
await Consents.i.shareGlobal('photo', allowed: true);    // the setting changed: partners' phones learn it

// The sender's phone, before it sends: the partner's choice, theirs in the room or everywhere.
await Consents.partnerAllows(remote, room: room, partner: partner, kind: 'photo', byDefault: false);
```

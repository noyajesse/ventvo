## Unreleased — VentvoColors UI unification

### Changed
- Unified Spaces (`spaces_screen.dart`, `space_card.dart`, `space_moment_card.dart`) onto `VentvoColors` surfaces, borders, and text hierarchy.
- Unified Ventvo Voice welcome, discovery, resonance, mark, name, birth, created, and seed manifestation gallery screens onto `VentvoColors` with violet selection states.
- Unified `crash_out_no_encounter_screen.dart`, `crash_out_processing_screen.dart`, `experience_thread_screen.dart`, and `discussion_screen.dart` onto `VentvoColors`.
- Converted literal symbol/emoji glyphs in the updated screens to Dart Unicode escapes.

### Preserved
- No changes to navigation, routes, providers, Supabase backend wiring, or domain boundaries.
- Retained `crash_out_space_screen.dart` styling from `e5b3376` and existing white foregrounds on primary/buttonBlue controls.
## Unreleased — Crash Out Voice ownership boundaries

### Added
- Require an owner Voice ID when creating a new private Crash Out.
- Scope the Private Crash Outs screen to the active local Voice.
- Require matching owner IDs for Space-entry transitions, deletion and collection clearing.
- Exclude same-Voice Vents from Crash Out opposition candidates.
- Preserve legacy unowned local Crash Outs for the current single-Voice prototype and claim them when Space entry is successfully recorded.

### Fixed
- Prevent one Voice from updating or deleting another Voice's owned Crash Out.
- Prevent navigation into a Space when the lifecycle ownership check fails.
- Avoid deleting associated local thread data when Crash Out deletion is rejected.

### Boundaries
- These are local prototype ownership checks, not production authentication or authorization.
- No backend, database, API, authentication, server-side authorization, or realtime infrastructure was added.

## Unreleased — Crash Out Space and processing hardening

### Added
- Added recovery actions for failed Crash Out processing so the user can retry or return to Private.
- Added the wider Crash Out Space destination to the private lifecycle record, with an optional highlighted opposing experience ID.
- Added a return path from Private Crash Outs to the same wider Space, including compatibility for older local records.

### Improved
- Serialized local Crash Out, Space experience and reply mutations to avoid lost updates.
- Waited for initial local storage reads and avoided publishing state before successful persistence.
- Validated reply-to-reply targets against the same experience and preserved drafts when a save fails.
- Made experience signal matching respect nearby negation.

### Boundaries
- The original Crash Out remains private; it is never copied into the wider Space.
- Fictional preview content is disclosed as prototype-only, and replies written by the user remain local to the device.
- No backend, database, API, authentication, server-side authorization, or realtime infrastructure was added.

## Unreleased — Crash Out ownership and lifecycle foundation

### Added
- Added an owner Voice ID to newly created private Crash Outs.
- Added the `spaceEntered` lifecycle state to record entry into the wider tension Space.
- Kept the original Crash Out private after entering a Space; the lifecycle marker does not imply a public copy or a confirmed opposite match.
- Kept legacy local Crash Outs without an owner Voice ID readable.

### Improved
- Private Crash Out listing now includes both newly kept-private and Space-entered entries.
- Crash Out provider mutations wait for initial local storage loading before changing the collection.
- Let Go continues to delete the original Crash Out; no public experience is created from it.

### Boundaries
- Voice ownership is local prototype metadata, not authentication or server-side authorization.
- No backend, database, API, authentication, or realtime infrastructure was added.

## Unreleased - Crash Out Opposition Architecture

## Unreleased — Crash Out reply persistence

### Fixed
- Keep reply composer text when a reply is rejected or local saving fails.
- Clear the composer only after the local reply save is accepted.
- Cover rejected reply references and persistence across provider reloads.


### Product

- Reframed Crash Out from a collection of selectable outcomes into a private experience that may surface a meaningful opposing experience.
- Separated Crash Out from Find People Who Understand.
- Defined Crash Out as opposition on a shared human tension rather than similarity, topic difference, or literal antonyms.
- Defined Experience Representation around Situation, Human Tension, Position, Direction, Need/Desire, Emotional State, Context, and Intensity.
- Established that Human Tension + Position + Direction are the primary Crash Out signals.
- Established that Crash Out may contain multiple experience atoms.
- Established that Ventvo must not manufacture an opposite when no meaningful match exists.
- Defined the encounter as the relationship between experiences rather than an algorithmic match result.
- Established that people are not described as “opposites”; experiences are.

### Privacy

- Private Crash Out content must not be published or indexed merely to enable opposition discovery.
- Delayed encounters require an explicit privacy-safe retention design.
- Deleting a Crash Out must remove any matching representation created for delayed discovery.

### Architecture

- Established a dedicated Crash Out opposition domain separate from Resonance similarity discovery.
- Kept the existing CrashOutOppositeExperienceService as deterministic prototype scaffolding.
- Defined the target architecture: CrashOutExperienceInterpreter → ExperienceRepresentation → CrashOutOppositionEngine → Candidate Eligibility → CrashOutEncounter.
- Find People Who Understand remains the similarity/understanding pathway.
- Shared safety, privacy, moderation, and repository infrastructure may be reused without making Crash Out a Resonance similarity flow.

### UX

- Crash Out encounter language should describe the human relationship between the two experiences.
- The encounter should not expose scores or call another person “your opposite”.
- No automatic social-media actions are part of the core encounter.

---

# Changelog

All notable changes to Ventvo will be documented here.

---

## Unreleased - Resonance Connection Lifecycle

### Added

- Added the `ResonanceConnectionLifecycle` finite-state policy.
- Added controlled Resonance connection states: `suggested`, `accepted`, `active`, `closed`, and `blocked`.
- Added `updateConnection()` to the Resonance repository and engine contracts.
- Added local persistence/update behavior for Resonance connections.
- Added lifecycle orchestration through `ResonanceConnectionService`.
- Added automated coverage for valid and invalid lifecycle transitions.

### Architecture

```text
UI
 ↓
Riverpod
 ↓
ResonanceConnectionService
 ↓
ResonanceEngine
 ↓
ResonanceRepository
 ↓
Local / Backend implementation
```

Connection state is now controlled by the Resonance domain rather than directly by UI code.

### Current Connection Lifecycle

```text
SUGGESTED
   ├── ACCEPTED
   ├── CLOSED
   └── BLOCKED

ACCEPTED
   ├── ACTIVE
   ├── CLOSED
   └── BLOCKED

ACTIVE
   ├── CLOSED
   └── BLOCKED

CLOSED  → terminal
BLOCKED → terminal
```

### Validation

- `flutter analyze` passes with no issues.
- `flutter test` passes all tests.

---

## Version 0.1.1 - Ventvo Voice Experience

### Added

- New Ventvo Voice onboarding experience.
- Voice Welcome screen.
- Voice Discovery flow.
- Voice Mark selection system.
- Voice Created confirmation screen.
- Authentication connection to Ventvo Voice creation.

### Improved

- Reorganized Flutter feature structure.
- Updated project documentation.
- Improved anonymous identity flow.
---

## Version 0.1.2 - Vent Foundation

### Added

- Added the initial Vent system.
- Added `Vent` model and state management.
- Connected Vent creation to the user's Ventvo Voice.
- Added the initial Feed foundation.
- Added reusable Vent card structure.
- Connected Voice Space with created Vents and Feed.

### Product Decisions

- A Vent represents an intentional expression brought into Ventvo.
- A Vent creates a Space for people to experience that expression.
- Ventvo does not use traditional likes as the primary measure of connection.
- Resonance is the foundation for meaningful connection between Voices.
- Just Listen and Open Discussion are distinct Spaces with different interaction rules.

### Just Listen

- Added the initial Just Listen prototype.
- Just Listen allows a person to express something without asking others to fix it.
- The current prototype uses a `Heard` interaction.
- Persistent interaction state will be implemented with the backend.

### Open Discussion

- Added the initial Open Discussion prototype.
- Added navigation into a dedicated discussion experience.
- Open Discussion is intended for deeper conversation and different perspectives.
- Persistent discussion and participant data remain future work.

---

## Version 0.1.3 - Crash Out Foundation

### Added

- Added dedicated Crash Out model.
- Added `CrashOutNotifier` and `crashOutProvider`.
- Added Crash Out entry experience.
- Added text-based Crash Out release.
- Added Crash Out fate screen.
- Added private Crash Out storage.
- Added Private Crash Outs screen.
- Connected Crash Out entry to Voice Space.

### Crash Out Flow

```text
Voice Space
↓
Crash Out
↓
Release
↓
Fate
├── Let Go
└── Keep Private
```

### Product Decisions

Crash Out is separate from the Vent system.
A Crash Out is a private release, not a Vent type.
A Crash Out does not appear in the normal Feed unless explicitly converted into a Vent.
Private Crash Outs remain visible only to their owner.

### Current Crash Out Outcomes

Implemented:

- Let Go
- Keep Private

Future:

- Turn into a Vent
- Find People Who Understand
- Voice Crash Out

### Backend Direction

Supabase has been selected as the planned backend platform.
PostgreSQL will serve as the primary database.
Supabase Auth will handle authentication.
Supabase Storage will handle user-generated media.
Supabase Realtime will support future real-time interactions.

---

## Version 0.1.4 - Space Foundation

### Added

- Added a dedicated `Space` domain model.
- Added `SpaceMode` with only `Just Listen` and `Open Discussion`.
- Added local Space persistence.
- Added initial Space and Spaces screens.
- Added Space card and Space Moment card foundations.

### Changed

- Vent now stores `spaceId` rather than duplicating the Space interaction mode.
- Vent creation now creates a Space alongside the Vent.
- Feed expressions now enter their owning Space.
- Just Listen and Open Discussion behavior is resolved from the Space model.

### Product Boundary

This is the first Space domain foundation, not the final Space experience.

Moments, Resonance, Echo Notes, persistent discussions, Supabase persistence, and connection systems remain future work.

No additional Space modes were introduced.

---

## Unreleased - Ventvo Voice Foundation

### Added

- Ventvo visual theme foundation
- Centralized Ventvo colors
- Ventvo typography system
- Ventvo spacing system
- Ventvo motion system
- Ventvo Mark component
- Email authentication screen foundation
- Finding Your Voice onboarding experience
- Voice Reveal experience
- `VentvoVoice` model
- `VentvoVoiceProfile`
- `VentvoVoiceSeed`
- Initial Voice foundations:
  - VAELOR
  - NYVEN
  - AUREN
- Voice Marks associated with each foundation
- Initial Voice growth state

### Changed

- Updated authentication choice experience
- Updated Welcome experience
- Refined onboarding visual direction
- Established Voice as an evolving identity rather than a fixed personality category

### Validation

- `flutter analyze` passes with no issues.

## Unreleased — Crash Out Experience Threads

### Product direction
- Extended Crash Out from a one-shot opposite encounter toward an Experience Thread model.
- Defined Experience Threads as collections of related/opposing experiences rather than rooms, groups, comments, or conventional chats.
- Established the principle that experiences are the conversation object.
- Preserved the separation between Crash Out opposition, Find People Who Understand similarity, and Resonance connection.
- Defined conversational responses as experience-grounded contributions rather than generic messages.
- Preserved privacy, anonymity, consent, and no-popularity boundaries.

## Unreleased — Crash Out Space domain separation

- Added a dedicated `CrashOutSpaceExperience` model separate from public Vents.
- Added local SharedPreferences persistence and Space-scoped retrieval for Crash Out Space experiences.
- Changed the discovered opposite to become the initial doorway stored in the local Space collection.
- Changed the Space UI to render the dedicated model rather than a filtered list of public Vents.
- Added regression tests for Space scoping, duplicate doorway prevention, and invalid experience content.
- Confirmed scope remains frontend-only; no backend, auth, database, API, or realtime changes are included.
- Local Flutter validation is required after pulling these commits.


## Unreleased — Crash Out Space populated frontend preview

- Reworked the destination around a broader Space of experiences instead of a single matching result.
- Allowed a recognized human tension to open its Space even when no eligible opposing public Vent is found; the UI does not claim an unverified match.
- Added three explicitly fictional local preview experiences and two sample replies for each supported human tension.
- Redesigned the Space layout and added a clear disclosure that sample experiences are not real user posts and replies are local-only.
- Added tests for idempotent preview seeding and recognition of “I hate people” as a connection-withdrawal signal.
- Kept all changes frontend-only; no backend, auth, database, API, server, or realtime work was introduced.
- Local Flutter validation is required after pulling the latest changes.


## Unreleased — Crash Out lifecycle integrity

### Fixed
- Persist private Crash Out changes before publishing updated Riverpod state.
- Serialize add, Space-entry, delete, and clear mutations so overlapping actions cannot overwrite one another.
- Treat unsuccessful SharedPreferences writes and clears as failures rather than reporting unsaved state as successful.

### Tested
- Added coverage for concurrent Crash Out additions.
- Added regression coverage ensuring failed local writes do not publish an unsaved Crash Out.
- Strengthened the privacy lifecycle test to verify that Keep Private does not erase the Space-entered marker.

## Unreleased — Crash Out Space persistence integrity

### Fixed
- Serialize local experience and reply mutations to prevent concurrent writes from losing data.
- Wait for initial local storage reads before mutating Crash Out Space collections.
- Do not publish unsaved experiences or replies after failed local writes.
- Treat unsuccessful local clears as failures.

### Tested
- Added regression coverage for concurrent experience/reply additions and failed local writes.
- Updated README and architecture documentation to reflect the approved wider Crash Out Space lifecycle.

## Unreleased — Crash Out processing recovery

### Fixed
- Replace the indefinite processing state with a clear recovery screen when experience loading or local Space persistence fails.
- Allow retrying the idempotent processing steps or returning to the Private Crash Outs list.
- Reassure the user that the original Crash Out remains private when processing cannot complete.

### Tested
- Added a widget regression test that simulates a local persistence failure and verifies retry can complete the Space entry.

## Unreleased — Crash Out Space return path

### Fixed
- Persist the wider Space destination and any highlighted opposing experience on the private Crash Out lifecycle record.
- Allow people to reopen the same wider Space from their Private Crash Outs list.
- Avoid showing the no-opposite message for Crash Outs that have already entered a wider Space.

### Tested
- Verify a Crash Out can reopen its Space when no individual opposite was found, without implying that a match exists.


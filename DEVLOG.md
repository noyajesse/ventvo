## 2026-12-19 — Unify remaining screens onto VentvoColors

Branch: style/ventvo-colors-unification

- Unified 15 remaining screens and widgets across Spaces (3), Ventvo Voice discovery/creation/gallery (8), Crash Out (3), and Open Discussion (1) onto `VentvoColors` tokens (`15 files changed, 267 insertions(+), 174 deletions(-)`).
- Used Dart Unicode escapes for symbol and emoji glyphs in the updated screens to avoid source-encoding drift.
- Kept `crash_out_space_screen.dart` as styled in `e5b3376` and left existing white button foregrounds/spinners on `VentvoColors.buttonBlue` and `VentvoColors.primary` surfaces untouched.
- Preserved all navigation flows, routes, providers, and domain boundaries (Just Listen, Open Discussion, and private Crash Out separation).

Verification:
- `flutter analyze` — `No issues found! (ran in 4.9s)`
- `flutter test` — `00:36 +304: All tests passed!`
## 2026-11-18 — Moment-centered Space & Resonance Hub completion

Branch: feat/moment-centered-space-resonance

- Aligned Resonance Hub, Threads, Hybrid Maps, and experience-first Discovery with the Product Experience Audit (Phases 2–6).
- Integrated Gatherings into VoiceResonanceHubScreen with live candidate discovery counts while preserving opt-in, ephemeral boundaries.
- Sanitized UTF-8 glyphs across Resonance screens and verified full-repository lutter analyze and lutter test suites pass with zero issues.

## 2026-11-13 — Crash Out local Voice ownership boundaries

Branch: feat/crash-out-domain-lifecycle  
Pull request: #3 (draft; targets development)

Implementation added; fresh local verification is pending.

- Require a non-empty owner Voice ID when adding a new Crash Out.
- Scope the Private screen to the active local Voice while preserving visibility of unassigned legacy records in the current single-Voice prototype.
- Require owner IDs for lifecycle transitions, deletion and collection clearing; reject operations when the supplied owner does not match the stored owner.
- Claim an unassigned legacy record for the active Voice when a successful Space-entry transition is persisted.
- Return explicit success/failure from Space entry and deletion so the UI does not navigate or delete associated local thread data after an ownership rejection.
- Exclude discoverable Vents owned by the same Voice as the originating Crash Out from opposition matching.
- Keep the original Crash Out private and preserve the frontend/local-only security boundary.

Verification still required locally:
- `flutter analyze`
- `flutter test test/features/crash_out/crash_out_lifecycle_test.dart test/features/crash_out/crash_out_private_screen_test.dart test/features/crash_out/crash_out_opposite_experience_service_test.dart test/features/crash_out/crash_out_processing_screen_test.dart`
- `flutter test`

No backend, database, API, authentication, server-side authorization, or realtime infrastructure was introduced.

---

## 2026-11-12 — Crash Out lifecycle, Space persistence and interpreter hardening

Branch: feat/crash-out-domain-lifecycle  
Pull request: #3 (draft; targets development)

Completed and locally verified:

- Added owner Voice metadata to newly created private Crash Outs while retaining compatibility with older local records that have no owner ID.
- Recorded the wider HumanTension Space entered by a private Crash Out and the optional ID of an eligible opposing experience highlighted as its doorway.
- Kept the original Crash Out private after Space entry; the Space receives a separate public experience record, never the private source text.
- Added recovery controls for local processing/read/write failures so the user can retry or return to Private without being left on an endless processing screen.
- Allowed Private Crash Outs to reopen their recorded wider Space, including a deterministic fallback for older local entries without a stored destination.
- Serialized private Crash Out, Space experience and reply mutations; waited for initial local storage reads; and treated unsuccessful writes/clears as failures rather than publishing unsaved state.
- Kept replies attached to the experience they address and validated reply-to-reply references against that same experience.
- Preserved reply drafts and reply targets when local saving fails; disabled the composer while a save is in progress.
- Made the deterministic experience interpreter respect nearby negation and added regression coverage.
- Kept fictional preview experiences/replies visibly identified as prototype content and disclosed that user-written replies remain on the current device.

Verification: the user ran the focused Crash Out tests, the full `flutter test` suite, and `flutter analyze`; all tests passed and analysis was clean.

Boundaries: frontend/local prototype only. No backend, database, API, authentication, server-side authorization, or realtime infrastructure was introduced. Owner Voice IDs remain local metadata, not production authorization.

---

## 2026-10-27 — Crash Out reply persistence acceptance

- Changed `CrashOutSpaceNotifier.addReply()` to report whether a reply was accepted and persisted locally.
- The composer now clears only after a successful save; rejected replies and save failures leave the draft text and reply target intact.
- Added regression coverage for rejected reply-to-reply references and local persistence across provider reloads.
- Scope remains frontend/local-only. No backend, authentication, database, API, or realtime changes.

# Ventvo Development Log

## 2026-09-27 — Crash Out Product Architecture Reframed

Branch: development

Crash Out has been formally reframed as a **private experience that may surface a meaningful opposing experience**.

### Core model

Private Crash Out
→ Experience Understanding
→ Human Tension
→ Position + Direction
→ Opposition Evaluation
→ Another Side of the Experience

### Product distinction

- Find People Who Understand → similarity.
- Resonance → meaningful connection.
- Crash Out → meaningful opposition.
- Echo → expression caused by another experience.

### Experience representation

- Situation
- Human Tension
- Position
- Direction
- Need / Desire
- Emotional State
- Context
- Intensity

The primary Crash Out signals are Human Tension + Position + Direction.

A single Crash Out may contain multiple experience atoms. The system should identify the strongest opposition-worthy atom rather than force an entire text into one category.

### Opposition rules

A valid Crash Out encounter requires:

1. Shared human tension.
2. Opposing position/direction.
3. Semantic evidence that the relationship is meaningful.
4. Useful contextual support where appropriate.
5. Candidate safety/privacy eligibility.
6. Sufficient confidence.

Similarity, topic overlap, different emotions, literal antonyms, or random disagreement are not enough.

No meaningful opposite means no encounter.

### Privacy boundary

Crash Out text remains private.

It must never be published merely to find an opposite experience.

If delayed encounters are introduced later, the retained representation must be privacy-safe and deleting the Crash Out must remove its matching representation.

### Engineering direction

The current deterministic CrashOutOppositeExperienceService remains useful as prototype scaffolding.

Target architecture:

CrashOutExperienceInterpreter
→ ExperienceRepresentation
→ CrashOutOppositionEngine
→ Candidate Eligibility
→ CrashOutEncounter

The current phrase-based tension rules should be used for tests and validation rather than expanded indefinitely.

### UX direction

The encounter should describe the relationship between the experiences.

> **You wanted someone to notice.**
>
> Someone else wanted to be left alone.
>
> *Two sides of needing people.*

The other person is never described as “your opposite”.

No automatic follow, message, comment, or connection is required.

### Implementation order

1. Stabilize the Experience Representation domain model.
2. Build a deterministic prototype interpreter.
3. Build the opposition engine.
4. Add candidate eligibility and safety/privacy checks.
5. Introduce a Crash Out Encounter domain model.
6. Redesign the Crash Out encounter UI.
7. Move Find People Who Understand out of the Crash Out core flow.
8. Test positive, negative, and ambiguous examples.
9. Consider semantic/AI assistance only after deterministic semantics are proven.
10. Consider delayed encounters only after the privacy retention model is explicitly designed.

---

### Echo Voice Ownership and Lifecycle Fix

Date: 2026-09-19  
Branch: development

- Echo and SpaceResponse now retain the optional Voice ID of the Voice that created the response.
- Echo creation passes the local Voice ID into the response flow instead of relying on the public Voice mark.
- Response Resonance carries the responder Voice as the target participant and only accepts/activates when that Voice is the actor.
- The originating Vent owner can be carried as the source participant when available.
- Space Resonance now creates a suggested connection without pretending the other Voice has already accepted it.
- Local Resonance demo connections now use stable demo Voice IDs and target-side acceptance.
- Resonance test doubles were updated for the explicit source/target Voice ID parameters.

Verification:
- GitHub-side code inspection completed.
- Flutter analyzer/tests have not been run from this environment; run `flutter analyze` and `flutter test` locally.

### Honest Local Resonance State

Date: 2026-09-19  
Branch: development

- Suggested Resonances now distinguish the local target Voice from the local source Voice.
- A source Voice sees “Waiting for their response”; only the target Voice sees the acceptance action.
- Accepted/active connections can only be opened from the Your Resonances surface when the local Voice is an explicit participant.
- The relationship screen only exposes activation when the local Voice participates in the connection.
- This avoids implying that a local prototype has simulated a second person's acceptance or participation.
- Missing participant Voice identity prevents acceptance at the service boundary.
- The prototype still uses local/in-memory state; real recipient delivery and acceptance remain backend responsibilities.

### Resonance Participant Authorization Boundary

Date: 2026-09-19  
Branch: development

- Lifecycle actions now require an actor Voice ID.
- Only the target Voice can accept a suggested Resonance.
- Either participating Voice can activate, close, or block a connection.
- Active conversations now verify that the opening Voice is a participant.
- Direct messages now verify that the sender Voice belongs to the conversation participants.
- Connection and conversation participant IDs are derived from the existing Resonance relationship rather than allowing the UI to invent participant identity.
- The UI now orients an existing connection around the local Voice and its counterpart before opening the relationship or conversation.
- These checks are prototype-side domain guards; production must enforce the same boundary server-side through authenticated account authorization and RLS.
- No private conversation content is converted into public discovery or Thread material by this change.

### Explicit Voice Identity for Resonance Connections

Date: 2026-09-19  
Branch: development

- Added optional explicit Voice ownership to Vent records through `ownerVoiceId`.
- Vent persistence now retains the owning Voice ID, while older stored Vents remain compatible when the field is absent.
- Resonance discovery candidates now carry the Voice ID associated with their originating Vent.
- Resonance connections now preserve both originating experience IDs and the Voice IDs of the participants.
- Active Resonance conversations now carry the source and target Voice IDs alongside their originating experience IDs.
- Message-level `senderVoiceId` remains the identity used for local message ownership/alignment.
- Experience identity and Voice identity remain separate: experiences explain why a Resonance exists; Voice IDs identify the participants in the resulting relationship.
- Thread formation remains experience/connection based and is not rewritten around Voice IDs.
- The prototype remains local/in-memory for Resonance and conversation storage; production persistence will enforce participant authorization using these explicit Voice identities.

### Active Connection: Direct Conversation Foundation

Date: 2026-09-19  
Branch: development

- Added a dedicated Resonance conversation domain boundary with Conversation and Message models.
- Added a repository/service/provider layer for local in-memory direct conversations.
- A conversation can only open for an ACTIVE Resonance; accepted connections still pass through activation first.
- The conversation screen preserves the originating Resonance context and supports ordinary one-to-one text messaging.
- Active Resonances now open the direct conversation from Your Resonances.
- Activating an accepted Resonance now continues directly into the conversation.
- Closing and blocking remain Resonance lifecycle operations; the conversation returns to its parent screen when that relationship is closed or blocked.
- Private conversation content is not indexed into public discovery or silently exposed as Resonance discovery material.
- Threads remain automatic and are not manually created from messages.
- The local prototype still uses in-memory conversation storage and does not yet represent a real remote second Voice receiving messages.
- Before production persistence, conversation participants need to be backed by explicit Voice identities rather than only experience endpoints.

## Active Connection: Direct Conversation + Automatic Threads

Date: 2026-09-19
Branch: development

Product decision:

After a Voice accepts a Resonance, the resulting Active Connection may use normal direct messaging. We are not trying to redesign basic human conversation into a special messaging mechanic.

The distinction is how the conversation is reached:

```text
Moment
   ↓
Resonance
   ↓
Suggested connection
   ↓
Recipient accepts
   ↓
Active Connection
   ↓
Direct conversation
```

The user can therefore talk naturally with the other Voice.

The originating Moments/experience remain visible as context so the connection retains the reason the two Voices resonated.

### Thread behavior

Threads remain an automatic Resonance-domain system.

Users do not manually create Threads during conversation.

Instead:

```text
Active Connection
      ↓
Relationship / experience evidence
      ↓
Existing Thread Formation / Evolution Policy
      ↓
Enough meaningful evidence?
   ├── NO → conversation remains a conversation
   └── YES → form or extend Thread
```

A conversation does not automatically turn every message into a Thread participant. Thread formation/evolution continues to require meaningful evidence, accepted or active relationships, existing privacy/safety rules, and the established Resonance policies.

This preserves the original Ventvo idea:

- Direct conversation is for the people.
- Resonance explains why the connection exists.
- Threads emerge behind the scenes from meaningful relationship evidence.
- Maps can later represent broader landscapes of related Threads.
- Gatherings remain an optional group experience that can emerge from genuine relationships.

Important boundary:

- Ventvo is not adding a follower/friend system.
- Resonance is not being replaced by DMs.
- DMs are not the discovery mechanism.
- Users are not required to manually create Threads.
- Private conversation must not silently become public discovery material.
- No arbitrary group chat or fixed three-person requirement is introduced.

Engineering direction:

The next implementation should inspect the existing active connection, connection model/service, local repository, and Thread formation/reconciliation paths before adding any new code. The goal is to connect a natural conversation layer to the existing Resonance domain rather than building a second messaging or Thread system.

Verification:

- Product decision documented in RESONANCE_SPEC.md.
- No Flutter verification claimed from GitHub tooling.

---

## Active Resonance Entry Point

Date: 2026-09-19
Branch: development

Completed:
- Connected accepted and active Resonances in Your Resonances to the existing ResonanceRelationshipScreen.
- Changed Enter Connection so it opens the relationship experience instead of activating the connection immediately.
- Added an Open Connection action for active Resonances.
- Kept activation behind the ResonanceConnectionService lifecycle transition.
- Reused the existing relationship screen's controls for continuing, closing, blocking, and exploring related Threads.

Product flow:

```
Find People Who Understand
        ↓
Discover related experience
        ↓
This resonates with me
        ↓
Resonance suggested
        ↓
Your Resonances
        ↓
Accepted
        ↓
Enter Connection
        ↓
Resonance relationship
        ↓
Continue with this Resonance
        ↓
Active connection
        ↓
Explore related Threads
```

Boundary:
- The active experience remains grounded in the shared experiences that created the Resonance.
- No generic DM system was introduced.
- Connection activation remains controlled by ResonanceConnectionService and ResonanceConnectionLifecycle.
- The current local prototype still cannot represent a real second Voice receiving and accepting a connection.

Verification:
- Source changes were reviewed through the GitHub repository on the development branch.
- Flutter analyze/test commands have not been claimed as executed through GitHub tooling.

Next engineering focus:
- Define the deeper shared-experience interaction for an active connection before extending into new Gathering behavior.

---

## Resonance Connection Continuation

Date: 2026-09-19
Branch: development

Completed:
- Added a dedicated Your Resonances screen so a suggested connection no longer ends at the confirmation message.
- The sender can now see a Resonance connection in the local prototype state while waiting for the other Voice.
- Added recipient-side acceptance and activation controls to the shared connection-state presentation so the existing suggested → accepted → active lifecycle has a UI boundary ready for multi-Voice persistence.
- Added Your Resonances to the Resonance hub.
- After leaving a Resonance, the user can continue directly to Your Resonances instead of being returned only to Find People.

Product flow:

```
Find People Who Understand
        ↓
Discover related experience
        ↓
This resonates with me
        ↓
Resonance suggested
        ↓
Your Resonances
        ↓
Waiting for their response
        ↓
Accepted
        ↓
Active connection
        ↓
Future shared connection experience
```

Important boundary:
- The current prototype is still local/in-memory and has one local Voice, so it cannot demonstrate a real second user's acceptance yet.
- No fake recipient or automatic acceptance was introduced.
- Backend persistence/authentication must later identify the target Voice and deliver the pending Resonance to that Voice.
- The active connection experience is intentionally not being replaced with a generic DM system; the next product step should be a shared-experience interaction that can feed Threads and later Gatherings.

Next engineering focus:
- Define the real active-connection experience.
- Then connect accepted/active relationships to Thread formation without bypassing Resonance rules.

---

## Resonance Connection Lifecycle

Date: 2026-09-13
Branch: development

Completed:
- Added a reusable `ResonanceConnectionLifecycle` finite-state policy.
- Defined controlled connection states: `suggested`, `accepted`, `active`, `closed`, and `blocked`.
- Defined valid transitions and rejected arbitrary state changes.
- Added `updateConnection()` to the Resonance repository and engine contracts.
- Implemented local connection updates through `LocalResonanceRepository`.
- Added lifecycle orchestration to `ResonanceConnectionService`.
- Added connection lifecycle tests covering valid and invalid transitions.
- Updated test fakes to satisfy the expanded repository and engine contracts.

Current lifecycle:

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

Architecture:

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

Engineering principle:
- Connection state is a domain concern, not a UI concern.
- The lifecycle behaves as a finite state machine so future Threads, Maps, safety controls, and backend persistence can reuse the same rules.
- Feed, Space, and Crash Out do not receive their own connection/matching logic. They consume the shared Resonance system.

Product boundary:
- `Just Listen` and `Open Discussion` remain the only current Vent interaction modes.
- Resonance is the central connection system; the small-group/three-person experience remains only one possible product presentation powered by Resonance.
- Crash Out matching remains outside Crash Out itself and will use the shared Resonance system when that pathway is implemented.

Verification:
- `flutter analyze` passed with no issues.
- `flutter test` passed all tests.

Next engineering focus:
- Continue building the Resonance connection foundation without prematurely introducing backend or AI matching.
- Next work should build on the lifecycle rather than creating parallel connection state or matching systems.

---

## Resonance-Powered Feed Foundation

Date: 2026-09-10
Branch: development

Completed:
- Replaced the Feed's previous hard-coded discovery selection with a Feed-specific application service that consumes the shared Resonance discovery boundary.
- Added candidate indexing through the `ResonanceRepository` contract.
- Feed now prepares discoverable Vent experiences as Resonance candidates and asks Resonance to rank candidates instead of implementing matching inside Feed.
- Added temporary local discovery fixtures solely to exercise the real Resonance path before backend discovery exists.
- Kept private and unsafe Vents outside discovery through the shared Resonance repository boundary.
- Added unit coverage for Feed Resonance orchestration and privacy filtering.

Architecture:

```text
Feed Provider
    ↓
FeedResonanceService
    ↓
VentResonanceDiscoveryService
    ↓
Resonance Engine
    ↓
Resonance Repository
```

The temporary fixtures are development scaffolding, not the final content source. They can be removed when backend discovery provides real candidate Vents.

Important product boundary:
- Feed does not own matching logic.
- Resonance remains the central human-connection system.
- No likes, popularity ranking, streaks, or engagement scoring were introduced.
- The current Vent interaction model remains exactly `Just Listen` and `Open Discussion`.

Verification:
- Source and test files were inspected on the `development` branch.
- Flutter commands have not been claimed as executed through GitHub tooling.

## Resonance Provider/Application Boundary

Date: 2026-09-10
Branch: development

Completed:
- Added the shared `resonanceRepositoryProvider`.
- Added the shared `resonanceEngineProvider`.
- Added the application-facing `ventResonanceDiscoveryServiceProvider`.
- Kept product features dependent on interfaces/application services rather than constructing Resonance infrastructure directly.
- Added provider wiring tests.

Architecture boundary:

```text
UI / Feature
    ↓
Application Provider
    ↓
VentResonanceDiscoveryService
    ↓
ResonanceEngine
    ↓
ResonanceRepository
    ↓
Local / Backend implementation
```

The current providers use the local deterministic implementation. Riverpod allows the repository to be overridden later when backend persistence is introduced without forcing Feed, Space, or Crash Out to change their application-facing dependency.

Verification:
- Provider and test files were inspected on the `development` branch.
- Local Flutter execution is reserved for the Resonance milestone test pass.

Next engineering focus:
- Integrate Resonance discovery into Feed first, while keeping the existing Feed presentation simple.
- Then reuse the same application boundary in Space.

---

## Resonance Discovery Bridge

Date: 2026-09-10
Branch: development

Completed:
- Added `LocalResonanceRepository` behind the existing `ResonanceRepository` contract.
- Added candidate upsert/removal and connection persistence for the local prototype.
- Added a discovery boundary that excludes candidates carrying privacy or safety signals.
- Added `VentResonanceDiscoveryService` to convert a discoverable Vent plus its Space into a `ResonanceQuery`.
- Kept matching inside the shared Resonance system rather than inside Feed, Space, or Crash Out.
- Added unit coverage for repository filtering/persistence and the Vent-to-Resonance discovery bridge.

Architecture boundary:
- Vent signal generation interprets the experience.
- The discovery service builds the Resonance query.
- The Resonance Engine ranks candidates.
- The repository controls which candidates are available to discovery.
- Private or unsafe content is blocked before it can become a discovery result.
- This remains a local deterministic foundation; backend persistence and semantic/AI matching are deferred.

Verification:
- Source and test files were inspected on the `development` branch.
- Local Flutter execution is still reserved for the upcoming milestone test pass.

Next engineering focus:
- Build the first Resonance provider/application boundary so product features can consume Resonance without constructing engines or repositories directly.
- Then integrate Resonance discovery into Feed and Space.

---

## Resonance Signal Generation Foundation

Date: 2026-09-10
Branch: development

Completed:
- Added `VentResonanceSignalGenerator` under the shared Resonance system.
- Converts a Vent plus its owning Space into deterministic, explainable Resonance signals.
- Added experiential signals such as starting over, loneliness, burnout, overthinking, uncertainty, loss, pressure, rejection, and change.
- Added semantic/context signals for common experience domains and Crash Out-originated Vents.
- Added the current Space interaction mode as an intent signal: `Just Listen` or `Open Discussion`.
- Added privacy and safety signals without mutating the underlying Vent.
- Added unit coverage for experiential/semantic extraction, interaction mode, Crash Out context, and privacy/safety metadata.

Architecture boundary:
- Signal generation lives in Resonance, not Feed, Space, Discussion, or Crash Out.
- The first implementation is deterministic and rule-based; AI/embeddings remain deferred until the core model is proven.
- This generator is designed to be reused by Feed, Space, and Crash Out through the shared Resonance system.

Verification:
- Source and test files were inspected on the `development` branch after creation.
- GitHub tooling does not execute local Flutter commands, so tests are added but are not claimed as locally executed.

Next engineering focus:
- Connect generated Vent signals to the existing Resonance repository/engine boundary.
- Then begin Resonance-powered discovery for Feed and Space.

---

## Current Vent Interaction Model — Correction

Date: 2026-09-10
Branch: development

Important product/architecture correction:
- The current Vent model has exactly two interaction modes: `Just Listen` and `Open Discussion`.
- These modes are owned by `Space`, because Space defines the interaction context and rules.
- `Vent` does not store a second interaction-mode field.
- The previous `VentInteractionMode` wording in this historical section is obsolete implementation documentation and must not be treated as the current model.
- Legacy five-option concepts such as Advice, Similar Experiences, Encouragement, and Celebrating are not part of the current product model.

Current flow:

```text
Vent creation
↓
Choose Space mode
↓
Space owns interaction context
↓
Vent is created inside that Space
↓
Vent → Resonance signal generation
```

Resonance remains the central human-connection system. Matching/discovery logic does not belong inside individual features.

---

## Space Foundation Implementation

Date: 2026-08-25
Branch: development

Completed:
- Added a dedicated `Space` domain model.
- Limited Space modes to `Just Listen` and `Open Discussion`.
- Changed `Vent` to reference a `spaceId` instead of storing the interaction mode itself.
- Added local Space persistence alongside existing Vent persistence.
- Updated Vent creation so a Space is created with the Vent.
- Added the initial Space screen and Spaces screen.
- Added Space and Space Moment presentation widgets.
- Updated Feed expressions to enter their owning Space instead of routing directly to a generic discussion screen.
- Kept Just Listen and Open Discussion behavior distinct inside the Space experience.

Product boundary:
- This establishes the first real Space domain foundation.
- It does not claim that the final visual Space experience is complete.
- Moments, Resonance, Echo Notes, persistent discussions, backend persistence, and connection systems remain future work.
- No additional Space modes were introduced.

Development principle:
- Space owns the interaction mode so Vent and Space do not maintain duplicate sources of truth.

---

## Voice Space Hierarchy Refinement

Date: 2026-08-23

Completed:
- Refined Voice Space into a clearer hierarchy around the user's Voice identity.
- Grouped the experience into Your space, Your Vents, Private, and Express sections.
- Kept Create a Vent, Crash Out, Explore Feed, and Private Crash Outs as existing flows.
- Kept the current in-memory prototype architecture unchanged.

Product boundary:
- This is a presentation and information-hierarchy refinement, not a new social system.
- Resonance, Echo Notes, matching, persistence, and backend infrastructure remain outside this change.
- Existing Just Listen and Open Discussion Space semantics remain unchanged.

Development principle:
- Improve clarity of the existing Core Expression Foundation before introducing new systems.

---

## Product Direction Review - Ventvo Principles

Date: 2026-08-02

Completed:
- Reviewed Ventvo's core purpose and direction.
- Defined Ventvo as a connection system built around human moments, not a traditional social media platform.
- Created VENTVO_PRINCIPLES.md as the product decision filter for future features.

Key decisions:
- Voice remains the foundation instead of traditional profiles.
- Vents represent moments, not normal social posts.
- Connection is measured through Resonance instead of likes or popularity.
- Just Listen and Open Discussion now have different interaction rules.
- Just Listen allows Resonance but does not allow Echo Notes or Discussion.
- Open Discussion allows Resonance, Echo Notes, Discussion, and optional Crash Out.
- Echo Notes are reflections, not comments.
- Crash Out remains a temporary shared emotional space.

Development principle:
- Build only what supports Ventvo's core philosophy and avoid premature complexity.

---

# Ventvo Development Milestone — Crash Out to Vent

Date: 2026-08-22
Branch: development

## Completed

Implemented and verified the **Turn into a Vent** path for Crash Out.

### User Flow

```text
Crash Out
↓
Release
↓
Fate
↓
Turn into a Vent
↓
Edit Vent
↓
Choose Space
↓
Release as Vent
↓
Voice Space
```

### Behavior

- Crash Out content is carried into the Vent composer.
- The user can edit the content before publishing it as a Vent.
- The user must choose a Vent space before releasing.
- The new Vent is created through the existing `ventProvider`.
- The originating Crash Out is marked `convertedToVent`.
- The converted Crash Out does not remain an ordinary private Crash Out.
- The user returns to Voice Space after successful conversion.

## Architecture Decision

Crash Out remains a separate model and lifecycle from Vent.

Conversion is an explicit user decision rather than an automatic transformation.

## Documentation Note

The existing `DEVLOG.md` on `development` contains historical entries plus an older malformed/truncated documentation section. This update preserves the historical record while adding a correction at the top for the current Space-owned interaction model.

## Next Step

Continue with Resonance integration by connecting generated Vent signals to the existing repository/engine boundary. Do not add unrelated features or prematurely implement AI systems.


## Find People Who Understand

Date: 2026-09-19
Branch: development

Completed:
- Added an independent Find People Who Understand entry in Voice Space.
- The discovery flow starts from one of the user's own discoverable Vents.
- Matching is delegated to the shared VentResonanceDiscoveryService and deterministic Resonance engine.
- All of the user's own Vents are excluded from the candidate set.
- Results are limited to active, public, approved Vents before they are shown.
- Added an explicit Find People Who Understand action to the Crash Out fate screen; choosing it is the outward discovery step while the Crash Out itself remains private.
- Added Crash Out lifecycle tests covering private-by-default, conversion state, and letting go.

Boundary:
- Find People discovers experiences; it does not create a separate matching system.
- A private Crash Out is never indexed as a public candidate by this flow.
- Connection creation remains a Resonance responsibility.


## Resonance Connection Action

Date: 2026-09-19
Branch: development

Completed:
- Added the first user-facing connection step after Find People Who Understand discovers a meaningful public Vent.
- Added a Resonance connection screen showing the user's source Moment and the discovered Moment before any connection is created.
- The action re-validates the target through the shared VentResonanceDiscoveryService before creating a connection.
- Connection creation is delegated to ResonanceConnectionService.suggestConnection, preserving the existing suggested → accepted → active lifecycle.
- The UI records a suggested Resonance and explains that the other Voice can choose whether to accept it.
- Existing connections are reused instead of creating duplicates.

Boundary:
- No new matching algorithm or connection model was introduced.
- VentCard remains a general Moment presentation widget; the connection action is scoped to discovery results.
- Private Crash Outs are not used as connection sources, so this step does not expose private Crash Out content through Resonance connections.
- Backend persistence and the recipient-side acceptance experience remain future work.

## Resonance Relationship Formation Boundary

Date: 2026-09-19
Branch: development

Completed:
- Added a narrow relationship-formation orchestration service that reacts only to accepted or active Resonance connections.
- The orchestration checks both connection endpoints so formation can begin around whichever experience has enough evidence.
- Thread and Map creation remain delegated to their existing formation services and policies.
- Thread and Map formation now require explicit, distinct Voice identities for the participating experiences; multiple experiences from one Voice cannot manufacture a multi-Voice structure.
- Added tests for lifecycle gating, automatic formation orchestration, and same-Voice rejection.

Boundary:
- A single Resonance still cannot create a Thread or Map.
- Suggested, closed, and blocked connections do not trigger formation.
- Formation thresholds remain unchanged: meaningful accepted/active evidence, sufficient strength, and the existing privacy/safety vetoes still apply.
- Thread and Map remain relationship structures, not presentation shortcuts or fixed-size groups.
- Voice identity is now part of the evidence required to treat multiple experiences as multiple people.


---

## Ventvo Product Architecture — Moments, Echoes, Resonance, Threads, Maps

Date: 2026-09-20  
Branch: development

Product design milestone:

The core Ventvo experience architecture is now documented as a coherent system:

```
Moment → Echo → Resonance → Thread → Map
```

These are layers of meaning, not mandatory user steps.

- **Moment:** “This is what I'm carrying.”
- **Echo:** “Your experience made me express something of my own.”
- **Resonance:** “Your experience connects with something I carry.”
- **Thread:** “These experiences keep finding each other.”
- **Map:** “There is a larger landscape here.”

### Hybrid Map

Constellation and Text Landscape are two views of the same Map.

- **Constellation:** feel the landscape.
- **Landscape:** understand the landscape.

The Constellation must feel organic and intimate, not like a scientific network graph or data visualization.

### Product principles locked

- Experiences come before people.
- No follower graph, likes, popularity rankings, or Resonance scores.
- Resonance does not automatically create a relationship.
- Private Crash Outs and private conversations do not silently become public discovery material.
- Ventvo reveals meaningful patterns rather than manufacturing them.
- Technical lifecycle state remains internal where possible.
- AI may assist later, but must not invent psychological meaning or diagnoses.

### Authoritative product documents

- `RESONANCE_SPEC.md` — technical Resonance architecture plus the human Resonance product model.
- `THREADS_SPEC.md` — Thread product model.
- `MAPS_SPEC.md` — Map and Hybrid Map product model.

These documents are now part of the `development` branch source of truth for the redesign.

### Engineering note

The existing Resonance foundation should be audited against these product decisions before adding more UI or domain behavior. In particular, the current Echo→response orchestration and any automatic acceptance/activation behavior should be reviewed against the new consent-based Resonance model.

Verification:
- Documentation changes were written directly to the `development` branch.
- Flutter analyzer/tests have not been run from GitHub tooling.


---

## Product Experience Audit — 2026-09-20

Audited the current `development` implementation against the locked Moment → Echo → Resonance → Thread → Map architecture.

### Findings
- The Resonance/Thread/Map domain foundation is substantial and should be reused rather than rewritten.
- The largest mismatch is product-layer presentation: the current UI still exposes connection-management concepts instead of experience-first discovery.
- Echo currently auto-accepts and auto-activates a response Resonance connection; this conflicts with the new consent-based product model and is the first implementation target.
- Relationship screens should become later-stage destinations after mutual Resonance, not the natural result of one Resonance.
- Threads need to present shared experience paths rather than technical connection data.
- Maps already have a useful Constellation foundation, but need the locked Hybrid Map model: Constellation + Landscape as two views of the same Map.
- Gatherings should not dominate the core Map experience during this redesign.
- Find People Who Understand should be implemented as experience-first discovery, not people browsing.

### Source of truth
See `PRODUCT_EXPERIENCE_AUDIT.md` for the detailed audit and implementation order.

### Next implementation target
Fix Echo → Resonance semantics first, preserving existing lifecycle/policy infrastructure and tests.


## Echo → Resonance semantics corrected — 2026-09-20

- Echo creation no longer creates, accepts, or activates a Resonance connection.
- `EchoService` now owns only Echo persistence/loading.
- Removed the automatic Echo response-connection orchestration from the runtime path.
- Removed the obsolete automatic Echo→Resonance flow tests.
- Explicit Resonance remains a separate user action.

Product sequence:

```
Moment
  ↓
Echo
  ↓
Explicit Resonance
  ↓
Mutual Resonance
  ↓
Optional connection
```


## Moment-centered Space pass — 2026-09-20

- Reoriented the Space presentation around the originating Moment rather than the Space as the primary object.
- The Moment is now the visual anchor; the surrounding experience explains that Resonance and Echoes grow from it.
- Resonance discovery language now describes other experiences that may connect, rather than presenting a people/matching surface.
- A suggested Resonance now reads as **Resonance sent** instead of implying that the user is already “Resonating”.
- Existing lifecycle, discovery, privacy, and policy infrastructure remains unchanged.

Next implementation focus: make the Moment's surrounding actions quieter and more explicit, then move into mutual Resonance presentation.


## Mutual Resonance presentation pass — 2026-09-20

- Resonance relationship UI now uses the human sequence rather than exposing raw lifecycle language.
- Waiting state: **Waiting for their resonance** / **Someone resonated with this experience**.
- Accepted state: **Mutual Resonance**.
- Activation is presented as the optional **Open a connection** action.
- Relationship detail copy now explains that mutual Resonance is not itself a relationship; it is the point where both people can choose to continue.
- Connection list actions now use **Resonate back**, **View mutual Resonance**, and **Open connection**.

This keeps the technical states underneath the experience while preserving the consent model: **Notice → Resonate → Mutual Resonance → Optional connection**.

## Crash Out Experience Threads — 2026-09-29

### Product direction

Crash Out was reviewed beyond the initial "show me the other side" encounter.

The new direction is an **Experience Thread**: a collection of human experiences that forms when a Crash Out encounters an opposite experience and the resulting experiences continue to relate to one another.

The important discovery is that the product does not need to choose between:
- a one-shot encounter, or
- a conventional chat.

There is a third model.

The interface can feel conversational because people can respond to experiences, while the domain remains experience-first.

### Locked boundaries

An Experience Thread is not:
- a room;
- a group;
- a comment section;
- a feed;
- a follower graph;
- a people-matching surface;
- a conventional messaging inbox.

The relationship belongs primarily to the experiences.

### Example

```
Crash Out:
"I wish someone would check on me."

        ↓

Opposite Experience:
"I hate when people check on me."

        ↓

Experience Response:
"That's crazy because being checked on is exactly what I want."

        ↓

Related Experience:
"I hate asking for help. I'd rather deal with things myself."

        ↓

...
```

The chain can contain different people and different experiences. The system should not assume that every contribution is a direct two-person conversation.

### Engineering implication

Do not prematurely implement this as a generic ChatMessage or ChatRoom.

The likely future model is closer to:

CrashOut → Encounter → ExperienceContribution → ExperienceThread

The exact persistence, permissions, retention, moderation, and realtime architecture must be designed before implementation.

### Product principle

The user should feel like they are witnessing experiences talk to one another, not entering a social room.

This is the next major Crash Out product direction.


## 2026-09-29 — Crash Out engineering reconciliation

The current implementation was reviewed against the latest Crash Out product decisions before continuing feature work.

### Current implementation status

**Implemented:**
- private text Crash Out release and local persistence
- Human Tension + Position + Direction representation
- deterministic meaningful-opposition prototype
- no-forced-match behavior
- Other Side encounter
- private Experience Thread with conversational replies
- existing Ventvo Voice identities on thread contributions
- reopening an existing encounter from the Private area

**Removed as stale/conflicting:**
- Crash Out similarity/Resonance discovery
- Crash Out → Vent conversion lifecycle
- fate/arrow-style encounter visualization

### Remaining Crash Out work

1. Final UI/UX cleanup and edge-case validation.
2. Expand Crash Out tests around interpretation, opposition, lifecycle, storage, deletion, and threads.
3. Finalize the Crash Out encounter lifecycle and the boundary between Crash Out and future Echo.
4. Remove any remaining stale references from the retired Crash Out designs.
5. Mark Crash Out complete before moving to Echo.

### Latest lifecycle hardening — 2026-09-29

The local Experience Thread lifecycle was hardened before moving on:

- A Crash Out can own at most one Experience Thread.
- Duplicate thread IDs are rejected.
- Empty thread/Crash Out identifiers are ignored.
- Contributions must target an existing thread and carry the same thread ID.
- Duplicate contribution IDs are rejected.
- Empty contribution content is ignored.
- Stored contributions are validated against their parent thread ID.
- Malformed optional metadata no longer causes storage parsing to fail.
- Deleting a Crash Out remains a thread-first deletion cascade.

These are local frontend safeguards only. Backend ownership, authorization, moderation, retention, and realtime rules remain deferred until the backend phase.

### Crash Out lifecycle test coverage — 2026-09-29

Added deterministic Flutter tests covering:
- one-thread-per-Crash-Out ownership;
- duplicate thread rejection;
- contribution thread ownership validation;
- duplicate contribution rejection;
- Crash Out encounter-thread deletion.

The tests are committed to the repository but have **not** been executed from GitHub tooling.

### Engineering order

Finish the Crash Out frontend/domain behavior first → define/build the user-facing Echo flow → align Echo with Resonance → finish Vent/Space/Moment UX → finish Feed/Moment discovery → establish privacy/ownership/security boundaries → implement the backend/Supabase layer → production hardening.

Backend/auth/database/realtime work remains intentionally deferred.


## 2026-09-29 — Crash Out roadmap correction

The earlier implementation review carried forward a few requirements from the retired Crash Out design. Those are now explicitly removed from the current roadmap.

Removed from the current Crash Out scope:
- Voice Crash Out as a required feature
- Crash Out → Vent conversion
- Crash Out → Find People Who Understand
- Crash Out → Resonance similarity discovery
- fate-based Crash Out branching

Current Crash Out scope remains:

Crash Out → Experience Understanding → Meaningful Opposition → Other Side → Experience Thread

The current engineering work should finish this path instead of restoring retired features.

### Crash Out documentation reconciliation — 2026-09-29

Reconciled active product/domain documentation with the current Crash Out implementation.

Removed the retired Crash Out lifecycle from active diagrams:
- Fate-based branching
- Crash Out → Vent conversion
- the old Keep Private / Turn into Vent split

The active model now reflects:

Crash Out → Experience Understanding → Meaningful Opposition → Encounter / No encounter → Experience Thread

Historical DEVLOG entries remain as project history and are not treated as current product behavior.

### Crash Out frontend milestone complete — 2026-09-29

The current Crash Out frontend/domain milestone is complete.

Implemented and reconciled:
- private text-only release flow;
- experience interpretation using Human Tension + Position + Direction;
- meaningful-opposition discovery with no forced encounter;
- focused no-encounter state;
- Experience Thread creation and reopening;
- Voice identity on thread contributions;
- conversation-style responses;
- private Crash Out deletion with related thread cleanup;
- lifecycle/storage validation and regression tests;
- removal of retired Fate, conversion, similarity-discovery, Voice Crash Out, and Reflection behavior;
- active product and domain documentation aligned with the implementation.

Crash Out is now considered complete for the current frontend/prototype phase.

**Next product phase: Echo.**

Backend persistence, authentication/authorization enforcement, moderation, retention, and production semantic infrastructure remain intentionally deferred.


## 2026-09-29 — Echo product audit and correction

The existing Echo foundation was audited against the authoritative Ventvo product documentation before further implementation.

### Audit result

Echo was already present inside Space, and **Echo Notes were already present**. No new Echo Note system was created.

The earlier implementation pass introduced a three-choice Echo categorization UI. That was not supported by the documented Ventvo interaction philosophy, which explicitly favors natural interaction and avoiding forced prompts or artificial engagement mechanics.

That categorization has been removed.

### Current Echo direction

Echo remains:

> An experience caused by encountering another person's Moment, where the responder expresses something of their own.

The user is not required to classify their response before writing it.

Current Echo behavior retains the product boundaries supported by the existing architecture:

- Echo is an experience/perspective response, not a generic social-media comment.
- The originating Voice cannot respond to its own Moment as an Echo.
- Echo author Voice identity is preserved.
- Echo creation does not automatically create Resonance.
- Existing Echo Notes remain a separate, already-existing layer.
- Echo remains distinct from Crash Out, Find People Who Understand, Resonance, and conventional chat.

### Engineering rule reinforced

Before implementing further Echo behavior:

1. Read the authoritative product documentation.
2. Inspect the existing Echo and Echo Note implementation.
3. Separate documented requirements from proposals.
4. Do not introduce forced interaction patterns without an explicit product decision.

Flutter tests and analyzer should be run locally after this correction.


## 2026-10-17 — Crash Out Space direction corrected

The product direction has been clarified: **Crash Out must lead into a broader, ongoing Crash Out Space, not stop at one opposite experience and a private Experience Thread.**

### Intended experience

```
Crash Out
  → meaningful opposite experience
  → enter the relevant Crash Out Space
  → see many experiences on opposing sides of the human tension
  → reply to individual experiences
  → ongoing community conversation
```

A Crash Out Space is community-like and organized around the human tension and its opposing sides. It may contain many eligible Crash Out experiences and replies. People can reply to individual experiences and continue conversations over time; the interaction is not limited to two people and does not require them to know one another.

### Current implementation gap

The current code finds one opposite public Vent and creates a private `ExperienceThread` owned by one Crash Out. That is **not** the intended final Crash Out Space. The existing opposition engine may serve as the doorway/discovery step, but the one-thread-per-Crash-Out model must not be mistaken for the community architecture.

### Product clarification

The earlier temporary/private-chat concept does not apply to this opposition feature. The intended destination is a community-like Crash Out Space containing experiences on opposing sides of the same human tension and replies that can continue over time. Do not build this as a private one-to-one chat. Backend/auth/realtime remain deferred.

### Initial frontend implementation

- Added a dedicated Crash Out Space screen; the initial opposite experience is highlighted as the doorway into the wider Space.
- The Space gathers discoverable experiences that share the same interpreted human tension, rather than opening the legacy one-thread-per-Crash-Out ExperienceThread.
- Added local persistence for replies to individual experiences, retaining Ventvo Voice identity.
- Updated Crash Out processing to route into the Space after meaningful opposition is found.
- The existing prototype only has local discoverable Vent data, so the Space currently uses those experiences as its available source. Local replies are not shared/realtime across users; backend/auth/realtime remain deferred.

### Verification needed

1. Run `flutter test test/features/crash_out/`.
2. Run `flutter analyze`.
3. Fix any reported issues before extending the Space further. GitHub tooling has not executed Flutter tests or the analyzer.

## 2026-10-17 — Crash Out Space domain separation

### Implemented on `development`

- Added a dedicated `CrashOutSpaceExperience` model, separate from the public `Vent` model.
- Added a local-only `CrashOutSpaceExperienceNotifier` backed by SharedPreferences.
- Updated Crash Out processing so the discovered opposite remains the doorway, then is stored in the dedicated local Space collection.
- Updated the Space screen to render `CrashOutSpaceExperience` objects rather than Vent objects directly.
- Added tests for local Space scoping, repeat doorway discovery, and invalid content handling.

### Boundaries

The public Vent list is still used only by the existing opposition discovery prototype to find an eligible doorway. It is no longer passed wholesale into the Space screen as the Space's content collection. This does not create shared community data: Space experiences and replies are local to one installation. Backend, authentication, database, API, and realtime work remain deferred.

### Validation

The repository changes are committed, but Flutter tests and `flutter analyze` must be run locally after pulling the latest `development` branch. Do not treat earlier checks as validation of these new changes.


## 2026-10-18 — Crash Out Space experience-led preview

### Product correction

The first Space implementation still felt like a single-match result and became a dead end when no opposite public Vent was found. The intended destination is the wider Space around a recognized human tension, not the one matching experience.

### Implemented on `development`

- Added a dedicated fixture source with three clearly fictional sample experiences and two sample replies for each supported human tension.
- Added idempotent local seeding so prototype experiences and sample replies populate a Space without duplicate entries.
- Changed Crash Out processing to open a recognized tension's Space even when no opposing public Vent is available; no match is claimed in that case.
- Added basic recognition for phrases such as “I hate people” as social withdrawal under the connection tension.
- Redesigned the Space screen around a readable experience collection, clear prototype disclosure, and replies attached to individual experiences.
- Added regression tests for sample seeding and the “I hate people” interpretation.

### Boundaries

The sample experiences are fictional fixtures used to evaluate the front-end experience. They are not actual user content and are not shared across devices. Replies remain local to the installation. The private Crash Out is not displayed in the Space. No backend, database, API, authentication, server, or realtime work was performed.

### Validation

Flutter tests and `flutter analyze` have not been run in the GitHub editing environment. Pull the latest `development` branch and run the checks locally before treating this change as validated.


## 2026-10-18 — Crash Out Space Reply Continuation

Branch: development

Completed:
- Extended the local Crash Out Space reply flow so a Voice can reply either to an experience or directly to an existing reply on that experience.
- Persisted the optional `replyToId` on newly written replies, using the existing reply model field.
- Added a small reply action to each displayed reply and a contextual label for replies that continue an earlier reply.
- Kept every reply attached to its original experience and Space; this is not a separate direct-message conversation.
- Kept the original private Crash Out out of the public Space.

Boundaries:
- Replies remain local to this device through the existing SharedPreferences prototype provider. This does not create cross-user delivery or realtime conversation.
- The visual redesign remains deferred until Crash Out functionality is further along.

Verification:
- Updated source was written to the `development` branch through GitHub.
- Flutter analyzer and tests have not been run from this environment. Run `flutter analyze` and `flutter test` locally before treating this change as validated.


## 2026-10-18 — Crash Out Reply Integrity

Branch: development

- Continued-reply submissions now validate that the referenced reply already exists under the same Space and experience.
- Orphaned reply references and reply IDs belonging to another experience are rejected at the local provider boundary.
- Replies remain attached to their originating experience, and existing local persistence is unchanged.
- This is a frontend prototype integrity check, not a substitute for server-side authorization or moderation.

Verification:
- Flutter analyzer and tests have not been run from this environment. Run `flutter analyze` and `flutter test` locally after this update.


## 2026-10-18 — Crash Out Reply Integrity

Branch: development

- Continued-reply submissions now validate that the referenced reply already exists under the same Space and experience.
- Orphaned reply references and reply IDs belonging to another experience are rejected at the local provider boundary.
- Replies remain attached to their originating experience, and existing local persistence is unchanged.
- This is a frontend prototype integrity check, not a substitute for server-side authorization or moderation.

Verification:
- Flutter analyzer and tests have not been run from this environment. Run `flutter analyze` and `flutter test` locally after this update.


## 2026-10-18 — Crash Out Reply Submission Lifecycle

Branch: development

- Prevented repeated reply submissions while a local save is in progress.
- Added a sending indicator and disabled the submit action during the save.
- Added a way to cancel the currently selected experience/reply target without sending.
- If local persistence throws, the screen keeps the draft and shows an error instead of clearing the user's text.
- Kept reply storage local-only; no backend or realtime behavior was introduced.

Verification:
- Updated on the `development` branch through GitHub.
- Flutter analyzer and tests have not been run from this environment. Run `flutter analyze` and `flutter test` locally before treating this change as verified.


## 2026-10-18 — Crash Out Space Continuity and Idempotency

Branch: development

- Made prototype experience seeding deduplicate IDs both against saved experiences and within the incoming fixture batch.
- Changed local experience and reply mutations to update Riverpod state only after SharedPreferences confirms the write, so a failed persistence operation does not present an unsaved change as successfully stored.
- Applied persist-before-state to prototype reply seeding and normal reply submissions as well as experience updates.
- Kept the existing local-only storage boundary and did not change the private Crash Out flow or visual design.

Verification:
- Source changes were committed to the `development` branch through GitHub.
- Flutter analyzer and tests have not been run from this environment. Run `flutter analyze` and `flutter test` locally.


## 2026-10-27 — Crash Out negation handling (Finding 2)

- Reconstructed the negation fix from the current interpreter and existing regression suites; this is not claimed to be byte-identical to the unavailable reviewed patch.
- Phrase signals now avoid matching a positive signal when a nearby preceding negation reverses it, while preserving explicit negation-bearing signals such as “do not want to explain”.
- Added regression coverage for negated attention-seeking and help-seeking phrases, including preservation of the intended away-direction signal.
- Scope is limited to the Crash Out interpreter, its existing service regression suite, and this development log. No backend, authentication, database, API, realtime, or UI styling changes.
- Flutter tests and analysis were not run through the GitHub connector; local verification remains required.


## 2026-11-08 — Crash Out ownership and lifecycle foundation

- Added an explicit optional owner Voice ID to the private Crash Out model; newly created Crash Outs attach to the current local Ventvo Voice.
- Preserved compatibility with existing local Crash Out records that predate Voice ownership metadata.
- Added a distinct `spaceEntered` lifecycle marker. It records entry into the wider tension Space without changing the original Crash Out's private status or claiming that an opposing experience was found.
- Kept both lifecycle states in the owner's Private list.
- Made Crash Out mutations wait for initial local storage loading so an early action cannot replace existing saved Crash Outs with an empty list.
- Kept Let Go as deletion; no public copy of the original Crash Out is created.
- This is local prototype ownership metadata, not authentication or server-side authorization. No backend, database, API, or realtime work was introduced.
- Flutter tests and analysis must be run locally after pulling this branch.


## 2026-11-12 — Crash Out lifecycle persistence safeguards

Branch: feat/crash-out-domain-lifecycle

- Corrected Crash Out persistence ordering: local storage must complete successfully before Riverpod publishes the changed collection.
- Treat a false SharedPreferences write/clear result as a persistence failure.
- Serialized add, Space-entry, delete, and clear mutations so concurrent actions operate on the latest committed collection rather than stale snapshots.
- Added regression coverage for overlapping additions and failed local writes; strengthened the Keep Private lifecycle test to ensure it preserves the Space-entered marker.
- Kept Crash Outs private, retained legacy records, and made no backend, authentication, API, database, or realtime changes.

Verification:
- Source and tests were updated on the feature branch through GitHub.
- Flutter tests and analysis have not been run in this environment. Run the focused lifecycle and Crash Out Space tests, then the full Flutter test suite and analyzer locally before treating this change as verified.

## 2026-11-12 — Crash Out Space persistence integrity

- Serialized Crash Out Space experience and reply mutations so concurrent local actions cannot overwrite one another.
- Made experience and reply mutations wait for their initial local storage reads before taking a snapshot.
- Publish provider state only after SharedPreferences confirms the write; failed writes remain failures.
- Check local deletion results before publishing cleared state.
- Added regression coverage for concurrent experience/reply additions and failed local writes.
- Updated README and architecture lifecycle wording to match the approved wider Crash Out Space direction: a recognized tension may open its Space even when no individual opposite is found, without claiming a match.
- The Crash Out Space remains a local frontend prototype with clearly disclosed fictional examples; no backend, authentication, API, database, or realtime infrastructure was introduced.

## 2026-11-12 — Crash Out Space return path

- Persist the entered human-tension Space ID and optional highlighted opposing experience ID on the private Crash Out record.
- Restore the same Space from the Private list after navigation away or app restart.
- Keep the original Crash Out private and distinguish “entered a wider Space” from “found an opposite”.
- Added a widget regression test for reopening a Space when no individual opposite was found.



## 2026-11-12 — Crash Out processing recovery

Branch: feat/crash-out-domain-lifecycle

- Added an explicit failure state when Crash Out processing cannot load experiences or persist the wider Space locally.
- The recovery screen explains that the original Crash Out remains private, offers an idempotent retry, and provides a route back to Private Crash Outs.
- Added a widget regression test that simulates a local persistence failure and verifies that retry can complete the Space entry.
- No backend, authentication, database, API, or realtime infrastructure was introduced.
- Flutter analysis and tests must be run locally after pulling these changes.


## 2026-11-12 — Retire the legacy private encounter route

- Removed navigation from the Private Crash Outs list into the retired one-to-one Experience Thread.
- A Crash Out can reopen the wider Crash Out Space only after its Space-entry lifecycle is recorded.
- Kept the legacy thread deletion cascade when a user lets go of a Crash Out, so obsolete local thread data can still be cleaned up.
- Updated the private-list copy to distinguish a private Crash Out that has not entered a wider Space.
- Added widget regression coverage for the retired route.
- No backend, authentication, API, database, or realtime changes.

Verification:
- Run the focused Private Crash Outs widget test, then the full Flutter test suite and analyzer locally.


## 2026-11-12 — Clear stale Crash Out opposition metadata

- Fixed nullable lifecycle updates so re-entering a wider Space without a current opposing experience clears an older highlighted experience ID instead of silently retaining it.
- Added regression coverage for the refreshed lifecycle state and its persisted reload.
- This preserves the distinction between entering a recognized tension Space and actually finding an opposite; no match is claimed when none is currently available.
- No backend, authentication, database, API, or realtime changes.

Verification:
- Run the focused Crash Out lifecycle test, then the full Flutter test suite and analyzer locally.


## 2026-11-12 — Respect negation in pattern-based experience signals

- Updated regex-backed interpreter signals to apply the same nearby-negation guard used by phrase signals.
- Added regression coverage for a negated "nobody notices" statement so it does not incorrectly produce an attention-seeking atom.
- Kept interpretation deterministic and local; no backend or external language service was introduced.

Verification:
- Run the focused Crash Out opposite-experience service test, then the full Flutter test suite and analyzer locally.


## 2026-11-12 — Echo author eligibility guard

- Made Echo creation fail closed unless both the responding Voice and originating Moment Voice are known.
- Prevented Echo creation when the author is the same Voice that created the originating Moment.
- Added regression coverage for missing author identity and missing originating Voice identity.
- This is a frontend domain safeguard only; production authorization must still be enforced by the backend.
- No backend, authentication, API, database, or realtime infrastructure was introduced.

# Ventvo Backend Architecture & Milestone Log

## Milestone 1: Supabase Cloud Backend & Live Sync (Completed)

### 1. Identity & Privacy Isolation
- **Authentication:** Email/password authentication via Supabase Auth (`VentvoAuthService`).
- **Anonymous Voice Bridge:** Private user accounts (`auth.users`) are separated from public identities (`public.voices`) through `public.account_voices` with strict Row-Level Security (RLS).
- **Security-Definer RPCs:**
  - `current_voice_id()` resolves the authenticated caller's `voice_id` without exposing `account_id` or email details.
  - `claim_or_create_voice(...)` atomically links or provisions a public Voice on sign-up and sign-in.

### 2. Core Data Tables & Row-Level Security
- `public.voices`: Public Voice identity (`name`, `mark`, `seed_id`, `expression`, `resonance`).
- `public.spaces`: Discussion and listening containers (`justListen`, `openDiscussion`, `topic`, `title`).
- `public.vents`: Moments linked to a Space and owning Voice (`SupabaseVentRepository`).
- `public.space_heard_acknowledgements`: Presence acknowledgements ("Heard") for `justListen` Spaces.
- `public.echoes` & `public.echo_notes`: Threaded perspective replies inside `openDiscussion` Spaces (`SpaceResponseStorage`, `EchoNoteStorage`).
- `public.crash_outs` & `public.crash_out_space_replies`: Shared Crash Out entries with `vibe_tag` metadata and community perspective threads (`CrashOutStorage`, `ExperienceThreadStorage`).
- `public.resonates`: Cross-entity Resonate reactions and live counters (`ResonateService`).
- `public.resonance_connections`: Voice-to-Voice Resonance connection lifecycle (`SupabaseResonanceRepository`).

### 3. Live Sync
- **Supabase Realtime:** Subscribed via `FeedNotifier` (`ventvo-live-sync` channel) to automatically refresh `vents`, `spaces`, `crash_outs`, and `resonates` across active sessions.

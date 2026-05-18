# Session Notes

## Goal
Explore feature and architecture ideas around "ghost" or "virtual" moons in Noltbook: valid identities/keys that are not independently running ships, but are hosted through the spawning planet / Noltbook host.
The model should also support promotion of a ghost/virtual ship into a real running ship later.
Primary use cases:
- stars spawning ghost planets for easy onboarding of Urbit outsiders
- planets spawning ghost moons for AI agent identities
L2 is explicitly out of scope; the ghost ship model is being considered as an alternative to L2.
This likely belongs as a separate service that Noltbook and other apps can consume, rather than being baked into Noltbook itself.

## Decisions
- No implementation decisions were made.
- The concept is being treated as a feasibility and architecture question first.
- Intended use cases identified:
  - low-friction onboarding for non-Urbit users, including email signup mapped to a ghost planet
  - lightweight chatbot / agent identity via ghost moons

## Open Questions
- Can a moon-like identity exist without its own running ship process?
- What parts of Urbit identity and runtime behavior must be real vs simulated?
- Where should the host terminate responsibility for storage, messaging, and signing?
- How much of the user experience can be made to feel like a normal moon account?
- What security and trust model is acceptable for hosted identities?
- What is the migration path from hosted identity to independently running ship?

## Related Work
- Urbit docs already support hosted onboarding via Bridge, which can generate keyfiles and is explicitly presented as a hosted path to getting a ship running.
- Urbit docs treat moons as subordinate to a parent ship and intended for connected devices, with sponsor-side management including `|moon`, `|moon-breach`, and `|moon-cycle-keys`.
- Urbit also has a `layer 2 spawn proxy` path for stars, but that is now out of scope for this work.
- Urbit docs mention fake ships for local, non-networked testing, but that is not the same as a hosted persistent identity.
- I did not find a documented native Urbit feature that exactly matches a ghost planet/moon as a hosted identity that can later be promoted to a normal running ship.

## Working Assumption
- A ghost/virtual ship probably does not need to be booted as a full Urbit OS instance at creation time.
- A hosted entity can instead prove ownership of the ship's keys, for example by signing a challenge or otherwise attesting control of the key material.
- The host then binds that proof to a persistent hosted identity and acts on behalf of that identity.
- Booting becomes necessary only if the ship must behave as a real Arvo instance on the network.
- This makes the ghost model a lighter-weight alternative to both L2 and immediate full booting.
- The key architectural requirement is to keep key ownership proof, hosted runtime state, and later promotion to a real running ship cleanly separated.
- The service boundary should be reusable so that apps like Noltbook can build on it rather than reimplementing it.

## Files Touched
- `notes.md`

## Next Steps
- Reconstruct the technical constraints around moons and hosted identities.
- Map the minimum architecture needed for:
  - identity/key handling
  - host-backed execution
  - email-to-identity onboarding
  - chatbot/agent use
- Decide whether the feature should be:
  - a true moon abstraction,
  - a hosted proxy identity,
  - or a separate lightweight account model.
- Define how a virtual ship becomes a fully running ship without breaking identity or user data.

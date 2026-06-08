# Skiffs Design Brief

## Summary
Skiffs are hosted, Urbit-shaped identities that can exist without immediately booting a full ship. They are intended as a reusable service that apps like Noltbook can consume.

The core idea is to let a host attest control of ship keys, bind that proof to a persistent hosted identity, and operate on behalf of that identity until or unless it is promoted into a real running ship.

## Problem
Urbit's native model assumes a booted Arvo instance. That works well for real network participation, but it is heavy for:

- onboarding outsiders with low friction
- giving AI agents lightweight Urbit-like identities

We want an alternative that preserves useful identity and sponsorship semantics while avoiding immediate booting and avoiding L2.

## Goals
- Support hosted identities that look like ship accounts at the app layer.
- Support stars spawning skiffs for onboarding and planets spawning skiffs for agents.
- Allow later promotion to a real running ship.
- Keep the service reusable across apps.

## Non-Goals
- This is not an L2 design.
- This is not a proposal to change Urbit's core network model.
- This is not just a Noltbook-specific feature.

## High-Level Model
Skiffs are hosted identities with validated key ownership, not fully booted Urbit instances.

Native sponsorship is what Urbit already understands. Hosted attestation is the skiff-specific layer that proves control of keys and binds that proof to a hosted record.

## Service Boundary
Skiffs should live in a separate service layer with a clear API that apps can consume.

Each consuming group should decide what kinds of identities it trusts. Apps like Noltbook can render skiffs differently from real ships, for example with a distinct color or badge.

For Noltbook, skiffs should behave like normal moons for group participation and
group writes. The important restriction is capability-level: skiffs should not
create artefacts. Group writes are acceptable because they are written through
the host, while artefact creation remains reserved for real running identities
or another class Noltbook explicitly allows.

## Related Urbit Precedents
- Bridge supports hosted onboarding and keyfile generation.
- Moons are already subordinate to a parent ship.
- Stars have layer 2 spawn-proxy mechanics, but L2 is out of scope.
- Fake ships exist for local testing, but they are not hosted persistent identities.
- Aqua can virtualize whole ships, including moons, inside one host ship for testing.

## Aqua and Native Moon Precedent
Aqua is an important precedent for skiff moons. It is a Gall-based test
harness that keeps multiple virtual ship states inside one host ship. Each
virtual ship has its own Arvo snapshot, event log, queued events, and simulated
I/O. Aqua can also initialize real moon identities by having the parent register
moon keys and then booting the moon inside Aqua.

This shows that a hosted moon can be more than an app-layer account record: it
can be backed by native moon PKI and, when needed, by a full virtual Arvo
instance. That makes skiff moons a better first target than skiff planets,
because Urbit already treats moons as subordinate to a parent ship. Moon life,
rift, key administration, peer discovery, and relay already depend on the
parent.

The caveat is resource cost. Aqua avoids separate OS processes, separate piers,
and real runtime I/O, but it still stores a full Arvo snapshot for each virtual
ship inside the host ship's loom. Active Aqua ships consume host memory and
computation, and their state diverges as they process events. This is much
heavier than a skiff control-plane record.

The design should therefore distinguish these modes:

- Dormant skiff moon: native moon identity and key/policy record only.
- Active hosted skiff: lightweight service-backed behavior without full Arvo.
- Virtual running skiff: Aqua-like full Arvo virtualization for tests or special cases.
- Promoted skiff: a separate real moon pier or ship runtime.

Aqua validates the feasibility of hosted moons, but it should not be assumed to
be the default backend for many lightweight skiffs. The skiff service should keep
identity, policy, attestation, and promotion state separate from any optional
full-ship virtualization layer.

## Proxy and Network Transparency
A skiff that is not a running ship cannot transparently receive normal Ames/Gall
traffic as though it had its own Arvo runtime. Native moon registration gives the
skiff a real identity relationship with its parent, but it does not cause pokes
addressed to the moon to arrive at the parent's Gall agents.

Network-transparent skiffs would require one of:

- a real running moon
- an Aqua-like virtual Arvo for the skiff
- a lightweight protocol/runtime proxy that can receive traffic for the skiff
  identity and dispatch it to host-side stubs

The third option is worth exploring later as a minimal virtualization path, but
it is explicitly parked for now. The open question is whether enough Ames/Gall
semantics can be virtualized for app transparency without allocating a full loom
or full Arvo state per skiff.

The near-term model is app-level host proxying. A skiff client sends an
authenticated request to the host. The host validates the skiff, then routes the
request to an app-specific shim or skiff-aware action path. Unknown apps should
default to no response, as if that app is not installed on the skiff.

For Noltbook, this means the app should need minimal but explicit awareness of
skiff authorship. Normal ships can keep using normal Noltbook pokes. Skiffs use
the host proxy, and Noltbook receives an action with an explicit skiff actor.
Noltbook must not infer actor identity only from `src.bowl`, because the
transport ship will be the host.

The practical Noltbook target is:

- group writes: routed through the host and authored by the skiff
- artefact creation: denied for skiffs
- unknown or unsupported app actions: no response

## Next Step
Define the host proxy and Noltbook shim surface. Keep the generic proxy small:
identify the skiff, target app, target action, and payload. Put app semantics in
app-specific shims instead of pretending arbitrary Gall agents can run without a
runtime.

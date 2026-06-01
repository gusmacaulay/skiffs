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

## Related Urbit Precedents
- Bridge supports hosted onboarding and keyfile generation.
- Moons are already subordinate to a parent ship.
- Stars have layer 2 spawn-proxy mechanics, but L2 is out of scope.
- Fake ships exist for local testing, but they are not hosted persistent identities.

## Next Step
Define the skiff service API and state model.


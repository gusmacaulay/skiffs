# Skiffs Design Brief

## Summary
Skiffs are hosted, Urbit-shaped identities that can exist without immediately booting a full ship. They are meant to provide a lightweight, reusable service for apps such as Noltbook, not a feature embedded only inside one app.

The core idea is to let a host attest or prove control of ship keys, bind that proof to a persistent hosted identity, and operate on behalf of that identity until or unless it is promoted into a real running ship.

## Problem
Urbit's native model assumes a ship is booted and running as an Arvo instance. That is a strong fit for native network participation, but it is heavy for two use cases we care about:

- onboarding outsiders into Urbit with as little friction as possible
- giving AI agents lightweight Urbit-like identities without requiring a full ship

We want an alternative that preserves the useful parts of identity and sponsorship while avoiding immediate booting and avoiding L2.

## Goals
- Support hosted identities that look and behave like ship accounts at the app layer.
- Support two primary creation paths:
  - stars spawning skiffs for outsider onboarding
  - planets spawning skiffs for AI agents
- Allow a skiff to be promoted later into a real running ship.
- Keep the service reusable so apps like Noltbook can integrate with it.
- Keep key ownership proof, hosted state, and later promotion cleanly separated.

## Non-Goals
- This is not an L2 design.
- This is not a proposal to change Urbit's core network model.
- This is not just a Noltbook-specific feature.
- This is not a substitute for a real booted ship when full network participation is required.

## Working Model
Skiffs should be treated as hosted identities with validated key ownership, not as fully booted Urbit instances.

The likely creation flow is:
1. A sponsor ship creates or allocates a skiff.
2. The claimant or host proves control of the relevant ship keys, likely with a signed challenge or similar attestation.
3. The service binds that proof to a hosted identity record.
4. Apps interact with the skiff through the service boundary.

Booting a full ship becomes necessary only when the identity needs to behave as a live Arvo instance on the network.

## Native Sponsorship vs Hosted Attestation
These are related but different models.

### Native sponsorship
- This is the Urbit ID / Azimuth relationship between sponsor and sponsored ship.
- The network already knows about the relationship because it is part of the native identity model.
- For moons, the parent ship is the real sponsor and the moon is subordinate to that sponsor.
- For planets, the sponsoring star is part of the ID topology, not a separate hosted service mapping.

### Hosted attestation
- This is an application-layer or service-layer proof that a claimant controls the relevant keys.
- The host does not need the network to already know anything about the skiff.
- The host verifies a signature or similar challenge response, then binds that proof to a hosted record.
- The hosted record can be used by apps as a stand-in identity, even if the underlying ship is not booted.

### Practical implication
- Native sponsorship is what Urbit already understands.
- Hosted attestation is what skiffs need for the lightweight creation flow.
- A skiff can be backed by a real Urbit identity, but the skiff abstraction itself is not native to the network.

## Related Urbit Precedents
- Bridge already supports hosted onboarding and keyfile generation.
- Moons are already subordinate to a parent ship and managed by the sponsor.
- Stars have layer 2 spawn-proxy mechanics, but L2 is out of scope here.
- Fake ships exist for local testing, but they are not hosted persistent identities.

These suggest that Urbit already has pieces of the model, but not the exact hosted-skiff abstraction we want.

## Service Boundary
Skiffs should live in a separate service layer with a clear API that apps can consume.

Likely responsibilities:
- identity creation and lookup
- key ownership attestation
- hosted state management
- promotion workflow to a real ship
- app-facing authentication and authorization hooks

Likely non-responsibilities:
- app-specific UI
- full Arvo runtime execution unless promoted
- reimplementation of each consuming app's business logic

## Group Trust Policy
Each consuming group should decide what kinds of identities it trusts.

That means a Noltbook group can choose, independently:
- whether to trust real ships only
- whether to allow skiffs
- whether to allow skiffs from any issuer or only from certain sponsors
- whether to require extra verification before accepting a skiff

This makes skiffs portable across groups in principle, while leaving final acceptance to each group.

### UI implication
Apps like Noltbook can display skiff identities differently from real ships, for example by using a different color or badge for the ID.
That should be a presentation convention, not a hard protocol requirement.

## Can This Be A Gall App?
Possibly, but only for part of the system.

### Yes, if:
- the skiff service lives on a ship you control
- the service is primarily about attestation, state, and app-facing coordination
- consuming apps run in the same Urbit environment and talk to it through Gall or local pokes/scries

In that case, a Gall app can manage:
- challenge generation
- signature verification flows
- hosted skiff records
- promotion state
- app notifications and permissions

### Not by itself, if:
- you need external clients to interact over HTTP or another off-ship interface
- you need the service to coordinate identities across multiple ships or deployments
- you want the service to exist independently of any one Urbit instance

In that case, you likely need a host-facing service boundary in addition to, or instead of, a pure Gall implementation.

### Design read
A Gall app is a good implementation shape for the on-ship control plane, but the overall skiff product may still need a broader service layer if it is meant to be reusable outside a single ship.

## Interoperability
Skiffs should be able to interact with real ships and with groups not hosted by their attesting sponsor, provided the receiving group accepts them.

This implies:
- the issuing sponsor is not the sole authority over all future use of the skiff
- the skiff needs a portable identity claim that other groups can verify
- group policy, not sponsor ownership alone, decides admission

For Noltbook, a reasonable convention is:
- real ships render normally
- skiffs render in a distinct style or color
- the group can still choose to treat them as full members if desired

## Candidate User Flows
### Outsider Onboarding
1. A star creates a skiff planet for a new user.
2. The user claims it through a low-friction onboarding flow, possibly starting from email.
3. The host verifies ownership and binds the hosted identity.
4. The user can begin using Urbit-shaped apps without full ship setup.

### AI Agent Identity
1. A planet creates a skiff moon for an agent.
2. The host verifies or provisions the identity.
3. The agent uses the skiff as a lightweight account or persona.
4. If needed later, the identity can be promoted to a running ship.

## Promotion Path
Promotion should preserve identity continuity as much as possible.

The design should answer:
- what data lives with the skiff before promotion
- what needs to migrate into the running ship
- how keys, signatures, and sponsorship state are preserved
- how apps learn that the identity has transitioned from hosted to running

## Open Questions
- What exact proof format should be used for key ownership?
- Should the host ever hold keys, or only verify possession?
- How much Urbit semantics need to be emulated at the service layer?
- What is the minimum state that must survive promotion?
- What is the trust model for sponsors, hosts, and end users?
- How much of the model should be generic versus app-specific?
- Should the first implementation be Gall-only, or a Gall app plus an external service wrapper?
- What identity claim format should other groups verify when accepting skiffs?

## Immediate Next Step
Define the skiff service API and state model before implementing app integrations.

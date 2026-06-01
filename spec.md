# Skiffs Spec

## Version
v0

## Terminology
- `Skiff`: a hosted identity that behaves like an Urbit-shaped account at the app layer.
- `Sponsor`: the star or planet that creates or vouches for a skiff.
- `Attestor`: the service that verifies key ownership and binds the claim to a hosted record.
- `Host`: the runtime or service that stores skiff state and acts on its behalf.
- `Claimant`: the person or agent attempting to take control of a skiff identity.
- `Promotion`: the transition from hosted identity to a real running ship.

## Scope
This spec covers the hosted identity layer, not a full Urbit ship runtime.

It is intended to support:
- outsider onboarding through skiff planets
- AI agent identities through skiff moons
- group-specific trust decisions
- later promotion to a booted ship

It does not define L2, and it does not replace Urbit's native sponsorship model.

## Normative Requirements
- The system MUST support hosted identities that are not booted ships.
- The system MUST support a proof of key control before activating a skiff.
- The system MUST allow each consuming group to decide whether to trust a skiff.
- The system MUST support a promotion path from hosted identity to running ship.
- The system SHOULD preserve identity continuity through promotion.
- The system SHOULD allow skiffs to be distinguished visually by consuming apps.
- The system MUST NOT require L2.

## Native Sponsorship vs Hosted Attestation

### Native sponsorship
- This is the Urbit ID / Azimuth relationship between sponsor and sponsored ship.
- The network already knows this relationship because it is part of the native identity model.
- For moons, the parent ship is the sponsor.
- For planets, the sponsoring star is part of the ID topology.

### Hosted attestation
- This is an application-layer or service-layer proof that a claimant controls the relevant keys.
- The host does not need the network to already know anything about the skiff.
- The host verifies a signature or similar challenge response, then binds that proof to a hosted record.

### Practical implication
- Native sponsorship is what Urbit already understands.
- Hosted attestation is what skiffs need for the lightweight creation flow.
- A skiff can be backed by a real Urbit identity, but the skiff abstraction itself is not native to the network.

## Working Model
1. A sponsor ship creates or allocates a skiff.
2. The claimant or host proves control of the relevant ship keys.
3. The service binds that proof to a hosted identity record.
4. Apps interact with the skiff through the service boundary.

Booting a full ship becomes necessary only when the identity needs to behave as a live Arvo instance on the network.

## Identity State
A skiff record should minimally track:
- skiff ID
- ship type, such as planet or moon
- sponsor identity
- claimed key material or key reference
- attestation status
- trust policy state
- promotion state
- app-facing metadata, such as display name or badges
- owning user or agent reference

Suggested states:
- `unclaimed`
- `pending-attestation`
- `active-hosted`
- `restricted`
- `promoting`
- `running`
- `revoked`

State rules:
- `unclaimed` means allocated but not yet claimed.
- `pending-attestation` means a challenge has been issued and proof is awaited.
- `active-hosted` means the skiff is usable under at least one allowed policy.
- `restricted` means the skiff exists but is not accepted everywhere.
- `promoting` means the skiff is transitioning to a running ship.
- `running` means the identity is backed by a live booted ship.
- `revoked` means the record is no longer valid for trust decisions.

## Attestation Flow
1. Sponsor allocates a skiff ID.
2. Service issues a challenge.
3. Claimant signs the challenge with the relevant key.
4. Service verifies the signature.
5. Service binds the proof to the hosted record.
6. Service marks the skiff active for the permitted groups.

Notes:
- The host does not need to boot the ship to verify the signature.
- The host should retain proof metadata so later promotion can reuse it.
- The signature format should be simple enough for external clients and Urbit apps to produce and verify.

### Suggested attestation fields
- `skiff_id`
- `sponsor_id`
- `ship_type`
- `challenge`
- `signature`
- `claimed_key_ref`
- `issued_at`
- `expires_at`
- `status`

### Suggested attestation outcome
- verified
- rejected
- expired
- revoked

## Group Trust Model
Each group defines its own acceptance policy.

Policy options may include:
- real ships only
- skiffs from approved sponsors only
- any skiff with valid attestation
- skiffs requiring manual approval
- skiffs allowed only for read-only or limited roles

The policy decision belongs to the receiving group, not the issuer.

## Interoperability Contract
For another group to accept a skiff, it should be able to verify:
- who sponsored the skiff
- which ship type it represents
- that the skiff control proof is valid
- whether the skiff is currently active, restricted, or promoted

The exact claim format is still open, but it should be portable and signed.

## Group Trust Policy
Each consuming group should decide what kinds of identities it trusts.

That means a Noltbook group can choose, independently:
- whether to trust real ships only
- whether to allow skiffs
- whether to allow skiffs from any issuer or only from certain sponsors
- whether to require extra verification before accepting a skiff

### UI implication
Apps like Noltbook can display skiff identities differently from real ships, for example by using a different color or badge.

## Interoperability
Skiffs should be able to interact with real ships and with groups not hosted by their attesting sponsor, provided the receiving group accepts them.

This implies:
- the issuing sponsor is not the sole authority over all future use of the skiff
- the skiff needs a portable identity claim that other groups can verify
- group policy, not sponsor ownership alone, decides admission

## Promotion Path
Promotion should preserve identity continuity as much as possible.

The design should answer:
- what data lives with the skiff before promotion
- what needs to migrate into the running ship
- how keys, signatures, and sponsorship state are preserved
- how apps learn that the identity has transitioned from hosted to running

Suggested promotion steps:
1. Skiff enters `promoting`.
2. Service verifies that the claimant still controls the relevant identity.
3. Service exports or rebinds state needed by the booted ship.
4. Booted ship comes online with the same identity claim.
5. Service marks the skiff `running` and deprecates the hosted record as needed.

### Promotion constraints
- Promotion SHOULD not break app-visible identity unless unavoidable.
- Promotion SHOULD preserve sponsor linkage.
- Promotion MAY result in a linked replacement identity only if the underlying Urbit runtime requires it.
- Promotion SHOULD preserve trust history and attestation metadata.

## UI Contract
Apps may distinguish skiffs visually, but the presentation rule should not change the identity semantics.

For Noltbook, skiffs may be:
- shown in a different color
- marked with a badge
- optionally displayed with sponsor information

Those are UI conventions, not protocol requirements.

## Open Questions
- What exact proof format should be used for key ownership?
- Should the host ever hold keys, or only verify possession?
- How much Urbit semantics need to be emulated at the service layer?
- What is the minimum state that must survive promotion?
- What is the trust model for sponsors, hosts, and end users?
- What is the identity claim format that other groups verify when accepting skiffs?
- Should the first implementation be Gall-only, or a Gall app plus an external service wrapper?
- Should promotion preserve the same ship identifier, or produce a linked replacement identity?
- Should the claim proof be pure signature, or signature plus on-chain sponsorship reference?


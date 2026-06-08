# Skiffs Gall Contract

## Purpose
This document describes the on-ship Gall-facing contract for a skiff service when the implementation lives inside a single Urbit ship.

It covers the pieces that a Gall app should own directly:
- challenge issuance
- proof verification
- skiff state transitions
- group policy storage
- watches and notifications

If skiffs need to work across ships, external clients, or multiple deployments, a companion service wrapper may still be needed.

## Gall Responsibilities
A Gall app implementing skiffs SHOULD be responsible for:
- allocating skiff records
- issuing challenges
- verifying proofs
- storing hosted skiff state
- evaluating skiffs against group policy
- publishing status updates
- handling promotion state

## Conventions
- `skiff-id`: stable identifier for the hosted identity record.
- `group-id`: identifier for a consuming group or app-scoped policy bucket.
- `proof`: signed challenge response or equivalent attestation payload.
- `policy`: group trust configuration.
- `status`: current skiff lifecycle state.
- `identity`: backing information for the hosted identity.
- `native-moon`: a skiff backed by a moon administered by its parent ship.

## Gall Interface

### Pokes
- `allocate-skiff`
- `allocate-moon-skiff`
- `mark-registered`
- `mark-unregistered`
- `issue-challenge`
- `claim-skiff`
- `attest-skiff`
- `revoke-skiff`
- `set-group-policy`
- `start-promotion`
- `finish-promotion`
- `abort-promotion`
- `publish-status`
- `proxy-request`

### Scries
- `get-skiff`
- `list-skiffs`
- `get-group-policy`
- `evaluate-skiff-for-group`

### Watches
- skiff status changes
- promotion state changes
- policy change notifications

## Poke Shapes
The app SHOULD accept structured noun payloads for pokes.

### `allocate-skiff`
- `sponsor-id`
- `ship-type`
- `owner-ref` optional
- `meta` optional

This creates a lightweight hosted record. It does not imply native moon
registration.

### `allocate-moon-skiff`
- `moon-id`
- `parent-id`
- `public-key-ref` optional
- `custody`
- `owner-ref` optional
- `meta` optional

This creates a native moon-backed skiff record. The parent ship is the sponsor,
and the moon can remain allocated but unbooted.

### `mark-registered`
- `skiff-id`
- `public-key-ref` optional

This records that the skiff has been registered natively, such as by running
`|moon` on the parent ship. If a `public-key-ref` is supplied, it replaces the
stored key reference.

### `mark-unregistered`
- `skiff-id`

This clears the registration flag. It does not breach or revoke the native moon.

### `claim-skiff`
- `skiff-id`
- `claimant`
- `challenge-response`

### `issue-challenge`
- `skiff-id`
- `challenge`
- `expires-at`

This records the challenge that must be echoed by a later `attest-skiff` poke.
The current prototype rejects attestations after the recorded expiry.

### `attest-skiff`
- `skiff-id`
- `challenge`
- `signature`
- `claimed-key-ref`

The challenge must match the last issued challenge for the skiff. Signature
verification is still a placeholder.

### `set-group-policy`
- `group-id`
- `allowed-identity-classes`
- `sponsor-allowlist`
- `sponsor-denylist`
- `approval-mode`

### `start-promotion`
- `skiff-id`
- `target-ship-ref`
- `meta`

### `publish-status`
- `skiff-id`
- `status`
- `message` optional

### `proxy-request`
- `skiff-id`
- `target`
- `group-id` optional
- `payload`

`target` includes the target app, target mark, and requested capability. The
generic default is no response, as if the target app is not installed. App
semantics belong in app-specific shims, such as a Noltbook shim that turns a
validated skiff group write into a Noltbook action with explicit skiff actor
identity.

## Suggested Noun Shapes
These are implementation-oriented, not normative.

### Skiff record
`[skiff-id sponsor-id ship-type identity attestation policy promotion meta owner-ref]`

### Identity record
`[source native-ship parent-id public-key-ref custody registered]`

Identity source values:
- `hosted-record`
- `native-moon`
- `native-planet`

Custody values:
- `host-held`
- `claimant-held`
- `public-only`

### Proof record
`[challenge signature claimed-key-ref issued-at expires-at status]`

### Group policy
`[group-id allowed-identity-classes sponsor-allowlist sponsor-denylist approval-mode]`

### Promotion record
`[skiff-id target-ship-ref status started-at finished-at meta]`

### Proxy request
`[skiff-id target group-id payload]`

### Proxy target
`[app mark capability]`

Capabilities:
- `group-write`
- `artifact-create`
- `profile-update`
- `app-action`

## State Model
The Gall app should at minimum track:
- skiff ID
- sponsor identity
- ship type
- identity backing
- native ship reference when available
- parent ship reference when available
- key custody mode
- attestation status
- trust policy state
- promotion state
- app-facing metadata
- proof metadata

### Lifecycle states
- `unclaimed`
- `pending-attestation`
- `active-hosted`
- `restricted`
- `promoting`
- `running`
- `revoked`

### State transitions
- `unclaimed` -> `pending-attestation` on challenge issuance
- `pending-attestation` -> `active-hosted` on valid proof
- `active-hosted` -> `restricted` on policy downgrade
- `active-hosted` -> `promoting` on promotion start
- `promoting` -> `running` on promotion finish
- any non-terminal state -> `revoked` on revocation

## Scry Shapes
The app SHOULD expose queryable state for apps that integrate with skiffs.

### `get-skiff`
Input:
- `skiff-id`

Output:
- full skiff record or null

### `list-skiffs`
Input:
- optional sponsor or group filter

Output:
- list of skiff records

### `get-group-policy`
Input:
- `group-id`

Output:
- policy record or null

### `evaluate-skiff-for-group`
Input:
- `skiff-id`
- `group-id`

Output:
- `allowed`
- `restricted`
- `denied`
- `needs-review`

Current policy behavior:
- `real-only`: denies skiffs.
- `manual`: returns `needs-review`.
- `limited`: returns `restricted`.
- `any-valid-attestation`: allows active/running skiffs, restricts promoting or
  restricted skiffs, denies revoked skiffs, and otherwise returns `needs-review`.
- `approved-sponsors`: denies sponsor denylist matches, allows valid skiffs from
  the sponsor allowlist, and otherwise returns `needs-review`.

For native moon-backed skiffs, valid also means `registered` is true.

## Watches
The app SHOULD emit watches for:
- skiff record creation
- attestation success or failure
- policy updates
- promotion start and finish
- revocation

Watch payloads SHOULD include the `skiff-id` and the new status.

## Implementation Notes
- The Gall app can be the authoritative on-ship control plane.
- The app may expose its state to other consuming apps through scries or watches.
- External access is not defined here; if needed, it should be layered on top without changing the Gall core contract.
- Keep poke and scry nouns stable so external consumers do not need to understand the implementation details.

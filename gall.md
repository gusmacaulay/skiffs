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

## Gall Interface

### Pokes
- `allocate-skiff`
- `claim-skiff`
- `attest-skiff`
- `revoke-skiff`
- `set-group-policy`
- `start-promotion`
- `finish-promotion`
- `abort-promotion`
- `publish-status`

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

### `claim-skiff`
- `skiff-id`
- `claimant`
- `challenge-response`

### `attest-skiff`
- `skiff-id`
- `challenge`
- `signature`
- `claimed-key-ref`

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

## Suggested Noun Shapes
These are implementation-oriented, not normative.

### Skiff record
`[skiff-id sponsor-id ship-type attestation policy promotion meta proof owner-ref]`

### Proof record
`[challenge signature claimed-key-ref issued-at expires-at status]`

### Group policy
`[group-id allowed-identity-classes sponsor-allowlist sponsor-denylist approval-mode]`

### Promotion record
`[skiff-id target-ship-ref status started-at finished-at meta]`

## State Model
The Gall app should at minimum track:
- skiff ID
- sponsor identity
- ship type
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

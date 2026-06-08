# Skiffs

Skiffs are hosted, Urbit-shaped identities that can be allocated and managed by
a Gall service without immediately booting a full ship. The current desk is a
prototype control plane for that model.

## Current State

The `%skiffs` Gall agent currently supports:

- allocating deterministic skiff IDs like `%skiff-1`
- allocating native moon-backed skiff records without booting a moon
- recording whether a native moon-backed skiff has been registered by its parent
- claiming an allocated skiff
- recording attestation metadata and marking a skiff active
- revoking a skiff
- storing group trust policies
- starting, finishing, and aborting promotion to a running ship
- evaluating a skiff against a stored group policy
- accepting generic proxy request envelopes with default no-response behavior
- reading full state, skiff lists, group lists, and single records with noun scries
- reading full state, skiff summaries, and group summaries as JSON scries

This is still a local Gall prototype. It does not yet verify real signatures,
drive parent-side `|moon` registration, emit watch facts, or expose an HTTP JSON
API.

## Build and Install

From dojo on the fake ship:

```hoon
|commit %skiffs
```

If the desk has changed, Gall should reload `%skiffs` after the commit.

## Dojo Examples

Read full state as a raw noun:

```hoon
.^(* %gx /=skiffs=/state/noun)
```

Read full state as readable JSON:

```hoon
(en:json:html .^(json %gx /=skiffs=/state-json/json))
```

Allocate a skiff:

```hoon
:skiffs &skiffs-action [%allocate-skiff sponsor-id=~zod ship-type=%planet owner-ref=~ meta=~]
```

Allocate a native moon-backed skiff:

```hoon
:skiffs &skiffs-action [%allocate-moon-skiff moon-id=~mister-dozzod-dozzod-dozzod parent-id=~zod public-key-ref=`'moon-key-1' custody=%claimant-held owner-ref=~ meta=~]
```

Mark a native moon-backed skiff as registered:

```hoon
:skiffs &skiffs-action [%mark-registered skiff-id=%skiff-1 public-key-ref=~]
```

Mark it as unregistered:

```hoon
:skiffs &skiffs-action [%mark-unregistered skiff-id=%skiff-1]
```

List skiffs as a raw noun:

```hoon
.^(* %gx /=skiffs=/skiffs/noun)
```

List skiffs as readable JSON:

```hoon
(en:json:html .^(json %gx /=skiffs=/skiffs-json/json))
```

Read one skiff as a raw noun:

```hoon
.^(* %gx /=skiffs=/skiff/skiff-1/noun)
```

Read one skiff as readable JSON:

```hoon
(en:json:html .^(json %gx /=skiffs=/skiff-json/skiff-1/json))
```

Claim the skiff:

```hoon
:skiffs &skiffs-action [%claim-skiff skiff-id=%skiff-1 claimant='owner-one' challenge-response='response-one']
```

Issue an attestation challenge:

```hoon
:skiffs &skiffs-action [%issue-challenge skiff-id=%skiff-1 challenge='challenge-one' expires-at=~2026.6.1..00.00.00]
```

Attest the skiff:

```hoon
:skiffs &skiffs-action [%attest-skiff skiff-id=%skiff-1 challenge='challenge-one' signature='sig-one' claimed-key-ref='key-one']
```

Start promotion:

```hoon
:skiffs &skiffs-action [%start-promotion skiff-id=%skiff-1 target-ship-ref=~zod meta=~]
```

Finish promotion:

```hoon
:skiffs &skiffs-action [%finish-promotion skiff-id=%skiff-1]
```

Abort promotion:

```hoon
:skiffs &skiffs-action [%abort-promotion skiff-id=%skiff-1]
```

Publish a status directly:

```hoon
:skiffs &skiffs-action [%publish-status skiff-id=%skiff-1 status=%restricted message=~]
```

Revoke a skiff:

```hoon
:skiffs &skiffs-action [%revoke-skiff skiff-id=%skiff-1]
```

Set a group policy:

```hoon
:skiffs &skiffs-action [%set-group-policy policy=[group-id=%group-1 allowed-identity-classes=~['hosted'] sponsor-allowlist=~[~zod] sponsor-denylist=~ approval-mode=%approved-sponsors]]
```

List group policies as a raw noun:

```hoon
.^(* %gx /=skiffs=/groups/noun)
```

List group policies as readable JSON:

```hoon
(en:json:html .^(json %gx /=skiffs=/groups-json/json))
```

Read one group policy as a raw noun:

```hoon
.^(* %gx /=skiffs=/group/group-1/noun)
```

Read one group policy as readable JSON:

```hoon
(en:json:html .^(json %gx /=skiffs=/group-json/group-1/json))
```

Evaluate a skiff against a group policy:

```hoon
.^(@tas %gx /=skiffs=/evaluate/skiff-1/group-1/noun)
```

Evaluate a skiff against a group policy as readable JSON:

```hoon
(en:json:html .^(json %gx /=skiffs=/evaluate-json/skiff-1/group-1/json))
```

Send a generic proxy request envelope:

```hoon
:skiffs &skiffs-action [%proxy-request request=[skiff-id=%skiff-1 target=[app=%noltbook mark=%noltbook-action capability=%group-write] group-id=`%group-1 payload=~]]
```

The default proxy behavior is no response. App-specific shims decide which
requests are meaningful.

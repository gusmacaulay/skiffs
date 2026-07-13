# Skiffs

`%skiffs` is a host-ship control plane for Theseus fleets and the lightweight
auth records around them. A skiff can still be a hosted, Urbit-shaped identity,
but the project now treats that identity as something that may be promoted into
or attached to a running Theseus ship.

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
- defining fleets of Theseus-backed members
- adding and removing fleet members
- booting, pausing, unpausing, killing, and caching fleet members by poking `%theseus`
- recording email login-code requests, verification state, and delivery status
- reading full state, skiff lists, group lists, fleet lists, auth records, and
  single records with noun scries
- reading full state, skiff summaries, group summaries, fleet summaries, and
  auth summaries as JSON scries

This is still a local Gall prototype. It does not yet verify real signatures,
drive parent-side `|moon` registration, send email by itself, or expose an HTTP
JSON API. The intended shape is that `%skiffs` owns the fleet and auth state,
while a small delivery adapter can subscribe to auth facts and report whether an
email was sent.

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

Create a Theseus fleet:

```hoon
:skiffs &skiffs-action [%create-fleet fleet-id=%alpha title='Alpha fleet' default-cache=%alpha default-desks=~[%base] meta=~]
```

Add a moon member to the fleet:

```hoon
:skiffs &skiffs-action [%add-fleet-member fleet-id=%alpha skiff-id=%skiff-1 ship=~mister-dozzod-dozzod-dozzod cache=~ desks=~ meta=~]
```

Boot, pause, resume, or kill that member:

```hoon
:skiffs &skiffs-action [%boot-member fleet-id=%alpha skiff-id=%skiff-1]
:skiffs &skiffs-action [%pause-member fleet-id=%alpha skiff-id=%skiff-1]
:skiffs &skiffs-action [%unpause-member fleet-id=%alpha skiff-id=%skiff-1]
:skiffs &skiffs-action [%kill-member fleet-id=%alpha skiff-id=%skiff-1]
```

Read fleets as JSON:

```hoon
(en:json:html .^(json %gx /=skiffs=/fleets-json/json))
```

Request and verify an email login code:

```hoon
:skiffs &skiffs-action [%request-login-code email='alice@example.com' skiff-id=%skiff-1 code-hash=0x1234 expires-at=~2026.7.13..12.00.00]
:skiffs &skiffs-action [%mark-auth-sent email='alice@example.com']
:skiffs &skiffs-action [%verify-login-code email='alice@example.com' code-hash=0x1234]
```

Read auth records as JSON:

```hoon
(en:json:html .^(json %gx /=skiffs=/auth-json/json))
```

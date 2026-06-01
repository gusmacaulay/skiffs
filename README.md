# Skiffs

Skiffs are hosted, Urbit-shaped identities that can be allocated and managed by
a Gall service without immediately booting a full ship. The current desk is a
prototype control plane for that model.

## Current State

The `%skiffs` Gall agent currently supports:

- allocating deterministic skiff IDs like `%skiff-1`
- claiming an allocated skiff
- recording attestation metadata and marking a skiff active
- revoking a skiff
- storing group trust policies
- starting, finishing, and aborting promotion to a running ship
- reading full state, skiff lists, group lists, and single records with noun scries
- reading full state, skiff summaries, and group summaries as JSON scries

This is still a local Gall prototype. It does not yet verify real signatures,
emit watch facts, expose an HTTP JSON API, or implement group-policy
evaluation.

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

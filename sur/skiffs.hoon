|%
+$  skiff-id  @ta
+$  group-id  @ta
+$  ship-type  ?(%planet %moon)
+$  attestation-status  ?(%unclaimed %pending-attestation %active-hosted %restricted %promoting %running %revoked)
+$  trust-mode  ?(%real-only %approved-sponsors %any-valid-attestation %manual %limited)
+$  promotion-status  ?(%idle %promoting %finished %aborted)
+$  proof
  $:  challenge=@t
      signature=@t
      claimed-key-ref=@t
      issued-at=@da
      expires-at=@da
      status=attestation-status
  ==
+$  group-policy
  $:  group-id=group-id
      allowed-identity-classes=(list @t)
      sponsor-allowlist=(list @p)
      sponsor-denylist=(list @p)
      approval-mode=trust-mode
  ==
+$  promotion-record
  $:  skiff-id=skiff-id
      target-ship-ref=@p
      status=promotion-status
      started-at=@da
      finished-at=(unit @da)
      meta=(map @t @t)
  ==
+$  skiff
  $:  skiff-id=skiff-id
      sponsor-id=@p
      ship-type=ship-type
      attestation=proof
      policy=group-policy
      promotion=promotion-record
      meta=(map @t @t)
      owner-ref=(unit @t)
  ==
+$  action
  $%  [%allocate-skiff sponsor-id=@p ship-type=ship-type owner-ref=(unit @t) meta=(map @t @t)]
      [%claim-skiff skiff-id=skiff-id claimant=@t challenge-response=@t]
      [%attest-skiff skiff-id=skiff-id challenge=@t signature=@t claimed-key-ref=@t]
      [%revoke-skiff skiff-id=skiff-id]
      [%set-group-policy policy=group-policy]
      [%start-promotion skiff-id=skiff-id target-ship-ref=@p meta=(map @t @t)]
      [%finish-promotion skiff-id=skiff-id]
      [%abort-promotion skiff-id=skiff-id]
      [%publish-status skiff-id=skiff-id status=attestation-status message=(unit @t)]
  ==
+$  update
  $%  [%skiff-updated skiff=skiff]
      [%skiff-list skiffs=(list skiff)]
      [%group-policy-updated policy=group-policy]
      [%promotion-updated promotion=promotion-record]
      [%status-updated skiff-id=skiff-id status=attestation-status]
  ==
+$  skiffs-state
  $:  skiffs=(map skiff-id skiff)
      groups=(map group-id group-policy)
  ==
--

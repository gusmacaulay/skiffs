|%
+$  skiff-id  @ta
+$  group-id  @ta
+$  ship-type  ?(%planet %moon)
+$  identity-source  ?(%hosted-record %native-moon %native-planet)
+$  key-custody  ?(%host-held %claimant-held %public-only)
+$  attestation-status  ?(%unclaimed %pending-attestation %active-hosted %restricted %promoting %running %revoked)
+$  trust-mode  ?(%real-only %approved-sponsors %any-valid-attestation %manual %limited)
+$  promotion-status  ?(%idle %promoting %finished %aborted)
+$  policy-result  ?(%allowed %restricted %denied %needs-review)
+$  capability  ?(%group-write %artifact-create %profile-update %app-action)
+$  proxy-result  ?(%accepted %not-installed %denied %needs-review)
+$  identity
  $:  source=identity-source
      native-ship=(unit @p)
      parent-id=(unit @p)
      public-key-ref=(unit @t)
      custody=key-custody
      registered=?
  ==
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
+$  proxy-target
  $:  app=@tas
      mark=@tas
      capability=capability
  ==
+$  proxy-request
  $:  skiff-id=skiff-id
      target=proxy-target
      group-id=(unit group-id)
      payload=*
  ==
+$  skiff
  $:  skiff-id=skiff-id
      sponsor-id=@p
      ship-type=ship-type
      identity=identity
      attestation=proof
      policy=group-policy
      promotion=promotion-record
      meta=(map @t @t)
      owner-ref=(unit @t)
  ==
+$  action
  $%  [%allocate-skiff sponsor-id=@p ship-type=ship-type owner-ref=(unit @t) meta=(map @t @t)]
      [%allocate-moon-skiff moon-id=@p parent-id=@p public-key-ref=(unit @t) custody=key-custody owner-ref=(unit @t) meta=(map @t @t)]
      [%mark-registered skiff-id=skiff-id public-key-ref=(unit @t)]
      [%mark-unregistered skiff-id=skiff-id]
      [%issue-challenge skiff-id=skiff-id challenge=@t expires-at=@da]
      [%claim-skiff skiff-id=skiff-id claimant=@t challenge-response=@t]
      [%attest-skiff skiff-id=skiff-id challenge=@t signature=@t claimed-key-ref=@t]
      [%revoke-skiff skiff-id=skiff-id]
      [%set-group-policy policy=group-policy]
      [%start-promotion skiff-id=skiff-id target-ship-ref=@p meta=(map @t @t)]
      [%finish-promotion skiff-id=skiff-id]
      [%abort-promotion skiff-id=skiff-id]
      [%publish-status skiff-id=skiff-id status=attestation-status message=(unit @t)]
      [%proxy-request request=proxy-request]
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

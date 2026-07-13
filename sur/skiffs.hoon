|%
+$  skiff-id  @ta
+$  group-id  @ta
+$  fleet-id  @tas
+$  ship-type  ?(%planet %moon)
+$  identity-source  ?(%hosted-record %native-moon %native-planet)
+$  key-custody  ?(%host-held %claimant-held %public-only)
+$  attestation-status  ?(%unclaimed %pending-attestation %active-hosted %restricted %promoting %running %revoked)
+$  ship-status  ?(%planned %booting %running %paused %stopped %failed)
+$  trust-mode  ?(%real-only %approved-sponsors %any-valid-attestation %manual %limited)
+$  promotion-status  ?(%idle %promoting %finished %aborted)
+$  policy-result  ?(%allowed %restricted %denied %needs-review)
+$  capability  ?(%group-write %artifact-create %profile-update %app-action)
+$  proxy-result  ?(%accepted %not-installed %denied %needs-review)
+$  auth-status  ?(%pending %verified %expired %revoked)
+$  delivery-status  ?(%queued %sent %failed)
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
+$  fleet-member
  $:  skiff-id=skiff-id
      ship=@p
      status=ship-status
      cache=@tas
      desks=(list desk)
      last-started=(unit @da)
      last-stopped=(unit @da)
      meta=(map @t @t)
  ==
+$  fleet
  $:  fleet-id=fleet-id
      title=@t
      members=(map skiff-id fleet-member)
      default-cache=@tas
      default-desks=(list desk)
      meta=(map @t @t)
  ==
+$  auth-record
  $:  email=@t
      skiff-id=skiff-id
      moon=(unit @p)
      code-hash=@ux
      issued-at=@da
      expires-at=@da
      status=auth-status
      delivery=delivery-status
      attempts=@ud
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
      ::  Theseus fleet orchestration.
      [%create-fleet fleet-id=fleet-id title=@t default-cache=@tas default-desks=(list desk) meta=(map @t @t)]
      [%add-fleet-member fleet-id=fleet-id skiff-id=skiff-id ship=@p cache=(unit @tas) desks=(list desk) meta=(map @t @t)]
      [%remove-fleet-member fleet-id=fleet-id skiff-id=skiff-id]
      [%boot-member fleet-id=fleet-id skiff-id=skiff-id]
      [%boot-moon-member fleet-id=fleet-id skiff-id=skiff-id pub=pass key=@]
      [%pause-member fleet-id=fleet-id skiff-id=skiff-id]
      [%unpause-member fleet-id=fleet-id skiff-id=skiff-id]
      [%kill-member fleet-id=fleet-id skiff-id=skiff-id]
      [%commit-member fleet-id=fleet-id skiff-id=skiff-id desk=desk]
      [%dojo-member fleet-id=fleet-id skiff-id=skiff-id command=@t]
      [%cache-fleet fleet-id=fleet-id]
      ::  Host-side signup/login state.  Email transport can subscribe to these
      ::  records and report delivery with %mark-auth-sent / %mark-auth-failed.
      [%request-login-code email=@t skiff-id=skiff-id code-hash=@ux expires-at=@da]
      [%verify-login-code email=@t code-hash=@ux]
      [%revoke-login email=@t]
      [%mark-auth-sent email=@t]
      [%mark-auth-failed email=@t]
  ==
+$  update
  $%  [%skiff-updated skiff=skiff]
      [%skiff-list skiffs=(list skiff)]
      [%group-policy-updated policy=group-policy]
      [%promotion-updated promotion=promotion-record]
      [%status-updated skiff-id=skiff-id status=attestation-status]
      [%fleet-updated fleet=fleet]
      [%fleet-list fleets=(list fleet)]
      [%auth-updated auth=auth-record]
  ==
+$  skiffs-state
  $:  skiffs=(map skiff-id skiff)
      groups=(map group-id group-policy)
      fleets=(map fleet-id fleet)
      auth=(map @t auth-record)
  ==
--

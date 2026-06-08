/-  skiffs
/+  default-agent, dbug
|%
+$  skiffs-action  action:skiffs
+$  skiffs-id  skiff-id:skiffs
+$  skiffs-group-id  group-id:skiffs
+$  skiffs-skiff  skiff:skiffs
+$  skiffs-group-policy  group-policy:skiffs
+$  skiffs-identity  identity:skiffs
+$  skiffs-key-custody  key-custody:skiffs
+$  skiffs-policy-result  policy-result:skiffs
+$  skiffs-attestation-status  attestation-status:skiffs
+$  skiffs-ship-type  ship-type:skiffs
+$  skiffs-promotion-status  promotion-status:skiffs
+$  proof-0
  $:  challenge=@t
      signature=@t
      claimed-key-ref=@t
      issued-at=@da
      expires-at=@da
      status=skiffs-attestation-status
  ==
+$  promotion-record-0
  $:  skiff-id=skiffs-id
      target-ship-ref=@p
      status=skiffs-promotion-status
      started-at=@da
      finished-at=(unit @da)
      meta=(map @t @t)
  ==
+$  skiff-0
  $:  skiff-id=skiffs-id
      sponsor-id=@p
      ship-type=skiffs-ship-type
      attestation=proof-0
      policy=group-policy:skiffs
      promotion=promotion-record-0
      meta=(map @t @t)
      owner-ref=(unit @t)
  ==
+$  state-0
  $:  %0
      skiffs=(map skiffs-id skiff-0)
      groups=(map skiffs-group-id skiffs-group-policy)
      next-seq=@ud
  ==
+$  state-1
  $:  %1
      skiffs=(map skiffs-id skiffs-skiff)
      groups=(map skiffs-group-id skiffs-group-policy)
      next-seq=@ud
  ==
+$  versioned-state
  $%  state-0
      state-1
  ==
+$  card  card:agent:gall
--
%-  agent:dbug
=|  state-1
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
::
++  on-init
  ^-  (quip card _this)
  [~ this(state [%1 ~ ~ 1])]
::
++  on-save
  !>(state)
::
++  on-load
  |=  old=vase
  ^-  (quip card _this)
  =+  !<(old-state=versioned-state old)
  ?-    -.old-state
      %1
    [~ this(state old-state)]
  ::
      %0
    =|  migrated=(map skiffs-id skiffs-skiff)
    =/  entries  ~(tap by skiffs.old-state)
    |-  ^-  (quip card _this)
    ?~  entries
      [~ this(state [%1 migrated groups.old-state next-seq.old-state])]
    =/  old-entry=skiff-0  +.i.entries
    =/  source  ?:(=(%moon ship-type.old-entry) %native-moon %hosted-record)
    =/  parent  ?:(=(%moon ship-type.old-entry) `sponsor-id.old-entry ~)
    =/  ident=skiffs-identity
      [ source=source
        native-ship=~
        parent-id=parent
        public-key-ref=~
        custody=%public-only
        registered=|
      ]
    =/  new-entry=skiffs-skiff
      [ skiff-id=skiff-id.old-entry
        sponsor-id=sponsor-id.old-entry
        ship-type=ship-type.old-entry
        identity=ident
        attestation=attestation.old-entry
        policy=policy.old-entry
        promotion=promotion.old-entry
        meta=meta.old-entry
        owner-ref=owner-ref.old-entry
      ]
    $(entries t.entries, migrated (~(put by migrated) skiff-id.old-entry new-entry))
  ==
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?>  (team:title [our src]:bowl)
  ?.  ?=(%skiffs-action mark)
    (on-poke:def mark vase)
  =+  |%
      ++  make-skiff-id
        |=  seq=@ud
        ^-  @ta
        `@ta`(cat 3 'skiff-' (scot %ud seq))
      ++  make-skiff
        |=  [sid=@ta sponsor=@p typ=?(%planet %moon) identity=skiffs-identity owner=(unit @t) meta=(map @t @t)]
        [ skiff-id=sid
          sponsor-id=sponsor
          ship-type=typ
          identity=identity
          attestation=[challenge='' signature='' claimed-key-ref='' issued-at=now.bowl expires-at=now.bowl status=%unclaimed]
          policy=[group-id=sid allowed-identity-classes=~ sponsor-allowlist=~ sponsor-denylist=~ approval-mode=%manual]
          promotion=[skiff-id=sid target-ship-ref=our.bowl status=%idle started-at=now.bowl finished-at=~ meta=~]
          meta=meta
          owner-ref=owner
        ]
      --
  =/  act=skiffs-action  !<(skiffs-action vase)
  ?-    -.act
      %allocate-skiff
    =/  sid  (make-skiff-id next-seq.state)
    =/  ident=skiffs-identity  [source=%hosted-record native-ship=~ parent-id=~ public-key-ref=~ custody=%public-only registered=|]
    =/  entry  (make-skiff sid sponsor-id.act ship-type.act ident owner-ref.act meta.act)
    [~ this(state state(skiffs (~(put by skiffs.state) sid entry), next-seq +(next-seq.state)))]
  ::
      %allocate-moon-skiff
    =/  sid  (make-skiff-id next-seq.state)
    =/  ident=skiffs-identity
      [ source=%native-moon
        native-ship=`moon-id.act
        parent-id=`parent-id.act
        public-key-ref=public-key-ref.act
        custody=custody.act
        registered=|
      ]
    =/  entry  (make-skiff sid parent-id.act %moon ident owner-ref.act meta.act)
    [~ this(state state(skiffs (~(put by skiffs.state) sid entry), next-seq +(next-seq.state)))]
  ::
      %mark-registered
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  ident  identity.entry(registered &, public-key-ref ?~(public-key-ref.act public-key-ref.identity.entry public-key-ref.act))
    =/  updated  entry(identity ident)
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %mark-unregistered
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  updated  entry(identity identity.entry(registered |))
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %issue-challenge
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  proof
      attestation.entry(challenge challenge.act, signature '', issued-at now.bowl, expires-at expires-at.act, status %pending-attestation)
    =/  updated  entry(attestation proof)
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %claim-skiff
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  updated  entry(owner-ref `claimant.act, attestation attestation.entry(status %pending-attestation))
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %attest-skiff
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    ?.  =(challenge.act challenge.attestation.entry)
      [~ this]
    ?.  (lth now.bowl expires-at.attestation.entry)
      [~ this]
    =/  updated  entry(attestation attestation.entry(challenge challenge.act, signature signature.act, claimed-key-ref claimed-key-ref.act, issued-at now.bowl, expires-at now.bowl, status %active-hosted))
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %revoke-skiff
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  updated  entry(attestation attestation.entry(status %revoked))
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %set-group-policy
    [~ this(state state(groups (~(put by groups.state) group-id.policy.act policy.act)))]
  ::
      %start-promotion
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  promo  promotion.entry(target-ship-ref target-ship-ref.act, status %promoting, started-at now.bowl, finished-at ~, meta meta.act)
    =/  updated  entry(promotion promo, attestation attestation.entry(status %promoting))
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %finish-promotion
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  updated  entry(promotion promotion.entry(status %finished, finished-at `now.bowl), attestation attestation.entry(status %running))
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %abort-promotion
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  updated  entry(promotion promotion.entry(status %aborted, finished-at `now.bowl), attestation attestation.entry(status %restricted))
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %publish-status
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found
      [~ this]
    =/  entry  u.found
    =/  updated  entry(attestation attestation.entry(status status.act))
    [~ this(state state(skiffs (~(put by skiffs.state) skiff-id.act updated)))]
  ::
      %proxy-request
    ::  Generic proxy requests are accepted only by app-specific shims.
    ::  The default is no response, as if the target app is not installed.
    [~ this]
  ==
::
++  on-watch  on-watch:def
++  on-leave  on-leave:def
++  on-peek
  |=  =path
  ^-  (unit (unit cage))
  =+  |%
      ++  skiff-json
        |=  entry=skiffs-skiff
        ^-  json
        %-  pairs:enjs:format
        :~  'skiffId'^s+(scot %tas skiff-id.entry)
            'sponsorId'^s+(scot %p sponsor-id.entry)
            'shipType'^s+(scot %tas ship-type.entry)
            'identitySource'^s+(scot %tas source.identity.entry)
            'nativeShip'^?~(native-ship.identity.entry ~ s+(scot %p u.native-ship.identity.entry))
            'parentId'^?~(parent-id.identity.entry ~ s+(scot %p u.parent-id.identity.entry))
            'publicKeyRef'^?~(public-key-ref.identity.entry ~ s+u.public-key-ref.identity.entry)
            'keyCustody'^s+(scot %tas custody.identity.entry)
            'registered'^b+registered.identity.entry
            'status'^s+(scot %tas status.attestation.entry)
            'challenge'^s+challenge.attestation.entry
            'claimedKeyRef'^s+claimed-key-ref.attestation.entry
            'attestationExpiresAt'^s+(scot %da expires-at.attestation.entry)
            'ownerRef'^?~(owner-ref.entry ~ s+u.owner-ref.entry)
            'promotionStatus'^s+(scot %tas status.promotion.entry)
            'targetShipRef'^s+(scot %p target-ship-ref.promotion.entry)
        ==
      ++  skiffs-json
        |=  entries=(list [skiffs-id skiffs-skiff])
        ^-  json
        a+(turn entries |=(entry=[skiffs-id skiffs-skiff] (skiff-json +.entry)))
      ++  group-json
        |=  policy=skiffs-group-policy
        ^-  json
        %-  pairs:enjs:format
        :~  'groupId'^s+(scot %tas group-id.policy)
            'approvalMode'^s+(scot %tas approval-mode.policy)
            'allowedIdentityClasses'^a+(turn allowed-identity-classes.policy |=(id=@t s+id))
            'sponsorAllowlist'^a+(turn sponsor-allowlist.policy |=(ship=@p s+(scot %p ship)))
            'sponsorDenylist'^a+(turn sponsor-denylist.policy |=(ship=@p s+(scot %p ship)))
        ==
      ++  groups-json
        |=  entries=(list [skiffs-group-id skiffs-group-policy])
        ^-  json
        a+(turn entries |=(entry=[skiffs-group-id skiffs-group-policy] (group-json +.entry)))
      ++  valid-status
        |=  status=skiffs-attestation-status
        ^-  ?
        ?|  =(%active-hosted status)
            =(%promoting status)
            =(%running status)
        ==
      ++  registered-enough
        |=  entry=skiffs-skiff
        ^-  ?
        ?.  =(%native-moon source.identity.entry)
          &
        registered.identity.entry
      ++  valid-entry
        |=  entry=skiffs-skiff
        ^-  ?
        &((valid-status status.attestation.entry) (registered-enough entry))
      ++  evaluate
        |=  [entry=skiffs-skiff policy=skiffs-group-policy]
        ^-  skiffs-policy-result
        ?:  (lien sponsor-denylist.policy |=(ship=@p =(ship sponsor-id.entry)))
          %denied
        ?-    approval-mode.policy
            %real-only  %denied
            %manual  %needs-review
            %limited  %restricted
            %any-valid-attestation
          ?.  (registered-enough entry)
            %needs-review
          ?+  status.attestation.entry  %needs-review
              %active-hosted  %allowed
              %promoting      %restricted
              %running        %allowed
              %restricted     %restricted
              %revoked        %denied
          ==
            %approved-sponsors
          ?.  (valid-entry entry)
            ?:(=(%revoked status.attestation.entry) %denied %needs-review)
          ?:  (lien sponsor-allowlist.policy |=(ship=@p =(ship sponsor-id.entry)))
            %allowed
          %needs-review
        ==
      ++  evaluation-json
        |=  [entry=skiffs-skiff policy=skiffs-group-policy result=skiffs-policy-result]
        ^-  json
        %-  pairs:enjs:format
        :~  'skiffId'^s+(scot %tas skiff-id.entry)
            'groupId'^s+(scot %tas group-id.policy)
            'result'^s+(scot %tas result)
            'approvalMode'^s+(scot %tas approval-mode.policy)
            'status'^s+(scot %tas status.attestation.entry)
            'sponsorId'^s+(scot %p sponsor-id.entry)
        ==
      ++  state-json
        ^-  json
        %-  pairs:enjs:format
        :~  'skiffs'^(skiffs-json ~(tap by skiffs.state))
            'groups'^(groups-json ~(tap by groups.state))
            'nextSeq'^s+(scot %ud next-seq.state)
        ==
      --
  ?+  path  (on-peek:def path)
      [%x %state ~]   ``noun+!>(state)
      [%x %state-json ~]  ``json+!>(state-json)
      [%x %skiffs ~]  ``noun+!>(~(tap by skiffs.state))
      [%x %skiffs-json ~]  ``json+!>((skiffs-json ~(tap by skiffs.state)))
      [%x %skiff @ ~]
    =/  found  (~(get by skiffs.state) `@ta`i.t.t.path)
    ?~  found
      ~
    ``noun+!>(u.found)
      [%x %skiff-json @ ~]
    =/  found  (~(get by skiffs.state) `@ta`i.t.t.path)
    ?~  found
      ~
    ``json+!>((skiff-json u.found))
      [%x %groups ~]  ``noun+!>(~(tap by groups.state))
      [%x %groups-json ~]  ``json+!>((groups-json ~(tap by groups.state)))
      [%x %group @ ~]
    =/  found  (~(get by groups.state) `@ta`i.t.t.path)
    ?~  found
      ~
    ``noun+!>(u.found)
      [%x %group-json @ ~]
    =/  found  (~(get by groups.state) `@ta`i.t.t.path)
    ?~  found
      ~
    ``json+!>((group-json u.found))
      [%x %evaluate @ @ ~]
    =/  skiff  (~(get by skiffs.state) `@ta`i.t.t.path)
    ?~  skiff
      ~
    =/  policy  (~(get by groups.state) `@ta`i.t.t.t.path)
    ?~  policy
      ~
    ``noun+!>((evaluate u.skiff u.policy))
      [%x %evaluate-json @ @ ~]
    =/  skiff  (~(get by skiffs.state) `@ta`i.t.t.path)
    ?~  skiff
      ~
    =/  policy  (~(get by groups.state) `@ta`i.t.t.t.path)
    ?~  policy
      ~
    =/  result  (evaluate u.skiff u.policy)
    ``json+!>((evaluation-json u.skiff u.policy result))
  ==
++  on-agent  on-agent:def
++  on-arvo   on-arvo:def
++  on-fail   on-fail:def
--

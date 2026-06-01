/-  skiffs
/+  default-agent, dbug
|%
+$  skiffs-action  action:skiffs
+$  skiffs-id  skiff-id:skiffs
+$  skiffs-group-id  group-id:skiffs
+$  skiffs-skiff  skiff:skiffs
+$  skiffs-group-policy  group-policy:skiffs
+$  state-0
  $:  %0
      skiffs=(map skiff-id:skiffs skiff:skiffs)
      groups=(map group-id:skiffs group-policy:skiffs)
      next-seq=@ud
  ==
+$  card  card:agent:gall
--
%-  agent:dbug
=|  state-0
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
::
++  on-init
  ^-  (quip card _this)
  [~ this(state [%0 ~ ~ 1])]
::
++  on-save
  !>(state)
::
++  on-load
  |=  old=vase
  ^-  (quip card _this)
  [~ this(state !<(state-0 old))]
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
        |=  [sid=@ta sponsor=@p typ=?(%planet %moon) owner=(unit @t) meta=(map @t @t)]
        [ skiff-id=sid
          sponsor-id=sponsor
          ship-type=typ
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
    =/  entry  (make-skiff sid sponsor-id.act ship-type.act owner-ref.act meta.act)
    [~ this(state state(skiffs (~(put by skiffs.state) sid entry), next-seq +(next-seq.state)))]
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
            'status'^s+(scot %tas status.attestation.entry)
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
  ==
++  on-agent  on-agent:def
++  on-arvo   on-arvo:def
++  on-fail   on-fail:def
--

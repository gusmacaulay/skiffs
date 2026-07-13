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
+$  skiffs-fleet-id  fleet-id:skiffs
+$  skiffs-fleet  fleet:skiffs
+$  skiffs-fleet-member  fleet-member:skiffs
+$  skiffs-ship-status  ship-status:skiffs
+$  skiffs-auth-record  auth-record:skiffs
+$  skiffs-auth-status  auth-status:skiffs
+$  skiffs-delivery-status  delivery-status:skiffs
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
+$  state-2
  $:  %2
      skiffs=(map skiffs-id skiffs-skiff)
      groups=(map skiffs-group-id skiffs-group-policy)
      fleets=(map skiffs-fleet-id skiffs-fleet)
      auth=(map @t skiffs-auth-record)
      next-seq=@ud
  ==
+$  versioned-state
  $%  state-0
      state-1
      state-2
  ==
+$  card  card:agent:gall
--
%-  agent:dbug
=|  state-2
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
::
++  on-init
  ^-  (quip card _this)
  [~ this(state [%2 ~ ~ ~ ~ 1])]
::
++  on-save
  !>(state)
::
++  on-load
  |=  old=vase
  ^-  (quip card _this)
  =+  !<(old-state=versioned-state old)
  ?-    -.old-state
      %2
    [~ this(state old-state)]
  ::
      %1
    [~ this(state [%2 skiffs.old-state groups.old-state ~ ~ next-seq.old-state])]
  ::
      %0
    =|  migrated=(map skiffs-id skiffs-skiff)
    =/  entries  ~(tap by skiffs.old-state)
    |-  ^-  (quip card _this)
    ?~  entries
      [~ this(state [%2 migrated groups.old-state ~ ~ next-seq.old-state])]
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
      ++  theseus-action-card
        |=  act=*
        ^-  card
        :*  %pass  /skiffs/theseus/action  %agent  [our.bowl %theseus]  %poke
            %theseus-action  !>(act)
        ==
      ++  theseus-events-card
        |=  evs=*
        ^-  card
        :*  %pass  /skiffs/theseus/events  %agent  [our.bowl %theseus]  %poke
            %theseus-events  !>(evs)
        ==
      ++  fleet-card
        |=  =skiffs-fleet
        ^-  card
        [%give %fact ~[/fleets] %skiffs-update !>([%fleet-updated skiffs-fleet])]
      ++  auth-card
        |=  =skiffs-auth-record
        ^-  card
        [%give %fact ~[/auth] %skiffs-update !>([%auth-updated skiffs-auth-record])]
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
      ++  get-fleet-member
        |=  [fid=skiffs-fleet-id sid=skiffs-id]
        ^-  (unit [flt=skiffs-fleet mem=skiffs-fleet-member])
        =/  f  (~(get by fleets.state) fid)
        ?~  f  ~
        =/  m  (~(get by members.u.f) sid)
        ?~  m  ~
        `[u.f u.m]
      ++  put-fleet-member
        |=  [flt=skiffs-fleet mem=skiffs-fleet-member]
        ^-  skiffs-fleet
        flt(members (~(put by members.flt) skiff-id.mem mem))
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
  ::
      %create-fleet
    =/  flt=skiffs-fleet
      [ fleet-id=fleet-id.act
        title=title.act
        members=~
        default-cache=default-cache.act
        default-desks=default-desks.act
        meta=meta.act
      ]
    :_  this(state state(fleets (~(put by fleets.state) fleet-id.act flt)))
    ~[(fleet-card flt)]
  ::
      %add-fleet-member
    =/  flt  (~(get by fleets.state) fleet-id.act)
    ?~  flt  [~ this]
    =/  cache=@tas  ?~(cache.act default-cache.u.flt u.cache.act)
    =/  mem=skiffs-fleet-member
      [ skiff-id=skiff-id.act
        ship=ship.act
        status=%planned
        cache=cache
        desks=desks.act
        last-started=~
        last-stopped=~
        meta=meta.act
      ]
    =/  updated  (put-fleet-member u.flt mem)
    :_  this(state state(fleets (~(put by fleets.state) fleet-id.act updated)))
    ~[(fleet-card updated)]
  ::
      %remove-fleet-member
    =/  flt  (~(get by fleets.state) fleet-id.act)
    ?~  flt  [~ this]
    =/  updated  u.flt(members (~(del by members.u.flt) skiff-id.act))
    :_  this(state state(fleets (~(put by fleets.state) fleet-id.act updated)))
    ~[(fleet-card updated)]
  ::
      %boot-member
    =/  got  (get-fleet-member fleet-id.act skiff-id.act)
    ?~  got  [~ this]
    =/  flt  flt.u.got
    =/  mem  mem.u.got
    =/  updated-mem  mem(status %booting, last-started `now.bowl)
    =/  updated  (put-fleet-member flt updated-mem)
    :_  this(state state(fleets (~(put by fleets.state) fleet-id.act updated)))
    :~  (theseus-action-card [%init-ship ship.mem cache.mem])
        (fleet-card updated)
    ==
  ::
      %boot-moon-member
    =/  got  (get-fleet-member fleet-id.act skiff-id.act)
    ?~  got  [~ this]
    =/  flt  flt.u.got
    =/  mem  mem.u.got
    =/  updated-mem  mem(status %booting, last-started `now.bowl)
    =/  updated  (put-fleet-member flt updated-mem)
    :_  this(state state(fleets (~(put by fleets.state) fleet-id.act updated)))
    :~  (theseus-action-card [%init-moon ship.mem cache.mem pub.act key.act])
        (fleet-card updated)
    ==
  ::
      %pause-member
    =/  got  (get-fleet-member fleet-id.act skiff-id.act)
    ?~  got  [~ this]
    =/  flt  flt.u.got
    =/  mem  mem.u.got
    =/  updated  (put-fleet-member flt mem(status %paused))
    :_  this(state state(fleets (~(put by fleets.state) fleet-id.act updated)))
    :~  (theseus-action-card [%pause-ships ~[ship.mem]])
        (fleet-card updated)
    ==
  ::
      %unpause-member
    =/  got  (get-fleet-member fleet-id.act skiff-id.act)
    ?~  got  [~ this]
    =/  flt  flt.u.got
    =/  mem  mem.u.got
    =/  updated  (put-fleet-member flt mem(status %running))
    :_  this(state state(fleets (~(put by fleets.state) fleet-id.act updated)))
    :~  (theseus-action-card [%unpause-ships ~[ship.mem]])
        (fleet-card updated)
    ==
  ::
      %kill-member
    =/  got  (get-fleet-member fleet-id.act skiff-id.act)
    ?~  got  [~ this]
    =/  flt  flt.u.got
    =/  mem  mem.u.got
    =/  updated  (put-fleet-member flt mem(status %stopped, last-stopped `now.bowl))
    :_  this(state state(fleets (~(put by fleets.state) fleet-id.act updated)))
    :~  (theseus-action-card [%kill-ships ~[ship.mem]])
        (fleet-card updated)
    ==
  ::
      %commit-member
    ::  Needs a local copy of the Theseus ++park helper or a stable cross-desk
    ::  import path.  Keep the action in the model, but do not emit yet.
    [~ this]
  ::
      %dojo-member
    ::  Same as %commit-member: modelled now, wired once helper code lands.
    [~ this]
  ::
      %cache-fleet
    =/  flt  (~(get by fleets.state) fleet-id.act)
    ?~  flt  [~ this]
    :_  this
    ~[(theseus-action-card [%cache fleet-id.act ~ default-desks.u.flt])]
  ::
      %request-login-code
    =/  found  (~(get by skiffs.state) skiff-id.act)
    ?~  found  [~ this]
    =/  auth-rec=skiffs-auth-record
      [ email=email.act
        skiff-id=skiff-id.act
        moon=native-ship.identity.u.found
        code-hash=code-hash.act
        issued-at=now.bowl
        expires-at=expires-at.act
        status=%pending
        delivery=%queued
        attempts=0
      ]
    :_  this(state state(auth (~(put by auth.state) email.act auth-rec)))
    ~[(auth-card auth-rec)]
  ::
      %verify-login-code
    =/  found  (~(get by auth.state) email.act)
    ?~  found  [~ this]
    ?.  =(code-hash.act code-hash.u.found)  [~ this]
    ?.  (lth now.bowl expires-at.u.found)  [~ this]
    =/  updated  u.found(status %verified, attempts +(attempts.u.found))
    :_  this(state state(auth (~(put by auth.state) email.act updated)))
    ~[(auth-card updated)]
  ::
      %revoke-login
    =/  found  (~(get by auth.state) email.act)
    ?~  found  [~ this]
    =/  updated  u.found(status %revoked)
    :_  this(state state(auth (~(put by auth.state) email.act updated)))
    ~[(auth-card updated)]
  ::
      %mark-auth-sent
    =/  found  (~(get by auth.state) email.act)
    ?~  found  [~ this]
    =/  updated  u.found(delivery %sent)
    :_  this(state state(auth (~(put by auth.state) email.act updated)))
    ~[(auth-card updated)]
  ::
      %mark-auth-failed
    =/  found  (~(get by auth.state) email.act)
    ?~  found  [~ this]
    =/  updated  u.found(delivery %failed)
    :_  this(state state(auth (~(put by auth.state) email.act updated)))
    ~[(auth-card updated)]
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
      ++  member-json
        |=  mem=skiffs-fleet-member
        ^-  json
        %-  pairs:enjs:format
        :~  'skiffId'^s+(scot %tas skiff-id.mem)
            'ship'^s+(scot %p ship.mem)
            'status'^s+(scot %tas status.mem)
            'cache'^s+(scot %tas cache.mem)
            'desks'^a+(turn desks.mem |=(dek=desk s+(scot %tas dek)))
            'lastStarted'^?~(last-started.mem ~ s+(scot %da u.last-started.mem))
            'lastStopped'^?~(last-stopped.mem ~ s+(scot %da u.last-stopped.mem))
        ==
      ++  fleet-json
        |=  flt=skiffs-fleet
        ^-  json
        %-  pairs:enjs:format
        :~  'fleetId'^s+(scot %tas fleet-id.flt)
            'title'^s+title.flt
            'defaultCache'^s+(scot %tas default-cache.flt)
            'defaultDesks'^a+(turn default-desks.flt |=(dek=desk s+(scot %tas dek)))
            'members'^a+(turn ~(tap by members.flt) |=(entry=[skiffs-id skiffs-fleet-member] (member-json +.entry)))
        ==
      ++  fleets-json
        |=  entries=(list [skiffs-fleet-id skiffs-fleet])
        ^-  json
        a+(turn entries |=(entry=[skiffs-fleet-id skiffs-fleet] (fleet-json +.entry)))
      ++  auth-json
        |=  rec=skiffs-auth-record
        ^-  json
        %-  pairs:enjs:format
        :~  'email'^s+email.rec
            'skiffId'^s+(scot %tas skiff-id.rec)
            'moon'^?~(moon.rec ~ s+(scot %p u.moon.rec))
            'status'^s+(scot %tas status.rec)
            'delivery'^s+(scot %tas delivery.rec)
            'issuedAt'^s+(scot %da issued-at.rec)
            'expiresAt'^s+(scot %da expires-at.rec)
            'attempts'^s+(scot %ud attempts.rec)
        ==
      ++  auths-json
        |=  entries=(list [@t skiffs-auth-record])
        ^-  json
        a+(turn entries |=(entry=[@t skiffs-auth-record] (auth-json +.entry)))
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
            'fleets'^(fleets-json ~(tap by fleets.state))
            'auth'^(auths-json ~(tap by auth.state))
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
      [%x %fleets ~]  ``noun+!>(~(tap by fleets.state))
      [%x %fleets-json ~]  ``json+!>((fleets-json ~(tap by fleets.state)))
      [%x %fleet @ ~]
    =/  found  (~(get by fleets.state) `@tas`i.t.t.path)
    ?~  found
      ~
    ``noun+!>(u.found)
      [%x %fleet-json @ ~]
    =/  found  (~(get by fleets.state) `@tas`i.t.t.path)
    ?~  found
      ~
    ``json+!>((fleet-json u.found))
      [%x %auth ~]  ``noun+!>(~(tap by auth.state))
      [%x %auth-json ~]  ``json+!>((auths-json ~(tap by auth.state)))
      [%x %auth @ ~]
    =/  found  (~(get by auth.state) `@t`i.t.t.path)
    ?~  found
      ~
    ``noun+!>(u.found)
      [%x %auth-record-json @ ~]
    =/  found  (~(get by auth.state) `@t`i.t.t.path)
    ?~  found
      ~
    ``json+!>((auth-json u.found))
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

/-  skiffs
/+  skeleton
|_  =bowl:gall
++  on-init
  `agent
::
++  on-save
  !>(~)
::
++  on-load
  |=  old-state=vase
  `agent
::
++  on-poke
  |=  cage
  `agent
::
++  on-watch
  |=  path
  `agent
::
++  on-leave
  |=  path
  `agent
::
++  on-peek
  |=  path
  `agent
::
++  on-agent
  |=  [wire sign]
  ^-  (quip card:agent:gall _agent)
  `agent
::
++  on-arvo
  |=  [wire sign]
  `agent
::
++  on-fail
  |=  [term tang]
  `agent

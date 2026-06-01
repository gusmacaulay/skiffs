/-  skiffs
/+  skeleton, dbug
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
  ~|  "unexpected poke to {<dap.bowl>} with mark {<p.cage>}"
  !!
::
++  on-watch
  |=  path
  ~|  "unexpected subscription to {<dap.bowl>} on path {<path>}"
  !!
::
++  on-leave
  |=  path
  `agent
::
++  on-peek
  |=  path
  ~|  "unexpected scry into {<dap.bowl>} on path {<path>}"
  !!
::
++  on-agent
  |=  [wire sign]
  ^-  (quip card:agent:gall _agent)
  `agent
::
++  on-arvo
  |=  [wire sign]
  ~|  "unexpected system response {<-.sign>} to {<dap.bowl>} on wire {<wire>}"
  !!
::
++  on-fail
  |=  [term tang]
  %-  (slog leaf+"error in {<dap.bowl>}" >term< tang)
  `agent

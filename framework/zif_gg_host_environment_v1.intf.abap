INTERFACE zif_gg_host_environment_v1 PUBLIC.

* Process-wide state an application needs before its programs run, such as
* database fixtures. The HTTP router discovers every implementation and calls
* setup once before the first program starts, so the host never names
* application classes. Setup runs again in a new ICF session, so it must keep
* what is already there; nothing tears it down. Implementations need a public
* constructor without mandatory parameters.

  METHODS setup.

ENDINTERFACE.

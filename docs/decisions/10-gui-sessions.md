# GUI sessions and the roll area

Controls, ALV trees and screen attributes are held in static state. Each GUI
session (a window in the shell, or a browser tab) gets its own copy of that
state, and the copy for the session a request comes from is put in place
before the request runs, like the roll area in SAP.

- The shell at `/` shows a rail of sessions, with each session in its own
  iframe, so pages keep their own styles, ids and scripts.
- Requests name their session in the `x-gg-window` header or the `gg_window`
  field; a request that names none belongs to the first session. A shell's
  first request asks for a new session, so browser tabs never share one; its
  other requests wait for the session's name.
- Each shell or browser tab has an id the host never uses again, and the
  last session of a shell stays open. The shell can reload its live screens
  by presenting its resume keys. The server keeps suspended sessions for
  five minutes and expires them on subsequent requests. Each shell page names
  itself, and a reloaded page that resumes the shell takes it over, so the
  suspension the old page sends late is ignored. A shell with no screen to
  resume, as after an error page, ends its sessions when it goes. A shell in the
  standalone preview starts afresh on reload because its runtime lives in
  the reloaded document.
- Browser Back in the shell invokes the active transaction's Back action
  while it is available. The HTTP host redirects ordinary browser form
  submissions to a GET view so reloading a result can display the live
  screen without reposting its action. Without the shell all browser tabs
  share the first session, so each program keeps a view of its own, which
  goes when the program ends.
- Programs started in a session end with it.
- Where the ICF service tree has other active services, the rail offers them
  under Services and opens each in an iframe of its own, listed beside the
  sessions. A service is no GUI session: its frame loads and navigates by
  itself, the host never hears of it, and a new session or a hash route goes
  to the GUI session that was on screen last. The tree is read through
  express-icf-shim, so a real SAP system and the browser preview offer none.
- The rail lists each session under the transaction on screen, which the host
  names in the `x-gg-transaction` header; the shell never guesses it from the
  URL, since CALL TRANSACTION, SUBMIT and Back change it without one.

Code: [framework/zcl_gg_host_windows.clas.abap](../../framework/zcl_gg_host_windows.clas.abap),
[framework/zcl_gg_shell.clas.abap](../../framework/zcl_gg_shell.clas.abap)

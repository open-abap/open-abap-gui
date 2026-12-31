REPORT zgg_ex_184.

* A FORM of another program, named as form(prog). The program does not exist,
* so IF FOUND skips the call.

DATA: gv_time TYPE p,
      gv_out  TYPE string.

START-OF-SELECTION.
  PERFORM format_time(zgg_ex_none) IF FOUND USING gv_time CHANGING gv_out.
  WRITE: / 'Result:', gv_out.

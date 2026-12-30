REPORT zgg_ex_282.

* A line of the list starts a transaction or a report; when that ends, the
* event goes on and the list is still there.
DATA gv_kind TYPE c LENGTH 12.
DATA gv_calls TYPE i.

TOP-OF-PAGE.
  WRITE / 'What to start'.

START-OF-SELECTION.
  gv_kind = 'transaction'.
  WRITE / 'Call a transaction'.
  HIDE gv_kind.
  gv_kind = 'report'.
  WRITE / 'Submit a report'.
  HIDE gv_kind.
  CLEAR gv_kind.

AT LINE-SELECTION.
  CASE gv_kind.
    WHEN 'transaction'.
      CALL TRANSACTION 'ZGG_EX_279' WITH AUTHORITY-CHECK.
      PERFORM returned.
    WHEN 'report'.
      SUBMIT zgg_ex_281 AND RETURN.
      PERFORM returned.
  ENDCASE.

FORM returned.
  gv_calls = gv_calls + 1.
  WRITE / |Back from the { gv_kind }, call { gv_calls }|.
ENDFORM.

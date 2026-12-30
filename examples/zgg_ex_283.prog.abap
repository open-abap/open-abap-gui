REPORT zgg_ex_283.

* A function module that does not exist ends the step with a runtime error,
* which names the function module.

PARAMETERS p_run AS CHECKBOX DEFAULT 'X'.

START-OF-SELECTION.
  CALL FUNCTION 'Z_GG_EX_NOT_THERE'.
  WRITE / 'Never reached'.

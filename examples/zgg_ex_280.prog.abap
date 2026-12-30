REPORT zgg_ex_280.

* Choosing a line opens the order on a screen; when the screen is left, the
* event goes on and the list is still there, with the line changed.
DATA gv_state TYPE c LENGTH 70.
DATA gv_vbeln TYPE n LENGTH 4.
DATA gv_code TYPE sy-ucomm.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_runs TYPE i.

START-OF-SELECTION.
  gv_runs = gv_runs + 1.
  gv_vbeln = 4711.
  DO 3 TIMES.
    WRITE: / gv_vbeln, 'open'.
    HIDE gv_vbeln.
    gv_vbeln = gv_vbeln + 1.
  ENDDO.
  CLEAR gv_vbeln.

AT LINE-SELECTION.
  gv_state = |Order { gv_vbeln }, run { gv_runs }|.
  CALL SCREEN 100.
  IF gv_code = 'RELEASE'.
    MESSAGE |Order { gv_vbeln } released| TYPE 'S'.
    MODIFY CURRENT LINE LINE FORMAT COLOR COL_POSITIVE.
  ELSE.
    WRITE / |Order { gv_vbeln } was only shown|.
  ENDIF.

MODULE status_0100 OUTPUT.
  SET PF-STATUS 'MAIN'.
  SET TITLEBAR 'MAIN'.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_code = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_code.
    WHEN 'RELEASE' OR 'CLOSE'.
      LEAVE TO SCREEN 0.
  ENDCASE.
ENDMODULE.

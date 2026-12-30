REPORT zgg_ex_279.

* A screen opens a list, whose events belong to the program: a line shows its
* details, a function counts, and Back returns to the screen.
DATA gv_state TYPE c LENGTH 70.
DATA gv_vbeln TYPE n LENGTH 4.
DATA gv_answer TYPE c LENGTH 1.
DATA gv_code TYPE sy-ucomm.
DATA gv_ok_code TYPE sy-ucomm.

TOP-OF-PAGE.
  WRITE / 'Orders of the week'.

AT LINE-SELECTION.
  IF gv_vbeln IS NOT INITIAL.
    WRITE / |Items of order { gv_vbeln }|.
    CLEAR gv_vbeln.
  ENDIF.

AT USER-COMMAND.
  CASE sy-ucomm.
    WHEN 'KEEP'.
      gv_state = |Left on level { sy-lsind }|.
      LEAVE LIST-PROCESSING.
    WHEN 'GOTO'.
      gv_state = 'The screen was started again'.
      LEAVE TO SCREEN 100.
  ENDCASE.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  SET PF-STATUS 'MAIN'.
  SET TITLEBAR 'MAIN'.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_code = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_code.
    WHEN 'LIST'.
      PERFORM write_orders.
    WHEN 'DELETE'.
      PERFORM ask USING 'Delete the orders?'.
      IF gv_answer = '1'.
        gv_state = 'Orders deleted'.
      ELSE.
        gv_state = 'Orders kept'.
      ENDIF.
    WHEN 'BACK'.
      LEAVE TO SCREEN 0.
  ENDCASE.
ENDMODULE.

FORM write_orders.
  LEAVE TO LIST-PROCESSING AND RETURN TO SCREEN 100.
  SET PF-STATUS 'ORDERS'.
  gv_vbeln = 4711.
  DO 3 TIMES.
    WRITE / gv_vbeln.
    HIDE gv_vbeln.
    gv_vbeln = gv_vbeln + 1.
  ENDDO.
  CLEAR gv_vbeln.
ENDFORM.

FORM ask USING iv_question TYPE clike.
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar              = 'Orders'
      text_question         = iv_question
      display_cancel_button = ' '
    IMPORTING
      answer                = gv_answer.
ENDFORM.

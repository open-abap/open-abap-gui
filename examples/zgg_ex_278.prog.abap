REPORT zgg_ex_278.

* A report stops at a popup and goes on behind it with the answer: on the
* selection screen, while it writes the list and in an event of the list.
PARAMETERS p_rows TYPE i DEFAULT 3.
PARAMETERS p_ask AS CHECKBOX DEFAULT 'X'.

DATA gv_answer TYPE c LENGTH 1.
DATA gv_name TYPE c LENGTH 10.
DATA gv_question TYPE c LENGTH 40.

AT SELECTION-SCREEN.
  IF p_rows > 10.
    PERFORM ask USING 'Many rows' 'Write more than ten rows?' ' '.
    IF gv_answer <> '1'.
      MESSAGE 'Enter fewer rows' TYPE 'E'.
    ENDIF.
  ENDIF.

START-OF-SELECTION.
  WRITE / 'Rows of the store'.
  IF p_ask = 'X'.
    PERFORM ask USING 'Prices' 'Write the rows with prices?' 'X'.
    IF gv_answer = 'A'.
      MESSAGE 'Cancelled' TYPE 'S'.
      LEAVE LIST-PROCESSING.
    ENDIF.
  ENDIF.
  DO p_rows TIMES.
    gv_name = |ROW { sy-index }|.
    WRITE / gv_name HOTSPOT ON.
    IF gv_answer = '1'.
      WRITE '10.00 EUR'.
    ENDIF.
    HIDE gv_name.
  ENDDO.

AT LINE-SELECTION.
  gv_question = |Show { gv_name }?|.
  PERFORM ask USING 'Details' gv_question ' '.
  IF gv_answer = '1'.
    WRITE / |Details of { gv_name }|.
  ELSE.
    MESSAGE |{ gv_name } stays closed| TYPE 'S'.
  ENDIF.

FORM ask USING iv_title TYPE clike
               iv_question TYPE clike
               iv_cancel TYPE clike.
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar              = iv_title
      text_question         = iv_question
      default_button        = '2'
      display_cancel_button = iv_cancel
    IMPORTING
      answer                = gv_answer.
ENDFORM.

REPORT zgg_ex_281.

* The user ticks lines and types into them; a function of the list reads the
* lines back, changes them and closes them for input.
DATA gv_mark TYPE c LENGTH 1.
DATA gv_vbeln TYPE n LENGTH 4.
DATA gv_name TYPE c LENGTH 10.
DATA gv_text TYPE c LENGTH 12.
DATA gv_line TYPE i.
DATA gv_count TYPE i.
DATA gv_field TYPE c LENGTH 30.
DATA gv_value TYPE c LENGTH 30.
DATA gv_total TYPE i.

START-OF-SELECTION.
  SET PF-STATUS 'ORDERS'.
  WRITE / 'Tick the orders to release'.
  DO 4 TIMES.
    gv_vbeln = 4710 + sy-index.
    gv_name = |Customer { sy-index }|.
    CLEAR gv_text.
    WRITE: / gv_mark AS CHECKBOX, gv_vbeln, gv_name COLOR COL_KEY, gv_text INPUT ON.
    HIDE gv_vbeln.
  ENDDO.
  gv_total = sy-linno.
  CLEAR gv_vbeln.

AT USER-COMMAND.
  CASE sy-ucomm.
    WHEN 'RELEASE'.
      PERFORM release.
    WHEN 'ALL'.
      PERFORM mark_all.
  ENDCASE.

AT LINE-SELECTION.
  GET CURSOR FIELD gv_field VALUE gv_value.
  IF sy-subrc = 0.
    MESSAGE |{ gv_field } = { gv_value } in line { sy-lilli }| TYPE 'S'.
  ELSE.
    MESSAGE |No field: { sy-lisel }| TYPE 'S'.
  ENDIF.

FORM release.
  CLEAR gv_count.
  PERFORM read_lines.
  MESSAGE |{ gv_count } orders released, the last is { gv_vbeln }| TYPE 'S'.
ENDFORM.

FORM read_lines.
  DO gv_total TIMES.
    gv_line = sy-index.
    PERFORM read_line.
  ENDDO.
ENDFORM.

FORM read_line.
  CLEAR: gv_mark, gv_text.
  READ LINE gv_line FIELD VALUE gv_mark gv_text.
  IF gv_mark = 'X'.
    gv_count = gv_count + 1.
    PERFORM close_line.
  ENDIF.
ENDFORM.

FORM close_line.
  IF gv_text IS INITIAL.
    gv_text = 'released'.
  ENDIF.
  CLEAR gv_mark.
  MODIFY LINE gv_line FIELD VALUE gv_mark gv_text.
  MODIFY LINE gv_line FIELD FORMAT gv_mark INPUT OFF.
  MODIFY LINE gv_line FIELD FORMAT gv_text INPUT OFF.
  MODIFY LINE gv_line FIELD FORMAT gv_text COLOR COL_POSITIVE.
ENDFORM.

FORM mark_all.
  gv_mark = 'X'.
  DO gv_total TIMES.
    MODIFY LINE sy-index FIELD VALUE gv_mark.
  ENDDO.
ENDFORM.

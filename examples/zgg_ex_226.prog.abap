REPORT zgg_ex_226.

* The bars of a splitter: the user drags them, and the program reads the sizes
* back. A bar can be locked or hidden, and the grid can be built anew.
DATA go_container TYPE REF TO cl_gui_custom_container.
DATA go_splitter TYPE REF TO cl_gui_splitter_container.
DATA go_text TYPE REF TO cl_gui_textedit.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_splitter IS INITIAL.
    go_container = NEW #( container_name = 'CC_MAIN' ).
    go_splitter = NEW #( parent  = go_container
                         rows    = 2
                         columns = 2 ).
    go_splitter->set_column_width( id    = 1
                                   width = 30 ).
    go_splitter->set_row_height( id     = 1
                                 height = 60 ).
    PERFORM add_text USING 1 1 'Top left'.
    PERFORM add_text USING 1 2 'Top right'.
    PERFORM add_text USING 2 1 'Bottom left'.
    PERFORM add_text USING 2 2 'Bottom right'.
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'SIZES'.
      PERFORM read_sizes.
    WHEN 'LOCK'.
      PERFORM lock_bars.
    WHEN 'PIXELS'.
      PERFORM use_pixels.
    WHEN 'REMOVE'.
      go_splitter->remove_control( row    = 1
                                   column = 1 ).
      gv_state = 'The first pane is empty'.
    WHEN 'GRID'.
      PERFORM new_grid.
  ENDCASE.
ENDMODULE.

FORM read_sizes.
  DATA lv_first TYPE i.
  DATA lv_second TYPE i.

  go_splitter->get_column_width( EXPORTING id     = 1
                                 IMPORTING result = lv_first ).
  go_splitter->get_row_height( EXPORTING id     = 1
                               IMPORTING result = lv_second ).
  gv_state = |Column 1: { lv_first }, row 1: { lv_second }|.
ENDFORM.

FORM lock_bars.
  DATA lv_flag TYPE i.
  DATA lv_result TYPE i.

  go_splitter->set_column_sash( EXPORTING id     = 1
                                          type   = cl_gui_splitter_container=>type_movable
                                          value  = cl_gui_splitter_container=>false
                                IMPORTING result = lv_result ).
  go_splitter->set_row_sash( EXPORTING id     = 1
                                       type   = cl_gui_splitter_container=>type_sashvisible
                                       value  = cl_gui_splitter_container=>false
                             IMPORTING result = lv_result ).
  go_splitter->get_column_sash( EXPORTING id     = 1
                                          type   = cl_gui_splitter_container=>type_movable
                                IMPORTING result = lv_flag ).
  go_splitter->get_row_sash( EXPORTING id     = 1
                                       type   = cl_gui_splitter_container=>type_sashvisible
                             IMPORTING result = lv_result ).
  gv_state = |Column bar movable: { lv_flag }, row bar visible: { lv_result }|.
ENDFORM.

FORM use_pixels.
  DATA lv_mode TYPE i.
  DATA lv_flag TYPE i.

  go_splitter->set_column_mode( cl_gui_splitter_container=>mode_absolute ).
  go_splitter->set_column_width( id    = 1
                                 width = 200 ).
  go_splitter->get_column_mode( IMPORTING result = lv_mode ).
  go_splitter->get_row_mode( IMPORTING result = lv_flag ).
  gv_state = |Column mode { lv_mode }, row mode { lv_flag }|.
ENDFORM.

FORM new_grid.
  DATA lv_rows TYPE i.
  DATA lv_columns TYPE i.

  go_splitter->set_grid( rows    = 1
                         columns = 3 ).
  PERFORM add_text USING 1 3 'Third column'.
  go_splitter->add_control( row     = 1
                            column  = 1
                            control = go_text ).
  go_splitter->get_rows( IMPORTING result = lv_rows ).
  go_splitter->get_columns( IMPORTING result = lv_columns ).
  gv_state = |{ lv_rows } row, { lv_columns } columns|.
ENDFORM.

FORM add_text USING pv_row TYPE i
                    pv_column TYPE i
                    pv_text TYPE clike.
  go_text = NEW #( parent = go_splitter->get_container( row    = pv_row
                                                        column = pv_column ) ).
  go_text->set_textstream( CONV string( pv_text ) ).
ENDFORM.

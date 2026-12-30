REPORT zgg_ex_259.

* A docking container takes a side of the window, and the screen gets the rest.
* It can float as a window of its own, and a second one shares the space.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS to_right.
    METHODS to_top.
    METHODS to_bottom.
    METHODS to_left.
    METHODS wider.
    METHODS float.
    METHODS redock.
    METHODS rename.
    METHODS second.
    METHODS toggle.
    METHODS millimetres.
    METHODS ask.

  PRIVATE SECTION.
    DATA mo_dock TYPE REF TO cl_gui_docking_container.
    DATA mo_second TYPE REF TO cl_gui_docking_container.
    DATA mo_notes TYPE REF TO cl_gui_textedit.
    DATA mo_log TYPE REF TO cl_gui_textedit.
    DATA mv_hidden TYPE abap_bool.

    METHODS move
      IMPORTING
        side TYPE i.
ENDCLASS.

DATA go_model TYPE REF TO lcl_model.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_model IS INITIAL.
    go_model = NEW #( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'RIGHT'.
      go_model->to_right( ).
    WHEN 'TOP'.
      go_model->to_top( ).
    WHEN 'BOTTOM'.
      go_model->to_bottom( ).
    WHEN 'LEFT'.
      go_model->to_left( ).
    WHEN 'WIDER'.
      go_model->wider( ).
    WHEN 'FLOAT'.
      go_model->float( ).
    WHEN 'REDOCK'.
      go_model->redock( ).
    WHEN 'CAPTION'.
      go_model->rename( ).
    WHEN 'SECOND'.
      go_model->second( ).
    WHEN 'HIDE'.
      go_model->toggle( ).
    WHEN 'METRIC'.
      go_model->millimetres( ).
    WHEN 'ASK'.
      go_model->ask( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_dock = NEW #( repid     = sy-repid
                     dynnr     = '0100'
                     side      = cl_gui_docking_container=>dock_at_left
                     extension = 220
                     caption   = 'Notes' ).
    mo_notes = NEW #( parent = mo_dock ).
    mo_notes->set_textstream( 'Docked notes' ).
    gv_state = 'Docked left with 220 pixels'.
  ENDMETHOD.

  METHOD move.
    mo_dock->dock_at( side ).
    ask( ).
  ENDMETHOD.

  METHOD to_right.
    move( cl_gui_docking_container=>dock_at_right ).
  ENDMETHOD.

  METHOD to_top.
    move( cl_gui_docking_container=>dock_at_top ).
  ENDMETHOD.

  METHOD to_bottom.
    move( cl_gui_docking_container=>dock_at_bottom ).
  ENDMETHOD.

  METHOD to_left.
    move( cl_gui_docking_container=>dock_at_left ).
  ENDMETHOD.

  METHOD wider.
    mo_dock->set_extension( 300 ).
    ask( ).
  ENDMETHOD.

  METHOD float.
    mo_dock->float( 1 ).
    ask( ).
  ENDMETHOD.

  METHOD redock.
    mo_dock->float( 0 ).
    ask( ).
  ENDMETHOD.

  METHOD rename.
    mo_dock->set_caption( 'Renamed notes' ).
    gv_state = 'Only a floating container shows its caption'.
  ENDMETHOD.

  METHOD second.
    IF mo_second IS BOUND.
      gv_state = 'Second container exists already'.
      RETURN.
    ENDIF.
    mo_second = NEW #( side  = cl_gui_docking_container=>dock_at_bottom
                       ratio = 25 ).
    mo_log = NEW #( parent = mo_second ).
    mo_log->set_textstream( 'A quarter of the window' ).
    gv_state = 'Second container at the bottom'.
  ENDMETHOD.

  METHOD toggle.
    mv_hidden = xsdbool( mv_hidden = abap_false ).
    mo_dock->set_visible( xsdbool( mv_hidden = abap_false ) ).
    gv_state = COND string( WHEN mv_hidden = abap_true THEN `Hidden` ELSE `Shown` ).
  ENDMETHOD.

  METHOD millimetres.
    IF mo_second IS BOUND.
      mo_second->free( ).
    ENDIF.
    mo_second = NEW #( side      = cl_gui_docking_container=>dock_at_right
                       extension = 50
                       metric    = cl_gui_control=>metric_mm ).
    mo_second->get_extension( IMPORTING extension = DATA(lv_pixels) ).
    gv_state = |50 millimetres are { lv_pixels } pixels|.
  ENDMETHOD.

  METHOD ask.
    DATA lv_side TYPE i.
    DATA lv_pixels TYPE i.
    DATA lv_second TYPE i.

    mo_dock->get_extension( IMPORTING extension = lv_pixels ).
    mo_dock->get_docking_side(
      RECEIVING
        docking_side = lv_side
      EXCEPTIONS
        not_docked   = 1 ).
    IF sy-subrc <> 0.
      gv_state = |Not docked, { lv_pixels } pixels|.
    ELSE.
      gv_state = |Side { lv_side }, { lv_pixels } pixels|.
    ENDIF.
    IF mo_second IS BOUND.
      mo_second->get_extension( IMPORTING extension = lv_second ).
      gv_state = |{ gv_state }, second { lv_second }|.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

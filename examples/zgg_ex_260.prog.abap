REPORT zgg_ex_260.

* The usual place of a docking container is next to a selection screen: it is
* created once in AT SELECTION-SCREEN OUTPUT and stays while the user works
* with the screen. The list has a container of its own.
PARAMETERS p_city TYPE c LENGTH 20 DEFAULT 'Berlin'.
PARAMETERS p_check AS CHECKBOX.

CLASS lcl_side DEFINITION.
  PUBLIC SECTION.
    METHODS show_help.
    METHODS show_summary.

  PRIVATE SECTION.
    DATA mo_dock TYPE REF TO cl_gui_docking_container.
    DATA mo_split TYPE REF TO cl_gui_splitter_container.
    DATA mo_toolbar TYPE REF TO cl_gui_toolbar.
    DATA mo_notes TYPE REF TO cl_gui_textedit.
    DATA mo_summary TYPE REF TO cl_gui_docking_container.
    DATA mo_text TYPE REF TO cl_gui_textedit.
    DATA mv_count TYPE i.

    METHODS on_function FOR EVENT function_selected OF cl_gui_toolbar
      IMPORTING fcode.
ENDCLASS.

CLASS lcl_side IMPLEMENTATION.
  METHOD show_help.
    DATA lt_events TYPE cntl_simple_events.

    IF mo_dock IS BOUND.
      RETURN.
    ENDIF.
    mo_dock = NEW #( repid     = sy-repid
                     dynnr     = '1000'
                     side      = cl_gui_docking_container=>dock_at_right
                     extension = 320 ).
    mo_split = NEW #( parent  = mo_dock
                      rows    = 2
                      columns = 1 ).
    mo_split->set_row_height( id     = 1
                              height = 10 ).
    mo_toolbar = NEW #( parent = mo_split->get_container( row    = 1
                                                          column = 1 ) ).
    mo_toolbar->add_button( fcode     = 'COUNT'
                            icon      = icon_set_sum
                            butn_type = cntb_btype_button
                            text      = 'Count' ).
    lt_events = VALUE #( ( eventid = cl_gui_toolbar=>m_id_function_selected ) ).
    mo_toolbar->set_registered_events( lt_events ).
    SET HANDLER on_function FOR mo_toolbar.
    mo_notes = NEW #( parent = mo_split->get_container( row    = 2
                                                        column = 1 ) ).
    mo_notes->set_textstream( 'Notes on the selection' ).
  ENDMETHOD.

  METHOD on_function.
    mv_count = mv_count + 1.
    mo_notes->set_textstream( |{ fcode } { mv_count }| ).
    MESSAGE |Function { fcode } number { mv_count }| TYPE 'S'.
  ENDMETHOD.

  METHOD show_summary.
    mo_summary = NEW #( repid = 'SAPMSSY0'
                        dynnr = '0120'
                        side  = cl_gui_docking_container=>dock_at_bottom
                        ratio = 30 ).
    mo_text = NEW #( parent = mo_summary ).
    mo_text->set_textstream( |Summary of { p_city }| ).
    mo_text->set_readonly_mode( cl_gui_textedit=>true ).
  ENDMETHOD.
ENDCLASS.

DATA go_side TYPE REF TO lcl_side.

INITIALIZATION.
  go_side = NEW #( ).

AT SELECTION-SCREEN OUTPUT.
  go_side->show_help( ).

AT SELECTION-SCREEN.
  IF p_city = 'NOWHERE'.
    MESSAGE 'Enter another city' TYPE 'E'.
  ENDIF.

START-OF-SELECTION.
  go_side->show_summary( ).
  DO 60 TIMES.
    WRITE: / 'Line', sy-index, p_city.
  ENDDO.

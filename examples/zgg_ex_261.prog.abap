REPORT zgg_ex_261.

* The lower grid follows the cursor of the upper one: a delayed event tells the
* program that the user stopped at another row. The lower one checks an entry
* as soon as it is changed.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS retitle.
    METHODS toolbar.
    METHODS command.
    METHODS list_events.
    METHODS arrange.
    METHODS load.
    METHODS drop.
    METHODS info.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_airline,
             carrid TYPE c LENGTH 3,
             name   TYPE c LENGTH 20,
             city   TYPE c LENGTH 15,
           END OF ty_airline.
    TYPES: BEGIN OF ty_flight,
             carrid TYPE c LENGTH 3,
             connid TYPE n LENGTH 4,
             seats  TYPE i,
             gate   TYPE c LENGTH 4,
           END OF ty_flight.
    DATA mt_airline TYPE STANDARD TABLE OF ty_airline WITH DEFAULT KEY.
    DATA mt_all TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
    DATA mt_flight TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
    DATA mo_split TYPE REF TO cl_gui_splitter_container.
    DATA mo_top TYPE REF TO cl_gui_alv_grid.
    DATA mo_bottom TYPE REF TO cl_gui_alv_grid.
    DATA mv_interactive TYPE abap_bool.
    DATA mv_log TYPE string.

    METHODS show_flights
      IMPORTING
        row TYPE i.

    METHODS catalog
      RETURNING
        VALUE(result) TYPE lvc_t_fcat.

    METHODS on_cell FOR EVENT delayed_callback OF cl_gui_alv_grid.
    METHODS on_rows FOR EVENT delayed_changed_sel_callback OF cl_gui_alv_grid.
    METHODS on_toolbar FOR EVENT toolbar OF cl_gui_alv_grid
      IMPORTING e_object e_interactive.
    METHODS on_command FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
    METHODS on_changed FOR EVENT data_changed OF cl_gui_alv_grid
      IMPORTING er_data_changed.
* The events of a grid do not run PAI and PBO; a function code does, and the
* fields of the screen show their new values.
    METHODS refresh_screen.

    METHODS on_top FOR EVENT print_top_of_list OF cl_gui_alv_grid.
    METHODS on_end FOR EVENT print_end_of_list OF cl_gui_alv_grid.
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
    WHEN 'TITLE'.
      go_model->retitle( ).
    WHEN 'TOOLS'.
      go_model->toolbar( ).
    WHEN 'COMMAND'.
      go_model->command( ).
    WHEN 'EVENTS'.
      go_model->list_events( ).
    WHEN 'LAYOUT'.
      go_model->arrange( ).
    WHEN 'LOAD'.
      go_model->load( ).
    WHEN 'DROP'.
      go_model->drop( ).
    WHEN 'INFO'.
      go_model->info( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_airline = VALUE #( ( carrid = 'AA' name = 'American Airlines' city = 'Dallas' )
                          ( carrid = 'LH' name = 'Lufthansa' city = 'Frankfurt' )
                          ( carrid = 'SQ' name = 'Singapore Airlines' city = 'Singapore' ) ).
    mt_all = VALUE #( ( carrid = 'AA' connid = 17 seats = 385 gate = 'A1' )
                      ( carrid = 'LH' connid = 400 seats = 280 gate = 'B2' )
                      ( carrid = 'LH' connid = 402 seats = 300 gate = 'B4' )
                      ( carrid = 'SQ' connid = 2 seats = 390 gate = 'C7' ) ).
    mo_split = NEW #( parent  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
                      rows    = 2
                      columns = 1 ).
    mo_top = NEW #( i_parent = mo_split->get_container( row    = 1
                                                        column = 1 ) ).
    SET HANDLER on_cell FOR mo_top.
    SET HANDLER on_rows FOR mo_top.
    SET HANDLER on_toolbar FOR mo_top.
    SET HANDLER on_command FOR mo_top.
    SET HANDLER on_top FOR mo_top.
    SET HANDLER on_end FOR mo_top.
    mo_top->register_delayed_event( cl_gui_alv_grid=>mc_evt_delayed_move_curr_cell ).
    mo_top->register_delayed_event( cl_gui_alv_grid=>mc_evt_delayed_change_select ).
    DATA(lt_catalog) = catalog( ).
    mo_top->set_table_for_first_display(
      EXPORTING
        is_variant      = VALUE #( report = 'ZGG_EX_261' )
        i_save          = 'A'
        is_layout       = VALUE #( grid_title = 'Airlines'
                                   sel_mode   = 'A' )
      CHANGING
        it_outtab       = mt_airline
        it_fieldcatalog = lt_catalog ).
    show_flights( 1 ).
  ENDMETHOD.

  METHOD catalog.
    result = VALUE #( ( fieldname = 'CARRID' coltext = 'Code' outputlen = 5 )
                      ( fieldname = 'NAME' coltext = 'Airline' outputlen = 20 )
                      ( fieldname = 'CITY' coltext = 'City' outputlen = 15 ) ).
  ENDMETHOD.

  METHOD show_flights.
    READ TABLE mt_airline INTO DATA(ls_airline) INDEX row.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    CLEAR mt_flight.
    LOOP AT mt_all INTO DATA(ls_flight) WHERE carrid = ls_airline-carrid.
      APPEND ls_flight TO mt_flight.
    ENDLOOP.
    IF mo_bottom IS BOUND.
      mo_bottom->set_gridtitle( |Flights of { ls_airline-name }| ).
      mo_bottom->refresh_table_display( ).
      RETURN.
    ENDIF.
    mo_bottom = NEW #( i_parent = mo_split->get_container( row    = 2
                                                           column = 1 ) ).
    SET HANDLER on_changed FOR mo_bottom.
    mo_bottom->register_edit_event( cl_gui_alv_grid=>mc_evt_modified ).
    mo_bottom->register_edit_event( cl_gui_alv_grid=>mc_evt_enter ).
    DATA(lt_catalog) = VALUE lvc_t_fcat( ( fieldname = 'CONNID' coltext = 'Flight' outputlen = 6 )
                                         ( fieldname = 'SEATS' coltext = 'Seats' outputlen = 8 edit = abap_true )
                                         ( fieldname = 'GATE' coltext = 'Gate' outputlen = 6 edit = abap_true ) ).
    mo_bottom->set_table_for_first_display(
      EXPORTING
        is_layout       = VALUE #( grid_title = |Flights of { ls_airline-name }|
                                   no_toolbar = abap_true )
      CHANGING
        it_outtab       = mt_flight
        it_fieldcatalog = lt_catalog ).
  ENDMETHOD.

  METHOD on_cell.
    mo_top->get_current_cell( IMPORTING e_row     = DATA(lv_row)
                                        es_col_id = DATA(ls_col) ).
    show_flights( lv_row ).
    gv_state = |Cursor in row { lv_row }, column { ls_col-fieldname }|.
    refresh_screen( ).
  ENDMETHOD.

  METHOD on_rows.
    mo_top->get_selected_rows( IMPORTING et_index_rows = DATA(lt_rows) ).
    gv_state = |{ lines( lt_rows ) } rows marked|.
    refresh_screen( ).
  ENDMETHOD.

  METHOD on_toolbar.
    IF e_interactive = abap_true.
      mv_interactive = abap_true.
    ENDIF.
    IF mv_interactive = abap_true.
      APPEND VALUE #( function  = 'COUNT'
                      icon      = icon_set_sum
                      text      = 'Count'
                      quickinfo = 'Count the rows' ) TO e_object->mt_toolbar.
    ENDIF.
  ENDMETHOD.

  METHOD on_command.
    gv_state = |{ e_ucomm }: { lines( mt_airline ) } airlines|.
    refresh_screen( ).
  ENDMETHOD.

  METHOD on_changed.
    LOOP AT er_data_changed->mt_good_cells INTO DATA(ls_cell).
      gv_state = |{ ls_cell-fieldname } of row { ls_cell-row_id } is now { ls_cell-value }|.
    ENDLOOP.
    refresh_screen( ).
  ENDMETHOD.

  METHOD refresh_screen.
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.

  METHOD on_top.
    mv_log = |{ mv_log } top|.
  ENDMETHOD.

  METHOD on_end.
    mv_log = |{ mv_log } end|.
  ENDMETHOD.

  METHOD retitle.
    mo_top->set_gridtitle( 'Members of the alliance' ).
    gv_state = 'The title is new'.
  ENDMETHOD.

  METHOD toolbar.
    mo_top->set_toolbar_interactive( ).
    gv_state = 'The toolbar was built again'.
  ENDMETHOD.

  METHOD command.
    mo_top->set_user_command( 'COUNT' ).
  ENDMETHOD.

  METHOD list_events.
    CLEAR mv_log.
    mo_top->list_processing_events( i_event_name = 'PRINT_TOP_OF_LIST' ).
    mo_top->list_processing_events( i_event_name = 'PRINT_END_OF_LIST' ).
    gv_state = |Events:{ mv_log }|.
  ENDMETHOD.

  METHOD arrange.
    DATA(lt_catalog) = catalog( ).
    lt_catalog[ fieldname = 'NAME' ]-no_out = abap_true.
    lt_catalog[ fieldname = 'CITY' ]-col_pos = 1.
    lt_catalog[ fieldname = 'CARRID' ]-col_pos = 2.
    mo_top->set_frontend_fieldcatalog( lt_catalog ).
    mo_top->set_sort_criteria( VALUE #( ( fieldname = 'CITY' spos = 1 down = abap_true ) ) ).
    mo_top->refresh_table_display( ).
    gv_state = 'Save it with the layout button'.
  ENDMETHOD.

  METHOD load.
    DATA(lo_variant) = NEW cl_alv_variant( it_fieldcatalog = catalog( ) ).
    lo_variant->get_variant_info_from_db(
      EXPORTING
        is_variant = VALUE #( report  = 'ZGG_EX_261'
                              variant = '/CITY' )
      IMPORTING
        et_fcat    = DATA(lt_catalog) ).
    gv_state = |{ lines( lo_variant->mt_sort ) } sort criteria:|.
    LOOP AT lt_catalog INTO DATA(ls_catalog) WHERE no_out IS INITIAL.
      gv_state = |{ gv_state } { ls_catalog-fieldname }|.
    ENDLOOP.
  ENDMETHOD.

  METHOD drop.
    DATA(lv_deleted) = NEW cl_alv_variant( )->delete_variants( VALUE #( ( report  = 'ZGG_EX_261'
                                                                          variant = '/CITY' ) ) ).
    gv_state = COND string( WHEN lv_deleted = abap_true THEN `Layout deleted` ELSE `There is no such layout` ).
  ENDMETHOD.

  METHOD info.
    mo_top->get_frontend_print( IMPORTING es_print = DATA(ls_print) ).
    gv_state = |Offline { cl_gui_alv_grid=>offline( ) }, print settings { COND string( WHEN ls_print IS INITIAL THEN `initial` ELSE `set` ) }|.
  ENDMETHOD.
ENDCLASS.

REPORT zgg_ex_257.

* The program checks what the user changed: it reads other cells of the row,
* fills cells that depend on them, locks cells, and logs errors and warnings.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS check.
    METHODS show_log.
    METHODS empty_log.
    METHODS quiet.
    METHODS show_table.
    METHODS refresh.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_flight,
             flight TYPE c LENGTH 10,
             seats  TYPE i,
             booked TYPE i,
             free   TYPE i,
             note   TYPE c LENGTH 20,
           END OF ty_flight.
    TYPES ty_flights TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.

    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mo_protocol TYPE REF TO cl_alv_changed_data_protocol.
    DATA mt_flights TYPE ty_flights.

    METHODS check_row
      IMPORTING
        protocol TYPE REF TO cl_alv_changed_data_protocol
        cell     TYPE lvc_s_modi.

    METHODS on_changed FOR EVENT data_changed OF cl_gui_alv_grid
      IMPORTING er_data_changed.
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
    WHEN 'CHECK'.
      go_model->check( ).
    WHEN 'LOG'.
      go_model->show_log( ).
    WHEN 'EMPTY'.
      go_model->empty_log( ).
    WHEN 'QUIET'.
      go_model->quiet( ).
    WHEN 'TABLE'.
      go_model->show_table( ).
    WHEN 'REFRESH'.
      go_model->refresh( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_fieldcat TYPE lvc_t_fcat.

    mt_flights = VALUE #( ( flight = 'LH 400' seats = 280 booked = 180 free = 100 )
                          ( flight = 'LH 402' seats = 150 booked = 150 free = 0 ) ).
    lt_fieldcat = VALUE #( ( fieldname = 'FLIGHT' coltext = 'Flight' key = abap_true outputlen = 10 )
                           ( fieldname = 'SEATS' coltext = 'Seats' outputlen = 8 inttype = 'I' )
                           ( fieldname = 'BOOKED' coltext = 'Booked' scrtext_l = 'Booked seats' edit = abap_true outputlen = 8 inttype = 'I' )
                           ( fieldname = 'FREE' coltext = 'Free' outputlen = 8 inttype = 'I' )
                           ( fieldname = 'NOTE' coltext = 'Note' edit = abap_true outputlen = 20 ) ).
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    SET HANDLER on_changed FOR mo_grid.
    mo_grid->set_table_for_first_display(
      EXPORTING
        is_layout       = VALUE #( no_toolbar = abap_true )
      CHANGING
        it_outtab       = mt_flights
        it_fieldcatalog = lt_fieldcat ).
  ENDMETHOD.

  METHOD on_changed.
    mo_protocol = er_data_changed.
    LOOP AT er_data_changed->mt_good_cells INTO DATA(ls_cell) WHERE fieldname = 'BOOKED'.
      check_row( protocol = er_data_changed
                 cell     = ls_cell ).
    ENDLOOP.
  ENDMETHOD.

  METHOD check_row.
    DATA lv_seats TYPE i.
    DATA lv_booked TYPE i.
    FIELD-SYMBOLS <lt_flights> TYPE ty_flights.

* The seats were not changed, but the protocol knows them as well.
    protocol->get_cell_value(
      EXPORTING
        i_row_id    = cell-row_id
        i_fieldname = 'SEATS'
      IMPORTING
        e_value     = lv_seats ).
    protocol->get_cell_value(
      EXPORTING
        i_row_id    = cell-row_id
        i_tabix     = cell-tabix
        i_fieldname = cell-fieldname
      IMPORTING
        e_value     = lv_booked ).
    IF lv_booked > lv_seats.
      protocol->add_protocol_entry( i_msgid     = '0K'
                                    i_msgty     = 'E'
                                    i_msgno     = '000'
                                    i_msgv1     = |Only { lv_seats } seats|
                                    i_fieldname = cell-fieldname
                                    i_row_id    = cell-row_id ).
      RETURN.
    ENDIF.
    protocol->modify_cell( i_row_id    = cell-row_id
                           i_fieldname = 'FREE'
                           i_value     = lv_seats - lv_booked ).
    IF lv_booked = lv_seats.
      protocol->add_protocol_entry( i_msgid     = '0K'
                                    i_msgty     = 'W'
                                    i_msgno     = '000'
                                    i_msgv1     = 'The flight is full'
                                    i_fieldname = cell-fieldname
                                    i_row_id    = cell-row_id ).
      protocol->modify_cell( i_tabix     = cell-tabix
                             i_fieldname = 'NOTE'
                             i_value     = 'Full' ).
      protocol->modify_style( i_row_id    = cell-row_id
                              i_fieldname = 'NOTE'
                              i_style     = cl_gui_alv_grid=>mc_style_disabled ).
    ENDIF.
* The changed rows with their new values.
    ASSIGN protocol->mp_mod_rows->* TO <lt_flights>.
    READ TABLE <lt_flights> INTO DATA(ls_flight) INDEX cell-tabix.
    gv_state = |{ ls_flight-flight }: { ls_flight-booked } booked, { ls_flight-free } free|.
  ENDMETHOD.

  METHOD check.
    CLEAR gv_state.
    mo_grid->check_changed_data( IMPORTING e_valid = DATA(lv_valid) ).
    gv_state = |{ gv_state } valid: { lv_valid }|.
  ENDMETHOD.

  METHOD show_log.
    IF mo_protocol IS BOUND.
      mo_protocol->display_protocol( i_optimize_columns = abap_true ).
    ENDIF.
  ENDMETHOD.

  METHOD empty_log.
    IF mo_protocol IS BOUND.
      mo_protocol->refresh_protocol( ).
      gv_state = |{ lines( mo_protocol->mt_protocol ) } messages|.
    ENDIF.
  ENDMETHOD.

  METHOD quiet.
    mo_grid->m_display_protocol = abap_false.
  ENDMETHOD.

  METHOD show_table.
    DATA(ls_flight) = mt_flights[ 1 ].
    gv_state = |{ ls_flight-booked }/{ ls_flight-free }/{ ls_flight-note }|.
  ENDMETHOD.

  METHOD refresh.
    mo_grid->refresh_table_display( ).
  ENDMETHOD.
ENDCLASS.

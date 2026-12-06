* A screen painted at the widest size the Screen Painter allows, 255 columns,
* with a custom control across its whole width that resizes in both
* directions, C_RESIZE_H and C_RESIZE_V, and may shrink to 20 columns,
* C_COLN_MIN. An ALV grid fills the control, its ten columns narrower than a
* window of 1128 pixels and wider than one of 760. The browser tests check that
* the page takes the width of the window, not the 2550 pixels of the design.
CLASS zcl_gg_integration_wide_grid DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_gg_report_v1.
    INTERFACES zif_gg_screen_provider_v1.
    INTERFACES zif_gg_transaction_v1.
    INTERFACES zif_gg_resumable_v1.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_flight,
             carrid   TYPE c LENGTH 3,
             carrname TYPE c LENGTH 20,
             connid   TYPE n LENGTH 4,
             seatsmax TYPE i,
             seatsocc TYPE i,
             cityfrom TYPE c LENGTH 20,
             cityto   TYPE c LENGTH 20,
             airpfrom TYPE c LENGTH 3,
             airpto   TYPE c LENGTH 3,
             distance TYPE i,
           END OF ty_flight.
    DATA gt_flights TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
    DATA gt_fieldcat TYPE lvc_t_fcat.
    DATA go_container TYPE REF TO cl_gui_custom_container.
    DATA go_grid TYPE REF TO cl_gui_alv_grid.

ENDCLASS.

CLASS zcl_gg_integration_wide_grid IMPLEMENTATION.

  METHOD zif_gg_transaction_v1~get_transaction.
    rs_transaction = VALUE #( tcode = 'ZGG_INT_WIDE' description = 'Integration wide grid' ).
  ENDMETHOD.

  METHOD zif_gg_report_v1~load_of_program.
    io_session->get_list( )->set_title( 'Wide grid' ).
  ENDMETHOD.

  METHOD zif_gg_report_v1~get_logical_database.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~get_list_processing.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~build_screen.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~initialization.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen_output.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen_on_field.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen_on_end_of.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen_on_block.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen_on_radio.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen_value_req.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen_help_req.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_selection_screen_on_exit.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~start_of_selection.
    gt_flights = VALUE #(
      ( carrid = 'LH' carrname = 'Lufthansa' connid = '0400' seatsmax = 280 seatsocc = 180
        cityfrom = 'Frankfurt' cityto = 'New York' airpfrom = 'FRA' airpto = 'JFK' distance = 6162 )
      ( carrid = 'UA' carrname = 'United Airlines' connid = '0941' seatsmax = 300 seatsocc = 210
        cityfrom = 'Frankfurt' cityto = 'San Francisco' airpfrom = 'FRA' airpto = 'SFO' distance = 9100 )
      ( carrid = 'AF' carrname = 'Air France' connid = '0010' seatsmax = 220 seatsocc = 160
        cityfrom = 'Paris' cityto = 'Rio de Janeiro' airpfrom = 'CDG' airpto = 'GIG' distance = 9165 ) ).
    io_session->get_dialog( )->call_screen(
      is_call         = VALUE #( screen = '0100' )
      is_continuation = VALUE #( id = 'AFTER_0100' ) ).
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_get.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~at_get_late.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_report_v1~end_of_selection.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_screen_provider_v1~get_initial_screen.
    rv_screen = '0100'.
  ENDMETHOD.

  METHOD zif_gg_screen_provider_v1~build_screens.
* 255 columns by 24 lines, in the pixel units of the converter: 10 a column,
* 26 a line. CC_MAIN starts in column 1 and runs to column 255.
    io_builder->begin_screen( VALUE #( number = '0100' title = 'Wide grid' next_screen = '0100' width = 2550 height = 644 ) ).
    io_builder->add_custom_control( VALUE #( control  = VALUE #( name = 'CC_MAIN' position = VALUE #( row = 10 column = 5 width = 2550 height = 416 ) )
                                             resizing = VALUE #( vertical = abap_true min_height = 130 horizontal = abap_true min_width = 200 ) ) ).
    io_builder->end_screen( ).
  ENDMETHOD.

  METHOD zif_gg_screen_provider_v1~build_flow_logic.
    io_builder->begin_screen( '0100' ).
    io_builder->begin_pbo( ).
    io_builder->add_module( VALUE #( name = 'STATUS_0100' ) ).
    io_builder->end_processing( ).
    io_builder->end_screen( ).
  ENDMETHOD.

  METHOD zif_gg_screen_provider_v1~initialization.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_screen_provider_v1~process_output_module.
    IF is_context-module <> 'STATUS_0100' OR go_container IS BOUND.
      RETURN.
    ENDIF.
    go_container = NEW #( container_name = 'CC_MAIN' ).
    go_grid = NEW #( i_parent = go_container ).
    gt_fieldcat = VALUE #(
      ( fieldname = 'CARRID' col_pos = 1 coltext = 'Airline' key = abap_true outputlen = 7 )
      ( fieldname = 'CARRNAME' col_pos = 2 coltext = 'Name' outputlen = 20 )
      ( fieldname = 'CONNID' col_pos = 3 coltext = 'Flight' outputlen = 6 )
      ( fieldname = 'SEATSMAX' col_pos = 4 coltext = 'Capacity' outputlen = 8 )
      ( fieldname = 'SEATSOCC' col_pos = 5 coltext = 'Occupied' outputlen = 8 )
      ( fieldname = 'CITYFROM' col_pos = 6 coltext = 'Departure city' outputlen = 20 )
      ( fieldname = 'CITYTO' col_pos = 7 coltext = 'Arrival city' outputlen = 20 )
      ( fieldname = 'AIRPFROM' col_pos = 8 coltext = 'From' outputlen = 4 )
      ( fieldname = 'AIRPTO' col_pos = 9 coltext = 'To' outputlen = 4 )
      ( fieldname = 'DISTANCE' col_pos = 10 coltext = 'Distance' outputlen = 8 ) ).
    go_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = gt_flights
        it_fieldcatalog = gt_fieldcat ).
  ENDMETHOD.

  METHOD zif_gg_screen_provider_v1~process_input_module.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_screen_provider_v1~process_on_value_request.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_screen_provider_v1~process_on_help_request.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_resumable_v1~resume.
    RETURN.
  ENDMETHOD.

ENDCLASS.

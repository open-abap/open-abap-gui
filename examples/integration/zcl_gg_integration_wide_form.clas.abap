* A screen painted 153 columns wide, 1530 pixels, with three framed groups of
* fields side by side and a pushbutton at its right edge. Nothing on it
* resizes: in a window narrower than the screen, the screen scrolls sideways
* with its layout intact. The browser tests check that.
CLASS zcl_gg_integration_wide_form DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_gg_dynpro_v1.
    INTERFACES zif_gg_transaction_v1.

ENDCLASS.

CLASS zcl_gg_integration_wide_form IMPLEMENTATION.

  METHOD zif_gg_transaction_v1~get_transaction.
    rs_transaction = VALUE #( tcode = 'ZGG_INT_WIDE_FORM' description = 'Integration wide form' ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~get_initial_screen.
    rv_screen = '0100'.
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~build_screens.
* In the pixel units of the converter: 10 a column, 26 a line.
    io_builder->begin_screen( VALUE #( number = '0100' title = 'Wide form' next_screen = '0100' width = 1530 height = 520 ) ).
    io_builder->add_box( VALUE #( control = VALUE #( name = 'FRAME_CARRIER' position = VALUE #( row = 10 column = 5 width = 490 height = 208 ) ) text = 'Carrier' ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'LBL_CARRID' position = VALUE #( row = 62 column = 25 width = 120 height = 26 ) ) text = 'Airline' ) ).
    io_builder->add_input_field( VALUE #( control = VALUE #( name = 'P_CARRID' position = VALUE #( row = 62 column = 165 width = 300 height = 26 ) ) data_type = VALUE #( typ = 'C' length = 3 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'LBL_CONNID' position = VALUE #( row = 114 column = 25 width = 120 height = 26 ) ) text = 'Flight' ) ).
    io_builder->add_input_field( VALUE #( control = VALUE #( name = 'P_CONNID' position = VALUE #( row = 114 column = 165 width = 300 height = 26 ) ) data_type = VALUE #( typ = 'N' length = 4 ) ) ).

    io_builder->add_box( VALUE #( control = VALUE #( name = 'FRAME_ROUTE' position = VALUE #( row = 10 column = 515 width = 490 height = 208 ) ) text = 'Route' ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'LBL_FROM' position = VALUE #( row = 62 column = 535 width = 120 height = 26 ) ) text = 'From' ) ).
    io_builder->add_input_field( VALUE #( control = VALUE #( name = 'P_FROM' position = VALUE #( row = 62 column = 675 width = 300 height = 26 ) ) data_type = VALUE #( typ = 'C' length = 20 ) ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'LBL_TO' position = VALUE #( row = 114 column = 535 width = 120 height = 26 ) ) text = 'To' ) ).
    io_builder->add_input_field( VALUE #( control = VALUE #( name = 'P_TO' position = VALUE #( row = 114 column = 675 width = 300 height = 26 ) ) data_type = VALUE #( typ = 'C' length = 20 ) ) ).

    io_builder->add_box( VALUE #( control = VALUE #( name = 'FRAME_SEATS' position = VALUE #( row = 10 column = 1025 width = 500 height = 208 ) ) text = 'Seats' ) ).
    io_builder->add_text( VALUE #( control = VALUE #( name = 'LBL_MAX' position = VALUE #( row = 62 column = 1045 width = 120 height = 26 ) ) text = 'Capacity' ) ).
    io_builder->add_input_field( VALUE #( control = VALUE #( name = 'P_MAX' position = VALUE #( row = 62 column = 1185 width = 150 height = 26 ) ) data_type = VALUE #( typ = 'C' length = 10 ) ) ).
    io_builder->add_pushbutton( VALUE #( control = VALUE #( name = 'BTN_FAR_RIGHT' position = VALUE #( row = 166 column = 1365 width = 150 height = 26 ) ) text = 'Far right' ucomm = 'FAR' ) ).

* Lines below the groups, so the screen is taller than a short window too.
    io_builder->add_text( VALUE #( control = VALUE #( name = 'LBL_NOTE' position = VALUE #( row = 478 column = 5 width = 300 height = 26 ) ) text = 'End of screen' ) ).
    io_builder->end_screen( ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~build_flow_logic.
    io_builder->begin_screen( '0100' ).
    io_builder->begin_pai( ).
    io_builder->add_module( VALUE #( name = 'PAI_0100' ) ).
    io_builder->end_processing( ).
    io_builder->end_screen( ).
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~initialization.
    INSERT VALUE #( name = 'P_CARRID' ) INTO TABLE ct_values.
    INSERT VALUE #( name = 'P_CONNID' ) INTO TABLE ct_values.
    INSERT VALUE #( name = 'P_FROM' ) INTO TABLE ct_values.
    INSERT VALUE #( name = 'P_TO' ) INTO TABLE ct_values.
    INSERT VALUE #( name = 'P_MAX' ) INTO TABLE ct_values.
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~process_output_module.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~process_input_module.
    IF is_context-ucomm = 'FAR'.
      ct_values[ name = 'P_MAX' ]-value = 'PRESSED'.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~process_on_value_request.
    RETURN.
  ENDMETHOD.

  METHOD zif_gg_dynpro_v1~process_on_help_request.
    RETURN.
  ENDMETHOD.

ENDCLASS.

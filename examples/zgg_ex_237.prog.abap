REPORT zgg_ex_237.

* What one column of a SALV table can be: a key, icons, check boxes, push
* buttons or hotspots, with its own texts, color, alignment and number format.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS key.
    METHODS icons.
    METHODS checkbox.
    METHODS button.
    METHODS link.
    METHODS color.
    METHODS texts.
    METHODS alignment.
    METHODS numbers.
    METHODS mask.
    METHODS hide.
    METHODS text_field.
    METHODS info.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_flight,
             carrier TYPE c LENGTH 3,
             city    TYPE c LENGTH 12,
             state   TYPE c LENGTH 4,
             sign    TYPE c LENGTH 1,
             booked  TYPE c LENGTH 1,
             seats   TYPE i,
             price   TYPE p LENGTH 8 DECIMALS 2,
             number  TYPE n LENGTH 6,
             code    TYPE c LENGTH 6,
             airline TYPE c LENGTH 20,
           END OF ty_flight.
    DATA mt_flight TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.

    METHODS column
      IMPORTING
        iv_name       TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE REF TO cl_salv_column_table.
    METHODS on_link
      FOR EVENT link_click OF cl_salv_events_table
      IMPORTING row column.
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
    WHEN 'KEY'.
      go_model->key( ).
    WHEN 'ICON'.
      go_model->icons( ).
    WHEN 'CHECK'.
      go_model->checkbox( ).
    WHEN 'BUTTON'.
      go_model->button( ).
    WHEN 'LINK'.
      go_model->link( ).
    WHEN 'COLOR'.
      go_model->color( ).
    WHEN 'TEXT'.
      go_model->texts( ).
    WHEN 'ALIGN'.
      go_model->alignment( ).
    WHEN 'NUMBER'.
      go_model->numbers( ).
    WHEN 'MASK'.
      go_model->mask( ).
    WHEN 'HIDE'.
      go_model->hide( ).
    WHEN 'FIELD'.
      go_model->text_field( ).
    WHEN 'INFO'.
      go_model->info( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_flight = VALUE #(
      ( carrier = 'LH' city = 'Frankfurt' state = '@08@' sign = '+' booked = 'X' seats = 120 price = '430.50' number = '000400' code = 'FRAJFK' airline = 'Lufthansa' )
      ( carrier = 'AA' city = 'New York' state = '@0A@' sign = '-' seats = 0 price = '-20.25' number = '000017' code = 'JFKSFO' airline = 'American Airlines' ) ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
          IMPORTING
            r_salv_table = mo_alv
          CHANGING
            t_table      = mt_flight ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.
    LOOP AT mo_alv->get_columns( )->get( ) INTO DATA(ls_column).
      ls_column-r_column->set_medium_text( to_mixed( ls_column-columnname ) ).
    ENDLOOP.
    SET HANDLER on_link FOR mo_alv->get_event( ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD column.
    TRY.
        result ?= mo_alv->get_columns( )->get_column( iv_name ).
      CATCH cx_salv_not_found.
        gv_state = |No column { iv_name }|.
    ENDTRY.
  ENDMETHOD.

  METHOD key.
    column( 'CARRIER' )->set_key( ).
    column( 'CARRIER' )->set_key_presence_required( ).
    mo_alv->refresh( ).
    gv_state = |Key: { column( 'CARRIER' )->is_key( ) }, must stay: { column( 'CARRIER' )->is_key_presence_required( ) }|.
  ENDMETHOD.

  METHOD icons.
    column( 'STATE' )->set_icon( ).
    column( 'SIGN' )->set_symbol( ).
    mo_alv->refresh( ).
    gv_state = |Icon: { column( 'STATE' )->is_icon( ) }, symbol: { column( 'SIGN' )->is_symbol( ) }|.
  ENDMETHOD.

  METHOD checkbox.
    column( 'BOOKED' )->set_cell_type( if_salv_c_cell_type=>checkbox_hotspot ).
    mo_alv->refresh( ).
    gv_state = |Cell type { column( 'BOOKED' )->get_cell_type( ) }|.
  ENDMETHOD.

  METHOD button.
    column( 'CITY' )->set_cell_type( if_salv_c_cell_type=>button ).
    mo_alv->refresh( ).
    gv_state = |Cell type { column( 'CITY' )->get_cell_type( ) }|.
  ENDMETHOD.

  METHOD link.
    column( 'CARRIER' )->set_cell_type( if_salv_c_cell_type=>hotspot ).
    mo_alv->refresh( ).
    gv_state = |Cell type { column( 'CARRIER' )->get_cell_type( ) }|.
  ENDMETHOD.

  METHOD color.
    column( 'SEATS' )->set_color( VALUE #( col = 3 int = 1 ) ).
    mo_alv->refresh( ).
    gv_state = |Color { column( 'SEATS' )->get_color( )-col }|.
  ENDMETHOD.

  METHOD texts.
    column( 'SEATS' )->set_short_text( 'Seats' ).
    column( 'SEATS' )->set_medium_text( 'Free seats' ).
    column( 'SEATS' )->set_long_text( 'Free seats in all classes' ).
    column( 'SEATS' )->set_fixed_header_text( 'S' ).
    column( 'SEATS' )->set_tooltip( 'Seats that can be booked' ).
    mo_alv->refresh( ).
    gv_state = |{ column( 'SEATS' )->get_short_text( ) }, { column( 'SEATS' )->get_medium_text( ) }, { column( 'SEATS' )->get_long_text( ) }|.
  ENDMETHOD.

  METHOD alignment.
    column( 'CITY' )->set_alignment( if_salv_c_alignment=>centered ).
    column( 'CITY' )->set_output_length( 30 ).
    mo_alv->refresh( ).
    gv_state = |Alignment { column( 'CITY' )->get_alignment( ) }, length { column( 'CITY' )->get_output_length( ) }|.
  ENDMETHOD.

  METHOD numbers.
    column( 'SEATS' )->set_zero( abap_false ).
    column( 'PRICE' )->set_sign( abap_false ).
    column( 'PRICE' )->set_decimals( '1' ).
    column( 'NUMBER' )->set_leading_zero( ).
    mo_alv->refresh( ).
    gv_state = |Zero: { COND #( WHEN column( 'SEATS' )->is_zero( ) = abap_true THEN `yes` ELSE `no` ) }, sign: {
               COND #( WHEN column( 'PRICE' )->has_sign( ) = abap_true THEN `yes` ELSE `no` ) }, leading zeros: {
               COND #( WHEN column( 'NUMBER' )->has_leading_zero( ) = abap_true THEN `yes` ELSE `no` ) }|.
  ENDMETHOD.

  METHOD mask.
    column( 'CODE' )->set_edit_mask( '___-___' ).
    mo_alv->refresh( ).
    gv_state = |Edit mask { column( 'CODE' )->get_edit_mask( ) }|.
  ENDMETHOD.

  METHOD hide.
    column( 'CITY' )->set_visible( abap_false ).
    column( 'SIGN' )->set_technical( ).
    mo_alv->refresh( ).
    gv_state = |City visible: { COND #( WHEN column( 'CITY' )->is_visible( ) = abap_true THEN `yes` ELSE `no` )
               }, sign technical: { column( 'SIGN' )->is_technical( ) }|.
  ENDMETHOD.

  METHOD text_field.
    TRY.
        column( 'CARRIER' )->set_text_column( 'AIRLINE' ).
        mo_alv->refresh( ).
        gv_state = |Text of the carrier in { column( 'CARRIER' )->get_text_column( ) }|.
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'No such column'.
    ENDTRY.
  ENDMETHOD.

  METHOD info.
    gv_state = |Price: { column( 'PRICE' )->get_ddic_datatype( ) } { column( 'PRICE' )->get_ddic_inttype( ) } {
               column( 'PRICE' )->get_ddic_decimals( ) }; number: { column( 'NUMBER' )->get_ddic_datatype( ) } { column( 'NUMBER' )->get_ddic_outputlen( ) }|.
  ENDMETHOD.

  METHOD on_link.
    gv_state = |Link { column } in row { row }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.
ENDCLASS.

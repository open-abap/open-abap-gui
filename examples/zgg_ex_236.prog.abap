REPORT zgg_ex_236.

* What the columns object of a SALV table sets for the whole list: the order and
* width of columns, and the columns that carry colors, lights, cell types,
* links and counts for the rows.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS move.
    METHODS optimize.
    METHODS colors.
    METHODS lights.
    METHODS leds.
    METHODS cell_types.
    METHODS links.
    METHODS count_lines.
    METHODS headings.
    METHODS keys.
    METHODS info.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_partner,
             id      TYPE c LENGTH 6,
             name    TYPE c LENGTH 20,
             country TYPE c LENGTH 2,
             orders  TYPE i,
             lines   TYPE i,
             status  TYPE c LENGTH 1,
             color   TYPE lvc_t_scol,
             types   TYPE salv_t_int4_column,
             links   TYPE salv_t_int4_column,
           END OF ty_partner.
    DATA mt_partner TYPE STANDARD TABLE OF ty_partner WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.
    DATA mo_columns TYPE REF TO cl_salv_columns_table.

    METHODS set_lights
      IMPORTING
        iv_condensed TYPE abap_bool.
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
    WHEN 'POS'.
      go_model->move( ).
    WHEN 'OPT'.
      go_model->optimize( ).
    WHEN 'COLOR'.
      go_model->colors( ).
    WHEN 'LIGHT'.
      go_model->lights( ).
    WHEN 'LED'.
      go_model->leds( ).
    WHEN 'TYPES'.
      go_model->cell_types( ).
    WHEN 'LINKS'.
      go_model->links( ).
    WHEN 'COUNT'.
      go_model->count_lines( ).
    WHEN 'HEAD'.
      go_model->headings( ).
    WHEN 'KEY'.
      go_model->keys( ).
    WHEN 'INFO'.
      go_model->info( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_partner = VALUE #(
      ( id = 'P-1' name = 'Northwind' country = 'DK' orders = 12 lines = 40 status = '3'
        color = VALUE #( ( fname = 'ORDERS' color = VALUE #( col = 5 ) ) )
        types = VALUE #( ( columnname = 'NAME' value = if_salv_c_cell_type=>button ) )
        links = VALUE #( ( columnname = 'NAME' value = 1 ) ) )
      ( id = 'P-2' name = 'Contoso' country = 'US' orders = 3 lines = 9 status = '2'
        types = VALUE #( ( columnname = 'NAME' value = if_salv_c_cell_type=>hotspot ) )
        links = VALUE #( ( columnname = 'NAME' value = 2 ) ) )
      ( id = 'P-3' name = 'Fabrikam' country = 'DE' orders = 0 lines = 0 status = '1'
        color = VALUE #( ( color = VALUE #( col = 6 ) ) ) ) ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
          IMPORTING
            r_salv_table = mo_alv
          CHANGING
            t_table      = mt_partner ).
        mo_columns = mo_alv->get_columns( ).
        CAST cl_salv_column_table( mo_columns->get_column( 'ID' ) )->set_key( ).
        mo_columns->get_column( 'ID' )->set_medium_text( 'Partner' ).
        mo_columns->get_column( 'NAME' )->set_medium_text( 'Name' ).
        mo_columns->get_column( 'COUNTRY' )->set_medium_text( 'Country' ).
        mo_columns->get_column( 'ORDERS' )->set_medium_text( 'Orders' ).
        mo_columns->get_column( 'LINES' )->set_visible( abap_false ).
        mo_columns->get_column( 'STATUS' )->set_technical( ).
      CATCH cx_salv_msg cx_salv_not_found.
        RETURN.
    ENDTRY.
    SET HANDLER on_link FOR mo_alv->get_event( ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD move.
    mo_columns->set_column_position( columnname = 'COUNTRY'
                                     position   = 1 ).
    mo_alv->refresh( ).
    TRY.
        gv_state = |Country { mo_columns->get_column_position( 'COUNTRY' ) }, partner { mo_columns->get_column_position( 'ID' ) }|.
      CATCH cx_salv_not_found.
        gv_state = 'No such column'.
    ENDTRY.
  ENDMETHOD.

  METHOD optimize.
    mo_columns->set_optimize( ).
    mo_alv->refresh( ).
    gv_state = |Optimized: { mo_columns->is_optimized( ) }|.
  ENDMETHOD.

  METHOD colors.
    mo_columns->set_color_column( 'COLOR' ).
    mo_alv->refresh( ).
    gv_state = |Colors from { mo_columns->get_color_column( ) }|.
  ENDMETHOD.

  METHOD lights.
    set_lights( abap_false ).
  ENDMETHOD.

  METHOD leds.
    set_lights( abap_true ).
  ENDMETHOD.

  METHOD set_lights.
    DATA lv_condensed TYPE abap_bool.

    mo_columns->set_exception_column( value     = 'STATUS'
                                      condensed = iv_condensed ).
    TRY.
        mo_alv->get_functional_settings( )->get_tooltips( )->add_tooltip(
          type    = cl_salv_tooltip=>c_type_exception
          value   = '1'
          tooltip = 'Blocked' ).
      CATCH cx_salv_existing.
        gv_state = 'The quick info is there already'.
    ENDTRY.
    mo_alv->refresh( ).
    mo_columns->get_exception_settings( IMPORTING condensed = lv_condensed ).
    gv_state = |Lights from { mo_columns->get_exception_column( ) }, condensed: { COND #( WHEN lv_condensed = abap_true THEN `yes` ELSE `no` ) }|.
  ENDMETHOD.

  METHOD cell_types.
    TRY.
        mo_columns->set_cell_type_column( 'TYPES' ).
        mo_alv->refresh( ).
        gv_state = |Cell types from { mo_columns->get_cell_type_column( ) }|.
      CATCH cx_salv_data_error.
        gv_state = 'No column of cell types'.
    ENDTRY.
  ENDMETHOD.

  METHOD links.
    DATA lo_links TYPE REF TO cl_salv_hyperlinks.

    lo_links = mo_alv->get_functional_settings( )->get_hyperlinks( ).
    TRY.
        lo_links->add_hyperlink( handle    = 1
                                 hyperlink = 'https://example.com/northwind' ).
        lo_links->add_hyperlink( handle    = 2
                                 hyperlink = 'https://example.com/contoso' ).
        mo_columns->set_hyperlink_entry_column( 'LINKS' ).
        mo_alv->refresh( ).
        gv_state = |{ lo_links->get_count( ) } links from { mo_columns->get_hyperlink_entry_column( ) }|.
      CATCH cx_salv_existing cx_salv_data_error.
        gv_state = 'The links are there already'.
    ENDTRY.
  ENDMETHOD.

  METHOD count_lines.
    mo_columns->set_count_column( 'LINES' ).
    TRY.
        mo_columns->get_column( 'LINES' )->set_visible( abap_true ).
        mo_columns->get_column( 'LINES' )->set_medium_text( 'Lines' ).
        mo_alv->get_aggregations( )->add_aggregation( 'LINES' ).
        mo_alv->refresh( ).
        gv_state = |Lines counted in { mo_columns->get_count_column( ) }|.
      CATCH cx_salv_not_found cx_salv_data_error cx_salv_existing.
        gv_state = 'The lines are counted already'.
    ENDTRY.
  ENDMETHOD.

  METHOD headings.
    mo_columns->set_headers_visible( xsdbool( mo_columns->is_headers_visible( ) = abap_false ) ).
    mo_alv->refresh( ).
    gv_state = |Headings: { COND #( WHEN mo_columns->is_headers_visible( ) = abap_true THEN `shown` ELSE `hidden` ) }|.
  ENDMETHOD.

  METHOD keys.
    mo_columns->set_key_fixation( xsdbool( mo_columns->has_key_fixation( ) = abap_false ) ).
    mo_alv->refresh( ).
    gv_state = |Key columns: { COND #( WHEN mo_columns->has_key_fixation( ) = abap_true THEN `fixed` ELSE `scroll` ) }|.
  ENDMETHOD.

  METHOD info.
    DATA lv_visible TYPE i.
    DATA lv_technical TYPE i.

    LOOP AT mo_columns->get( ) INTO DATA(ls_column).
      IF ls_column-r_column->is_technical( ) = abap_true.
        lv_technical = lv_technical + 1.
      ELSEIF ls_column-r_column->is_visible( ) = abap_true.
        lv_visible = lv_visible + 1.
      ENDIF.
    ENDLOOP.
    gv_state = |{ lines( mo_columns->get( ) ) } columns, { lv_visible } visible, { lv_technical } technical|.
  ENDMETHOD.

  METHOD on_link.
    gv_state = |Link { column } in row { row }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.
ENDCLASS.

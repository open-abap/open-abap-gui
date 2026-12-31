CLASS ltcl_grid_regressions DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_row,
             name   TYPE string,
             amount TYPE i,
           END OF ty_row.
    DATA mt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mv_event TYPE string.
    METHODS setup.
    METHODS teardown.
    METHODS standard_sort_and_sum FOR TESTING.
    METHODS filter_and_find FOR TESTING.
    METHODS layout_modes_and_order FOR TESTING.
    METHODS delete_all_layouts.
    METHODS help_and_menu_events FOR TESTING.
    METHODS protocol_marks_bad_cells FOR TESTING.
    METHODS sort_keeps_its_text FOR TESTING.
    METHODS filter_keeps_its_order FOR TESTING.
    METHODS formats_like_the_sap_grid FOR TESTING.
    METHODS format_flags_of_the_catalog FOR TESTING.
    METHODS parses_what_the_user_types FOR TESTING.
    METHODS sorts_numbers_by_value FOR TESTING.
    METHODS edits_take_the_output_format FOR TESTING.
    METHODS toolbar_menus_run_functions FOR TESTING.
    METHODS totals_use_marked_columns FOR TESTING.
    METHODS current_cell_from_the_browser FOR TESTING.
    METHODS row_functions_of_an_edit_grid FOR TESTING.
    METHODS display_mode_locks_cells FOR TESTING.
    METHODS format
      IMPORTING
        value         TYPE string
        fieldcat      TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE string.
    METHODS on_f4 FOR EVENT onf4 OF cl_gui_alv_grid IMPORTING e_fieldname es_row_no.
    METHODS on_menu FOR EVENT menu_button OF cl_gui_alv_grid IMPORTING e_object e_ucomm.
    METHODS on_context FOR EVENT context_menu_request OF cl_gui_alv_grid IMPORTING e_object.
    METHODS on_command FOR EVENT user_command OF cl_gui_alv_grid IMPORTING e_ucomm.
ENDCLASS.

CLASS cl_gui_alv_grid DEFINITION LOCAL FRIENDS ltcl_grid_regressions.

CLASS ltcl_grid_regressions IMPLEMENTATION.
  METHOD setup.
    zcl_gg_gui_runtime=>clear( ).
    mt_rows = VALUE #( ( name = 'Zulu' amount = 8 ) ( name = 'Alpha' amount = 2 ) ).
    mo_grid = NEW cl_gui_alv_grid( i_parent = cl_gui_container=>default_screen ).
    DATA(lt_fields) = VALUE lvc_t_fcat( ( fieldname = 'NAME' inttype = 'C' col_pos = 1 )
      ( fieldname = 'AMOUNT' inttype = 'I' col_pos = 2 ) ).
    mo_grid->set_table_for_first_display( EXPORTING is_variant = VALUE #( report = 'FOO_TEST' )
                                                    i_save = 'A'
      CHANGING it_outtab = mt_rows it_fieldcatalog = lt_fields ).
  ENDMETHOD.

  METHOD teardown.
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD standard_sort_and_sum.
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&SORT_ASC` ) ) ).
    mo_grid->get_sort_criteria( IMPORTING et_sort = DATA(lt_sort) ).
    cl_abap_unit_assert=>assert_equals( act = lt_sort[ 1 ]-fieldname
                                        exp = 'NAME' ).
    cl_abap_unit_assert=>assert_true( lt_sort[ 1 ]-up ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS '>Alpha<' ) ).
    mo_grid->ms_current_col-fieldname = 'AMOUNT'.
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&SUMC` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS 'gg-grid-total' ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS '>10</td>' ) ).
  ENDMETHOD.

  METHOD filter_and_find.
    mo_grid->mt_selected_columns = VALUE #( ( fieldname = 'NAME' ) ).
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&FILTER` ) ) ).
    mo_grid->mt_layout_input = VALUE #( ( name = 'layout_low:1' value = 'Alpha' ) ).
    mo_grid->dispatch_frontend_event( event  = 'LAYOUT'
                                      params = VALUE #( ( `FILTER` ) ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( mo_grid->render_model( ) CS '>Zulu<' ) ).
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&DELETE_FILTER` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS '>Zulu<' ) ).
    mo_grid->mt_layout_input = VALUE #( ( name = 'layout_term' value = 'ALPHA' ) ).
    mo_grid->dispatch_frontend_event( event  = 'LAYOUT'
                                      params = VALUE #( ( `FIND` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS 'gg-state-current' ) ).
  ENDMETHOD.

  METHOD layout_modes_and_order.
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&COL0` ) ) ).
    mo_grid->mt_layout_input = VALUE #( ( name = 'layout_mark:AMOUNT' value = 'X' ) ).
    mo_grid->dispatch_frontend_event( event  = 'LAYOUT'
                                      params = VALUE #( ( `UP` ) ) ).
    mo_grid->dispatch_frontend_event( event  = 'LAYOUT'
                                      params = VALUE #( ( `APPLY` ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_grid->mt_fieldcatalog[ 1 ]-fieldname
                                        exp = 'AMOUNT' ).
    mo_grid->mv_variant_save = 'U'.
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&SAVE` ) ) ).
    mo_grid->mt_layout_input = VALUE #( ( name = 'layout_name' value = '/GLOBAL' ) ).
    mo_grid->dispatch_frontend_event( event  = 'LAYOUT'
                                      params = VALUE #( ( `SAVE` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS 'must begin with a letter' ) ).
    mo_grid->mt_layout_input = VALUE #( ( name = 'layout_name' value = 'PERSONAL' ) ).
    mo_grid->dispatch_frontend_event( event  = 'LAYOUT'
                                      params = VALUE #( ( `SAVE` ) ) ).
    DATA(ls_layout) = zcl_gg_alv_layouts=>read_layout( VALUE #( report = 'FOO_TEST' variant = 'PERSONAL' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_layout-fields[ 1 ]
                                        exp = 'AMOUNT' ).
    zcl_gg_alv_layouts=>save_layout( VALUE #( report = 'FOO_TEST' variant = '/GLOBAL' ) ).
    delete_all_layouts( ).
    cl_abap_unit_assert=>assert_initial( zcl_gg_alv_layouts=>read_layout( VALUE #( report = 'FOO_TEST' variant = 'PERSONAL' ) ) ).
    cl_abap_unit_assert=>assert_not_initial( zcl_gg_alv_layouts=>read_layout( VALUE #( report = 'FOO_TEST' variant = '/GLOBAL' ) ) ).
    mo_grid->mv_variant_save = 'X'.
    delete_all_layouts( ).
    cl_abap_unit_assert=>assert_initial( zcl_gg_alv_layouts=>read_layout( VALUE #( report = 'FOO_TEST' variant = '/GLOBAL' ) ) ).
  ENDMETHOD.

  METHOD delete_all_layouts.
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&MAINTAIN` ) ) ).
    mo_grid->mt_layout_input = VALUE #( ( name = 'layout_pick:PERSONAL' value = 'X' ) ( name = 'layout_pick:/GLOBAL' value = 'X' ) ).
    mo_grid->dispatch_frontend_event( event  = 'LAYOUT'
                                      params = VALUE #( ( `DELETE` ) ) ).
    mo_grid->dispatch_frontend_event( event  = 'LAYOUT'
                                      params = VALUE #( ( `CANCEL` ) ) ).
  ENDMETHOD.

  METHOD protocol_marks_bad_cells.
    mo_grid->mt_protocol = VALUE #( ( row_id = 1 fieldname = 'NAME'
      msgid = 'ZGG_EX' msgno = '001' msgty = 'E' msgv1 = 'Bad' msgv2 = 'name' ) ).
    DATA(lv_html) = mo_grid->render_model( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_html CS 'aria-invalid="true"' ) ).
  ENDMETHOD.

  METHOD on_f4.
    mv_event = |F4:{ e_fieldname }:{ es_row_no-row_id }|.
  ENDMETHOD.

  METHOD on_menu.
    mv_event = e_ucomm.
    e_object->add_function( fcode = 'CHOOSE'
                            text  = 'Choose' ).
  ENDMETHOD.

  METHOD on_context.
    mv_event = 'CONTEXT'.
    e_object->add_function( fcode = 'CHOOSE'
                            text  = 'Choose' ).
  ENDMETHOD.

  METHOD on_command.
    mv_event = e_ucomm.
  ENDMETHOD.

  METHOD help_and_menu_events.
    SET HANDLER on_f4 FOR mo_grid.
    SET HANDLER on_menu FOR mo_grid.
    SET HANDLER on_context FOR mo_grid.
    SET HANDLER on_command FOR mo_grid.
    mo_grid->dispatch_frontend_event( event  = 'F4'
                                      params = VALUE #( ( `2` ) ( `NAME` ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mv_event
                                        exp = 'F4:NAME:2' ).
    mo_grid->dispatch_frontend_event( event  = 'MENU'
                                      params = VALUE #( ( `MYMENU` ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mv_event
                                        exp = 'MYMENU' ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS 'role="menuitem"' ) ).
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `CHOOSE` ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mv_event
                                        exp = 'CHOOSE' ).
    mo_grid->dispatch_frontend_event( event  = 'CONTEXT'
                                      params = VALUE #( ( `1` ) ( `NAME` ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mv_event
                                        exp = 'CONTEXT' ).
  ENDMETHOD.

  METHOD sort_keeps_its_text.
    DATA ls_sort TYPE lvc_s_sort.
    ls_sort-fieldname = 'NAME'.
    ls_sort-up = abap_true.
    ls_sort-seltext = 'Document'.
    mo_grid->set_sort_criteria( VALUE #( ( ls_sort ) ) ).
    mo_grid->get_sort_criteria( IMPORTING et_sort = DATA(lt_sort) ).
    cl_abap_unit_assert=>assert_equals( act = lt_sort[ 1 ]-seltext
                                        exp = 'Document' ).
  ENDMETHOD.

  METHOD filter_keeps_its_order.
    DATA ls_filter TYPE lvc_s_filt.
    DATA lt_filter TYPE lvc_t_filt.
    ls_filter-fieldname = 'NAME'.
    ls_filter-sign = 'I'.
    ls_filter-option = 'EQ'.
    ls_filter-low = 'Alpha'.
    ls_filter-seltext = 'Name'.
    ls_filter-order = 1 + lines( lt_filter ).
    APPEND ls_filter TO lt_filter.
    mo_grid->set_filter_criteria( lt_filter ).
    mo_grid->get_filter_criteria( IMPORTING et_filter = lt_filter ).
    cl_abap_unit_assert=>assert_equals( act = lt_filter[ 1 ]-order
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_false( xsdbool( mo_grid->render_model( ) CS '>Zulu<' ) ).
  ENDMETHOD.

  METHOD format.
    result = cl_gui_alv_grid=>format_field_value( iv_value    = value
                                                  is_fieldcat = fieldcat ).
  ENDMETHOD.

  METHOD formats_like_the_sap_grid.
    cl_abap_unit_assert=>assert_equals( act = format( value    = `1234567`
                                                      fieldcat = VALUE #( inttype = 'I' ) )
                                        exp = `1,234,567` ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `-1234.50`
                                                      fieldcat = VALUE #( inttype = 'P' ) )
                                        exp = `1,234.50-` ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `000120`
                                                      fieldcat = VALUE #( inttype = 'N' ) )
                                        exp = `120` ).
    cl_abap_unit_assert=>assert_initial( format( value    = `0000`
                                                 fieldcat = VALUE #( inttype = 'N' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `20260830`
                                                      fieldcat = VALUE #( inttype = 'D' ) )
                                        exp = `30.08.2026` ).
    cl_abap_unit_assert=>assert_initial( format( value    = `00000000`
                                                 fieldcat = VALUE #( inttype = 'D' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `0007`
                                                      fieldcat = VALUE #( inttype = 'C' ) )
                                        exp = `0007` ).
  ENDMETHOD.

  METHOD format_flags_of_the_catalog.
    cl_abap_unit_assert=>assert_equals( act = format( value    = `0012`
                                                      fieldcat = VALUE #( inttype = 'N' lzero = 'X' ) )
                                        exp = `0012` ).
    cl_abap_unit_assert=>assert_initial( format( value    = `0.00`
                                                 fieldcat = VALUE #( inttype = 'P' no_zero = 'X' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `-7`
                                                      fieldcat = VALUE #( inttype = 'I' no_sign = 'X' ) )
                                        exp = `7` ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `1234.567`
                                                      fieldcat = VALUE #( inttype = 'P' decimals_o = '1' ) )
                                        exp = `1,234.6` ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `45000`
                                                      fieldcat = VALUE #( inttype = 'I' round = 3 ) )
                                        exp = `45` ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `AB1234`
                                                      fieldcat = VALUE #( inttype = 'C' edit_mask = '__-____' ) )
                                        exp = `AB-1234` ).
    cl_abap_unit_assert=>assert_equals( act = format( value    = `0000004711`
                                                      fieldcat = VALUE #( inttype = 'C' convexit = 'ALPHA' ) )
                                        exp = `4711` ).
  ENDMETHOD.

  METHOD parses_what_the_user_types.
    cl_abap_unit_assert=>assert_equals( act = cl_gui_alv_grid=>parse_field_value( iv_value    = `1,234.50-`
                                                                                  is_fieldcat = VALUE #( inttype = 'P' ) )
                                        exp = `-1234.50` ).
    cl_abap_unit_assert=>assert_equals( act = cl_gui_alv_grid=>parse_field_value( iv_value    = `30.08.2026`
                                                                                  is_fieldcat = VALUE #( inttype = 'D' ) )
                                        exp = `20260830` ).
    cl_abap_unit_assert=>assert_equals( act = cl_gui_alv_grid=>parse_field_value( iv_value    = `12:30:00`
                                                                                  is_fieldcat = VALUE #( inttype = 'T' ) )
                                        exp = `123000` ).
    cl_abap_unit_assert=>assert_equals( act = cl_gui_alv_grid=>parse_field_value( iv_value    = ``
                                                                                  is_fieldcat = VALUE #( inttype = 'I' ) )
                                        exp = `0` ).
  ENDMETHOD.

  METHOD sorts_numbers_by_value.
    APPEND VALUE #( name   = 'Big'
                    amount = 1000 ) TO mt_rows.
    APPEND VALUE #( name   = 'Minus'
                    amount = -5 ) TO mt_rows.
    mo_grid->refresh_table_display( ).
    mo_grid->set_sort_criteria( VALUE #( ( spos = 1 fieldname = 'AMOUNT' up = abap_true ) ) ).
    cl_abap_unit_assert=>assert_equals( act = concat_lines_of( table = VALUE string_table( FOR ls_row IN mo_grid->mt_html_rows ( ls_row-cells[ 2 ]-text ) )
                                                               sep   = ` ` )
                                        exp = `5- 2 8 1,000` ).
    mo_grid->set_sort_criteria( VALUE #( ( spos = 1 fieldname = 'AMOUNT' down = abap_true ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_grid->mt_html_rows[ 1 ]-cells[ 2 ]-text
                                        exp = `1,000` ).
  ENDMETHOD.

  METHOD edits_take_the_output_format.
    mo_grid->mt_fieldcatalog[ 2 ]-edit = abap_true.
    mo_grid->refresh_table_display( ).
    mo_grid->receive_frontend_values( VALUE #( ( name = 'present' value = 'X' ) ( name = 'cell:1:AMOUNT' value = '1,500-' ) ) ).
    mo_grid->check_changed_data( ).
    cl_abap_unit_assert=>assert_equals( act = mt_rows[ 1 ]-amount
                                        exp = -1500 ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS 'value="1,500-"' ) ).
  ENDMETHOD.

  METHOD toolbar_menus_run_functions.
    mo_grid->ms_current_col-fieldname = 'AMOUNT'.
    mo_grid->dispatch_frontend_event( event  = 'MENU'
                                      params = VALUE #( ( `&MB_SUM` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS '>Mean Value</button>' ) ).
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&AVERAGE` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS '>5</td>' ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( mo_grid->render_model( ) CS '>Mean Value</button>' ) ).
  ENDMETHOD.

  METHOD totals_use_marked_columns.
    mo_grid->receive_frontend_values( VALUE #( ( name = 'present' value = 'X' ) ( name = 'column:AMOUNT' value = 'AMOUNT' ) ) ).
    mo_grid->get_selected_columns( IMPORTING et_index_columns = DATA(lt_columns) ).
    cl_abap_unit_assert=>assert_equals( act = lt_columns[ 1 ]-fieldname
                                        exp = 'AMOUNT' ).
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&MAXIMUM` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS '<tfoot>' ) ).
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&SORT_ASC` ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_grid->mt_html_rows[ 1 ]-cells[ 1 ]-text
                                        exp = `Alpha` ).
  ENDMETHOD.

  METHOD current_cell_from_the_browser.
    mo_grid->receive_frontend_values( VALUE #( ( name = 'present' value = 'X' ) ( name = 'current' value = '2:AMOUNT' ) ) ).
    mo_grid->get_current_cell( IMPORTING e_row     = DATA(lv_row)
                                         e_col     = DATA(lv_col)
                                         es_col_id = DATA(ls_column) ).
    cl_abap_unit_assert=>assert_equals( act = lv_row
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lv_col
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_column-fieldname
                                        exp = 'AMOUNT' ).
  ENDMETHOD.

  METHOD row_functions_of_an_edit_grid.
    cl_abap_unit_assert=>assert_false( xsdbool( mo_grid->render_model( ) CS 'aria-label="Insert row"' ) ).
    mo_grid->mt_fieldcatalog[ 1 ]-edit = abap_true.
    mo_grid->refresh_table_display( ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS 'aria-label="Insert row"' ) ).
    mo_grid->mt_selected_rows = VALUE #( ( index = 2 ) ).
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&LOCAL&COPY_ROW` ) ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( mt_rows )
                                        exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = mt_rows[ 2 ]-name
                                        exp = `Alpha` ).
    mo_grid->mt_selected_rows = VALUE #( ( index = 1 ) ).
    mo_grid->dispatch_frontend_event( event  = 'FUNCTION'
                                      params = VALUE #( ( `&LOCAL&INSERT_ROW` ) ) ).
    cl_abap_unit_assert=>assert_initial( mt_rows[ 1 ]-name ).
  ENDMETHOD.

  METHOD display_mode_locks_cells.
    mo_grid->mt_fieldcatalog[ 1 ]-edit = abap_true.
    mo_grid->refresh_table_display( ).
    cl_abap_unit_assert=>assert_equals( act = mo_grid->is_ready_for_input( )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_grid->render_model( ) CS '<input type="text"' ) ).
    mo_grid->set_ready_for_input( 0 ).
    mo_grid->refresh_table_display( ).
    cl_abap_unit_assert=>assert_false( xsdbool( mo_grid->render_model( ) CS '<input type="text"' ) ).
  ENDMETHOD.
ENDCLASS.

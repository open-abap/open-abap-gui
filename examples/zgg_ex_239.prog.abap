REPORT zgg_ex_239.

* The settings objects of a SALV table: sort criteria with subtotals, filters
* with several conditions, totals, the look of the list and what is marked.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS sort.
    METHODS subtotals.
    METHODS swap.
    METHODS filter.
    METHODS sum.
    METHODS mean.
    METHODS totals_first.
    METHODS lock.
    METHODS no_lines.
    METHODS wide.
    METHODS next_mode.
    METHODS mark.
    METHODS read.
    METHODS reset.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_sale,
             region   TYPE c LENGTH 6,
             product  TYPE c LENGTH 8,
             quantity TYPE i,
             amount   TYPE p LENGTH 8 DECIMALS 2,
           END OF ty_sale.
    DATA mt_sale TYPE STANDARD TABLE OF ty_sale WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.
    DATA mv_mode TYPE i VALUE if_salv_c_selection_mode=>single.

    METHODS answer
      IMPORTING
        iv_flag       TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.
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
    WHEN 'SORT'.
      go_model->sort( ).
    WHEN 'SUB'.
      go_model->subtotals( ).
    WHEN 'SWAP'.
      go_model->swap( ).
    WHEN 'FILTER'.
      go_model->filter( ).
    WHEN 'SUM'.
      go_model->sum( ).
    WHEN 'MEAN'.
      go_model->mean( ).
    WHEN 'FIRST'.
      go_model->totals_first( ).
    WHEN 'LOCK'.
      go_model->lock( ).
    WHEN 'LINES'.
      go_model->no_lines( ).
    WHEN 'WIDE'.
      go_model->wide( ).
    WHEN 'MODES'.
      go_model->next_mode( ).
    WHEN 'MARK'.
      go_model->mark( ).
    WHEN 'READ'.
      go_model->read( ).
    WHEN 'RESET'.
      go_model->reset( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_sale = VALUE #(
      ( region = 'South' product = 'Pump' quantity = 4 amount = '400.00' )
      ( region = 'North' product = 'Valve' quantity = 10 amount = '150.00' )
      ( region = 'South' product = 'Hose' quantity = 6 amount = '60.00' )
      ( region = 'North' product = 'Pump' quantity = 2 amount = '200.00' ) ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
          IMPORTING
            r_salv_table = mo_alv
          CHANGING
            t_table      = mt_sale ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.
    LOOP AT mo_alv->get_columns( )->get( ) INTO DATA(ls_column).
      ls_column-r_column->set_medium_text( to_mixed( ls_column-columnname ) ).
    ENDLOOP.
    mo_alv->get_display_settings( )->set_list_header( 'Sales' ).
    mo_alv->get_selections( )->set_selection_mode( mv_mode ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD sort.
    TRY.
        mo_alv->get_sorts( )->add_sort( 'REGION' ).
        mo_alv->get_sorts( )->add_sort( columnname = 'PRODUCT'
                                        sequence   = if_salv_c_sort=>sort_down ).
        mo_alv->refresh( ).
        gv_state = |{ lines( mo_alv->get_sorts( )->get( ) ) } sorts, region { mo_alv->get_sorts( )->get_sort( 'REGION' )->get_sequence( )
                   }, product { mo_alv->get_sorts( )->get_sort( 'PRODUCT' )->get_sequence( ) }|.
      CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
        gv_state = 'The list is sorted already'.
    ENDTRY.
  ENDMETHOD.

  METHOD subtotals.
    TRY.
        mo_alv->get_sorts( )->get_sort( 'REGION' )->set_subtotal( ).
        mo_alv->refresh( ).
        gv_state = |Subtotals: { mo_alv->get_sorts( )->get_sort( 'REGION' )->is_subtotalled( ) }|.
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'Sort the list first'.
    ENDTRY.
  ENDMETHOD.

  METHOD swap.
    TRY.
        mo_alv->get_sorts( )->set_position( columnname = 'PRODUCT'
                                            position   = 1 ).
        mo_alv->refresh( ).
        gv_state = 'Product before region'.
      CATCH cx_salv_not_found.
        gv_state = 'Sort the list first'.
    ENDTRY.
  ENDMETHOD.

  METHOD filter.
    DATA lo_filter TYPE REF TO cl_salv_filter.

    TRY.
        lo_filter = mo_alv->get_filters( )->add_filter( columnname = 'PRODUCT'
                                                        low        = 'Pump' ).
        lo_filter->add_selopt( low = 'Hose' ).
        lo_filter = mo_alv->get_filters( )->add_filter( columnname = 'QUANTITY'
                                                        sign       = 'E'
                                                        option     = 'LT'
                                                        low        = '4' ).
        mo_alv->refresh( ).
        LOOP AT lo_filter->get( ) INTO DATA(lo_selopt).
          gv_state = |{ lo_selopt->get_sign( ) } { lo_selopt->get_option( ) } { lo_selopt->get_low( ) }|.
        ENDLOOP.
        gv_state = |{ lines( mo_alv->get_filters( )->get( ) ) } filters, quantity { gv_state }|.
      CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
        gv_state = 'The list is filtered already'.
    ENDTRY.
  ENDMETHOD.

  METHOD sum.
    TRY.
        mo_alv->get_aggregations( )->add_aggregation( 'QUANTITY' ).
        mo_alv->get_aggregations( )->add_aggregation( 'AMOUNT' ).
        mo_alv->refresh( ).
        gv_state = |{ lines( mo_alv->get_aggregations( )->get( ) ) } totals|.
      CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
        gv_state = 'No totals added'.
    ENDTRY.
  ENDMETHOD.

  METHOD mean.
    TRY.
        mo_alv->get_aggregations( )->get_aggregation( 'QUANTITY' )->set( if_salv_c_aggregation=>average ).
        mo_alv->refresh( ).
        gv_state = |Aggregation { mo_alv->get_aggregations( )->get_aggregation( 'QUANTITY' )->get( ) }|.
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'No total of the quantity'.
    ENDTRY.
  ENDMETHOD.

  METHOD totals_first.
    mo_alv->get_aggregations( )->set_aggregation_before_items( ).
    mo_alv->refresh( ).
    gv_state = |Totals first: { mo_alv->get_aggregations( )->is_aggregation_before_items( ) }|.
  ENDMETHOD.

  METHOD lock.
    TRY.
        mo_alv->get_aggregations( )->set_aggregation_allowed( columnname = 'QUANTITY'
                                                              value      = abap_false ).
      CATCH cx_salv_not_found.
        gv_state = 'No such column'.
    ENDTRY.
    mo_alv->refresh( ).
    TRY.
        mo_alv->get_aggregations( )->add_aggregation( 'QUANTITY' ).
      CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
        gv_state = 'No total of the quantity is allowed'.
    ENDTRY.
  ENDMETHOD.

  METHOD no_lines.
    DATA lo_display TYPE REF TO cl_salv_display_settings.

    lo_display = mo_alv->get_display_settings( ).
    lo_display->set_horizontal_lines( abap_false ).
    lo_display->set_vertical_lines( abap_false ).
    lo_display->set_no_merging( abap_true ).
    lo_display->set_striped_pattern( abap_true ).
    lo_display->set_list_header_size( cl_salv_display_settings=>c_header_size_small ).
    mo_alv->refresh( ).
    gv_state = |Merged: { COND #( WHEN lo_display->is_merged( ) = abap_true THEN `yes` ELSE `no` ) }, striped: { lo_display->is_striped_pattern( ) }|.
  ENDMETHOD.

  METHOD wide.
    mo_alv->get_display_settings( )->set_fit_column_to_table_size( ).
    mo_alv->refresh( ).
    gv_state = 'The columns fill the table'.
  ENDMETHOD.

  METHOD next_mode.
    mv_mode = SWITCH #( mv_mode
      WHEN if_salv_c_selection_mode=>single THEN if_salv_c_selection_mode=>multiple
      WHEN if_salv_c_selection_mode=>multiple THEN if_salv_c_selection_mode=>cell
      WHEN if_salv_c_selection_mode=>cell THEN if_salv_c_selection_mode=>row_column
      WHEN if_salv_c_selection_mode=>row_column THEN if_salv_c_selection_mode=>none
      ELSE if_salv_c_selection_mode=>single ).
    mo_alv->get_selections( )->set_selection_mode( mv_mode ).
    mo_alv->refresh( ).
    gv_state = |Mode { mo_alv->get_selections( )->get_selection_mode( ) }|.
  ENDMETHOD.

  METHOD mark.
    mo_alv->get_selections( )->set_selected_rows( VALUE #( ( 1 ) ( 3 ) ) ).
    mo_alv->get_selections( )->set_selected_columns( VALUE #( ( 'AMOUNT' ) ) ).
    mo_alv->get_selections( )->set_current_cell( VALUE #( row        = 2
                                                          columnname = 'PRODUCT' ) ).
    mo_alv->refresh( ).
    gv_state = 'Marked'.
  ENDMETHOD.

  METHOD read.
    DATA lv_rows TYPE string.
    DATA lv_columns TYPE string.

    LOOP AT mo_alv->get_selections( )->get_selected_rows( ) INTO DATA(lv_row).
      lv_rows = |{ lv_rows } { lv_row }|.
    ENDLOOP.
    LOOP AT mo_alv->get_selections( )->get_selected_columns( ) INTO DATA(lv_column).
      lv_columns = |{ lv_columns } { lv_column }|.
    ENDLOOP.
    DATA(ls_cell) = mo_alv->get_selections( )->get_current_cell( ).
    gv_state = |Rows:{ lv_rows }; columns:{ lv_columns }; cell: { ls_cell-row } { ls_cell-columnname } { ls_cell-value }|.
  ENDMETHOD.

  METHOD reset.
    mo_alv->get_sorts( )->clear( ).
    mo_alv->get_filters( )->clear( ).
    mo_alv->get_aggregations( )->clear( ).
    mo_alv->refresh( ).
    gv_state = |Filters: { answer( mo_alv->get_filters( )->is_filter_defined( ) ) }|.
    gv_state = |{ gv_state }, sorts: { answer( mo_alv->get_sorts( )->is_sort_defined( ) ) }|.
    gv_state = |{ gv_state }, totals: { answer( mo_alv->get_aggregations( )->is_aggregation_defined( ) ) }|.
  ENDMETHOD.

  METHOD answer.
    result = COND #( WHEN iv_flag = abap_true THEN `yes` ELSE `no` ).
  ENDMETHOD.
ENDCLASS.

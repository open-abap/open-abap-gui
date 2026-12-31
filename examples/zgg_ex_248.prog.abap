REPORT zgg_ex_248.

* The criteria of a SALV table are objects the program changes and reads. What
* the user sorts, filters or totals is in the same objects afterwards.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS sort_groups.
    METHODS turn_sort.
    METHODS drop_sort.
    METHODS filter.
    METHODS widen_filter.
    METHODS drop_filter.
    METHODS total.
    METHODS drop_total.
    METHODS appearance.
    METHODS printing.
    METHODS read.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_stock,
             plant    TYPE c LENGTH 5,
             material TYPE c LENGTH 12,
             quantity TYPE i,
             boxes    TYPE n LENGTH 4,
           END OF ty_stock.
    DATA mt_stock TYPE STANDARD TABLE OF ty_stock WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.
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
      go_model->sort_groups( ).
    WHEN 'TURN'.
      go_model->turn_sort( ).
    WHEN 'SOFF'.
      go_model->drop_sort( ).
    WHEN 'FILT'.
      go_model->filter( ).
    WHEN 'WIDE'.
      go_model->widen_filter( ).
    WHEN 'FOFF'.
      go_model->drop_filter( ).
    WHEN 'TOTL'.
      go_model->total( ).
    WHEN 'TOFF'.
      go_model->drop_total( ).
    WHEN 'DISP'.
      go_model->appearance( ).
    WHEN 'PRNT'.
      go_model->printing( ).
    WHEN 'READ'.
      go_model->read( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_stock = VALUE #( ( plant = 'North' material = 'Pump' quantity = 12 boxes = 1 )
                        ( plant = 'South' material = 'Valve' quantity = 140 boxes = 14 )
                        ( plant = 'North' material = 'Hose' quantity = 30 boxes = 3 )
                        ( plant = 'South' material = 'Bolt' quantity = 900 boxes = 9 )
                        ( plant = 'East' material = 'Pump' quantity = 7 boxes = 1 ) ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
          IMPORTING
            r_salv_table = mo_alv
          CHANGING
            t_table      = mt_stock ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.
    LOOP AT mo_alv->get_columns( )->get( ) INTO DATA(ls_column).
      ls_column-r_column->set_medium_text( to_mixed( ls_column-columnname ) ).
    ENDLOOP.
    mo_alv->get_functions( )->set_all( ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD sort_groups.
    DATA(lo_sorts) = mo_alv->get_sorts( ).
    TRY.
        lo_sorts->clear( ).
        DATA(lo_sort) = lo_sorts->add_sort( 'PLANT' ).
        lo_sort->set_subtotal( ).
        lo_sort->set_obligatory( ).
        lo_sort->set_group( if_salv_c_sort=>group_with_underline ).
        lo_sorts->set_group_active( ).
        lo_sorts->set_compressed_subtotal( 'PLANT' ).
        DATA(lo_totals) = mo_alv->get_aggregations( ).
        lo_totals->clear( ).
        lo_totals->add_aggregation( 'QUANTITY' ).
        gv_state = |{ lo_sort->get_columnname( ) } group { lo_sort->get_group( ) }| &&
                   |, active { lo_sorts->is_group_active( ) }, obligatory { lo_sort->is_obligatory( ) }| &&
                   |, closed { lo_sort->is_subtotal_compressed( ) } { lo_sorts->get_compressed_subtotal( ) }|.
      CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
        gv_state = 'Not possible'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD turn_sort.
    TRY.
        mo_alv->get_sorts( )->get_sort( 'PLANT' )->set_sequence( if_salv_c_sort=>sort_down ).
        gv_state = 'Sort turned'.
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'No sort'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD drop_sort.
    TRY.
        mo_alv->get_sorts( )->remove_sort( 'PLANT' ).
        gv_state = 'Sort removed'.
      CATCH cx_salv_not_found.
        gv_state = 'No sort'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD filter.
    DATA(lo_filters) = mo_alv->get_filters( ).
    lo_filters->clear( ).
    TRY.
        lo_filters->set_filter_allowed( columnname = 'BOXES'
                                        value      = abap_false ).
        lo_filters->add_filter( columnname = 'BOXES'
                                low        = '1' ).
      CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
        gv_state = |Boxes allowed: "{ lo_filters->is_filter_allowed( 'BOXES' ) }"|.
    ENDTRY.
    TRY.
        lo_filters->add_filter( columnname = 'MATERIAL'
                                low        = 'Pump' ).
      CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
        gv_state = 'Not possible'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD widen_filter.
    TRY.
        LOOP AT mo_alv->get_filters( )->get_filter( 'MATERIAL' )->get( ) INTO DATA(lo_selopt).
          lo_selopt->set_option( 'BT' ).
          lo_selopt->set_low( 'H' ).
          lo_selopt->set_high( 'Q' ).
          gv_state = |{ lo_selopt->get_sign( ) }{ lo_selopt->get_option( ) } { lo_selopt->get_low( ) } { lo_selopt->get_high( ) }|.
        ENDLOOP.
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'No filter'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD drop_filter.
    TRY.
        mo_alv->get_filters( )->remove_filter( 'MATERIAL' ).
        gv_state = 'Filter removed'.
      CATCH cx_salv_not_found.
        gv_state = 'No filter'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD total.
    DATA(lo_totals) = mo_alv->get_aggregations( ).
    lo_totals->clear( ).
    lo_totals->set_numerical_aggregation( ).
    TRY.
        lo_totals->add_aggregation( 'QUANTITY' ).
        lo_totals->add_aggregation( 'BOXES' ).
        gv_state = |Numerical { lo_totals->is_numerical_aggregation_on( ) }, boxes { lo_totals->is_aggregation_allowed( 'BOXES' ) }|.
      CATCH cx_salv_not_found cx_salv_existing cx_salv_data_error.
        gv_state = 'Not possible'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD drop_total.
    TRY.
        mo_alv->get_aggregations( )->remove_aggregation( 'BOXES' ).
        gv_state = |Totals left: { lines( mo_alv->get_aggregations( )->get( ) ) }|.
      CATCH cx_salv_not_found.
        gv_state = 'No total'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD appearance.
    DATA(lo_display) = mo_alv->get_display_settings( ).
    lo_display->set_list_header( 'Stock' ).
    lo_display->set_list_header_size( cl_salv_display_settings=>c_header_size_small ).
    lo_display->set_horizontal_lines( abap_false ).
    lo_display->set_vertical_lines( abap_false ).
    lo_display->set_min_linesize( 40 ).
    lo_display->set_max_linesize( 200 ).
    lo_display->set_suppress_empty_data( abap_true ).
    lo_display->set_fit_column_to_table_size( ).
    gv_state = |{ lo_display->get_list_header( ) } { lo_display->get_list_header_size( ) }| &&
               |, lines "{ lo_display->is_horizontal_lines( ) }{ lo_display->is_vertical_lines( ) }"| &&
               |, size { lo_display->get_min_linesize( ) }-{ lo_display->get_max_linesize( ) }| &&
               |, { lo_display->get_suppress_empty_data( ) }{ lo_display->get_fit_column_to_table_size( ) }|.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD printing.
    DATA(lo_print) = mo_alv->get_print( ).
    DATA(ls_control) = lo_print->get_print_control( ).
    lo_print->init_print_control( CHANGING value = ls_control ).
    lo_print->set_print_control( ls_control ).
    lo_print->set_listinfo_on( abap_true ).
    lo_print->set_print_parameters_enabled( abap_true ).
    lo_print->set_report_standard_header_on( abap_true ).
    lo_print->set_print_only( abap_false ).
    gv_state = |List info { lo_print->is_listinfo_on( ) }, parameters { lo_print->is_print_parameters_enabled( ) }| &&
               |, print only "{ lo_print->is_print_only( ) }"|.
  ENDMETHOD.

  METHOD read.
    CLEAR gv_state.
    LOOP AT mo_alv->get_sorts( )->get( ) INTO DATA(ls_sort).
      gv_state = |{ gv_state } sort { ls_sort-columnname } { ls_sort-r_sort->get_sequence( ) }|.
    ENDLOOP.
    LOOP AT mo_alv->get_filters( )->get( ) INTO DATA(ls_filter).
      gv_state = |{ gv_state } filter { ls_filter-columnname } { lines( ls_filter-r_filter->get( ) ) }|.
    ENDLOOP.
    LOOP AT mo_alv->get_aggregations( )->get( ) INTO DATA(ls_total).
      gv_state = |{ gv_state } total { ls_total-columnname }|.
    ENDLOOP.
    IF gv_state IS INITIAL.
      gv_state = 'No settings'.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

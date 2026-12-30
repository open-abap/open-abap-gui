REPORT zgg_ex_242.

* Each function of a SALV table has a method of its own that offers it. The
* functions of one menu show together; a program's own function is an object
* with an icon, a text and a position.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS totals.
    METHODS exports.
    METHODS layouts.
    METHODS views.
    METHODS searches.
    METHODS analysis.
    METHODS nested.
    METHODS own_object.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_stock,
             plant    TYPE c LENGTH 4,
             store    TYPE c LENGTH 6,
             material TYPE c LENGTH 12,
             quantity TYPE i,
           END OF ty_stock.
    DATA mt_stock TYPE STANDARD TABLE OF ty_stock WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.
    DATA mo_functions TYPE REF TO cl_salv_functions_list.

    METHODS start_over.

* Redisplays the table and counts what the program offered.
    METHODS show
      IMPORTING
        iv_text TYPE string.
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
    WHEN 'TOTAL'.
      go_model->totals( ).
    WHEN 'EXPO'.
      go_model->exports( ).
    WHEN 'LAYO'.
      go_model->layouts( ).
    WHEN 'VIEW'.
      go_model->views( ).
    WHEN 'FIND'.
      go_model->searches( ).
    WHEN 'ANAL'.
      go_model->analysis( ).
    WHEN 'NEST'.
      go_model->nested( ).
    WHEN 'OBJ'.
      go_model->own_object( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_stock = VALUE #(
      ( plant = '1000' store = 'East' material = 'Pump' quantity = 12 )
      ( plant = '1000' store = 'East' material = 'Valve' quantity = 140 )
      ( plant = '1000' store = 'West' material = 'Hose' quantity = 30 )
      ( plant = '2000' store = 'East' material = 'Pump' quantity = 7 )
      ( plant = '2000' store = 'North' material = 'Bolt' quantity = 900 ) ).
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
    mo_functions = mo_alv->get_functions( ).
    mo_alv->get_layout( )->set_key( VALUE #( report = 'ZGG_EX_242' ) ).
    mo_alv->get_layout( )->set_save_restriction( if_salv_c_layout=>restrict_none ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD start_over.
    mo_functions->set_all( abap_false ).
  ENDMETHOD.

  METHOD show.
    DATA lv_count TYPE i.

    LOOP AT mo_functions->get_functions( ) INTO DATA(ls_function).
      IF ls_function-r_function->get_visible( ) = abap_true.
        lv_count = lv_count + 1.
      ENDIF.
    ENDLOOP.
    mo_alv->refresh( ).
    gv_state = |{ iv_text }: { lv_count }|.
  ENDMETHOD.

  METHOD totals.
    start_over( ).
    mo_functions->set_aggregation_total( ).
    mo_functions->set_aggregation_average( ).
    mo_functions->set_aggregation_minimum( ).
    mo_functions->set_aggregation_maximum( ).
    mo_functions->set_aggregation_count( ).
    mo_functions->set_subtotals( ).
    mo_functions->set_subtotals_outline( ).
    show( `Totals` ).
  ENDMETHOD.

  METHOD exports.
    start_over( ).
    mo_functions->set_export_spreadsheet( ).
    mo_functions->set_export_wordprocessor( ).
    mo_functions->set_export_send( ).
    mo_functions->set_export_mail( ).
    mo_functions->set_export_folder( ).
    mo_functions->set_export_html( ).
    mo_functions->set_export_xml( ).
    show( `Exports` ).
  ENDMETHOD.

  METHOD layouts.
    start_over( ).
    mo_functions->set_layout_load( ).
    mo_functions->set_layout_save( ).
    mo_functions->set_layout_maintain( ).
    show( `Layouts` ).
  ENDMETHOD.

  METHOD views.
    start_over( ).
    mo_functions->set_view_grid( ).
    mo_functions->set_view_excel( ).
    mo_functions->set_view_lotus( ).
    mo_functions->set_view_crystal( ).
    mo_functions->set_print_preview( ).
    show( `Views` ).
  ENDMETHOD.

  METHOD searches.
    start_over( ).
    mo_functions->set_sort_desc( ).
    mo_functions->set_find( ).
    mo_functions->set_find_more( ).
    mo_functions->set_filter( ).
    mo_functions->set_filter_delete( ).
    show( `Searches` ).
  ENDMETHOD.

  METHOD analysis.
    start_over( ).
    mo_functions->set_graphics( ).
    mo_functions->set_abc_analysis( ).
    mo_functions->set_detail( ).
    show( `Analysis` ).
  ENDMETHOD.

  METHOD nested.
    TRY.
        mo_alv->get_aggregations( )->add_aggregation( 'QUANTITY' ).
        mo_alv->get_sorts( )->add_sort( columnname = 'PLANT'
                                        subtotal   = abap_true ).
        mo_alv->get_sorts( )->add_sort( columnname = 'STORE'
                                        subtotal   = abap_true ).
      CATCH cx_salv_data_error cx_salv_not_found cx_salv_existing.
        gv_state = 'The levels are there already'.
    ENDTRY.
    totals( ).
  ENDMETHOD.

  METHOD own_object.
    start_over( ).
    TRY.
        DATA(lo_function) = mo_functions->add_function(
          name     = 'ZORDER'
          icon     = 'ICON_ORDER'
          text     = 'Order'
          tooltip  = 'Order material'
          position = if_salv_c_function_position=>right_of_salv_functions ).
      CATCH cx_salv_existing cx_salv_wrong_call.
        gv_state = 'The function is there already'.
        RETURN.
    ENDTRY.
    lo_function->set_text( 'Reorder' ).
    lo_function->set_position( if_salv_c_function_position=>left_of_salv_functions ).
    mo_functions->set_find( ).
    show( `Functions` ).
    DATA(lv_look) = |{ lo_function->get_name( ) } { lo_function->get_icon( ) } at { lo_function->get_position( ) }|.
    gv_state = |{ gv_state }; { lv_look }, visible { lo_function->get_visible( ) }, enabled { lo_function->get_enable( ) }|.
  ENDMETHOD.
ENDCLASS.

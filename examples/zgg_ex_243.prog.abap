REPORT zgg_ex_243.

* The toolbar of a SALV tree: single functions, groups of functions and what
* the user does with them, read from the object model afterwards.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS one_by_one.
    METHODS groups.
    METHODS all_functions.
    METHODS model.
    METHODS items.
    METHODS nodes.
    METHODS settings.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_route,
             carrier TYPE c LENGTH 10,
             trips   TYPE i,
             weight  TYPE i,
           END OF ty_route.
    DATA mt_routes TYPE STANDARD TABLE OF ty_route WITH DEFAULT KEY.
    DATA mo_tree TYPE REF TO cl_salv_tree.
    DATA mo_functions TYPE REF TO cl_salv_functions_tree.
    DATA mo_north TYPE REF TO cl_salv_node.
    DATA mo_first TYPE REF TO cl_salv_node.

    METHODS fill
      RAISING
        cx_salv_error.

    METHODS on_link FOR EVENT link_click OF cl_salv_events_tree
      IMPORTING columnname node_key.

    METHODS on_double FOR EVENT double_click OF cl_salv_events_tree
      IMPORTING columnname node_key.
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
    WHEN 'ONE'.
      go_model->one_by_one( ).
    WHEN 'GRPS'.
      go_model->groups( ).
    WHEN 'ALLF'.
      go_model->all_functions( ).
    WHEN 'MODEL'.
      go_model->model( ).
    WHEN 'ITEMS'.
      go_model->items( ).
    WHEN 'NODES'.
      go_model->nodes( ).
    WHEN 'SETT'.
      go_model->settings( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    TRY.
        cl_salv_tree=>factory(
          EXPORTING
            r_container = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
          IMPORTING
            r_salv_tree = mo_tree
          CHANGING
            t_table     = mt_routes ).
        LOOP AT mo_tree->get_columns( )->get( ) INTO DATA(ls_column).
          ls_column-r_column->set_medium_text( to_mixed( ls_column-columnname ) ).
        ENDLOOP.
        fill( ).
      CATCH cx_salv_error.
        RETURN.
    ENDTRY.
    mo_functions = mo_tree->get_functions( ).
    mo_functions->set_all( ).
    mo_tree->get_layout( )->set_key( VALUE #( report = 'ZGG_EX_243' ) ).
    mo_tree->get_layout( )->set_save_restriction( if_salv_c_layout=>restrict_none ).
    DATA(lo_events) = mo_tree->get_event( ).
    SET HANDLER on_link FOR lo_events.
    SET HANDLER on_double FOR lo_events.
    mo_tree->display( ).
  ENDMETHOD.

  METHOD fill.
    DATA(lo_nodes) = mo_tree->get_nodes( ).
    mo_north = lo_nodes->add_node( related_node = ''
                                   relationship = cl_gui_column_tree=>relat_last_child
                                   text         = 'North'
                                   folder       = abap_true ).
    mo_first = lo_nodes->add_node( related_node = mo_north->get_key( )
                                   relationship = cl_gui_column_tree=>relat_last_child
                                   data_row     = VALUE ty_route( carrier = 'Rail' trips = 4 weight = 800 )
                                   text         = 'Oslo' ).
    mo_first->get_item( 'WEIGHT' )->set_type( if_salv_c_item_type=>link ).
    lo_nodes->add_node( related_node = mo_north->get_key( )
                        relationship = cl_gui_column_tree=>relat_last_child
                        data_row     = VALUE ty_route( carrier = 'Ship' trips = 2 weight = 3000 )
                        text         = 'Bergen' ).
    mo_north->expand( ).
  ENDMETHOD.

  METHOD one_by_one.
    mo_functions->set_all( abap_false ).
    mo_functions->set_expand( abap_true ).
    mo_functions->set_collapse( abap_true ).
    mo_functions->set_aggregation_total( abap_true ).
    mo_functions->set_aggregation_average( abap_true ).
    mo_functions->set_aggregation_minimum( abap_true ).
    mo_functions->set_aggregation_maximum( abap_false ).
    mo_functions->set_print_view( abap_true ).
    mo_functions->set_print_all_preview( abap_true ).
    mo_functions->set_layout_load( abap_true ).
    mo_functions->set_layout_change( abap_false ).
    TRY.
        mo_functions->enable_function( name    = if_salv_c_function_tree=>agg_average
                                       boolean = abap_false ).
        gv_state = 'Average is offered, but not possible'.
      CATCH cx_salv_not_found cx_salv_wrong_call.
        gv_state = 'No such function'.
    ENDTRY.
  ENDMETHOD.

  METHOD groups.
    mo_functions->set_all( abap_false ).
    mo_functions->set_group_print( abap_true ).
    mo_functions->set_print_all( abap_false ).
    mo_functions->set_print_view_preview( abap_false ).
    mo_functions->set_help( abap_false ).
    mo_functions->set_layout_maintain( abap_true ).
    mo_functions->set_layout_save( abap_true ).
    gv_state = 'Print and two layout functions'.
  ENDMETHOD.

  METHOD all_functions.
    mo_functions->set_all( ).
    TRY.
        mo_functions->enable_function( name    = if_salv_c_function_tree=>agg_average
                                       boolean = abap_true ).
      CATCH cx_salv_not_found cx_salv_wrong_call.
        gv_state = 'No such function'.
        RETURN.
    ENDTRY.
    gv_state = 'All functions'.
  ENDMETHOD.

  METHOD model.
    DATA lv_columns TYPE string.
    DATA lv_totals TYPE string.

    LOOP AT mo_tree->get_columns( )->get( ) INTO DATA(ls_column).
      IF ls_column-r_column->is_visible( ) = abap_true.
        lv_columns = |{ lv_columns } { ls_column-columnname }|.
      ENDIF.
    ENDLOOP.
    LOOP AT mo_tree->get_aggregations( )->get( ) INTO DATA(ls_aggregation).
      lv_totals = |{ lv_totals } { ls_aggregation-columnname }={ ls_aggregation-r_aggregation->get( ) }|.
    ENDLOOP.
    gv_state = |Columns{ lv_columns }, totals{ lv_totals }, layout { mo_tree->get_layout( )->get_current_layout( )-layout }|.
  ENDMETHOD.

  METHOD items.
    FIELD-SYMBOLS <value> TYPE any.

    TRY.
        DATA(lo_item) = mo_first->get_item( 'CARRIER' ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.
    lo_item->set_type( if_salv_c_item_type=>checkbox ).
    lo_item->set_value( 'Rail+Road' ).
    lo_item->set_editable( abap_true ).
    lo_item->set_checked( abap_true ).
    lo_item->set_style( if_salv_c_tree_style=>emphasized_a ).
    mo_tree->get_selections( )->set_selected_item( lo_item ).
    DATA(lo_selected) = mo_tree->get_selections( )->get_selected_item( ).
    TRY.
        DATA(lr_value) = lo_selected->get_value( ).
      CATCH cx_salv_error.
        RETURN.
    ENDTRY.
    ASSIGN lr_value->* TO <value>.
    gv_state = |{ <value> } type { lo_selected->get_type( ) } style { lo_selected->get_style( ) }|
            && | editable { lo_selected->is_editable( ) } checked { lo_selected->is_checked( ) }|.
  ENDMETHOD.

  METHOD nodes.
    FIELD-SYMBOLS <route> TYPE ty_route.

    mo_first->set_data_row( VALUE ty_route( carrier = 'Plane' trips = 9 weight = 50 ) ).
    mo_first->set_text( 'Tromso' ).
    mo_first->set_collapsed_icon( 'ICON_TRANSPORT' ).
    mo_first->set_expanded_icon( 'ICON_TRANSPORT' ).
    mo_first->set_folder( abap_false ).
    mo_north->set_expander( abap_true ).
    DATA(lr_row) = mo_first->get_data_row( ).
    ASSIGN lr_row->* TO <route>.
    IF sy-subrc = 0.
      gv_state = |{ mo_first->get_text( ) } by { <route>-carrier }, { <route>-trips } trips, folder { COND string( WHEN mo_first->is_folder( ) = abap_true THEN `yes` ELSE `no` ) }|.
    ENDIF.
  ENDMETHOD.

  METHOD settings.
    DATA(lo_settings) = mo_tree->get_tree_settings( ).
    lo_settings->set_header( 'Routes' ).
    lo_settings->set_hierarchy_header( 'Region' ).
    lo_settings->set_hierarchy_tooltip( 'Region and city' ).
    lo_settings->set_hierarchy_size( 240 ).
    lo_settings->set_hierarchy_size_in_pixel( abap_true ).
    gv_state = |{ lo_settings->get_header( ) }: { lo_settings->get_hierarchy_header( ) }, { lo_settings->get_hierarchy_tooltip( ) }, |
            && |{ CONV i( lo_settings->get_hierarchy_size( ) ) } pixels { lo_settings->is_hierarchy_size_in_pixel( ) }|.
  ENDMETHOD.

  METHOD on_link.
* The function code brings the new state to the screen.
    gv_state = |Link { columnname }|.
    IF node_key = mo_first->get_key( ).
      gv_state = |{ gv_state } of { mo_first->get_text( ) }|.
    ENDIF.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_double.
    gv_state = |{ gv_state }, double click { columnname }|.
    IF node_key = mo_first->get_key( ).
      gv_state = |{ gv_state } of { mo_first->get_text( ) }|.
    ENDIF.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.
ENDCLASS.

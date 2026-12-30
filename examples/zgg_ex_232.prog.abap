REPORT zgg_ex_232.

* A column tree model: columns that are inserted, changed, ordered and deleted,
* and several columns in the hierarchy.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS insert.
    METHODS update.
    METHODS order.
    METHODS fit.
    METHODS delete.
    METHODS wrong.

  PRIVATE SECTION.
    DATA mo_model TYPE REF TO cl_column_tree_model.

    METHODS add_order
      IMPORTING
        node_key TYPE tm_nodekey
        parent   TYPE tm_nodekey OPTIONAL
        text     TYPE string
        customer TYPE string
        value    TYPE string.
    METHODS on_menu
      FOR EVENT item_context_menu_request OF cl_column_tree_model
      IMPORTING node_key item_name menu.
    METHODS on_function
      FOR EVENT item_context_menu_select OF cl_column_tree_model
      IMPORTING node_key item_name fcode.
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
    WHEN 'INSERT'.
      go_model->insert( ).
    WHEN 'UPDATE'.
      go_model->update( ).
    WHEN 'ORDER'.
      go_model->order( ).
    WHEN 'FIT'.
      go_model->fit( ).
    WHEN 'DELETE'.
      go_model->delete( ).
    WHEN 'WRONG'.
      go_model->wrong( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA ls_header TYPE treemhhdr.

    ls_header-heading = 'Order'.
    ls_header-width = 30.
    mo_model = NEW #( node_selection_mode   = cl_tree_model=>node_sel_mode_single
                      item_selection        = 'X'
                      hierarchy_column_name = 'ORDER'
                      hierarchy_header      = ls_header ).
    mo_model->add_column( name        = 'CUSTOMER'
                          width       = 20
                          header_text = 'Customer' ).
    mo_model->add_column( name        = 'VALUE'
                          width       = 12
                          alignment   = cl_item_tree_model=>align_right
                          header_text = 'Value' ).
    mo_model->set_registered_events( VALUE #( ( eventid = cl_item_tree_model=>eventid_item_context_menu_req ) ) ).
    SET HANDLER on_menu FOR mo_model.
    SET HANDLER on_function FOR mo_model.
    add_order( node_key = 'sales-organisation-1000'
               text     = 'Sales org. 1000'
               customer = ''
               value    = '3,150.00' ).
    add_order( node_key = 'sales-order-0000004711'
               parent   = 'sales-organisation-1000'
               text     = '4711'
               customer = 'Becker Berlin'
               value    = '1,250.00' ).
    add_order( node_key = 'sales-order-0000004712'
               parent   = 'sales-organisation-1000'
               text     = '4712'
               customer = 'Institut fuer Umweltforschung'
               value    = '1,900.00' ).
    mo_model->create_tree_control( parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    mo_model->expand_root_nodes( ).
  ENDMETHOD.

  METHOD add_order.
    DATA lt_items TYPE treemcitab.

    lt_items = VALUE #( class = cl_item_tree_model=>item_class_text
                        ( item_name = 'ORDER' text = text )
                        ( item_name = 'CUSTOMER' text = customer )
                        ( item_name = 'VALUE' text = value ) ).
    mo_model->add_node( node_key          = node_key
                        relative_node_key = parent
                        relationship      = cl_tree_model=>relat_last_child
                        isfolder          = xsdbool( parent IS INITIAL )
                        item_table        = lt_items ).
  ENDMETHOD.

  METHOD on_menu.
    menu->add_function( fcode = 'SHOW'
                        text  = |{ item_name } of { node_key }| ).
  ENDMETHOD.

  METHOD on_function.
    gv_state = |{ fcode }: { node_key } { item_name }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD insert.
    mo_model->insert_column(
      EXPORTING
        name               = 'STATUS'
        predecessor_column = 'CUSTOMER'
        width              = 10
        header_text        = 'Status'
        header_tooltip     = 'Overall status'
      EXCEPTIONS
        column_exists      = 1
        OTHERS             = 2 ).
    IF sy-subrc <> 0.
      gv_state = 'The column is there'.
      RETURN.
    ENDIF.
    mo_model->add_hierarchy_column( 'NOTE' ).
    mo_model->add_items( VALUE #( class    = cl_item_tree_model=>item_class_text
                                  node_key = 'sales-order-0000004711'
                                  ( item_name = 'STATUS' text = 'Open' )
                                  ( item_name = 'NOTE' text = '(rush)' ) ) ).
    mo_model->get_hierarchy_columns( IMPORTING column_table = DATA(lt_hierarchy) ).
    gv_state = |{ mo_model->get_nr_of_columns( ) } columns, { lines( lt_hierarchy ) } in the hierarchy|.
  ENDMETHOD.

  METHOD update.
    mo_model->update_column( name               = 'VALUE'
                             header_text        = 'Net value'
                             update_header_text = 'X'
                             width              = 16
                             update_width       = 'X'
                             header_tooltip     = 'Not taken over' ).
    mo_model->update_hierarchy_header( heading        = 'Sales order'
                                       update_heading = 'X' ).
    mo_model->column_get_properties(
      EXPORTING
        column_name = 'VALUE'
      IMPORTING
        properties  = DATA(ls_column) ).
    gv_state = |{ ls_column-headertext }: { ls_column-width } wide, tooltip "{ ls_column-headerttip }"|.
  ENDMETHOD.

  METHOD order.
    mo_model->set_column_order( VALUE #( ( 'VALUE' ) ( 'CUSTOMER' ) ) ).
    mo_model->get_column_order( IMPORTING columns = DATA(lt_columns) ).
    gv_state = 'Order:'.
    LOOP AT lt_columns INTO DATA(lv_column).
      gv_state = |{ gv_state } { lv_column }|.
    ENDLOOP.
    gv_state = |{ gv_state }, last { mo_model->get_last_column( ) }|.
  ENDMETHOD.

  METHOD fit.
    mo_model->adjust_column_width( all_columns     = 'X'
                                   include_heading = 'X' ).
    mo_model->get_widths_of_columns( IMPORTING widths_of_columns = DATA(lt_widths) ).
    gv_state = |{ lt_widths[ 1 ]-name } has { lt_widths[ 1 ]-width_char } characters|.
  ENDMETHOD.

  METHOD delete.
    mo_model->delete_column( 'CUSTOMER' ).
    mo_model->delete_node( 'sales-order-0000004712' ).
    mo_model->get_tree(
      EXPORTING
        root_node_key = ''
      IMPORTING
        node_table    = DATA(lt_nodes)
        item_table    = DATA(lt_items) ).
    gv_state = |{ lines( lt_nodes ) } nodes and { lines( lt_items ) } items left|.
  ENDMETHOD.

  METHOD wrong.
    mo_model->column_set_width(
      EXPORTING
        column_name      = 'ORDER'
        width            = 10
      EXCEPTIONS
        column_not_found = 1
        hierarchy_column = 2 ).
    gv_state = |Hierarchy: { sy-subrc }|.
    mo_model->set_column_order(
      EXPORTING
        columns              = VALUE #( ( 'VALUE' ) )
      EXCEPTIONS
        control_not_existing = 1
        control_dead         = 2
        cntl_system_error    = 3
        failed               = 4
        column_not_found     = 5
        hierarchy_column     = 6
        wrong_column_set     = 7 ).
    gv_state = |{ gv_state }, order with a column missing: { sy-subrc }|.
  ENDMETHOD.
ENDCLASS.

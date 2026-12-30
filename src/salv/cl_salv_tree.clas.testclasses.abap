CLASS lcl_salv_tree_event_handler DEFINITION.
  PUBLIC SECTION.
    DATA called TYPE abap_bool.
    METHODS handle_link
      FOR EVENT link_click OF cl_salv_events_tree
      IMPORTING
        columnname
        node_key.
ENDCLASS.

CLASS lcl_salv_tree_event_handler IMPLEMENTATION.
  METHOD handle_link.
    called = xsdbool( columnname = 'NAME' AND node_key IS NOT INITIAL ).
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_salv_tree_support DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS renders_hierarchy_and_state FOR TESTING
      RAISING
        cx_salv_msg
        cx_salv_error.
    METHODS renders_typed_items_and_events FOR TESTING
      RAISING
        cx_salv_msg
        cx_salv_error.
    METHODS keeps_tree_order_and_rows FOR TESTING
      RAISING
        cx_salv_msg
        cx_salv_error.
ENDCLASS.

CLASS cl_salv_tree DEFINITION LOCAL FRIENDS ltcl_salv_tree_support.

CLASS ltcl_salv_tree_support IMPLEMENTATION.
  METHOD renders_hierarchy_and_state.
    TYPES: BEGIN OF ty_row,
             id   TYPE i,
             name TYPE string,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lo_tree TYPE REF TO cl_salv_tree.
    DATA lo_root TYPE REF TO cl_salv_node.
    DATA lo_leaf TYPE REF TO cl_salv_node.
    DATA lt_selected TYPE salv_t_nodes.

    APPEND VALUE #( id = 1 name = 'Root' ) TO lt_rows.
    APPEND VALUE #( id = 2 name = 'Leaf <safe>' ) TO lt_rows.
    zcl_gg_gui_runtime=>clear( ).
    cl_salv_tree=>factory(
      EXPORTING
        hide_header = abap_false
      IMPORTING
        r_salv_tree = lo_tree
      CHANGING
        t_table     = lt_rows ).
    lo_root = lo_tree->get_nodes( )->add_node(
      text     = 'Root'
      folder   = abap_true
      expander = abap_true ).
    lo_leaf = lo_tree->get_nodes( )->add_node(
      related_node = lo_root->get_key( )
      text         = 'Leaf <safe>' ).
    APPEND VALUE #( node_key = lo_leaf->get_key( )
                    node     = lo_leaf ) TO lt_selected.
    lo_tree->get_selections( )->set_selected_nodes( lt_selected ).
    lo_tree->get_tree_settings( )->set_header( 'Tree header' ).
    lo_tree->get_nodes( )->expand_all( ).
    lo_tree->display( ).

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<table role="tree"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '>Tree header</h2>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Leaf &lt;safe&gt;' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-level="2"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-level="2"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'padding-left:18px' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'href="#wb-icon-folder-open"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'href="#wb-icon-file-code"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-selected="true"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-expanded="true"' ) ).
    lo_tree->get_nodes( )->collapse_all( ).
    lv_html = zcl_gg_gui_runtime=>render_html( ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'aria-expanded="false"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS | aria-selected="true" hidden| ) ).
  ENDMETHOD.

  METHOD renders_typed_items_and_events.
    TYPES: BEGIN OF ty_row,
             id   TYPE i,
             name TYPE string,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lo_tree TYPE REF TO cl_salv_tree.
    DATA lo_root TYPE REF TO cl_salv_node.
    DATA lo_leaf TYPE REF TO cl_salv_node.
    DATA ls_leaf TYPE ty_row.
    DATA lo_handler TYPE REF TO lcl_salv_tree_event_handler.
    DATA lo_events TYPE REF TO cl_salv_events_tree.

    lt_rows = VALUE #( ( id = 1 name = 'Root' )
                       ( id = 2 name = 'Leaf' ) ).
    ls_leaf = lt_rows[ 2 ].
    zcl_gg_gui_runtime=>clear( ).
    cl_salv_tree=>factory(
      IMPORTING
        r_salv_tree = lo_tree
      CHANGING
        t_table     = lt_rows ).
    lo_root = lo_tree->get_nodes( )->add_node(
      text   = 'Root'
      folder = abap_true ).
    lo_leaf = lo_tree->get_nodes( )->add_node(
      related_node = lo_root->get_key( )
      data_row     = ls_leaf
      text         = 'Leaf' ).
    lo_leaf->get_item( 'NAME' )->set_type( if_salv_c_item_type=>link ).
    lo_leaf->get_item( 'NAME' )->set_value( 'Open leaf' ).
    lo_root->get_item( 'ID' )->set_type( if_salv_c_item_type=>checkbox ).
    lo_root->get_item( 'ID' )->set_checked( abap_true ).
    lo_events = lo_tree->get_event( ).
    lo_handler = NEW lcl_salv_tree_event_handler( ).
    SET HANDLER lo_handler->handle_link FOR lo_events.
    lo_tree->on_link_click( node_key  = CONV #( lo_leaf->get_key( ) )
                            fieldname = `NAME` ).
    cl_abap_unit_assert=>assert_true( act = lo_handler->called ).
    lo_tree->display( ).

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'data-tree-action="link"' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'Open leaf' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'type="checkbox"' ) ).
  ENDMETHOD.

  METHOD keeps_tree_order_and_rows.
    TYPES: BEGIN OF ty_row,
             name   TYPE c LENGTH 10,
             amount TYPE i,
           END OF ty_row.
    DATA lt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA ls_row TYPE ty_row.
    DATA lo_tree TYPE REF TO cl_salv_tree.
    DATA lv_first TYPE i.
    DATA lv_second TYPE i.
    FIELD-SYMBOLS <row> TYPE ty_row.

    zcl_gg_gui_runtime=>clear( ).
    cl_salv_tree=>factory(
      IMPORTING
        r_salv_tree = lo_tree
      CHANGING
        t_table     = lt_rows ).
    DATA(lo_north) = lo_tree->get_nodes( )->add_node( text = 'North' ).
    DATA(lo_south) = lo_tree->get_nodes( )->add_node( text = 'South' ).
* The work area is reused for every node; each node keeps its own row.
    ls_row = VALUE #( name = 'Alpha' amount = 3 ).
    DATA(lo_alpha) = lo_tree->get_nodes( )->add_node(
      related_node = lo_north->get_key( )
      relationship = cl_gui_column_tree=>relat_last_child
      data_row     = ls_row
      text         = 'Alpha' ).
    ls_row = VALUE #( name = 'Beta' amount = 4 ).
    lo_tree->get_nodes( )->add_node(
      related_node = lo_alpha->get_key( )
      relationship = cl_gui_column_tree=>relat_prev_sibling
      data_row     = ls_row
      text         = 'Beta' ).
    DATA(lr_row) = lo_alpha->get_data_row( ).
    ASSIGN lr_row->* TO <row>.
    cl_abap_unit_assert=>assert_equals( act = <row>-name
                                        exp = 'Alpha' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lo_north->get_children( ) )
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lo_alpha->get_parent( )->get_key( )
                                        exp = lo_north->get_key( ) ).
    lo_tree->get_aggregations( )->add_aggregation( 'AMOUNT' ).
    lo_tree->display( ).

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).
* Beta was added last and comes before Alpha, which comes before South.
    FIND 'gg-tree-node-label">Beta' IN lv_html MATCH OFFSET lv_first.
    FIND 'gg-tree-node-label">Alpha' IN lv_html MATCH OFFSET lv_second.
    cl_abap_unit_assert=>assert_true( xsdbool( lv_first > 0 AND lv_first < lv_second ) ).
    FIND 'gg-tree-node-label">South' IN lv_html MATCH OFFSET lv_first.
    cl_abap_unit_assert=>assert_true( xsdbool( lv_second < lv_first ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_html CS 'gg-alv-tree-cell--total" data-fieldname="AMOUNT" data-total="true">7</td>' ) ).
    cl_abap_unit_assert=>assert_equals( act = lo_south->is_visible( )
                                        exp = abap_true ).
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.
ENDCLASS.

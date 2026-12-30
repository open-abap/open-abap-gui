CLASS ltcl_alv_tree DEFINITION DEFERRED.
CLASS cl_gui_alv_tree DEFINITION LOCAL FRIENDS ltcl_alv_tree.

CLASS ltcl_alv_tree DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_row,
             name   TYPE c LENGTH 10,
             amount TYPE p LENGTH 8 DECIMALS 2,
             pieces TYPE i,
           END OF ty_row.
    DATA mt_outtab TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA mo_tree TYPE REF TO cl_gui_alv_tree.

    METHODS setup.
    METHODS teardown.
    METHODS add
      IMPORTING
        relative      TYPE lvc_nkey OPTIONAL
        relationship  TYPE i DEFAULT cl_gui_column_tree=>relat_last_child
        text          TYPE lvc_value
        row           TYPE ty_row OPTIONAL
      RETURNING
        VALUE(result) TYPE lvc_nkey.
    METHODS order
      RETURNING
        VALUE(result) TYPE string.
    METHODS places_nodes_by_relationship FOR TESTING.
    METHODS keys_are_not_reused FOR TESTING.
    METHODS unknown_relative_is_rejected FOR TESTING.
    METHODS nodes_start_collapsed FOR TESTING.
    METHODS expands_levels_and_subtree FOR TESTING.
    METHODS calculates_parents FOR TESTING.
    METHODS changes_node_and_item FOR TESTING.
    METHODS keeps_checkbox_state FOR TESTING.
ENDCLASS.

CLASS ltcl_alv_tree IMPLEMENTATION.
  METHOD setup.
    DATA lt_fieldcat TYPE lvc_t_fcat.

    zcl_gg_gui_runtime=>clear( ).
    lt_fieldcat = VALUE #(
      ( fieldname = 'NAME' coltext = 'Name' )
      ( fieldname = 'AMOUNT' coltext = 'Amount' do_sum = 'X' )
      ( fieldname = 'PIECES' coltext = 'Pieces' do_sum = 'B' ) ).
    mo_tree = NEW #( parent     = NEW cl_gui_custom_container( container_name = 'TREE' )
                     no_toolbar = abap_true ).
    mo_tree->set_table_for_first_display(
      CHANGING
        it_outtab       = mt_outtab
        it_fieldcatalog = lt_fieldcat ).
  ENDMETHOD.

  METHOD teardown.
    zcl_gg_gui_runtime=>clear( ).
  ENDMETHOD.

  METHOD add.
    mo_tree->add_node(
      EXPORTING
        i_relat_node_key = relative
        i_relationship   = relationship
        i_node_text      = text
        is_outtab_line   = row
      IMPORTING
        e_new_node_key   = result
      EXCEPTIONS
        OTHERS           = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
  ENDMETHOD.

  METHOD order.
    DATA lt_labels TYPE match_result_tab.

    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).
    FIND ALL OCCURRENCES OF REGEX 'gg-tree-node-label">([^<]*)<' IN lv_html RESULTS lt_labels.
    LOOP AT lt_labels INTO DATA(ls_label).
      DATA(ls_text) = ls_label-submatches[ 1 ].
      result = |{ result }{ substring( val = lv_html
                                       off = ls_text-offset
                                       len = ls_text-length ) } |.
    ENDLOOP.
    CONDENSE result.
  ENDMETHOD.

  METHOD places_nodes_by_relationship.
    DATA(lv_b) = add( text = 'B' ).
    DATA(lv_b2) = add( relative = lv_b
                       text     = 'B2' ).
    add( relative     = lv_b2
         relationship = cl_gui_column_tree=>relat_prev_sibling
         text         = 'B1' ).
    add( relative     = lv_b2
         relationship = cl_gui_column_tree=>relat_next_sibling
         text         = 'B3' ).
    add( relative     = lv_b
         relationship = cl_gui_column_tree=>relat_first_child
         text         = 'B0' ).
    add( relative     = lv_b
         relationship = cl_gui_column_tree=>relat_prev_sibling
         text         = 'A' ).
    add( relative     = lv_b2
         relationship = cl_gui_column_tree=>relat_last_sibling
         text         = 'B4' ).
    add( relative     = lv_b
         relationship = cl_gui_column_tree=>relat_next_sibling
         text         = 'C' ).
    cl_abap_unit_assert=>assert_equals( act = order( )
                                        exp = 'A B B0 B1 B2 B3 B4 C' ).
  ENDMETHOD.

  METHOD keys_are_not_reused.
    DATA(lv_a) = add( text = 'A' ).
    DATA(lv_b) = add( text = 'B' ).
    mo_tree->delete_subtree( lv_a ).
    DATA(lv_c) = add( text = 'C' ).
    cl_abap_unit_assert=>assert_differs( act = lv_c
                                         exp = lv_b ).
    cl_abap_unit_assert=>assert_equals( act = order( )
                                        exp = 'B C' ).
  ENDMETHOD.

  METHOD unknown_relative_is_rejected.
    mo_tree->add_node(
      EXPORTING
        i_relat_node_key     = 'NOWHERE'
        i_relationship       = cl_gui_column_tree=>relat_last_child
        i_node_text          = 'X'
      EXCEPTIONS
        relat_node_not_found = 1
        node_not_found       = 2 ).
    cl_abap_unit_assert=>assert_equals( act = sy-subrc
                                        exp = 1 ).
  ENDMETHOD.

  METHOD nodes_start_collapsed.
    DATA lt_expanded TYPE lvc_t_nkey.
    DATA(lv_a) = add( text = 'A' ).
    add( relative = lv_a
         text     = 'A1' ).
    mo_tree->get_expanded_nodes( CHANGING ct_expanded_nodes = lt_expanded ).
    cl_abap_unit_assert=>assert_initial( lt_expanded ).
    cl_abap_unit_assert=>assert_true( xsdbool( zcl_gg_gui_runtime=>render_html( ) CS 'aria-expanded="false"' ) ).
    mo_tree->expand_node( lv_a ).
    mo_tree->get_expanded_nodes( CHANGING ct_expanded_nodes = lt_expanded ).
    cl_abap_unit_assert=>assert_equals( act = lt_expanded
                                        exp = VALUE lvc_t_nkey( ( lv_a ) ) ).
  ENDMETHOD.

  METHOD expands_levels_and_subtree.
    DATA lt_expanded TYPE lvc_t_nkey.
    DATA(lv_1) = add( text = '1' ).
    DATA(lv_2) = add( relative = lv_1
                      text     = '2' ).
    DATA(lv_3) = add( relative = lv_2
                      text     = '3' ).
    add( relative = lv_3
         text     = '4' ).
    mo_tree->expand_node( i_node_key    = lv_1
                          i_level_count = 2 ).
    mo_tree->get_expanded_nodes( CHANGING ct_expanded_nodes = lt_expanded ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_expanded )
                                        exp = 2 ).
    mo_tree->collapse_subtree( lv_1 ).
    mo_tree->get_expanded_nodes( CHANGING ct_expanded_nodes = lt_expanded ).
    cl_abap_unit_assert=>assert_initial( lt_expanded ).
    mo_tree->expand_node( i_node_key       = lv_1
                          i_expand_subtree = abap_true ).
    mo_tree->get_expanded_nodes( CHANGING ct_expanded_nodes = lt_expanded ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_expanded )
                                        exp = 3 ).
  ENDMETHOD.

  METHOD calculates_parents.
    DATA(lv_a) = add( text = 'A' ).
    DATA(lv_b) = add( relative = lv_a
                      text     = 'B' ).
    add( relative = lv_b
         text     = 'B1'
         row      = VALUE #( amount = '1.50' pieces = 7 ) ).
    add( relative = lv_a
         text     = 'A1'
         row      = VALUE #( amount = '2.25' pieces = 4 ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( zcl_gg_gui_runtime=>render_html( ) CS '>3.75</td>' ) ).
    mo_tree->update_calculations( ).
    DATA(lv_html) = zcl_gg_gui_runtime=>render_html( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_html CS 'data-fieldname="AMOUNT" data-total="true">3.75</td>' ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_html CS 'gg-alv-tree-cell--total" data-fieldname="PIECES" data-total="false">7</td>' ) ).
  ENDMETHOD.

  METHOD changes_node_and_item.
    DATA ls_row TYPE ty_row.
    DATA lv_text TYPE lvc_value.
    DATA(lv_a) = add( text = 'A'
                      row  = VALUE #( name = 'Old' ) ).
    mo_tree->change_node( i_node_key    = lv_a
                          i_outtab_line = VALUE ty_row( name = 'New' pieces = 2 )
                          i_node_text   = 'Renamed'
                          i_u_node_text = abap_true ).
    mo_tree->change_item( i_node_key  = lv_a
                          i_fieldname = 'PIECES'
                          i_data      = 9 ).
    mo_tree->get_outtab_line(
      EXPORTING
        i_node_key    = lv_a
      IMPORTING
        e_outtab_line = ls_row
        e_node_text   = lv_text ).
    cl_abap_unit_assert=>assert_equals( act = lv_text
                                        exp = 'Renamed' ).
    cl_abap_unit_assert=>assert_equals( act = ls_row
                                        exp = VALUE ty_row( name = 'New' pieces = 9 ) ).
* The program's output table holds the line as well.
    cl_abap_unit_assert=>assert_equals( act = lines( mt_outtab )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mt_outtab[ 1 ]
                                        exp = ls_row ).
  ENDMETHOD.

  METHOD keeps_checkbox_state.
    DATA lt_checked TYPE lvc_t_chit.
    DATA lv_key TYPE lvc_nkey.
    DATA lt_layout TYPE lvc_t_layi.

    lt_layout = VALUE #( ( fieldname = cl_gui_alv_tree=>c_hierarchy_column_name
                           class     = cl_gui_column_tree=>item_class_checkbox
                           editable  = abap_true ) ).
    mo_tree->add_node(
      EXPORTING
        i_relat_node_key = space
        i_relationship   = cl_gui_column_tree=>relat_last_child
        i_node_text      = 'Option'
        it_item_layout   = lt_layout
      IMPORTING
        e_new_node_key   = lv_key ).
    cl_abap_unit_assert=>assert_false( xsdbool( zcl_gg_gui_runtime=>render_html( ) CS ' checked' ) ).
    mo_tree->dispatch_frontend_event(
      event  = 'TREE_CHECKBOX'
      params = VALUE #(
        ( CONV string( lv_key ) )
        ( CONV string( cl_gui_alv_tree=>c_hierarchy_column_name ) )
        ( `` )
        ( `X` ) ) ).
    mo_tree->get_checked_items( IMPORTING et_checked_items = lt_checked ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_checked )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_true( xsdbool( zcl_gg_gui_runtime=>render_html( ) CS ' checked' ) ).
  ENDMETHOD.
ENDCLASS.

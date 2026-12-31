REPORT zgg_ex_218.

* The nodes of an ALV tree are added relative to other nodes, changed,
* deleted and totalled while the screen is shown.
TYPES: BEGIN OF ty_order,
         item   TYPE c LENGTH 10,
         pieces TYPE i,
         amount TYPE p LENGTH 8 DECIMALS 2,
       END OF ty_order.

CLASS lcl_tree DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS create.
    CLASS-METHODS add
      IMPORTING
        relative      TYPE lvc_nkey OPTIONAL
        relationship  TYPE i DEFAULT cl_gui_column_tree=>relat_last_child
        text          TYPE lvc_value
        order         TYPE ty_order OPTIONAL
      RETURNING
        VALUE(result) TYPE lvc_nkey.
    CLASS-METHODS execute
      IMPORTING
        fcode TYPE sy-ucomm.
ENDCLASS.

DATA gt_outtab TYPE STANDARD TABLE OF ty_order WITH DEFAULT KEY.
DATA go_container TYPE REF TO cl_gui_custom_container.
DATA go_tree TYPE REF TO cl_gui_alv_tree.
DATA gv_north TYPE lvc_nkey.
DATA gv_south TYPE lvc_nkey.
DATA gv_pump TYPE lvc_nkey.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_container IS INITIAL.
    lcl_tree=>create( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  DATA gv_fcode TYPE sy-ucomm.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  lcl_tree=>execute( gv_fcode ).
ENDMODULE.

CLASS lcl_tree IMPLEMENTATION.
  METHOD create.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA ls_header TYPE treev_hhdr.

    go_container = NEW #( container_name = 'CC_MAIN' ).
    go_tree = NEW #( parent         = go_container
                     no_html_header = abap_true ).
    lt_fieldcat = VALUE #(
      ( fieldname = 'ITEM' coltext = 'Item' outputlen = 10 )
      ( fieldname = 'PIECES' coltext = 'Pieces' outputlen = 8 do_sum = 'X' )
      ( fieldname = 'AMOUNT' coltext = 'Amount' outputlen = 12 do_sum = 'X' ) ).
    ls_header-heading = 'Region / order'.
    ls_header-width = 30.
    go_tree->set_table_for_first_display(
      EXPORTING
        is_hierarchy_header = ls_header
      CHANGING
        it_outtab           = gt_outtab
        it_fieldcatalog     = lt_fieldcat ).
    gv_north = add( text = 'North' ).
    gv_south = add( text = 'South' ).
    gv_pump = add( relative = gv_north
                   text     = 'Order 10'
                   order    = VALUE #( item = 'Pump' pieces = 2 amount = '200.00' ) ).
    add( relative = gv_north
         text     = 'Order 20'
         order    = VALUE #( item = 'Valve' pieces = 5 amount = '75.50' ) ).
    add( relative = gv_south
         text     = 'Order 30'
         order    = VALUE #( item = 'Filter' pieces = 1 amount = '20.00' ) ).
    go_tree->update_calculations( ).
    go_tree->frontend_update( ).
  ENDMETHOD.

  METHOD add.
    go_tree->add_node(
      EXPORTING
        i_relat_node_key     = relative
        i_relationship       = relationship
        i_node_text          = text
        is_outtab_line       = order
      IMPORTING
        e_new_node_key       = result
      EXCEPTIONS
        relat_node_not_found = 1
        node_not_found       = 2 ).
    IF sy-subrc <> 0.
      gv_state = |{ text }: the related node does not exist|.
    ENDIF.
  ENDMETHOD.

  METHOD execute.
    DATA lt_nodes TYPE lvc_t_nkey.
    DATA lv_parent TYPE lvc_nkey.
    DATA lv_text TYPE lvc_value.
    DATA ls_order TYPE ty_order.

    CASE fcode.
      WHEN 'EXPAND'.
        go_tree->expand_node( i_node_key = gv_north ).
        go_tree->get_expanded_nodes( CHANGING ct_expanded_nodes = lt_nodes ).
        gv_state = |{ lines( lt_nodes ) } node expanded|.
      WHEN 'COLLAPSE'.
        go_tree->collapse_subtree( gv_north ).
        gv_state = 'North collapsed'.
      WHEN 'BEFORE'.
        gv_state = 'Order 5 added before order 10'.
        add( relative     = gv_pump
             relationship = cl_gui_column_tree=>relat_prev_sibling
             text         = 'Order 5'
             order        = VALUE #( item = 'Hose' pieces = 4 amount = '12.00' ) ).
      WHEN 'NODE'.
        go_tree->get_outtab_line(
          EXPORTING
            i_node_key    = gv_pump
          IMPORTING
            e_outtab_line = ls_order ).
        ls_order-pieces = ls_order-pieces + 1.
        go_tree->change_node( i_node_key    = gv_pump
                              i_outtab_line = ls_order
                              i_node_text   = 'Order 10 (changed)'
                              i_u_node_text = abap_true ).
        gv_state = |Order 10 has { ls_order-pieces } pieces|.
      WHEN 'ITEM'.
        go_tree->change_item( i_node_key  = gv_pump
                              i_fieldname = 'ITEM'
                              i_data      = 'Big pump' ).
        go_tree->get_parent(
          EXPORTING
            i_node_key        = gv_pump
          IMPORTING
            e_parent_node_key = lv_parent ).
        go_tree->get_outtab_line(
          EXPORTING
            i_node_key  = lv_parent
          IMPORTING
            e_node_text = lv_text ).
        gv_state = |Item changed below { lv_text }|.
      WHEN 'TOTAL'.
        go_tree->update_calculations( ).
        go_tree->get_children(
          EXPORTING
            i_node_key  = gv_north
          IMPORTING
            et_children = lt_nodes ).
        gv_state = |Totals of { lines( lt_nodes ) } orders in North|.
      WHEN 'DELETE'.
        go_tree->delete_subtree(
          EXPORTING
            i_node_key            = gv_north
          EXCEPTIONS
            node_key_not_in_model = 1
            OTHERS                = 2 ).
        IF sy-subrc = 0.
          gv_state = 'North deleted'.
        ELSE.
          gv_state = 'North does not exist'.
        ENDIF.
      WHEN 'LOST'.
        add( relative = gv_north
             text     = 'Order 99' ).
      WHEN 'EMPTY'.
        go_tree->delete_all_nodes( ).
        gv_state = 'All nodes deleted'.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    go_tree->frontend_update( ).
  ENDMETHOD.
ENDCLASS.

REPORT zgg_ex_229.

* A list tree with headers shows the items up to LAST_HITEM in the hierarchy
* area and the others in the list area. Items have a length, a font, an
* alignment and a style of their own.
CLASS lcl_tree DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS headers.
    METHODS items.
    METHODS delete.

  PRIVATE SECTION.
    TYPES BEGIN OF ty_item.
    INCLUDE TYPE treev_item.
    TYPES text TYPE c LENGTH 40.
    TYPES END OF ty_item.
    TYPES ty_items TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY.

    DATA mo_container TYPE REF TO cl_gui_custom_container.
    DATA mo_tree TYPE REF TO cl_gui_list_tree.

    METHODS on_item
      FOR EVENT item_double_click OF cl_gui_list_tree
      IMPORTING node_key item_name.
    METHODS on_key
      FOR EVENT item_keypress OF cl_gui_list_tree
      IMPORTING node_key item_name key.
ENDCLASS.

DATA go_tree TYPE REF TO lcl_tree.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_tree IS INITIAL.
    go_tree = NEW #( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'HEADERS'.
      go_tree->headers( ).
    WHEN 'ITEMS'.
      go_tree->items( ).
    WHEN 'DELETE'.
      go_tree->delete( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_tree IMPLEMENTATION.
  METHOD constructor.
    DATA ls_header TYPE treev_hhdr.
    DATA lt_events TYPE cntl_simple_events.
    DATA lt_nodes TYPE treev_ntab.
    DATA lt_items TYPE ty_items.

    mo_container = NEW #( container_name = 'CC_MAIN' ).
    ls_header-heading = 'Object'.
    ls_header-width = 40.
    mo_tree = NEW #( parent              = mo_container
                     node_selection_mode = cl_gui_list_tree=>node_sel_mode_single
                     item_selection      = 'X'
                     with_headers        = 'X'
                     hierarchy_header    = ls_header ).
    mo_tree->list_header_set_text( 'Details' ).
    lt_events = VALUE #(
      ( eventid = cl_gui_list_tree=>eventid_item_double_click )
      ( eventid = cl_gui_list_tree=>eventid_item_keypress ) ).
    mo_tree->set_registered_events( lt_events ).
    mo_tree->add_key_stroke( cl_gui_list_tree=>key_f4 ).
    SET HANDLER on_item FOR mo_tree.
    SET HANDLER on_key FOR mo_tree.

    lt_nodes = VALUE #(
      ( node_key = 'PROG' isfolder = 'X' last_hitem = '1' )
      ( node_key = 'MAIN' relatkey = 'PROG' relatship = cl_gui_list_tree=>relat_last_child last_hitem = '2' )
      ( node_key = 'TEST' relatkey = 'PROG' relatship = cl_gui_list_tree=>relat_last_child last_hitem = '1' ) ).
    lt_items = VALUE #(
      ( node_key = 'PROG' item_name = '1' class = cl_gui_list_tree=>item_class_text text = 'Programs' )
      ( node_key = 'MAIN' item_name = '1' class = cl_gui_list_tree=>item_class_text text = 'ZMAIN' length = 10 )
      ( node_key = 'MAIN' item_name = '2' class = cl_gui_list_tree=>item_class_text text = 'active' )
      ( node_key = 'MAIN' item_name = '3' class = cl_gui_list_tree=>item_class_text text = 'Main program' length = 20 usebgcolor = 'X' )
      ( node_key = 'MAIN' item_name = '4' class = cl_gui_list_tree=>item_class_text text = 'WRITE' font = cl_gui_list_tree=>item_font_fixed )
      ( node_key = 'TEST' item_name = '1' class = cl_gui_list_tree=>item_class_text text = 'ZTEST' )
      ( node_key = 'TEST' item_name = '3' class = cl_gui_list_tree=>item_class_text text = 'Test program' length = 20 ) ).
    mo_tree->add_nodes_and_items( node_table                = lt_nodes
                                  item_table                = lt_items
                                  item_table_structure_name = 'MTREEITM' ).
    mo_tree->expand_root_nodes( ).
  ENDMETHOD.

  METHOD headers.
    DATA lv_width TYPE i.

    mo_tree->hierarchy_header_set_text( 'Program' ).
    mo_tree->hierarchy_header_set_tooltip( 'Programs of the package' ).
    mo_tree->hierarchy_header_set_width( width     = 240
                                         width_pix = 'X' ).
    mo_tree->hierarchy_header_get_width( IMPORTING width = lv_width ).
    mo_tree->list_header_set_text( 'Description' ).
    gv_state = |Hierarchy: { lv_width } pixels|.
  ENDMETHOD.

  METHOD items.
    mo_tree->item_set_text( node_key  = 'TEST'
                            item_name = '3'
                            text      = 'Unit test' ).
    mo_tree->item_set_alignment( node_key  = 'TEST'
                                 item_name = '3'
                                 alignment = cl_gui_list_tree=>align_right ).
    mo_tree->item_set_font( node_key  = 'TEST'
                            item_name = '3'
                            font      = cl_gui_list_tree=>item_font_fixed ).
    mo_tree->item_set_hidden( node_key  = 'MAIN'
                              item_name = '4'
                              hidden    = 'X' ).
    mo_tree->node_set_last_hierarchy_item( node_key            = 'MAIN'
                                           last_hierarchy_item = '1' ).
    mo_tree->item_set_text(
      EXPORTING
        node_key       = 'TEST'
        item_name      = '9'
        text           = 'none'
      EXCEPTIONS
        item_not_found = 1
        OTHERS         = 2 ).
    gv_state = |Items changed, item 9: { sy-subrc }|.
  ENDMETHOD.

  METHOD delete.
    mo_tree->delete_all_items_of_nodes( VALUE #( ( 'TEST' ) ) ).
    mo_tree->delete_nodes( VALUE #( ( 'MAIN' ) ) ).
    gv_state = 'ZMAIN and the items of ZTEST are deleted'.
  ENDMETHOD.

  METHOD on_item.
    gv_state = |Double click on { node_key } item { item_name }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_key.
    gv_state = |Key { key } on { node_key } item { item_name }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.
ENDCLASS.

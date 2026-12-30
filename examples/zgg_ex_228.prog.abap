REPORT zgg_ex_228.

* A column tree with check boxes, buttons and links as items; columns are
* added, hidden, moved and resized, and the headings react to clicks.
CLASS lcl_tree DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS reorder.
    METHODS columns.
    METHODS items.
    METHODS errors.

  PRIVATE SECTION.
    TYPES BEGIN OF ty_item.
    INCLUDE TYPE treev_item.
    TYPES text TYPE c LENGTH 40.
    TYPES END OF ty_item.
    TYPES ty_items TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY.

    DATA mo_container TYPE REF TO cl_gui_custom_container.
    DATA mo_tree TYPE REF TO cl_gui_column_tree.

    METHODS on_checkbox
      FOR EVENT checkbox_change OF cl_gui_column_tree
      IMPORTING node_key item_name checked.
    METHODS on_button
      FOR EVENT button_click OF cl_gui_column_tree
      IMPORTING node_key item_name.
    METHODS on_link
      FOR EVENT link_click OF cl_gui_column_tree
      IMPORTING node_key item_name.
    METHODS on_header
      FOR EVENT header_click OF cl_gui_column_tree
      IMPORTING header_name.
    METHODS on_item_menu
      FOR EVENT item_context_menu_request OF cl_gui_column_tree
      IMPORTING node_key item_name menu.
    METHODS on_item_function
      FOR EVENT item_context_menu_select OF cl_gui_column_tree
      IMPORTING node_key item_name fcode.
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
    WHEN 'ORDER'.
      go_tree->reorder( ).
    WHEN 'COLUMNS'.
      go_tree->columns( ).
    WHEN 'ITEMS'.
      go_tree->items( ).
    WHEN 'ERRORS'.
      go_tree->errors( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_tree IMPLEMENTATION.
  METHOD constructor.
    DATA ls_header TYPE treev_hhdr.
    DATA lt_events TYPE cntl_simple_events.
    DATA lt_nodes TYPE treev_ntab.
    DATA lt_items TYPE ty_items.

    mo_container = NEW #( container_name = 'CC_MAIN' ).
    ls_header-heading = 'Airline / flight'.
    ls_header-width = 30.
    mo_tree = NEW #( parent                = mo_container
                     node_selection_mode   = cl_gui_column_tree=>node_sel_mode_single
                     item_selection        = 'X'
                     hierarchy_column_name = 'FLIGHT'
                     hierarchy_header      = ls_header ).
    mo_tree->add_hierarchy_column( name = 'CITY' ).
    mo_tree->add_column( name        = 'BOOKED'
                         width       = 14
                         header_text = 'Booked' ).
    mo_tree->add_column( name           = 'PRICE'
                         width          = 12
                         alignment      = cl_gui_column_tree=>align_right
                         header_text    = 'Price'
                         header_tooltip = 'Price per seat' ).
    mo_tree->insert_column( name               = 'ACTION'
                            predecessor_column = 'BOOKED'
                            width              = 16
                            header_text        = 'Action' ).
    lt_events = VALUE #(
      ( eventid = cl_gui_column_tree=>eventid_checkbox_change )
      ( eventid = cl_gui_column_tree=>eventid_button_click )
      ( eventid = cl_gui_column_tree=>eventid_link_click )
      ( eventid = cl_gui_column_tree=>eventid_header_click )
      ( eventid = cl_gui_column_tree=>eventid_item_context_menu_req ) ).
    mo_tree->set_registered_events( lt_events ).
    SET HANDLER on_checkbox FOR mo_tree.
    SET HANDLER on_button FOR mo_tree.
    SET HANDLER on_link FOR mo_tree.
    SET HANDLER on_header FOR mo_tree.
    SET HANDLER on_item_menu FOR mo_tree.
    SET HANDLER on_item_function FOR mo_tree.

    lt_nodes = VALUE #(
      ( node_key = 'LH' isfolder = 'X' )
      ( node_key = 'LH400' relatkey = 'LH' relatship = cl_gui_column_tree=>relat_last_child )
      ( node_key = 'LH402' relatkey = 'LH' relatship = cl_gui_column_tree=>relat_last_child ) ).
    lt_items = VALUE #(
      ( node_key = 'LH' item_name = 'FLIGHT' class = cl_gui_column_tree=>item_class_text text = 'Lufthansa' )
      ( node_key = 'LH400' item_name = 'FLIGHT' class = cl_gui_column_tree=>item_class_text text = 'LH 400' )
      ( node_key = 'LH400' item_name = 'CITY' class = cl_gui_column_tree=>item_class_link text = 'New York' )
      ( node_key = 'LH400' item_name = 'BOOKED' class = cl_gui_column_tree=>item_class_checkbox editable = 'X' text = 'Confirmed' )
      ( node_key = 'LH400' item_name = 'ACTION' class = cl_gui_column_tree=>item_class_button text = 'Cancel' )
      ( node_key = 'LH400' item_name = 'PRICE' class = cl_gui_column_tree=>item_class_text text = '899.00' )
      ( node_key = 'LH402' item_name = 'FLIGHT' class = cl_gui_column_tree=>item_class_text text = 'LH 402' )
      ( node_key = 'LH402' item_name = 'BOOKED' class = cl_gui_column_tree=>item_class_checkbox chosen = 'X' text = 'Fixed' )
      ( node_key = 'LH402' item_name = 'PRICE' class = cl_gui_column_tree=>item_class_text text = '1,099.00' ) ).
    mo_tree->add_nodes_and_items( node_table                = lt_nodes
                                  item_table                = lt_items
                                  item_table_structure_name = 'MTREEITM' ).
    mo_tree->expand_root_nodes( ).
  ENDMETHOD.

  METHOD reorder.
    DATA lt_columns TYPE treev_cona.

    mo_tree->set_column_order( VALUE #( ( 'PRICE' ) ( 'BOOKED' ) ( 'ACTION' ) ) ).
    mo_tree->get_column_order( CHANGING columns = lt_columns ).
    gv_state = 'Order:'.
    LOOP AT lt_columns INTO DATA(lv_column).
      gv_state = |{ gv_state } { lv_column }|.
    ENDLOOP.
  ENDMETHOD.

  METHOD columns.
    DATA lv_width TYPE i.

    mo_tree->column_set_heading_text( column_name = 'PRICE'
                                      text        = 'Fare' ).
    mo_tree->column_set_alignment( column_name = 'PRICE'
                                   alignment   = cl_gui_column_tree=>align_center ).
    mo_tree->column_set_width( column_name = 'PRICE'
                               width       = 160
                               width_pix   = 'X' ).
    mo_tree->column_set_hidden( column_name = 'ACTION'
                                hidden      = 'X' ).
    mo_tree->hierarchy_header_set_text( 'Flight' ).
    mo_tree->hierarchy_header_set_width( width     = 300
                                         width_pix = 'X' ).
    mo_tree->column_get_width( EXPORTING column_name = 'PRICE'
                               IMPORTING width       = lv_width ).
    gv_state = |Fare is { lv_width } pixels wide|.
  ENDMETHOD.

  METHOD items.
    DATA lv_node TYPE tv_nodekey.
    DATA lv_item TYPE tv_itmname.

    mo_tree->item_set_text( node_key  = 'LH402'
                            item_name = 'PRICE'
                            text      = '1,199.00' ).
    mo_tree->item_set_style( node_key  = 'LH402'
                             item_name = 'PRICE'
                             style     = cl_gui_column_tree=>style_emphasized_positive ).
    mo_tree->item_set_disabled( node_key  = 'LH400'
                                item_name = 'ACTION'
                                disabled  = 'X' ).
    mo_tree->item_set_chosen( node_key  = 'LH400'
                              item_name = 'BOOKED'
                              chosen    = 'X' ).
    mo_tree->select_item( node_key  = 'LH402'
                          item_name = 'PRICE' ).
    mo_tree->get_selected_item( IMPORTING node_key  = lv_node
                                          item_name = lv_item ).
    gv_state = |Selected item: { lv_node } { lv_item }|.
  ENDMETHOD.

  METHOD errors.
    mo_tree->add_column(
      EXPORTING
        name          = 'PRICE'
        width         = 10
        header_text   = 'Twice'
      EXCEPTIONS
        column_exists = 1
        OTHERS        = 2 ).
    gv_state = |Twice: { sy-subrc }|.
    mo_tree->insert_column(
      EXPORTING
        name                         = 'NEW'
        predecessor_column           = 'NONE'
        width                        = 10
        header_text                  = 'New'
      EXCEPTIONS
        predecessor_column_not_found = 3
        OTHERS                       = 4 ).
    gv_state = |{ gv_state }, unknown predecessor: { sy-subrc }|.
    mo_tree->delete_column(
      EXPORTING
        column_name      = 'NONE'
      EXCEPTIONS
        column_not_found = 5
        OTHERS           = 6 ).
    gv_state = |{ gv_state }, unknown column: { sy-subrc }|.
  ENDMETHOD.

  METHOD on_checkbox.
    gv_state = |{ node_key } { item_name } is { COND string( WHEN checked = 'X' THEN 'set' ELSE 'not set' ) }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_button.
    gv_state = |Button { item_name } of { node_key }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_link.
    gv_state = |Link { item_name } of { node_key }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_header.
    gv_state = |Heading { header_name }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_item_menu.
    menu->add_function( fcode = 'INFO'
                        text  = |About { node_key } { item_name }| ).
  ENDMETHOD.

  METHOD on_item_function.
    gv_state = |{ fcode }: { node_key } { item_name }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.
ENDCLASS.

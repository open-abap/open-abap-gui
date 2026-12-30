REPORT zgg_ex_256.

* A tree model knows its columns, items, headers, settings and events, and goes
* on with a search where nodes still have to be loaded.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS columns.
    METHODS header.
    METHODS read_item.
    METHODS image.
    METHODS find.
    METHODS continue.
    METHODS expand.
    METHODS flags.
    METHODS clear_info.
    METHODS list.
    METHODS parts.
    METHODS simple.

  PRIVATE SECTION.
    DATA mo_container TYPE REF TO cl_gui_custom_container.
    DATA mo_columns TYPE REF TO cl_column_tree_model.
    DATA mo_list TYPE REF TO cl_list_tree_model.
    DATA mo_simple TYPE REF TO cl_simple_tree_model.
    DATA mo_drop TYPE REF TO cl_dragdrop.

    METHODS add_flight
      IMPORTING
        key      TYPE tm_nodekey
        parent   TYPE tm_nodekey OPTIONAL
        text     TYPE string
        seats    TYPE string OPTIONAL
        expander TYPE abap_bool OPTIONAL.

    METHODS add_columns.

    METHODS show_hits
      IMPORTING
        type  TYPE i
        count TYPE i
        node  TYPE tm_nodekey.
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
    WHEN 'COLUMNS'.
      go_model->columns( ).
    WHEN 'HEADER'.
      go_model->header( ).
    WHEN 'ITEM'.
      go_model->read_item( ).
    WHEN 'IMAGE'.
      go_model->image( ).
    WHEN 'FIND'.
      go_model->find( ).
    WHEN 'MORE'.
      go_model->continue( ).
    WHEN 'OPENALL'.
      go_model->expand( ).
    WHEN 'FLAGS'.
      go_model->flags( ).
    WHEN 'CLEAR'.
      go_model->clear_info( ).
    WHEN 'LIST'.
      go_model->list( ).
    WHEN 'PARTS'.
      go_model->parts( ).
    WHEN 'SIMPLE'.
      go_model->simple( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_container = NEW #( container_name = 'CC_MAIN' ).
    mo_columns = NEW #( node_selection_mode   = cl_tree_model=>node_sel_mode_single
                        item_selection        = abap_true
                        hierarchy_column_name = 'FLIGHT'
                        hierarchy_header      = VALUE #( heading = 'Flight'
                                                         tooltip = 'All flights'
                                                         width   = 30 ) ).
    add_columns( ).
    add_flight( key  = 'EUROPE'
                text = 'Flights in Europe' ).
    add_flight( key    = 'LH400'
                parent = 'EUROPE'
                text   = 'Flight LH 400'
                seats  = '12' ).
    add_flight( key      = 'ASIA'
                text     = 'Flights in Asia'
                expander = abap_true ).
    mo_columns->add_style_info( style = cl_tree_model=>style_emphasized_b
                                info  = 'Nearly full' ).
    mo_columns->add_style_info( style = cl_tree_model=>style_emphasized_c
                                info  = 'Full' ).
    mo_columns->node_set_style( node_key = 'LH400'
                                style    = cl_tree_model=>style_emphasized_b ).
    mo_columns->create_tree_control( parent = mo_container ).
  ENDMETHOD.

  METHOD add_columns.
    mo_columns->add_column( name        = 'SEATS'
                            width       = 10
                            header_text = 'Seats' ).
    mo_columns->add_column( name        = 'PRICE'
                            width       = 10
                            header_text = 'Price' ).
    mo_columns->add_column( name        = 'NOTE'
                            width       = 20
                            header_text = 'Note' ).
    mo_columns->set_column_order_frozen( abap_true ).
  ENDMETHOD.

  METHOD add_flight.
    mo_columns->add_node( node_key          = key
                          relative_node_key = parent
                          relationship      = COND #( WHEN parent IS NOT INITIAL THEN cl_tree_model=>relat_last_child )
                          isfolder          = xsdbool( parent IS INITIAL )
                          expander          = expander
                          item_table        = VALUE #( class = cl_item_tree_model=>item_class_text
                                                       ( item_name = 'FLIGHT' text = text )
                                                       ( item_name = 'SEATS' text = seats ) ) ).
  ENDMETHOD.

  METHOD columns.
    mo_columns->column_get_next_sibling(
      EXPORTING
        column_name         = 'PRICE'
      IMPORTING
        sibling_column_name = DATA(lv_next) ).
    mo_columns->column_get_prev_sibling(
      EXPORTING
        column_name         = 'PRICE'
      IMPORTING
        sibling_column_name = DATA(lv_previous) ).
    mo_columns->column_get_next_sibling(
      EXPORTING
        column_name                = 'FLIGHT'
      EXCEPTIONS
        column_not_found           = 1
        column_is_hierarchy_column = 2 ).
    DATA(lv_subrc) = sy-subrc.
    gv_state = |{ mo_columns->get_first_column( ) }: { lv_previous } < PRICE < { lv_next }, hierarchy { lv_subrc }|.
  ENDMETHOD.

  METHOD header.
    mo_columns->hierarchy_header_get_props( IMPORTING properties = DATA(ls_header) ).
    gv_state = |{ ls_header-heading }/{ ls_header-tooltip }/{ ls_header-width }|.
  ENDMETHOD.

  METHOD read_item.
    mo_columns->node_get_item(
      EXPORTING
        node_key  = 'LH400'
        item_name = 'SEATS'
      IMPORTING
        item      = DATA(ls_item) ).
    mo_columns->node_get_item(
      EXPORTING
        node_key       = 'LH400'
        item_name      = 'PRICE'
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    gv_state = |Seats { ls_item-text }, price { sy-subrc }|.
  ENDMETHOD.

  METHOD image.
    mo_columns->item_set_image( node_key  = 'LH400'
                                item_name = 'SEATS'
                                image     = '@5D@' ).
    mo_columns->update_view( ).
  ENDMETHOD.

  METHOD find.
    mo_columns->find_all(
      EXPORTING
        search_string            = 'Flight'
        stop_at_expander_node    = abap_true
      IMPORTING
        result_type              = DATA(lv_type)
        result_item_key_table    = DATA(lt_items)
        result_expander_node_key = DATA(lv_node) ).
    show_hits( type  = lv_type
               count = lines( lt_items )
               node  = lv_node ).
  ENDMETHOD.

  METHOD continue.
    IF mo_columns->get_nr_of_nodes( ) = 3.
      add_flight( key    = 'LH710'
                  parent = 'ASIA'
                  text   = 'Flight LH 710'
                  seats  = '3' ).
    ENDIF.
    mo_columns->find_all_continue(
      IMPORTING
        result_type              = DATA(lv_type)
        result_item_key_table    = DATA(lt_items)
        result_expander_node_key = DATA(lv_node) ).
    show_hits( type  = lv_type
               count = lines( lt_items )
               node  = lv_node ).
  ENDMETHOD.

  METHOD show_hits.
    gv_state = SWITCH #( type
                         WHEN cl_tree_model=>find_expander_node_hit THEN |{ count } hits, { node } is not loaded|
                         WHEN cl_tree_model=>find_match THEN |{ count } hits, all loaded|
                         ELSE 'No hit' ).
  ENDMETHOD.

  METHOD expand.
    mo_columns->save_expand_subtree(
      EXPORTING
        node_key           = 'EUROPE'
      IMPORTING
        all_nodes_expanded = DATA(lv_all) ).
    gv_state = |{ mo_columns->get_nr_of_root_nodes( ) } roots, all open: { lv_all }|.
  ENDMETHOD.

  METHOD flags.
    DATA lt_events TYPE cntl_simple_events.

    IF mo_drop IS NOT BOUND.
      mo_drop = NEW #( ).
      mo_drop->add( flavor     = 'Seat'
                    dragsrc    = abap_true
                    droptarget = abap_true ).
    ENDIF.
    mo_drop->get_handle( IMPORTING handle = DATA(lv_handle) ).
    mo_columns->node_set_dragdropid( node_key   = 'LH400'
                                     dragdropid = CONV #( lv_handle ) ).
    mo_columns->set_default_drop( mo_drop ).
    mo_columns->set_folder_show_exp_image( abap_true ).
    mo_columns->set_ctx_menu_select_event_appl( abap_true ).
    mo_columns->set_disable_sel_change_ctx_men( abap_true ).
    mo_columns->set_registered_events( VALUE #( ( eventid = cl_item_tree_model=>eventid_item_double_click appl_event = abap_true ) ) ).
    mo_columns->get_registered_events( IMPORTING events = lt_events ).
    DATA(lv_drop) = xsdbool( mo_columns->get_default_drop( ) = mo_drop ).
    gv_state = |{ mo_columns->get_item_selection( ) }{ mo_columns->get_folder_show_exp_image( ) }{ mo_columns->get_ctx_menu_select_event_appl( ) }{ lv_drop } { lines( lt_events ) }|.
  ENDMETHOD.

  METHOD clear_info.
    mo_columns->clear_style_info( cl_tree_model=>style_emphasized_b ).
    mo_columns->clear_all_style_infos( ).
  ENDMETHOD.

  METHOD list.
    mo_columns->delete_all_nodes( ).
    mo_list = NEW #( node_selection_mode = cl_tree_model=>node_sel_mode_single
                     item_selection      = abap_true
                     with_headers        = abap_true
                     hierarchy_header    = VALUE #( heading = 'Part'
                                                    width   = 20 )
                     list_header         = VALUE #( heading = 'Stock' ) ).
    mo_list->add_node( node_key   = 'ENGINE'
                       isfolder   = abap_false
                       item_table = VALUE #( class = cl_item_tree_model=>item_class_text
                                             ( item_name = '1' text = 'Engine' length = 10 )
                                             ( item_name = '2' text = '17 pieces in Hamburg' length = 9 ) ) ).
    mo_container->free( ).
    mo_container = NEW #( container_name = 'CC_MAIN' ).
    mo_list->create_tree_control( parent = mo_container ).
    gv_state = 'List tree'.
  ENDMETHOD.

  METHOD parts.
    IF mo_list IS NOT BOUND.
      list( ).
    ENDIF.
    mo_list->node_get_item(
      EXPORTING
        node_key  = 'ENGINE'
        item_name = '2'
      IMPORTING
        item      = DATA(ls_item) ).
    mo_list->item_set_length( node_key  = 'ENGINE'
                              item_name = '2'
                              length    = 30 ).
    mo_list->list_header_set_t_image( '@5B@' ).
    mo_list->get_with_headers( IMPORTING with_headers = DATA(lv_headers) ).
    mo_list->hierarchy_header_get_props( IMPORTING properties = DATA(ls_header) ).
    gv_state = |{ ls_item-text }: { ls_item-length }, headers { lv_headers }, { ls_header-heading }|.
  ENDMETHOD.

  METHOD simple.
    DATA lt_events TYPE cntl_simple_events.

    mo_simple = NEW #( node_selection_mode = cl_tree_model=>node_sel_mode_single ).
    mo_simple->set_registered_events( VALUE #( ( eventid = cl_simple_tree_model=>eventid_node_double_click ) ) ).
    mo_simple->add_node( node_key = 'A'
                         isfolder = abap_false
                         text     = 'Wing left' ).
    mo_simple->add_node( node_key = 'B'
                         isfolder = abap_true
                         expander = abap_true
                         text     = 'Wing parts' ).
    mo_simple->add_node( node_key = 'C'
                         isfolder = abap_false
                         text     = 'Wing right' ).
    mo_container->free( ).
    mo_container = NEW #( container_name = 'CC_MAIN' ).
    mo_simple->create_tree_control( parent = mo_container ).
    mo_simple->find_all(
      EXPORTING
        search_string         = 'Wing'
        stop_at_expander_node = abap_true
      IMPORTING
        result_node_key_table = DATA(lt_first) ).
    mo_simple->find_all_continue( IMPORTING result_node_key_table = DATA(lt_rest) ).
    mo_simple->get_registered_events( IMPORTING events = lt_events ).
    gv_state = |{ lines( lt_first ) } wings, then { lines( lt_rest ) }, { lines( lt_events ) } event|.
  ENDMETHOD.
ENDCLASS.

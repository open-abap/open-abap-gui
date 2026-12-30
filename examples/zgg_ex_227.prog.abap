REPORT zgg_ex_227.

* The operations of a simple tree: nodes placed by their relationship, moved
* and deleted; several selected nodes; keys, context menus and scrolling.
CLASS lcl_tree DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS move.
    METHODS change.
    METHODS read_selection.
    METHODS select_all.
    METHODS scroll_to_end.
    METHODS delete.

  PRIVATE SECTION.
    TYPES BEGIN OF ty_node.
    INCLUDE TYPE treev_node.
    TYPES text TYPE c LENGTH 40.
    TYPES END OF ty_node.
    TYPES ty_nodes TYPE STANDARD TABLE OF ty_node WITH DEFAULT KEY.

    DATA mo_container TYPE REF TO cl_gui_custom_container.
    DATA mo_tree TYPE REF TO cl_gui_simple_tree.

    METHODS add
      IMPORTING
        nodes TYPE ty_nodes.
    METHODS on_key
      FOR EVENT node_keypress OF cl_gui_simple_tree
      IMPORTING node_key key.
    METHODS on_node_menu
      FOR EVENT node_context_menu_request OF cl_gui_simple_tree
      IMPORTING node_key menu.
    METHODS on_node_function
      FOR EVENT node_context_menu_select OF cl_gui_simple_tree
      IMPORTING node_key fcode.
    METHODS on_default_menu
      FOR EVENT default_context_menu_request OF cl_gui_simple_tree
      IMPORTING menu.
    METHODS on_default_function
      FOR EVENT default_context_menu_select OF cl_gui_simple_tree
      IMPORTING fcode.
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
    WHEN 'MOVE'.
      go_tree->move( ).
    WHEN 'CHANGE'.
      go_tree->change( ).
    WHEN 'READ'.
      go_tree->read_selection( ).
    WHEN 'ALL'.
      go_tree->select_all( ).
    WHEN 'SCROLL'.
      go_tree->scroll_to_end( ).
    WHEN 'DELETE'.
      go_tree->delete( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_tree IMPLEMENTATION.
  METHOD constructor.
    DATA lt_events TYPE cntl_simple_events.

    mo_container = NEW #( container_name = 'CC_MAIN' ).
    mo_tree = NEW #( parent              = mo_container
                     node_selection_mode = cl_gui_simple_tree=>node_sel_mode_multiple ).
    lt_events = VALUE #(
      ( eventid = cl_gui_simple_tree=>eventid_node_keypress )
      ( eventid = cl_gui_simple_tree=>eventid_node_context_menu_req )
      ( eventid = cl_gui_simple_tree=>eventid_def_context_menu_req ) ).
    mo_tree->set_registered_events( lt_events ).
    SET HANDLER on_key FOR mo_tree.
    SET HANDLER on_node_menu FOR mo_tree.
    SET HANDLER on_node_function FOR mo_tree.
    SET HANDLER on_default_menu FOR mo_tree.
    SET HANDLER on_default_function FOR mo_tree.
    mo_tree->add_key_stroke( cl_gui_simple_tree=>key_delete ).
    mo_tree->add_key_stroke( cl_gui_simple_tree=>key_copy ).

* The rows come in any order of siblings; RELATSHIP decides the place.
    add( VALUE #(
      ( node_key = 'EU' isfolder = 'X' text = 'Europe' )
      ( node_key = 'PAR' relatkey = 'EU' relatship = cl_gui_simple_tree=>relat_last_child text = 'Paris' )
      ( node_key = 'BER' relatkey = 'EU' relatship = cl_gui_simple_tree=>relat_first_child text = 'Berlin' )
      ( node_key = 'ROM' relatkey = 'PAR' relatship = cl_gui_simple_tree=>relat_next_sibling text = 'Rome' )
      ( node_key = 'CPH' relatkey = 'PAR' relatship = cl_gui_simple_tree=>relat_prev_sibling text = 'Copenhagen' )
      ( node_key = 'US' relatkey = 'EU' relatship = cl_gui_simple_tree=>relat_last_sibling isfolder = 'X' text = 'America' )
      ( node_key = 'NYC' relatkey = 'US' relatship = cl_gui_simple_tree=>relat_last_child text = 'New York' ) ) ).
    mo_tree->expand_root_nodes( ).
  ENDMETHOD.

  METHOD add.
    mo_tree->add_nodes(
      EXPORTING
        table_structure_name           = 'MTREESNODE'
        node_table                     = nodes
      EXCEPTIONS
        error_in_node_table            = 1
        failed                         = 2
        dp_error                       = 3
        table_structure_name_not_found = 4
        OTHERS                         = 5 ).
    IF sy-subrc <> 0.
      gv_state = |The nodes were rejected: { sy-subrc }|.
    ENDIF.
  ENDMETHOD.

  METHOD move.
    mo_tree->move_node(
      EXPORTING
        node_key  = 'ROM'
        relatkey  = 'US'
        relatship = cl_gui_simple_tree=>relat_first_child
      EXCEPTIONS
        OTHERS    = 1 ).
    IF sy-subrc = 0.
      gv_state = 'Rome moved to America'.
    ENDIF.
* A node cannot be moved below itself.
    mo_tree->move_node(
      EXPORTING
        node_key  = 'EU'
        relatkey  = 'BER'
        relatship = cl_gui_simple_tree=>relat_next_sibling
      EXCEPTIONS
        OTHERS    = 1 ).
    IF sy-subrc <> 0.
      gv_state = |{ gv_state }, Europe stays|.
    ENDIF.
  ENDMETHOD.

  METHOD change.
    mo_tree->node_set_style( node_key = 'BER'
                             style    = cl_gui_simple_tree=>style_emphasized_negative ).
    mo_tree->node_set_disabled( node_key = 'PAR'
                                disabled = 'X' ).
    mo_tree->node_set_hidden( node_key = 'CPH'
                              hidden   = 'X' ).
    mo_tree->node_set_n_image( node_key = 'ROM'
                               n_image  = 'BNONE' ).
    gv_state = 'Berlin red, Paris locked, Copenhagen hidden'.
  ENDMETHOD.

  METHOD read_selection.
    DATA lt_keys TYPE treev_nks.

    mo_tree->get_selected_nodes( CHANGING node_key_table = lt_keys ).
    gv_state = 'Selected:'.
    LOOP AT lt_keys INTO DATA(lv_key).
      gv_state = |{ gv_state } { lv_key }|.
    ENDLOOP.
    mo_tree->get_selected_node( EXCEPTIONS single_node_selection_only = 1
                                           OTHERS                     = 2 ).
    IF sy-subrc = 1.
      gv_state = |{ gv_state } (multiple selection)|.
    ENDIF.
  ENDMETHOD.

  METHOD select_all.
    mo_tree->unselect_all( ).
    mo_tree->select_nodes( VALUE #( ( 'BER' ) ( 'PAR' ) ( 'NYC' ) ) ).
    mo_tree->unselect_nodes( VALUE #( ( 'PAR' ) ) ).
    read_selection( ).
  ENDMETHOD.

  METHOD scroll_to_end.
    DATA lt_nodes TYPE ty_nodes.

    DO 40 TIMES.
      APPEND VALUE #( node_key  = |N{ sy-index }|
                      relatkey  = 'US'
                      relatship = cl_gui_simple_tree=>relat_last_child
                      text      = |Airport { sy-index }| ) TO lt_nodes.
    ENDDO.
    add( lt_nodes ).
    mo_tree->expand_node( 'US' ).
    mo_tree->ensure_visible( 'N40' ).
    gv_state = 'Airport 40 is in view'.
  ENDMETHOD.

  METHOD delete.
    DATA lv_top TYPE tv_nodekey.
    DATA lt_open TYPE treev_nks.

    mo_tree->get_top_node( IMPORTING node_key = lv_top ).
    mo_tree->get_expanded_nodes( CHANGING node_key_table = lt_open ).
    mo_tree->delete_node( 'US' ).
    gv_state = |Top node { lv_top }, { lines( lt_open ) } open, America deleted|.
  ENDMETHOD.

  METHOD on_key.
    gv_state = SWITCH #( key WHEN cl_gui_simple_tree=>key_delete THEN |Delete on { node_key }|
                             WHEN cl_gui_simple_tree=>key_copy THEN |Copy on { node_key }| ).
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_node_menu.
    menu->add_function( fcode = 'SHOW'
                        text  = |Show { node_key }| ).
  ENDMETHOD.

  METHOD on_node_function.
    gv_state = |{ fcode } for node { node_key }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_default_menu.
    menu->add_function( fcode = 'REFRESH'
                        text  = 'Refresh tree' ).
  ENDMETHOD.

  METHOD on_default_function.
    gv_state = |{ fcode } for the tree|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.
ENDCLASS.

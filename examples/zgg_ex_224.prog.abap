REPORT zgg_ex_224.

* The program fills the context menu of a node or an item, and reads and
* sets the selection of the tree.
TYPES: BEGIN OF ty_part,
         part   TYPE c LENGTH 10,
         stock  TYPE i,
         active TYPE c LENGTH 1,
       END OF ty_part.

CLASS lcl_tree DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS create.
    CLASS-METHODS add
      IMPORTING
        parent        TYPE lvc_nkey OPTIONAL
        text          TYPE lvc_value
        part          TYPE ty_part OPTIONAL
      RETURNING
        VALUE(result) TYPE lvc_nkey.
    CLASS-METHODS execute
      IMPORTING
        fcode TYPE sy-ucomm.
    CLASS-METHODS names
      IMPORTING
        nodes         TYPE lvc_t_nkey
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS on_node_menu FOR EVENT node_context_menu_request OF cl_gui_alv_tree
      IMPORTING
        node_key
        menu.
    CLASS-METHODS on_node_function FOR EVENT node_context_menu_selected OF cl_gui_alv_tree
      IMPORTING
        fcode
        node_key.
    CLASS-METHODS on_item_menu FOR EVENT item_context_menu_request OF cl_gui_alv_tree
      IMPORTING
        fieldname
        menu
        node_key.
    CLASS-METHODS on_item_function FOR EVENT item_context_menu_selected OF cl_gui_alv_tree
      IMPORTING
        fcode
        fieldname
        node_key.

  PRIVATE SECTION.
    CLASS-METHODS set_layout.
    CLASS-METHODS node_name
      IMPORTING
        node_key      TYPE lvc_nkey
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

DATA gt_outtab TYPE STANDARD TABLE OF ty_part WITH DEFAULT KEY.
DATA go_container TYPE REF TO cl_gui_custom_container.
DATA go_tree TYPE REF TO cl_gui_alv_tree.
DATA gv_engine TYPE lvc_nkey.
DATA gv_pump TYPE lvc_nkey.
DATA gv_valve TYPE lvc_nkey.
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
    DATA ls_header TYPE treev_hhdr.
    DATA lt_events TYPE cntl_simple_events.
    DATA lt_fieldcat TYPE lvc_t_fcat.

    go_container = NEW #( container_name = 'CC_MAIN' ).
    go_tree = NEW #( parent              = go_container
                     node_selection_mode = cl_gui_column_tree=>node_sel_mode_multiple
                     item_selection      = abap_false
                     no_html_header      = abap_true ).
    ls_header-heading = 'Structure'.
    ls_header-width = 30.
    lt_fieldcat = VALUE #(
      ( fieldname = 'PART' coltext = 'Part' outputlen = 10 )
      ( fieldname = 'STOCK' coltext = 'Stock' outputlen = 8 )
      ( fieldname = 'ACTIVE' coltext = 'Active' outputlen = 8 checkbox = 'X' ) ).
    go_tree->set_table_for_first_display(
      EXPORTING
        is_hierarchy_header = ls_header
      CHANGING
        it_outtab           = gt_outtab
        it_fieldcatalog     = lt_fieldcat ).
    lt_events = VALUE #(
      ( eventid = cl_gui_column_tree=>eventid_node_context_menu_req appl_event = abap_true )
      ( eventid = cl_gui_column_tree=>eventid_item_context_menu_req appl_event = abap_true ) ).
    go_tree->set_registered_events( lt_events ).
    SET HANDLER on_node_menu FOR go_tree.
    SET HANDLER on_node_function FOR go_tree.
    SET HANDLER on_item_menu FOR go_tree.
    SET HANDLER on_item_function FOR go_tree.

    gv_engine = add( text = 'Engine' ).
    gv_pump = add( parent = gv_engine
                   text   = 'Pump'
                   part   = VALUE #( part = 'P-100' stock = 1250 active = 'X' ) ).
    add( parent = gv_pump
         text   = 'Seal'
         part   = VALUE #( part = 'S-010' stock = 40 ) ).
    gv_valve = add( parent = gv_engine
                    text   = 'Valve'
                    part   = VALUE #( part = 'V-200' stock = 8 active = 'X' ) ).
    go_tree->expand_node( i_node_key       = gv_engine
                          i_expand_subtree = abap_true ).
    set_layout( ).
    go_tree->frontend_update( ).
  ENDMETHOD.

  METHOD set_layout.
    go_tree->column_optimize( i_start_column = 'PART'
                              i_end_column   = 'STOCK' ).
  ENDMETHOD.

  METHOD add.
    go_tree->add_node(
      EXPORTING
        i_relat_node_key     = parent
        i_relationship       = cl_gui_column_tree=>relat_last_child
        i_node_text          = text
        is_outtab_line       = part
      IMPORTING
        e_new_node_key       = result
      EXCEPTIONS
        relat_node_not_found = 1
        node_not_found       = 2 ).
    IF sy-subrc <> 0.
      gv_state = |{ text }: the related node does not exist|.
    ENDIF.
  ENDMETHOD.

  METHOD node_name.
    DATA lv_text TYPE lvc_value.

    go_tree->get_outtab_line(
      EXPORTING
        i_node_key     = node_key
      IMPORTING
        e_node_text    = lv_text
      EXCEPTIONS
        node_not_found = 1 ).
    result = COND #( WHEN sy-subrc = 0 THEN lv_text ELSE '?' ).
  ENDMETHOD.

  METHOD names.
    LOOP AT nodes INTO DATA(lv_node).
      result = |{ result }{ COND string( WHEN result IS NOT INITIAL THEN `, ` ) }{ node_name( lv_node ) }|.
    ENDLOOP.
    IF result IS INITIAL.
      result = 'none'.
    ENDIF.
  ENDMETHOD.

  METHOD on_node_menu.
    DATA lt_children TYPE lvc_t_nkey.

    menu->add_function( fcode = 'OPEN'
                        text  = |Open { node_name( node_key ) }| ).
    go_tree->get_children(
      EXPORTING
        i_node_key  = node_key
      IMPORTING
        et_children = lt_children ).
    menu->add_function( fcode    = 'CHILDREN'
                        text     = 'List children'
                        disabled = xsdbool( lt_children IS INITIAL ) ).
  ENDMETHOD.

  METHOD on_node_function.
    DATA lt_children TYPE lvc_t_nkey.

    IF fcode = 'CHILDREN'.
      go_tree->get_children(
        EXPORTING
          i_node_key  = node_key
        IMPORTING
          et_children = lt_children ).
      gv_state = |{ node_name( node_key ) } has { names( lt_children ) }|.
    ELSE.
      gv_state = |{ fcode } { node_name( node_key ) }|.
    ENDIF.
  ENDMETHOD.

  METHOD on_item_menu.
    menu->add_function( fcode = 'COPY'
                        text  = |Copy { fieldname }| ).
    IF fieldname = 'STOCK'.
      menu->add_separator( ).
      menu->add_function( fcode = 'REORDER'
                          text  = |Reorder { node_name( node_key ) }| ).
    ENDIF.
  ENDMETHOD.

  METHOD on_item_function.
    gv_state = |{ fcode } { fieldname } of { node_name( node_key ) }|.
  ENDMETHOD.

  METHOD execute.
    DATA lt_nodes TYPE lvc_t_nkey.
    DATA lv_node TYPE lvc_nkey.

    CASE fcode.
      WHEN 'SELECT'.
        lt_nodes = VALUE #( ( gv_pump ) ( gv_valve ) ).
        go_tree->set_selected_nodes( lt_nodes ).
        gv_state = 'Pump and valve selected'.
      WHEN 'UNSELECT'.
        lt_nodes = VALUE #( ( gv_pump ) ).
        go_tree->unselect_nodes( lt_nodes ).
        gv_state = 'Pump not selected any more'.
      WHEN 'READ'.
        go_tree->get_selected_nodes( CHANGING ct_selected_nodes = lt_nodes ).
        gv_state = |Selected: { names( lt_nodes ) }|.
      WHEN 'SUBTREE'.
        go_tree->get_subtree(
          EXPORTING
            i_node_key       = gv_engine
          IMPORTING
            et_subtree_nodes = lt_nodes ).
        gv_state = |Subtree: { names( lt_nodes ) }|.
      WHEN 'TOP'.
        go_tree->set_top_node( gv_pump ).
        go_tree->get_top_node( IMPORTING e_node_key = lv_node ).
        gv_state = |{ node_name( lv_node ) } is at the top|.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.

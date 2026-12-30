CLASS cl_gui_alv_tree DEFINITION INHERITING FROM cl_alv_tree_base PUBLIC GLOBAL FRIENDS cl_salv_tree.
  PUBLIC SECTION.

    METHODS constructor
      IMPORTING
        parent              TYPE REF TO cl_gui_container OPTIONAL
        node_selection_mode TYPE i DEFAULT cl_gui_column_tree=>node_sel_mode_single
        item_selection      TYPE abap_bool DEFAULT 'X'
        no_toolbar          TYPE abap_bool OPTIONAL
        no_html_header      TYPE abap_bool OPTIONAL.

    METHODS collapse_subtree
      IMPORTING
        i_node_key TYPE lvc_nkey.

    METHODS get_parent
      IMPORTING
        i_node_key        TYPE lvc_nkey
      EXPORTING
        e_parent_node_key TYPE lvc_nkey.

    METHODS set_hierarchy_header
      IMPORTING
        is_hierarchy_header TYPE treev_hhdr
        u_t_image           TYPE abap_bool DEFAULT abap_true
        u_heading           TYPE abap_bool DEFAULT abap_true
        u_tooltip           TYPE abap_bool DEFAULT abap_true
        u_width             TYPE abap_bool DEFAULT abap_true.

    EVENTS checkbox_change
      EXPORTING
        VALUE(checked)   TYPE c
        VALUE(fieldname) TYPE lvc_fname
        VALUE(node_key)  TYPE lvc_nkey.

    EVENTS node_context_menu_request
      EXPORTING
        VALUE(node_key) TYPE lvc_nkey
        VALUE(menu)     TYPE REF TO cl_ctmenu.

    EVENTS node_context_menu_selected
      EXPORTING
        VALUE(fcode)    TYPE sy-ucomm
        VALUE(node_key) TYPE lvc_nkey.

    EVENTS item_context_menu_request
      EXPORTING
        VALUE(fieldname) TYPE lvc_fname
        VALUE(menu)      TYPE REF TO cl_ctmenu
        VALUE(node_key)  TYPE lvc_nkey.

    EVENTS item_context_menu_selected
      EXPORTING
        VALUE(fcode)     TYPE sy-ucomm
        VALUE(fieldname) TYPE lvc_fname
        VALUE(node_key)  TYPE lvc_nkey.

    EVENTS on_drag_multiple
      EXPORTING
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject
        VALUE(fieldname)        TYPE lvc_fname
        VALUE(node_key_table)   TYPE lvc_t_nkey.

    EVENTS on_drag
      EXPORTING
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject
        VALUE(fieldname)        TYPE lvc_fname
        VALUE(node_key)         TYPE lvc_nkey.

    EVENTS on_drop
      EXPORTING
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject
        VALUE(node_key)         TYPE lvc_nkey.

    METHODS get_outtab_line
      IMPORTING
        i_node_key     TYPE any
      EXPORTING
        e_outtab_line  TYPE any
        e_node_text    TYPE any
        et_item_layout TYPE any
        es_node_layout TYPE any
      EXCEPTIONS
        node_not_found.

    METHODS get_expanded_nodes
      CHANGING
        ct_expanded_nodes TYPE lvc_t_nkey.

    METHODS get_top_node
      EXPORTING
        e_node_key TYPE lvc_nkey.

    EVENTS link_click
      EXPORTING
        VALUE(fieldname) TYPE string
        VALUE(node_key)  TYPE string.

    EVENTS button_click
      EXPORTING
        VALUE(fieldname) TYPE lvc_fname
        VALUE(node_key)  TYPE lvc_nkey.

    EVENTS item_double_click
      EXPORTING
        VALUE(fieldname) TYPE any
        VALUE(node_key)  TYPE any.

    EVENTS node_double_click
      EXPORTING
        VALUE(node_key) TYPE any.

    EVENTS expand_nc
      EXPORTING
        VALUE(node_key) TYPE lvc_nkey.

    EVENTS header_click
      EXPORTING
        VALUE(fieldname) TYPE lvc_fname.

    METHODS set_table_for_first_display
      IMPORTING
        i_structure_name     TYPE any OPTIONAL
        is_variant           TYPE disvariant OPTIONAL
        i_save               TYPE abap_bool OPTIONAL
        i_default            TYPE abap_bool DEFAULT 'X'
        is_hierarchy_header  TYPE any OPTIONAL
        is_exception_field   TYPE any OPTIONAL
        it_special_groups    TYPE lvc_t_sgrp OPTIONAL
        it_list_commentary   TYPE any OPTIONAL
        i_logo               TYPE any OPTIONAL
        i_background_id      TYPE any OPTIONAL
        it_toolbar_excluding TYPE any OPTIONAL
        it_except_qinfo      TYPE any OPTIONAL
      CHANGING
        it_outtab            TYPE STANDARD TABLE
        it_filter            TYPE any OPTIONAL
        it_fieldcatalog      TYPE any OPTIONAL.

    METHODS delete_all_nodes
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS delete_subtree
      IMPORTING
        i_node_key TYPE lvc_nkey
      EXCEPTIONS
        failed
        cntl_system_error
        node_not_found
        error_in_node_key_table.

    METHODS add_node
      IMPORTING
        i_relat_node_key TYPE any
        i_relationship   TYPE i
        is_outtab_line   TYPE any OPTIONAL
        is_node_layout   TYPE lvc_s_layn OPTIONAL
        it_item_layout   TYPE lvc_t_layi OPTIONAL
        i_node_text      TYPE any OPTIONAL
      EXPORTING
        e_new_node_key   TYPE lvc_nkey
      EXCEPTIONS
        relat_node_not_found
        node_not_found.

    METHODS expand_node
      IMPORTING
        i_node_key       TYPE any
        i_level_count    TYPE i DEFAULT 1
        i_expand_subtree TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        illegal_level_count
        cntl_system_error
        node_not_found
        cannot_expand_leaf.

    METHODS expand_nodes
      IMPORTING
        it_node_key TYPE any.

    METHODS get_selected_item
      EXPORTING
        e_fieldname     TYPE any
        e_selected_node TYPE any.

    METHODS get_selected_nodes
      CHANGING
        ct_selected_nodes TYPE any.

    METHODS set_selected_nodes
      IMPORTING
        it_selected_nodes TYPE any.

    METHODS change_node
      IMPORTING
        i_node_key     TYPE any
        is_node_layout TYPE any OPTIONAL
        i_outtab_line  TYPE any
        it_item_layout TYPE lvc_t_laci OPTIONAL
        i_node_text    TYPE lvc_value OPTIONAL
        i_u_node_text  TYPE abap_bool OPTIONAL
      EXCEPTIONS
        node_not_found.

    METHODS get_checked_items
      EXPORTING
        et_checked_items TYPE lvc_t_chit.

    METHODS get_children
      IMPORTING
        i_node_key  TYPE lvc_nkey
      EXPORTING
        et_children TYPE lvc_t_nkey.

    METHODS set_top_node
      IMPORTING
        i_node_key TYPE lvc_nkey.

    METHODS get_subtree
      IMPORTING
        i_node_key       TYPE lvc_nkey
      EXPORTING
        et_subtree_nodes TYPE lvc_t_nkey.

    METHODS unselect_nodes
      IMPORTING
        it_node_key TYPE lvc_t_nkey.

    METHODS change_item
      IMPORTING
        i_node_key     TYPE lvc_nkey
        i_fieldname    TYPE lvc_fname
        i_data         TYPE any
        i_u_data       TYPE abap_bool DEFAULT abap_true
        is_item_layout TYPE lvc_s_laci OPTIONAL
      EXCEPTIONS
        node_not_found.

  PROTECTED SECTION.
    METHODS handle_browser_event REDEFINITION.

  PRIVATE SECTION.
    METHODS change_item_layout
      IMPORTING
        is_layout TYPE lvc_s_laci
      CHANGING
        cs_node   TYPE ty_html_node.

* Writes the node's row to its line of the program's output table.
    METHODS update_outtab
      CHANGING
        cs_node TYPE ty_html_node.
ENDCLASS.

CLASS cl_gui_alv_tree IMPLEMENTATION.
  METHOD set_hierarchy_header.
    ms_hierarchy_header = is_hierarchy_header.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD get_parent.
    tree_get_parent( EXPORTING i_node_key        = i_node_key
                     IMPORTING e_parent_node_key = e_parent_node_key ).
  ENDMETHOD.

  METHOD change_item.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <component> TYPE any.

    READ TABLE mt_html_nodes INTO DATA(ls_node)
      WITH KEY node_key = i_node_key.
    IF sy-subrc <> 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lv_index) = sy-tabix.
    IF i_u_data = abap_true.
      IF i_fieldname = c_hierarchy_column_name.
        ls_node-text = i_data.
      ELSEIF ls_node-data_row IS BOUND.
        ASSIGN ls_node-data_row->* TO <row>.
        ASSIGN COMPONENT i_fieldname OF STRUCTURE <row> TO <component>.
        IF sy-subrc = 0.
          <component> = i_data.
        ENDIF.
        update_outtab( CHANGING cs_node = ls_node ).
      ENDIF.
    ENDIF.
    IF is_item_layout IS SUPPLIED.
      DATA(ls_layout) = is_item_layout.
      ls_layout-fieldname = i_fieldname.
      change_item_layout( EXPORTING is_layout = ls_layout
                          CHANGING cs_node    = ls_node ).
    ENDIF.
    MODIFY mt_html_nodes FROM ls_node INDEX lv_index.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD unselect_nodes.
    LOOP AT mt_html_nodes INTO DATA(ls_node).
      IF line_exists( it_node_key[ table_line = ls_node-node_key ] ).
        ls_node-selected = abap_false.
        MODIFY mt_html_nodes FROM ls_node INDEX sy-tabix.
      ENDIF.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD get_checked_items.
    et_checked_items = mt_checked_items.
  ENDMETHOD.

  METHOD get_subtree.
    CLEAR et_subtree_nodes.
    READ TABLE mt_html_nodes TRANSPORTING NO FIELDS WITH KEY node_key = i_node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(lv_from) = sy-tabix.
    DATA(lv_to) = subtree_end( lv_from ) - 1.
    LOOP AT mt_html_nodes INTO DATA(ls_node) FROM lv_from TO lv_to.
      APPEND ls_node-node_key TO et_subtree_nodes.
    ENDLOOP.
  ENDMETHOD.

  METHOD collapse_subtree.
    DATA lt_subtree TYPE lvc_t_nkey.

    get_subtree( EXPORTING i_node_key       = i_node_key
                 IMPORTING et_subtree_nodes = lt_subtree ).
    LOOP AT lt_subtree INTO DATA(lv_node_key).
      set_html_node_state( node_key = CONV string( lv_node_key )
                           expanded = abap_false ).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_expanded_nodes.
    CLEAR ct_expanded_nodes.
    LOOP AT mt_html_nodes INTO DATA(ls_node) WHERE expanded = abap_true.
      IF node_has_children( ls_node-node_key ) = abap_true.
        APPEND ls_node-node_key TO ct_expanded_nodes.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_top_node.
    e_node_key = COND #(
      WHEN mv_html_top_node IS NOT INITIAL THEN mv_html_top_node
      ELSE VALUE #( mt_html_nodes[ 1 ]-node_key OPTIONAL ) ).
  ENDMETHOD.

  METHOD constructor.
    super->constructor( ).
    m_node_selection_mode = node_selection_mode.
    m_item_selection = item_selection.
    m_no_toolbar = no_toolbar.
    m_no_html_header = no_html_header.
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = 'ALV_TREE' ).
    cl_alv_tree_base=>register_instance( me ).
  ENDMETHOD.

  METHOD handle_browser_event.
    DATA lv_checked TYPE c LENGTH 1.
    DATA lo_menu TYPE REF TO cl_ctmenu.
    DATA lo_drag_drop TYPE REF TO cl_dragdropobject.
    result = super->handle_browser_event(
      event     = event
      node_key  = node_key
      fieldname = fieldname
      value     = value
      checked   = checked ).
    IF result = abap_true AND mo_salv IS BOUND.
      mo_salv->read_tree_state( ).
      IF event = 'LAYOUT'.
        mo_salv->adopt_user_changes( ).
      ENDIF.
    ENDIF.
    IF result = abap_true.
* EXPAND_NC is the expansion of a node that has no children yet; the handler
* adds them, and the node then shows them.
      IF event = 'TREE_TOGGLE'
          AND node_has_children( node_key ) = abap_false
          AND ( value = 'true' OR value = 'X' OR value = '1' ).
        RAISE EVENT expand_nc
          EXPORTING
            node_key = CONV lvc_nkey( node_key ).
      ENDIF.
      RETURN.
    ENDIF.

    IF mo_salv IS BOUND AND event = 'FUNCTION'.
      mo_salv->on_function( CONV #( node_key ) ).
      result = abap_true.
      RETURN.
    ENDIF.

    CASE event.
      WHEN 'TREE_CHECKBOX'.
        update_checked_items(
          i_node_key  = CONV lvc_nkey( node_key )
          i_fieldname = CONV lvc_fname( fieldname )
          i_checked   = checked ).
        IF checked = abap_true.
          lv_checked = 'X'.
        ENDIF.
        RAISE EVENT checkbox_change
          EXPORTING
            checked   = lv_checked
            fieldname = CONV lvc_fname( fieldname )
            node_key  = CONV lvc_nkey( node_key ).
        refresh_tree_html( ).
        result = abap_true.
      WHEN 'TREE_LINK'.
        RAISE EVENT link_click
          EXPORTING
            fieldname = fieldname
            node_key  = node_key.
        result = abap_true.
      WHEN 'TREE_ITEM_BUTTON'.
        RAISE EVENT button_click
          EXPORTING
            fieldname = CONV lvc_fname( fieldname )
            node_key  = CONV lvc_nkey( node_key ).
        result = abap_true.
      WHEN 'TREE_ITEM_DOUBLE'.
        RAISE EVENT item_double_click
          EXPORTING
            fieldname = fieldname
            node_key  = node_key.
        result = abap_true.
      WHEN 'TREE_NODE_DOUBLE'.
        RAISE EVENT node_double_click
          EXPORTING
            node_key = node_key.
        result = abap_true.
      WHEN 'TREE_CONTEXT'.
* A right click on an item cell carries its fieldname; one on the hierarchy
* column does not.
        lo_menu = NEW #( ).
        IF fieldname IS INITIAL.
          RAISE EVENT node_context_menu_request
            EXPORTING
              node_key = CONV lvc_nkey( node_key )
              menu     = lo_menu.
        ELSE.
          RAISE EVENT item_context_menu_request
            EXPORTING
              fieldname = CONV lvc_fname( fieldname )
              menu      = lo_menu
              node_key  = CONV lvc_nkey( node_key ).
        ENDIF.
        ms_menu = VALUE #( node_key  = node_key
                           fieldname = fieldname
                           items     = zcl_gg_context_menu_state=>get_items( lo_menu ) ).
        refresh_tree_html( ).
        result = abap_true.
      WHEN 'TREE_MENU'.
        DATA(lt_functions) = menu_functions( COND #( WHEN ms_open_menu IS INITIAL THEN ms_menu-items
                                                     ELSE ms_open_menu-items ) ).
        IF NOT line_exists( lt_functions[ table_line = value ] ).
          RETURN.
        ENDIF.
        IF fieldname IS INITIAL.
          RAISE EVENT node_context_menu_selected
            EXPORTING
              fcode    = CONV sy-ucomm( value )
              node_key = CONV lvc_nkey( node_key ).
        ELSE.
          RAISE EVENT item_context_menu_selected
            EXPORTING
              fcode     = CONV sy-ucomm( value )
              fieldname = CONV lvc_fname( fieldname )
              node_key  = CONV lvc_nkey( node_key ).
        ENDIF.
        result = abap_true.
      WHEN 'TREE_DRAG_START'.
        lo_drag_drop = NEW #( ).
        RAISE EVENT on_drag
          EXPORTING
            drag_drop_object = lo_drag_drop
            fieldname        = CONV lvc_fname( fieldname )
            node_key         = CONV lvc_nkey( node_key ).
        result = abap_true.
      WHEN 'TREE_DROP'.
        lo_drag_drop = NEW #( ).
        RAISE EVENT on_drop
          EXPORTING
            drag_drop_object = lo_drag_drop
            node_key         = CONV lvc_nkey( node_key ).
        result = abap_true.
    ENDCASE.
  ENDMETHOD.

  METHOD set_top_node.
    mv_html_top_node = i_node_key.
  ENDMETHOD.

  METHOD get_children.
    tree_get_children(
      EXPORTING
        i_node_key         = i_node_key
      IMPORTING
        et_children        = et_children
      EXCEPTIONS
        historic_error     = 1
        node_key_not_found = 2 ).
    IF sy-subrc <> 0.
      CLEAR et_children.
    ENDIF.
  ENDMETHOD.

  METHOD change_node.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <update> TYPE any.
    FIELD-SYMBOLS <value> TYPE any.

    READ TABLE mt_html_nodes INTO DATA(ls_node)
      WITH KEY node_key = i_node_key.
    IF sy-subrc <> 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lv_index) = sy-tabix.
    CREATE DATA ls_node-data_row LIKE i_outtab_line.
    ASSIGN ls_node-data_row->* TO <row>.
    <row> = i_outtab_line.
    update_outtab( CHANGING cs_node = ls_node ).
    IF i_u_node_text = abap_true.
      ls_node-text = i_node_text.
    ENDIF.
* The node layout names each field it changes in a U_ field of its own.
    IF is_node_layout IS SUPPLIED.
      ASSIGN COMPONENT 'U_N_IMAGE' OF STRUCTURE is_node_layout TO <update>.
      IF sy-subrc = 0 AND <update> = abap_true.
        ASSIGN COMPONENT 'N_IMAGE' OF STRUCTURE is_node_layout TO <value>.
        ls_node-node_image = <value>.
      ENDIF.
      ASSIGN COMPONENT 'U_EXP_IMAGE' OF STRUCTURE is_node_layout TO <update>.
      IF sy-subrc = 0 AND <update> = abap_true.
        ASSIGN COMPONENT 'EXP_IMAGE' OF STRUCTURE is_node_layout TO <value>.
        ls_node-open_image = <value>.
      ENDIF.
      ASSIGN COMPONENT 'U_ISFOLDER' OF STRUCTURE is_node_layout TO <update>.
      IF sy-subrc = 0 AND <update> = abap_true.
        ASSIGN COMPONENT 'ISFOLDER' OF STRUCTURE is_node_layout TO <value>.
        ls_node-is_folder = <value>.
      ENDIF.
      ASSIGN COMPONENT 'U_EXPANDER' OF STRUCTURE is_node_layout TO <update>.
      IF sy-subrc = 0 AND <update> = abap_true.
        ASSIGN COMPONENT 'EXPANDER' OF STRUCTURE is_node_layout TO <value>.
        ls_node-has_children = <value>.
      ENDIF.
      ASSIGN COMPONENT 'U_HIDDEN' OF STRUCTURE is_node_layout TO <update>.
      IF sy-subrc = 0 AND <update> = abap_true.
        ASSIGN COMPONENT 'HIDDEN' OF STRUCTURE is_node_layout TO <value>.
        ls_node-hidden = <value>.
      ENDIF.
      ASSIGN COMPONENT 'U_STYLE' OF STRUCTURE is_node_layout TO <update>.
      IF sy-subrc = 0 AND <update> = abap_true.
        ASSIGN COMPONENT 'STYLE' OF STRUCTURE is_node_layout TO <value>.
        ls_node-style = <value>.
      ENDIF.
    ENDIF.
    LOOP AT it_item_layout INTO DATA(ls_item_layout).
      change_item_layout( EXPORTING is_layout = ls_item_layout
                          CHANGING cs_node    = ls_node ).
    ENDLOOP.
    MODIFY mt_html_nodes FROM ls_node INDEX lv_index.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_selected_nodes.
    FIELD-SYMBOLS <selected_nodes> TYPE ANY TABLE.
    FIELD-SYMBOLS <selected_node> TYPE any.
    LOOP AT mt_html_nodes INTO DATA(ls_node).
      ls_node-selected = abap_false.
      MODIFY mt_html_nodes FROM ls_node INDEX sy-tabix.
    ENDLOOP.
    ASSIGN it_selected_nodes TO <selected_nodes>.
    IF sy-subrc = 0.
      LOOP AT <selected_nodes> ASSIGNING <selected_node>.
        READ TABLE mt_html_nodes INTO ls_node
          WITH KEY node_key = <selected_node>.
        IF sy-subrc = 0.
          ls_node-selected = abap_true.
          MODIFY mt_html_nodes FROM ls_node INDEX sy-tabix.
        ENDIF.
      ENDLOOP.
    ENDIF.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD expand_nodes.
    FIELD-SYMBOLS <node_keys> TYPE ANY TABLE.
    ASSIGN it_node_key TO <node_keys>.
    IF sy-subrc = 0.
      LOOP AT <node_keys> ASSIGNING FIELD-SYMBOL(<node_key>).
        set_html_node_state( node_key = CONV string( <node_key> )
                             expanded = abap_true ).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD get_selected_item.
    READ TABLE mt_html_nodes INTO DATA(ls_node) WITH KEY selected = abap_true.
    IF sy-subrc = 0.
      e_selected_node = ls_node-node_key.
      e_fieldname = mv_selected_field.
    ENDIF.
  ENDMETHOD.

  METHOD get_selected_nodes.
    FIELD-SYMBOLS <selected_nodes> TYPE STANDARD TABLE.
    ASSIGN ct_selected_nodes TO <selected_nodes>.
    IF sy-subrc = 0.
      CLEAR <selected_nodes>.
      LOOP AT mt_html_nodes INTO DATA(ls_node) WHERE selected = abap_true.
        APPEND CONV lvc_nkey( ls_node-node_key ) TO <selected_nodes>.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD expand_node.
    TYPES: BEGIN OF ty_pending_node,
             node_key TYPE string,
             level    TYPE i,
           END OF ty_pending_node.
    DATA lt_pending TYPE STANDARD TABLE OF ty_pending_node WITH DEFAULT KEY.

    IF i_level_count < 1.
      RAISE illegal_level_count.
    ENDIF.
    IF NOT line_exists( mt_html_nodes[ node_key = i_node_key ] ).
      RAISE node_not_found.
    ENDIF.
    APPEND VALUE #( node_key = i_node_key level = 1 ) TO lt_pending.
    WHILE lt_pending IS NOT INITIAL.
      READ TABLE lt_pending INTO DATA(ls_pending) INDEX 1.
      DELETE lt_pending INDEX 1.
      READ TABLE mt_html_nodes INTO DATA(ls_node)
        WITH KEY node_key = ls_pending-node_key.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      ls_node-expanded = abap_true.
      MODIFY mt_html_nodes FROM ls_node INDEX sy-tabix.
      IF i_expand_subtree = abap_false AND ls_pending-level >= i_level_count.
        CONTINUE.
      ENDIF.
      LOOP AT mt_html_nodes INTO DATA(ls_child)
          WHERE parent_key = ls_pending-node_key.
        APPEND VALUE #( node_key = ls_child-node_key
                        level    = ls_pending-level + 1 ) TO lt_pending.
      ENDLOOP.
    ENDWHILE.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD add_node.
    IF i_relat_node_key IS NOT INITIAL AND i_relat_node_key <> c_virtual_root_node
        AND NOT line_exists( mt_html_nodes[ node_key = i_relat_node_key ] ).
      RAISE relat_node_not_found.
    ENDIF.
    DATA(lv_key) = new_node_key( ).
    add_html_node( node_key       = lv_key
                   parent_key     = CONV string( i_relat_node_key )
                   relationship   = i_relationship
                   text           = CONV string( i_node_text )
                   has_children   = is_node_layout-expander
                   is_folder      = is_node_layout-isfolder
                   node_image     = CONV string( is_node_layout-n_image )
                   open_image     = CONV string( is_node_layout-exp_image )
                   hidden         = is_node_layout-hidden
                   style          = is_node_layout-style
                   it_item_layout = it_item_layout ).
    READ TABLE mt_html_nodes INTO DATA(ls_node) WITH KEY node_key = lv_key.
    DATA(lv_index) = sy-tabix.
    IF is_outtab_line IS SUPPLIED.
      CREATE DATA ls_node-data_row LIKE is_outtab_line.
      ASSIGN ls_node-data_row->* TO FIELD-SYMBOL(<row>).
      <row> = is_outtab_line.
    ENDIF.
    update_outtab( CHANGING cs_node = ls_node ).
    MODIFY mt_html_nodes FROM ls_node INDEX lv_index.
    IF mt_filter IS NOT INITIAL AND node_matches_filter( ls_node ) = abap_true.
      expand_ancestors( ls_node-parent_key ).
    ENDIF.
    e_new_node_key = lv_key.
  ENDMETHOD.

  METHOD delete_subtree.
    DATA lt_subtree TYPE lvc_t_nkey.
    get_subtree(
      EXPORTING
        i_node_key       = i_node_key
      IMPORTING
        et_subtree_nodes = lt_subtree ).
    IF lt_subtree IS INITIAL.
      RAISE node_not_found.
    ENDIF.
    LOOP AT lt_subtree INTO DATA(lv_node_key).
      DELETE mt_html_nodes WHERE node_key = lv_node_key.
      DELETE mt_checked_items WHERE nodekey = lv_node_key.
      DELETE mt_totals WHERE node_key = lv_node_key.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD delete_all_nodes.
    clear_html_nodes( ).
  ENDMETHOD.

  METHOD set_table_for_first_display.
    GET REFERENCE OF it_outtab INTO mt_outtab.
    IF is_hierarchy_header IS SUPPLIED.
      ms_hierarchy_header = is_hierarchy_header.
    ENDIF.
    IF it_fieldcatalog IS SUPPLIED.
      mt_fieldcatalog = it_fieldcatalog.
    ENDIF.
    IF it_filter IS SUPPLIED.
      mt_filter = it_filter.
    ENDIF.
    IF it_toolbar_excluding IS SUPPLIED.
      mt_toolbar_excluding = it_toolbar_excluding.
    ENDIF.
    IF it_special_groups IS SUPPLIED.
      mt_special_groups = it_special_groups.
    ENDIF.
    set_type_from_outtab( ).
    mv_variant_save = i_save.
    mv_variant_default = i_default.
    ms_variant = is_variant.
    IF ms_variant-report IS NOT INITIAL.
      DATA(ls_layout) = COND cl_alv_variant=>ty_layout(
        WHEN ms_variant-variant IS NOT INITIAL THEN cl_alv_variant=>read_layout( ms_variant )
        WHEN i_default = abap_true THEN cl_alv_variant=>read_default_layout( ms_variant ) ).
      IF ls_layout-variant IS NOT INITIAL.
        cl_alv_variant=>apply_layout(
          EXPORTING
            is_layout   = ls_layout
          CHANGING
            ct_fieldcat = mt_fieldcatalog
            ct_sort     = mt_sort ).
      ENDIF.
    ENDIF.
* The tree brings its toolbar along, unless the program switched it off.
    get_toolbar_object( ).
    reveal_filter_matches( ).
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD get_outtab_line.
    FIELD-SYMBOLS <outtab_line> TYPE any.
    FIELD-SYMBOLS <item_layout> TYPE any.

    READ TABLE mt_html_nodes INTO DATA(ls_node)
      WITH KEY node_key = i_node_key.
    IF sy-subrc <> 0.
      RAISE node_not_found.
    ENDIF.
    e_node_text = ls_node-text.
    IF ls_node-data_row IS BOUND.
      ASSIGN ls_node-data_row->* TO <outtab_line>.
      e_outtab_line = <outtab_line>.
    ELSE.
      CLEAR e_outtab_line.
    ENDIF.
    IF et_item_layout IS SUPPLIED.
      ASSIGN et_item_layout TO <item_layout>.
      <item_layout> = ls_node-item_layout.
    ENDIF.
    IF es_node_layout IS SUPPLIED.
      es_node_layout = VALUE lvc_s_layn( isfolder  = ls_node-is_folder
                                         expander  = ls_node-has_children
                                         hidden    = ls_node-hidden
                                         n_image   = ls_node-node_image
                                         exp_image = ls_node-open_image
                                         style     = ls_node-style ).
    ENDIF.
  ENDMETHOD.

  METHOD change_item_layout.
    READ TABLE cs_node-item_layout INTO DATA(ls_layout) WITH KEY fieldname = is_layout-fieldname.
    DATA(lv_index) = sy-tabix.
    IF sy-subrc <> 0.
      ls_layout = VALUE #( fieldname = is_layout-fieldname ).
      APPEND ls_layout TO cs_node-item_layout.
      lv_index = lines( cs_node-item_layout ).
    ENDIF.
    IF is_layout-u_class = abap_true.
      ls_layout-class = is_layout-class.
    ENDIF.
    IF is_layout-u_disabled = abap_true.
      ls_layout-disabled = is_layout-disabled.
    ENDIF.
    IF is_layout-u_editable = abap_true.
      ls_layout-editable = is_layout-editable.
    ENDIF.
    IF is_layout-u_hidden = abap_true.
      ls_layout-hidden = is_layout-hidden.
    ENDIF.
    IF is_layout-u_t_image = abap_true.
      ls_layout-t_image = is_layout-t_image.
    ENDIF.
    IF is_layout-u_style = abap_true.
      ls_layout-style = is_layout-style.
    ENDIF.
    IF is_layout-u_chosen = abap_true.
      ls_layout-chosen = is_layout-chosen.
      update_checked_items(
        i_node_key  = CONV #( cs_node-node_key )
        i_fieldname = is_layout-fieldname
        i_checked   = is_layout-chosen ).
    ENDIF.
    MODIFY cs_node-item_layout FROM ls_layout INDEX lv_index.
  ENDMETHOD.

  METHOD update_outtab.
* Every node owns a line of the output table, in the order of the ADD_NODE
* calls.
    DATA lr_line TYPE REF TO data.
    FIELD-SYMBOLS <outtab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <row> TYPE any.

    IF mt_outtab IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mt_outtab->* TO <outtab>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF cs_node-outtab_index = 0.
      CREATE DATA lr_line LIKE LINE OF <outtab>.
      ASSIGN lr_line->* TO <line>.
      APPEND <line> TO <outtab>.
      cs_node-outtab_index = lines( <outtab> ).
    ENDIF.
    READ TABLE <outtab> ASSIGNING <line> INDEX cs_node-outtab_index.
    IF sy-subrc = 0 AND cs_node-data_row IS BOUND.
      ASSIGN cs_node-data_row->* TO <row>.
      <line> = <row>.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

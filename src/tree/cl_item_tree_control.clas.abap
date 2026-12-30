CLASS cl_item_tree_control DEFINITION PUBLIC INHERITING FROM cl_tree_control_base GLOBAL FRIENDS cl_item_tree_model.
  PUBLIC SECTION.
    CONSTANTS align_left   TYPE i VALUE 0.
    CONSTANTS align_center TYPE i VALUE 1.
    CONSTANTS align_right  TYPE i VALUE 2.

    CONSTANTS item_class_text     TYPE i VALUE 2.
    CONSTANTS item_class_checkbox TYPE i VALUE 3.
    CONSTANTS item_class_button   TYPE i VALUE 4.
    CONSTANTS item_class_link     TYPE i VALUE 5.

    CONSTANTS item_font_default TYPE i VALUE 0.
    CONSTANTS item_font_fixed   TYPE i VALUE 1.
    CONSTANTS item_font_prop    TYPE i VALUE 2.

    METHODS delete_all_nodes REDEFINITION.
    METHODS unselect_all REDEFINITION.

    CONSTANTS eventid_button_click TYPE i VALUE 29.
    CONSTANTS eventid_checkbox_change TYPE i VALUE 33.
    CONSTANTS eventid_header_click TYPE i VALUE 28.
    CONSTANTS eventid_header_context_men_req TYPE i VALUE 41.
    CONSTANTS eventid_item_context_menu_req TYPE i VALUE 26.
    CONSTANTS eventid_item_double_click TYPE i VALUE 22.
    CONSTANTS eventid_item_keypress TYPE i VALUE 39.
    CONSTANTS eventid_link_click TYPE i VALUE 35.

    EVENTS button_click
      EXPORTING
        VALUE(node_key)  TYPE tv_nodekey
        VALUE(item_name) TYPE tv_itmname.

    EVENTS link_click
      EXPORTING
        VALUE(node_key)  TYPE tv_nodekey
        VALUE(item_name) TYPE tv_itmname.

    EVENTS item_context_menu_request
      EXPORTING
        VALUE(node_key)  TYPE tv_nodekey
        VALUE(item_name) TYPE tv_itmname
        VALUE(menu)      TYPE REF TO cl_ctmenu.

    EVENTS on_drag
      EXPORTING
      VALUE(node_key)         TYPE tv_nodekey
      VALUE(item_name)        TYPE tv_itmname
      VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS item_keypress
      EXPORTING
      VALUE(node_key)  TYPE tv_nodekey
      VALUE(item_name) TYPE tv_itmname
      VALUE(key)       TYPE i.

    EVENTS on_drag_multiple
      EXPORTING
      VALUE(node_key_table)   TYPE treev_nks
      VALUE(item_name)        TYPE tv_itmname
      VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS on_drop_complete
      EXPORTING
      VALUE(node_key)         TYPE tv_nodekey
      VALUE(item_name)        TYPE tv_itmname
      VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS on_drop_complete_multiple
      EXPORTING
      VALUE(node_key_table)   TYPE treev_nks
      VALUE(item_name)        TYPE tv_itmname
      VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS header_click
      EXPORTING
      VALUE(header_name) TYPE tv_hdrname.

    EVENTS header_context_menu_request
      EXPORTING
      VALUE(header_name) TYPE tv_hdrname
      VALUE(menu)        TYPE REF TO cl_ctmenu.

    EVENTS header_context_menu_select
      EXPORTING
      VALUE(header_name) TYPE tv_hdrname
      VALUE(fcode)       TYPE sy-ucomm.

    EVENTS item_context_menu_select
      EXPORTING
      VALUE(node_key)  TYPE tv_nodekey
      VALUE(item_name) TYPE tv_itmname
      VALUE(fcode)     TYPE sy-ucomm.

    EVENTS item_double_click
      EXPORTING
        VALUE(node_key)  TYPE tv_nodekey
        VALUE(item_name) TYPE tv_itmname.

    METHODS add_nodes_and_items
      IMPORTING
        node_table                TYPE STANDARD TABLE OPTIONAL
        item_table                TYPE STANDARD TABLE
        item_table_structure_name TYPE clike
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_tables
        dp_error
        table_structure_name_not_found.

    METHODS update_nodes_and_items
      IMPORTING
        node_table                TYPE STANDARD TABLE OPTIONAL
        item_table                TYPE STANDARD TABLE OPTIONAL
        item_table_structure_name TYPE any
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_tables
        dp_error
        table_structure_name_not_found.

    METHODS delete_all_items_of_nodes
      IMPORTING
        node_key_table TYPE treev_nks
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_node_key_table
        dp_error.

    METHODS delete_items
      IMPORTING
        item_key_table TYPE STANDARD TABLE
      EXCEPTIONS
        failed
        cntl_system_error
        error_in_item_key_table
        dp_error.

    METHODS item_set_text
      IMPORTING
        node_key  TYPE clike
        item_name TYPE clike
        text      TYPE clike
      EXCEPTIONS
        failed
        node_not_found
        item_not_found
        cntl_system_error.

    METHODS item_set_t_image
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
        t_image   TYPE tv_image
      EXCEPTIONS
        failed
        node_not_found
        item_not_found
        cntl_system_error.

    METHODS item_set_chosen
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
        chosen    TYPE abap_bool
      EXCEPTIONS
        failed
        node_not_found
        item_not_found
        cntl_system_error
        chosen_not_supported.

    METHODS item_set_editable
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
        editable  TYPE abap_bool
      EXCEPTIONS
        failed
        node_not_found
        item_not_found
        cntl_system_error
        no_item_selection
        editable_not_supported.

    METHODS item_set_hidden
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
        hidden    TYPE abap_bool
      EXCEPTIONS
        failed
        node_not_found
        item_not_found
        cntl_system_error.

    METHODS item_set_disabled
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
        disabled  TYPE abap_bool
      EXCEPTIONS
        failed
        node_not_found
        item_not_found
        no_item_selection
        cntl_system_error.

    METHODS item_set_style
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
        style     TYPE i
      EXCEPTIONS
        failed
        node_not_found
        item_not_found
        cntl_system_error.

    METHODS item_set_font
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
        font      TYPE i
      EXCEPTIONS
        failed
        node_not_found
        item_not_found
        cntl_system_error.

* Rows are as high as their content, so there is no height to reserve.
    METHODS set_min_node_height
      IMPORTING
        include_text     TYPE abap_bool OPTIONAL
        include_image    TYPE abap_bool OPTIONAL
        include_button   TYPE abap_bool OPTIONAL
        include_link     TYPE abap_bool OPTIONAL
        include_checkbox TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS get_selected_item
      EXPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
      EXCEPTIONS
        failed
        cntl_system_error
        no_item_selection.

    METHODS select_item
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
      EXCEPTIONS
        failed
        cntl_system_error
        key_or_item_name_not_found
        no_item_selection.

    EVENTS checkbox_change
      EXPORTING
        VALUE(node_key)  TYPE tv_nodekey
        VALUE(item_name) TYPE tv_itmname
        VALUE(checked)   TYPE abap_bool.

  PROTECTED SECTION.
* An item with the fields of its row in the item table of the program.
    TYPES: BEGIN OF ty_html_item,
             node_key   TYPE string,
             item_name  TYPE string,
             class      TYPE i,
             font       TYPE i,
             disabled   TYPE abap_bool,
             editable   TYPE abap_bool,
             hidden     TYPE abap_bool,
             alignment  TYPE i,
             t_image    TYPE string,
             chosen     TYPE abap_bool,
             togg_right TYPE abap_bool,
             style      TYPE i,
             length     TYPE i,
             length_pix TYPE abap_bool,
             ignoreimag TYPE abap_bool,
             usebgcolor TYPE abap_bool,
             txtisqinfo TYPE abap_bool,
             text       TYPE string,
           END OF ty_html_item.
    TYPES ty_html_items TYPE STANDARD TABLE OF ty_html_item WITH DEFAULT KEY.

* The name of the header over the hierarchy in the header events.
    CONSTANTS c_hierarchy_header TYPE string VALUE `HierarchyHeader`.
    CONSTANTS c_align_auto TYPE i VALUE 3.

    DATA mt_html_items TYPE ty_html_items.
    DATA mv_item_selection TYPE abap_bool.
    DATA mv_selected_item_node TYPE string.
    DATA mv_selected_item_name TYPE string.

* The item next to the icon of a node: the hierarchy column of a column tree,
* the first item of a node in a list tree.
    METHODS label_item
      IMPORTING
        node          TYPE ty_html_node_state
      RETURNING
        VALUE(result) TYPE ty_html_item.

    METHODS change_item
      IMPORTING
        node_key  TYPE clike
        item_name TYPE clike
        field     TYPE string
        value     TYPE any
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS update_item_fields
      IMPORTING
        node_key  TYPE string
        item_name TYPE string
        row       TYPE any.

    METHODS insert_items
      IMPORTING
        item_table    TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS item_html
      IMPORTING
        node          TYPE ty_html_node_state
        item          TYPE ty_html_item
        class         TYPE string DEFAULT `gg-tree-item`
      RETURNING
        VALUE(result) TYPE string.

    METHODS item_inner_html
      IMPORTING
        item          TYPE ty_html_item
      RETURNING
        VALUE(result) TYPE string.

    METHODS item_attributes
      IMPORTING
        item          TYPE ty_html_item
        class         TYPE string
        style         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    METHODS item_event_attributes
      IMPORTING
        node          TYPE ty_html_node_state
        item          TYPE ty_html_item
      RETURNING
        VALUE(result) TYPE string.

* What the browser sends for a header.
    METHODS header_attributes
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS header_content_html
      IMPORTING
        image         TYPE clike
        text          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    METHODS width_style
      IMPORTING
        width         TYPE i
        width_pix     TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.

* A character counts as eight pixels.
    CLASS-METHODS convert_width
      IMPORTING
        width         TYPE i
        from_pix      TYPE abap_bool
        to_pix        TYPE abap_bool
      RETURNING
        VALUE(result) TYPE i.

* The characters a node takes in the hierarchy: its indent, icons and text.
    METHODS hierarchy_width
      IMPORTING
        shown         TYPE ty_shown_node
      RETURNING
        VALUE(result) TYPE i.

    METHODS node_text REDEFINITION.
    METHODS node_content_html REDEFINITION.
    METHODS delete_subtree REDEFINITION.
    METHODS drag REDEFINITION.
    METHODS drop_complete REDEFINITION.
    METHODS dispatch_frontend_event REDEFINITION.
    METHODS event_id REDEFINITION.
    METHODS raise_menu_select REDEFINITION.

  PRIVATE SECTION.
    METHODS choose_item
      IMPORTING
        node_key  TYPE string
        item_name TYPE string.

    METHODS dispatch_item_event
      IMPORTING
        event TYPE string
        item  TYPE ty_html_item
        key   TYPE i.

    METHODS dispatch_header_event
      IMPORTING
        event       TYPE string
        header_name TYPE string.
ENDCLASS.

CLASS cl_item_tree_control IMPLEMENTATION.

  METHOD drag.
    RAISE EVENT on_drag EXPORTING node_key         = CONV tv_nodekey( key )
                                  item_name        = CONV tv_itmname( mv_selected_item_name )
                                  drag_drop_object = object.
  ENDMETHOD.

  METHOD drop_complete.
    RAISE EVENT on_drop_complete EXPORTING node_key         = CONV tv_nodekey( key )
                                           item_name        = CONV tv_itmname( mv_selected_item_name )
                                           drag_drop_object = object.
  ENDMETHOD.

  METHOD label_item.
    READ TABLE mt_html_items INTO result WITH KEY node_key = node-node_key.
  ENDMETHOD.

  METHOD node_text.
    result = label_item( node )-text.
    IF result IS INITIAL.
      result = node-text.
    ENDIF.
  ENDMETHOD.

  METHOD node_content_html.
    DATA(ls_item) = label_item( node ).
    IF ls_item-item_name IS NOT INITIAL AND ls_item-hidden = abap_false.
      result = item_html( node  = node
                          item  = ls_item
                          class = 'gg-tree-label' ).
    ENDIF.
  ENDMETHOD.

  METHOD item_attributes.
    DATA lv_style TYPE string.

    DATA(lv_class) = class.
    IF item-font = item_font_fixed.
      lv_class = lv_class && ` gg-tree-font-fixed`.
    ENDIF.
    IF item-usebgcolor = abap_true.
      lv_class = lv_class && ` gg-tree-bgcolor`.
    ENDIF.
    IF item-disabled = abap_true.
      lv_class = lv_class && ` gg-state-disabled`.
    ENDIF.
    IF item-item_name = mv_selected_item_name AND item-node_key = mv_selected_item_node.
      lv_class = lv_class && ` gg-state-selected`.
    ENDIF.
    lv_class = lv_class && COND string( WHEN item-alignment = align_right THEN ` gg-tree-align-right`
                                        WHEN item-alignment = align_center THEN ` gg-tree-align-center` ).
    IF item-togg_right = abap_true.
      lv_class = lv_class && ` gg-tree-toggle-right`.
    ENDIF.
    IF item-length > 0 AND item-alignment <> c_align_auto.
      lv_style = | style="{ width_style( width     = item-length
                                         width_pix = item-length_pix ) }"|.
    ENDIF.
    result = style_attributes( style = style
                               class = lv_class )
             && lv_style
             && | data-item-name="{ escape_html( item-item_name ) }"|.
    IF item-txtisqinfo = abap_true AND item-text IS NOT INITIAL.
      result = result && | title="{ escape_html( item-text ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD convert_width.
    result = width.
    IF from_pix IS INITIAL AND to_pix IS NOT INITIAL.
      result = width * 8.
    ELSEIF from_pix IS NOT INITIAL AND to_pix IS INITIAL.
      result = width DIV 8.
    ENDIF.
  ENDMETHOD.

  METHOD hierarchy_width.
    result = ( shown-level - 1 ) * 18 DIV 8 + 6 + strlen( node_text( shown-node ) ).
  ENDMETHOD.

  METHOD width_style.
    result = |width:{ width }{ COND string( WHEN width_pix = abap_true THEN 'px' ELSE 'ch' ) }|.
  ENDMETHOD.

  METHOD item_inner_html.
    IF item-t_image IS NOT INITIAL AND item-t_image <> 'BNONE'.
      result = |<span class="gg-tree-item-icon" data-gg-image="{ escape_html( item-t_image ) }">{ zcl_gg_host_icons=>icon( item-t_image ) }</span>|.
    ENDIF.
    IF item-txtisqinfo = abap_false.
      result = result && escape_html( item-text ).
    ENDIF.
  ENDMETHOD.

  METHOD item_event_attributes.
    IF mv_item_selection = abap_false.
      result = node_event_attributes( node ).
      RETURN.
    ENDIF.
    IF node-disabled = abap_true OR item-disabled = abap_true.
      RETURN.
    ENDIF.
    DATA(lt_params) = VALUE string_table( ( item-node_key ) ( item-item_name ) ).
    IF item-class = item_class_text OR item-class = 0.
      result = | data-gg-click-event="{ frontend_event_value( event  = 'ITEM_SELECT'
                                                              params = lt_params ) }"|
               && | data-gg-dblclick-event="{ frontend_event_value( event  = 'ITEM_DOUBLE_CLICK'
                                                                    params = lt_params ) }"|.
    ENDIF.
    result = result
             && context_attribute( event  = 'ITEM_CONTEXT'
                                   params = lt_params )
             && key_attributes( event  = 'ITEM_KEY'
                                params = lt_params ).
  ENDMETHOD.

  METHOD item_html.
    DATA lv_name TYPE string.

    DATA(lv_style) = COND i( WHEN item-style = style_inherited THEN node-style ELSE item-style ).
    DATA(lv_inner) = item_inner_html( item ).
    DATA(lt_params) = VALUE string_table( ( item-node_key ) ( item-item_name ) ).
    DATA(lv_disabled) = xsdbool( item-disabled = abap_true OR node-disabled = abap_true ).
    IF mv_item_selection = abap_true OR item-class = item_class_text OR item-class = 0.
      DATA(lv_events) = item_event_attributes( node = node
                                               item = item ).
    ENDIF.
    IF item-text IS INITIAL.
      lv_name = | aria-label="{ escape_html( item-item_name ) }"|.
    ENDIF.
    CASE item-class.
      WHEN item_class_checkbox.
        result = |<button type="submit" role="checkbox" aria-checked="{ COND string( WHEN item-chosen = abap_true THEN 'true' ELSE 'false' ) }"|
                 && item_attributes( item  = item
                                     class = class && ` gg-tree-item-checkbox`
                                     style = lv_style )
                 && | name="gg_control_event" value="{ frontend_event_value( event  = 'CHECKBOX'
                                                                             params = lt_params ) }" formnovalidate{ lv_name }|
                 && COND string( WHEN item-editable = abap_false OR lv_disabled = abap_true THEN ` disabled` )
                 && |{ lv_events }><span class="gg-tree-box" aria-hidden="true"></span>{ lv_inner }</button>|.
      WHEN item_class_button OR item_class_link.
        DATA(lv_link) = xsdbool( item-class = item_class_link ).
        result = |<button type="submit"{ COND string( WHEN lv_link = abap_true THEN ` role="link"` ) }|
                 && item_attributes( item  = item
                                     class = class && COND string( WHEN lv_link = abap_true THEN ` gg-tree-item-link` ELSE ` gg-tree-item-button` )
                                     style = lv_style )
                 && | name="gg_control_event" value="{ frontend_event_value( event  = COND #( WHEN lv_link = abap_true THEN 'LINK' ELSE 'BUTTON' )
                                                                             params = lt_params ) }" formnovalidate{ lv_name }|
                 && COND string( WHEN lv_disabled = abap_true THEN ` disabled` )
                 && |{ lv_events }>{ lv_inner }</button>|.
      WHEN OTHERS.
        result = |<span{ item_attributes( item  = item
                                          class = class
                                          style = lv_style ) } tabindex="0"{ lv_events }>{ lv_inner }</span>|.
    ENDCASE.
    result = result && open_menu_html( kind     = 'ITEM'
                                       node_key = item-node_key
                                       name     = item-item_name ).
  ENDMETHOD.

  METHOD header_attributes.
    DATA(lt_params) = VALUE string_table( ( name ) ).

    result = | data-header-name="{ escape_html( name ) }"|.
    IF is_registered( 'HEADER' ) = abap_true.
      result = result && | tabindex="0" data-gg-click-event="{ frontend_event_value( event  = 'HEADER'
                                                                                     params = lt_params ) }"|.
    ENDIF.
    result = result && context_attribute( event  = 'HEADER_CONTEXT'
                                          params = lt_params ).
  ENDMETHOD.

  METHOD header_content_html.
    IF image IS NOT INITIAL.
      result = |<span class="gg-tree-item-icon" data-gg-image="{ escape_html( CONV string( image ) ) }">{ zcl_gg_host_icons=>icon( CONV string( image ) ) }</span>|.
    ENDIF.
    result = result && escape_html( CONV string( text ) ).
  ENDMETHOD.

  METHOD event_id.
    CASE event.
      WHEN 'ITEM_DOUBLE_CLICK'.
        result = eventid_item_double_click.
      WHEN 'ITEM_CONTEXT'.
        result = eventid_item_context_menu_req.
      WHEN 'ITEM_KEY'.
        result = eventid_item_keypress.
      WHEN 'HEADER'.
        result = eventid_header_click.
      WHEN 'HEADER_CONTEXT'.
        result = eventid_header_context_men_req.
      WHEN 'CHECKBOX'.
        result = eventid_checkbox_change.
      WHEN 'BUTTON'.
        result = eventid_button_click.
      WHEN 'LINK'.
        result = eventid_link_click.
      WHEN OTHERS.
        result = super->event_id( event ).
    ENDCASE.
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    CASE event.
      WHEN 'HEADER' OR 'HEADER_CONTEXT'.
        dispatch_header_event( event       = event
                               header_name = VALUE #( params[ 1 ] OPTIONAL ) ).
      WHEN 'CHECKBOX' OR 'BUTTON' OR 'LINK' OR 'ITEM_SELECT' OR 'ITEM_DOUBLE_CLICK' OR 'ITEM_CONTEXT' OR 'ITEM_KEY'.
        READ TABLE mt_html_items INTO DATA(ls_item) WITH KEY node_key  = VALUE string( params[ 1 ] OPTIONAL )
                                                             item_name = VALUE string( params[ 2 ] OPTIONAL ).
        IF sy-subrc = 0 AND ls_item-disabled = abap_false.
          dispatch_item_event( event = event
                               item  = ls_item
                               key   = CONV #( VALUE string( params[ 3 ] OPTIONAL ) ) ).
        ENDIF.
      WHEN OTHERS.
        super->dispatch_frontend_event( event  = event
                                        params = params ).
    ENDCASE.
  ENDMETHOD.

  METHOD dispatch_header_event.
    DATA(lv_name) = CONV tv_hdrname( header_name ).

    IF is_registered( event ) = abap_false.
      RETURN.
    ENDIF.
    IF event = 'HEADER'.
      RAISE EVENT header_click EXPORTING header_name = lv_name.
      RETURN.
    ENDIF.
    DATA(lo_menu) = NEW cl_ctmenu( ).
    RAISE EVENT header_context_menu_request EXPORTING header_name = lv_name
                                                      menu        = lo_menu.
    open_menu( kind = 'HEADER'
               name = header_name
               menu = lo_menu ).
  ENDMETHOD.

  METHOD dispatch_item_event.
    DATA(lv_node) = CONV tv_nodekey( item-node_key ).
    DATA(lv_item) = CONV tv_itmname( item-item_name ).
    DATA(lv_checked) = xsdbool( item-chosen = abap_false ).

    IF event <> 'ITEM_KEY'.
      choose_item( node_key  = item-node_key
                   item_name = item-item_name ).
    ENDIF.
    IF event = 'CHECKBOX'.
      change_item( node_key  = item-node_key
                   item_name = item-item_name
                   field     = 'CHOSEN'
                   value     = lv_checked ).
    ENDIF.
    IF is_registered( event ) = abap_false.
      RETURN.
    ENDIF.
    CASE event.
      WHEN 'CHECKBOX'.
        RAISE EVENT checkbox_change EXPORTING node_key  = lv_node
                                              item_name = lv_item
                                              checked   = lv_checked.
      WHEN 'BUTTON'.
        RAISE EVENT button_click EXPORTING node_key  = lv_node
                                           item_name = lv_item.
      WHEN 'LINK'.
        RAISE EVENT link_click EXPORTING node_key  = lv_node
                                         item_name = lv_item.
      WHEN 'ITEM_DOUBLE_CLICK'.
        RAISE EVENT item_double_click EXPORTING node_key  = lv_node
                                                item_name = lv_item.
      WHEN 'ITEM_KEY'.
        RAISE EVENT item_keypress EXPORTING node_key  = lv_node
                                            item_name = lv_item
                                            key       = key.
      WHEN 'ITEM_CONTEXT'.
        DATA(lo_menu) = NEW cl_ctmenu( ).
        RAISE EVENT item_context_menu_request EXPORTING node_key  = lv_node
                                                        item_name = lv_item
                                                        menu      = lo_menu.
        open_menu( kind     = 'ITEM'
                   node_key = item-node_key
                   name     = item-item_name
                   menu     = lo_menu ).
    ENDCASE.
  ENDMETHOD.

  METHOD raise_menu_select.
    CASE kind.
      WHEN 'ITEM'.
        RAISE EVENT item_context_menu_select EXPORTING node_key  = CONV tv_nodekey( node_key )
                                                       item_name = CONV tv_itmname( name )
                                                       fcode     = fcode.
      WHEN 'HEADER'.
        RAISE EVENT header_context_menu_select EXPORTING header_name = CONV tv_hdrname( name )
                                                         fcode       = fcode.
      WHEN OTHERS.
        super->raise_menu_select( kind     = kind
                                  node_key = node_key
                                  name     = name
                                  fcode    = fcode ).
    ENDCASE.
  ENDMETHOD.

  METHOD choose_item.
* Without item selection a click on an item is one on its node.
    IF mv_item_selection = abap_false.
      select_by_user( node_key ).
      RETURN.
    ENDIF.
    unselect_all( ).
    mv_selected_item_node = node_key.
    mv_selected_item_name = item_name.
  ENDMETHOD.

  METHOD unselect_all.
    CLEAR: mv_selected_item_node, mv_selected_item_name.
    super->unselect_all( ).
  ENDMETHOD.

  METHOD select_item.
    IF mv_item_selection = abap_false.
      RAISE no_item_selection.
    ENDIF.
    IF NOT line_exists( mt_html_items[ node_key  = node_key
                                       item_name = item_name ] ).
      RAISE key_or_item_name_not_found.
    ENDIF.
    choose_item( node_key  = CONV #( node_key )
                 item_name = CONV #( item_name ) ).
  ENDMETHOD.

  METHOD get_selected_item.
    CLEAR: node_key, item_name.
    IF mv_item_selection = abap_false.
      RAISE no_item_selection.
    ENDIF.
    node_key = mv_selected_item_node.
    item_name = mv_selected_item_name.
  ENDMETHOD.

  METHOD delete_all_nodes.
    CLEAR mt_html_items.
    CLEAR: mv_selected_item_node, mv_selected_item_name.
    super->delete_all_nodes( ).
  ENDMETHOD.

  METHOD delete_subtree.
    super->delete_subtree( node_key ).
    LOOP AT mt_html_items INTO DATA(ls_item).
      DATA(lv_index) = sy-tabix.
      IF find_node( ls_item-node_key ) = 0.
        DELETE mt_html_items INDEX lv_index.
      ENDIF.
    ENDLOOP.
    IF find_node( mv_selected_item_node ) = 0.
      CLEAR: mv_selected_item_node, mv_selected_item_name.
    ENDIF.
  ENDMETHOD.

  METHOD insert_items.
    DATA ls_item TYPE ty_html_item.

* Items are checked against the nodes before any of them is taken.
    LOOP AT item_table ASSIGNING FIELD-SYMBOL(<row>).
      MOVE-CORRESPONDING <row> TO ls_item.
      IF find_node( ls_item-node_key ) = 0 OR ls_item-item_name IS INITIAL.
        RETURN.
      ENDIF.
    ENDLOOP.
    LOOP AT item_table ASSIGNING <row>.
      CLEAR ls_item.
      MOVE-CORRESPONDING <row> TO ls_item.
      READ TABLE mt_html_items TRANSPORTING NO FIELDS WITH KEY node_key  = ls_item-node_key
                                                               item_name = ls_item-item_name.
      IF sy-subrc = 0.
        MODIFY mt_html_items FROM ls_item INDEX sy-tabix.
      ELSE.
        APPEND ls_item TO mt_html_items.
      ENDIF.
    ENDLOOP.
    refresh_tree_html( ).
    result = abap_true.
  ENDMETHOD.

  METHOD update_item_fields.
    DATA lt_fields TYPE string_table.
    FIELD-SYMBOLS <new> TYPE any.
    FIELD-SYMBOLS <old> TYPE any.

    lt_fields = VALUE #( ( `FONT` ) ( `DISABLED` ) ( `EDITABLE` ) ( `HIDDEN` ) ( `T_IMAGE` ) ( `CHOSEN` )
                         ( `STYLE` ) ( `TEXT` ) ( `ALIGNMENT` ) ( `LENGTH` ) ).
    READ TABLE mt_html_items ASSIGNING FIELD-SYMBOL(<item>) WITH KEY node_key  = node_key
                                                                     item_name = item_name.
    LOOP AT lt_fields INTO DATA(lv_field).
      IF is_field_updated( row   = row
                           field = lv_field ) = abap_false.
        CONTINUE.
      ENDIF.
      ASSIGN COMPONENT lv_field OF STRUCTURE row TO <new>.
      IF sy-subrc = 0.
        ASSIGN COMPONENT lv_field OF STRUCTURE <item> TO <old>.
        <old> = <new>.
      ENDIF.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD add_nodes_and_items.
    IF insert_nodes( node_table ) = abap_false OR insert_items( item_table ) = abap_false.
      RAISE error_in_tables.
    ENDIF.
  ENDMETHOD.

  METHOD update_nodes_and_items.
    IF node_table IS SUPPLIED AND update_node_rows( node_table ) = abap_false.
      RAISE error_in_tables.
    ENDIF.
    IF item_table IS SUPPLIED AND insert_items( item_table ) = abap_false.
      RAISE error_in_tables.
    ENDIF.
  ENDMETHOD.

  METHOD delete_all_items_of_nodes.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF find_node( lv_node_key ) = 0.
        RAISE error_in_node_key_table.
      ENDIF.
      DELETE mt_html_items WHERE node_key = lv_node_key.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD delete_items.
    DATA ls_key TYPE ty_html_item.

    LOOP AT item_key_table ASSIGNING FIELD-SYMBOL(<key>).
      CLEAR ls_key.
      MOVE-CORRESPONDING <key> TO ls_key.
      DELETE mt_html_items WHERE node_key = ls_key-node_key AND item_name = ls_key-item_name.
      IF sy-subrc <> 0.
        RAISE error_in_item_key_table.
      ENDIF.
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD change_item.
    FIELD-SYMBOLS <value> TYPE any.

    IF find_node( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    READ TABLE mt_html_items ASSIGNING FIELD-SYMBOL(<item>) WITH KEY node_key  = node_key
                                                                     item_name = item_name.
    IF sy-subrc <> 0.
      RAISE item_not_found.
    ENDIF.
    ASSIGN COMPONENT field OF STRUCTURE <item> TO <value>.
    <value> = value.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_min_node_height.
    RETURN.
  ENDMETHOD.

  METHOD item_set_text.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'TEXT'
        value          = text
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_t_image.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'T_IMAGE'
        value          = t_image
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_hidden.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'HIDDEN'
        value          = hidden
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_style.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'STYLE'
        value          = style
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_font.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'FONT'
        value          = font
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_disabled.
    IF mv_item_selection = abap_false.
      RAISE no_item_selection.
    ENDIF.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'DISABLED'
        value          = disabled
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_editable.
    IF mv_item_selection = abap_false.
      RAISE no_item_selection.
    ENDIF.
    IF line_exists( mt_html_items[ node_key  = node_key
                                   item_name = item_name ] )
        AND NOT line_exists( mt_html_items[ node_key  = node_key
                                            item_name = item_name
                                            class     = item_class_checkbox ] ).
      RAISE editable_not_supported.
    ENDIF.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'EDITABLE'
        value          = editable
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_chosen.
    IF line_exists( mt_html_items[ node_key  = node_key
                                   item_name = item_name ] )
        AND NOT line_exists( mt_html_items[ node_key  = node_key
                                            item_name = item_name
                                            class     = item_class_checkbox ] ).
      RAISE chosen_not_supported.
    ENDIF.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'CHOSEN'
        value          = chosen
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.

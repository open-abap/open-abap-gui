CLASS cl_item_tree_model DEFINITION PUBLIC INHERITING FROM cl_tree_model.
  PUBLIC SECTION.
    CONSTANTS align_left TYPE i VALUE 0.
    CONSTANTS align_center TYPE i VALUE 1.
    CONSTANTS align_right TYPE i VALUE 2.

    CONSTANTS item_class_text TYPE i VALUE 2.
    CONSTANTS item_class_checkbox TYPE i VALUE 3.
    CONSTANTS item_class_button TYPE i VALUE 4.
    CONSTANTS item_class_link TYPE i VALUE 5.

    CONSTANTS item_font_default TYPE i VALUE 0.
    CONSTANTS item_font_fixed TYPE i VALUE 1.
    CONSTANTS item_font_prop TYPE i VALUE 2.

    CONSTANTS eventid_button_click TYPE i VALUE 100.
    CONSTANTS eventid_checkbox_change TYPE i VALUE 101.
    CONSTANTS eventid_header_click TYPE i VALUE 102.
    CONSTANTS eventid_header_context_men_req TYPE i VALUE 103.
    CONSTANTS eventid_item_context_menu_req TYPE i VALUE 104.
    CONSTANTS eventid_item_double_click TYPE i VALUE 105.
    CONSTANTS eventid_item_keypress TYPE i VALUE 106.
    CONSTANTS eventid_link_click TYPE i VALUE 107.

    EVENTS button_click
      EXPORTING
        VALUE(node_key)  TYPE tm_nodekey
        VALUE(item_name) TYPE tv_itmname.

    EVENTS checkbox_change
      EXPORTING
        VALUE(node_key)  TYPE tm_nodekey
        VALUE(item_name) TYPE tv_itmname
        VALUE(checked)   TYPE abap_bool.

    EVENTS link_click
      EXPORTING
        VALUE(node_key)  TYPE tm_nodekey
        VALUE(item_name) TYPE tv_itmname.

    EVENTS item_double_click
      EXPORTING
        VALUE(node_key)  TYPE tm_nodekey
        VALUE(item_name) TYPE tv_itmname.

    EVENTS item_keypress
      EXPORTING
        VALUE(node_key)  TYPE tm_nodekey
        VALUE(item_name) TYPE tv_itmname
        VALUE(key)       TYPE i.

    EVENTS item_context_menu_request
      EXPORTING
        VALUE(node_key)  TYPE tm_nodekey
        VALUE(item_name) TYPE tv_itmname
        VALUE(menu)      TYPE REF TO cl_ctmenu.

    EVENTS item_context_menu_select
      EXPORTING
        VALUE(node_key)  TYPE tm_nodekey
        VALUE(item_name) TYPE tv_itmname
        VALUE(fcode)     TYPE sy-ucomm.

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

    EVENTS drag
      EXPORTING
        VALUE(node_key)         TYPE tm_nodekey
        VALUE(item_name)        TYPE tv_itmname
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS drag_multiple
      EXPORTING
        VALUE(node_key_table)   TYPE treemnotab
        VALUE(item_name)        TYPE tv_itmname
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS drop_complete
      EXPORTING
        VALUE(node_key)         TYPE tm_nodekey
        VALUE(item_name)        TYPE tv_itmname
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    EVENTS drop_complete_multiple
      EXPORTING
        VALUE(node_key_table)   TYPE treemnotab
        VALUE(item_name)        TYPE tv_itmname
        VALUE(drag_drop_object) TYPE REF TO cl_dragdropobject.

    METHODS constructor
      IMPORTING
        node_selection_mode TYPE i
        hide_selection      TYPE abap_bool OPTIONAL
        item_selection      TYPE abap_bool OPTIONAL
      EXCEPTIONS
        illegal_node_selection_mode.

    METHODS set_registered_events
      IMPORTING
        events TYPE cntl_simple_events
      EXCEPTIONS
        illegal_event_combination
        unknown_event.

    METHODS get_registered_events
      EXPORTING
        events TYPE cntl_simple_events.

    METHODS item_set_chosen
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        chosen    TYPE abap_bool
      EXCEPTIONS
        node_not_found
        item_not_found
        chosen_not_supported.

    METHODS item_set_disabled
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        disabled  TYPE abap_bool
      EXCEPTIONS
        node_not_found
        item_not_found
        no_item_selection.

    METHODS item_set_editable
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        editable  TYPE abap_bool
      EXCEPTIONS
        node_not_found
        item_not_found
        editable_not_supported
        no_item_selection.

    METHODS item_set_font
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        font      TYPE i
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS item_set_hidden
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        hidden    TYPE abap_bool
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS item_set_image
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        image     TYPE tv_image
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS item_set_style
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        style     TYPE i
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS item_set_text
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        text      TYPE tm_itemtxt
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS item_get_text
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
      EXPORTING
        text      TYPE tm_itemtxt
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS get_item_selection
      RETURNING
        VALUE(item_selection) TYPE abap_bool.

    METHODS select_item
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
      EXCEPTIONS
        no_item_selection
        node_not_found
        item_not_found.

    METHODS get_selected_item
      EXPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
      EXCEPTIONS
        no_item_selection
        control_not_existing
        control_dead
        cntl_system_error
        failed.

    METHODS delete_items
      IMPORTING
        item_key_table TYPE treemiks
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS delete_all_items_of_nodes
      IMPORTING
        node_key_table TYPE treemnotab
      EXCEPTIONS
        error_in_node_key_table.

* Searches the texts of all items, or of those in ITEM_NAME_TABLE.
    METHODS find_first
      IMPORTING
        search_string            TYPE string
        item_name_table          TYPE treeminamt OPTIONAL
        pattern_search           TYPE abap_bool OPTIONAL
        start_node               TYPE tm_nodekey OPTIONAL
        stop_at_expander_node    TYPE abap_bool OPTIONAL
      EXPORTING
        result_type              TYPE i
        result_item_key_table    TYPE treemiks
        result_expander_node_key TYPE tm_nodekey
      EXCEPTIONS
        start_node_not_found.

    METHODS find_all
      IMPORTING
        search_string            TYPE string
        item_name_table          TYPE treeminamt OPTIONAL
        pattern_search           TYPE abap_bool OPTIONAL
        start_node               TYPE tm_nodekey OPTIONAL
        stop_at_expander_node    TYPE abap_bool OPTIONAL
      EXPORTING
        result_type              TYPE i
        result_item_key_table    TYPE treemiks
        result_expander_node_key TYPE tm_nodekey
      EXCEPTIONS
        start_node_not_found.

    METHODS find_next
      EXPORTING
        result_type              TYPE i
        result_item_key_table    TYPE treemiks
        result_expander_node_key TYPE tm_nodekey.

    METHODS find_all_continue
      EXPORTING
        result_type              TYPE i
        result_item_key_table    TYPE treemiks
        result_expander_node_key TYPE tm_nodekey.

  PROTECTED SECTION.
    TYPES: BEGIN OF ty_item_row,
             node_key   TYPE string,
             item_name  TYPE string,
             class      TYPE i,
             font       TYPE i,
             disabled   TYPE abap_bool,
             editable   TYPE abap_bool,
             hidden     TYPE abap_bool,
             t_image    TYPE tv_image,
             chosen     TYPE abap_bool,
             style      TYPE i,
             txtisqinfo TYPE abap_bool,
             text       TYPE string,
             alignment  TYPE i,
             length     TYPE i,
             ignoreimag TYPE abap_bool,
             usebgcolor TYPE abap_bool,
           END OF ty_item_row.
    TYPES ty_item_rows TYPE STANDARD TABLE OF ty_item_row WITH DEFAULT KEY.

    DATA mo_items TYPE REF TO cl_item_tree_control.
    DATA mv_item_selection TYPE abap_bool.

    METHODS set_item_tree
      IMPORTING
        tree TYPE REF TO cl_item_tree_control.

* Only check boxes can be chosen and edited, and every item has a class.
    METHODS items_are_valid
      IMPORTING
        item_table    TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

* The result is the exception to raise. Items of NODE_KEY have no key of their own.
    METHODS insert_item_rows
      IMPORTING
        item_table    TYPE STANDARD TABLE
        node_key      TYPE tm_nodekey OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS update_item_rows
      IMPORTING
        item_table    TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS item_rows
      IMPORTING
        view_key      TYPE string
      RETURNING
        VALUE(result) TYPE ty_item_rows.

    METHODS view_event_id REDEFINITION.

    METHODS node_matches REDEFINITION.

  PRIVATE SECTION.
    DATA mt_search_names TYPE treeminamt.
    DATA mt_search_hits TYPE treemiks.

    METHODS on_button_click FOR EVENT button_click OF cl_item_tree_control
      IMPORTING
        node_key
        item_name.

    METHODS on_checkbox_change FOR EVENT checkbox_change OF cl_item_tree_control
      IMPORTING
        node_key
        item_name
        checked.

    METHODS on_link_click FOR EVENT link_click OF cl_item_tree_control
      IMPORTING
        node_key
        item_name.

    METHODS on_item_double_click FOR EVENT item_double_click OF cl_item_tree_control
      IMPORTING
        node_key
        item_name.

    METHODS on_item_keypress FOR EVENT item_keypress OF cl_item_tree_control
      IMPORTING
        node_key
        item_name
        key.

    METHODS on_item_context_menu_request FOR EVENT item_context_menu_request OF cl_item_tree_control
      IMPORTING
        node_key
        item_name
        menu.

    METHODS on_item_context_menu_select FOR EVENT item_context_menu_select OF cl_item_tree_control
      IMPORTING
        node_key
        item_name
        fcode.

    METHODS on_header_click FOR EVENT header_click OF cl_item_tree_control
      IMPORTING
        header_name.

    METHODS on_header_context_menu_request FOR EVENT header_context_menu_request OF cl_item_tree_control
      IMPORTING
        header_name
        menu.

    METHODS on_header_context_menu_select FOR EVENT header_context_menu_select OF cl_item_tree_control
      IMPORTING
        header_name
        fcode.

    METHODS on_drag FOR EVENT on_drag OF cl_item_tree_control
      IMPORTING
        node_key
        item_name
        drag_drop_object.

    METHODS on_drag_multiple FOR EVENT on_drag_multiple OF cl_item_tree_control
      IMPORTING
        node_key_table
        item_name
        drag_drop_object.

    METHODS on_drop_complete FOR EVENT on_drop_complete OF cl_item_tree_control
      IMPORTING
        node_key
        item_name
        drag_drop_object.

    METHODS on_drop_complete_multiple FOR EVENT on_drop_complete_multiple OF cl_item_tree_control
      IMPORTING
        node_key_table
        item_name
        drag_drop_object.
ENDCLASS.

CLASS cl_item_tree_model IMPLEMENTATION.

  METHOD constructor.
    super->constructor(
      EXPORTING
        node_selection_mode         = node_selection_mode
        hide_selection              = hide_selection
      EXCEPTIONS
        illegal_node_selection_mode = 1 ).
    IF sy-subrc <> 0.
      RAISE illegal_node_selection_mode.
    ENDIF.
    mv_item_selection = xsdbool( item_selection IS NOT INITIAL ).
  ENDMETHOD.

  METHOD set_registered_events.
    IF register_events( events ) = abap_false.
      RAISE unknown_event.
    ENDIF.
  ENDMETHOD.

  METHOD get_registered_events.
    events = mt_events.
  ENDMETHOD.

  METHOD item_set_chosen.
    mo_items->item_set_chosen(
      EXPORTING
        node_key             = CONV #( view_key( node_key ) )
        item_name            = item_name
        chosen               = chosen
      EXCEPTIONS
        node_not_found       = 1
        item_not_found       = 2
        chosen_not_supported = 3 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
      WHEN 3.
        RAISE chosen_not_supported.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_disabled.
    mo_items->item_set_disabled(
      EXPORTING
        node_key          = CONV #( view_key( node_key ) )
        item_name         = item_name
        disabled          = disabled
      EXCEPTIONS
        node_not_found    = 1
        item_not_found    = 2
        no_item_selection = 3 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
      WHEN 3.
        RAISE no_item_selection.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_editable.
    mo_items->item_set_editable(
      EXPORTING
        node_key               = CONV #( view_key( node_key ) )
        item_name              = item_name
        editable               = editable
      EXCEPTIONS
        node_not_found         = 1
        item_not_found         = 2
        editable_not_supported = 3
        no_item_selection      = 4 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
      WHEN 3.
        RAISE editable_not_supported.
      WHEN 4.
        RAISE no_item_selection.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_font.
    mo_items->item_set_font(
      EXPORTING
        node_key       = CONV #( view_key( node_key ) )
        item_name      = item_name
        font           = font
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
    mo_items->item_set_hidden(
      EXPORTING
        node_key       = CONV #( view_key( node_key ) )
        item_name      = item_name
        hidden         = hidden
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

  METHOD item_set_image.
    mo_items->item_set_t_image(
      EXPORTING
        node_key       = CONV #( view_key( node_key ) )
        item_name      = item_name
        t_image        = image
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
    mo_items->item_set_style(
      EXPORTING
        node_key       = CONV #( view_key( node_key ) )
        item_name      = item_name
        style          = style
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

  METHOD item_set_text.
    mo_items->item_set_text(
      EXPORTING
        node_key       = CONV #( view_key( node_key ) )
        item_name      = item_name
        text           = text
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

  METHOD item_get_text.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lv_view_key) = view_key( node_key ).
    READ TABLE mo_items->mt_html_items INTO DATA(ls_item) WITH KEY node_key  = lv_view_key
                                                                   item_name = item_name.
    IF sy-subrc <> 0.
      RAISE item_not_found.
    ENDIF.
    text = ls_item-text.
  ENDMETHOD.

  METHOD get_item_selection.
    item_selection = mv_item_selection.
  ENDMETHOD.

  METHOD select_item.
    IF mv_item_selection = abap_false.
      RAISE no_item_selection.
    ENDIF.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lv_view_key) = view_key( node_key ).
    READ TABLE mo_items->mt_html_items INTO DATA(ls_item) WITH KEY node_key  = lv_view_key
                                                                   item_name = item_name.
    IF sy-subrc <> 0.
      RAISE item_not_found.
    ENDIF.
    mo_items->select_item( node_key  = CONV #( ls_item-node_key )
                           item_name = item_name ).
  ENDMETHOD.

  METHOD get_selected_item.
    CLEAR: node_key, item_name.
    IF mv_item_selection = abap_false.
      RAISE no_item_selection.
    ENDIF.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    node_key = model_key( mo_items->mv_selected_item_node ).
    item_name = mo_items->mv_selected_item_name.
  ENDMETHOD.

  METHOD delete_items.
    LOOP AT item_key_table INTO DATA(ls_key).
      IF find( ls_key-node_key ) = 0.
        RAISE node_not_found.
      ENDIF.
      DATA(lv_view_key) = view_key( ls_key-node_key ).
      IF NOT line_exists( mo_items->mt_html_items[ node_key  = lv_view_key
                                                   item_name = ls_key-item_name ] ).
        RAISE item_not_found.
      ENDIF.
    ENDLOOP.
    LOOP AT item_key_table INTO ls_key.
      lv_view_key = view_key( ls_key-node_key ).
      DELETE mo_items->mt_html_items WHERE node_key = lv_view_key AND item_name = ls_key-item_name.
    ENDLOOP.
    mo_items->refresh_tree_html( ).
  ENDMETHOD.

  METHOD delete_all_items_of_nodes.
    LOOP AT node_key_table INTO DATA(lv_node_key).
      IF find( lv_node_key ) = 0.
        RAISE error_in_node_key_table.
      ENDIF.
    ENDLOOP.
    LOOP AT node_key_table INTO lv_node_key.
      DATA(lv_view_key) = view_key( lv_node_key ).
      DELETE mo_items->mt_html_items WHERE node_key = lv_view_key.
    ENDLOOP.
    mo_items->refresh_tree_html( ).
  ENDMETHOD.

  METHOD find_first.
    CLEAR: result_type, result_item_key_table, result_expander_node_key.
    IF start_search( search_string         = search_string
                     pattern_search        = pattern_search
                     start_node            = start_node
                     stop_at_expander_node = stop_at_expander_node ) = abap_false.
      RAISE start_node_not_found.
    ENDIF.
    mt_search_names = item_name_table.
    find_next(
      IMPORTING
        result_type              = result_type
        result_item_key_table    = result_item_key_table
        result_expander_node_key = result_expander_node_key ).
  ENDMETHOD.

  METHOD find_all.
    CLEAR: result_type, result_item_key_table, result_expander_node_key.
    IF start_search( search_string         = search_string
                     pattern_search        = pattern_search
                     start_node            = start_node
                     stop_at_expander_node = stop_at_expander_node ) = abap_false.
      RAISE start_node_not_found.
    ENDIF.
    mt_search_names = item_name_table.
    find_all_continue(
      IMPORTING
        result_type              = result_type
        result_item_key_table    = result_item_key_table
        result_expander_node_key = result_expander_node_key ).
  ENDMETHOD.

  METHOD find_next.
    CLEAR: result_item_key_table, result_expander_node_key.
    search_next(
      IMPORTING
        result_type = result_type
        node_key    = DATA(lv_node_key) ).
    CASE result_type.
      WHEN find_match.
        result_item_key_table = mt_search_hits.
      WHEN find_expander_node_hit.
        result_expander_node_key = lv_node_key.
    ENDCASE.
  ENDMETHOD.

  METHOD find_all_continue.
    DATA lt_hits TYPE treemiks.
    DATA lv_type TYPE i.

    CLEAR: result_type, result_item_key_table, result_expander_node_key.
    DO.
      find_next(
        IMPORTING
          result_type              = lv_type
          result_item_key_table    = lt_hits
          result_expander_node_key = result_expander_node_key ).
      IF lv_type <> find_match.
        EXIT.
      ENDIF.
      result_type = find_match.
      APPEND LINES OF lt_hits TO result_item_key_table.
    ENDDO.
    IF lv_type = find_expander_node_hit.
      result_type = lv_type.
    ENDIF.
  ENDMETHOD.

  METHOD set_item_tree.
    mo_items = tree.
    set_tree( tree ).
    SET HANDLER on_button_click FOR tree.
    SET HANDLER on_checkbox_change FOR tree.
    SET HANDLER on_link_click FOR tree.
    SET HANDLER on_item_double_click FOR tree.
    SET HANDLER on_item_keypress FOR tree.
    SET HANDLER on_item_context_menu_request FOR tree.
    SET HANDLER on_item_context_menu_select FOR tree.
    SET HANDLER on_header_click FOR tree.
    SET HANDLER on_header_context_menu_request FOR tree.
    SET HANDLER on_header_context_menu_select FOR tree.
    SET HANDLER on_drag FOR tree.
    SET HANDLER on_drag_multiple FOR tree.
    SET HANDLER on_drop_complete FOR tree.
    SET HANDLER on_drop_complete_multiple FOR tree.
  ENDMETHOD.

  METHOD items_are_valid.
    DATA ls_item TYPE ty_item_row.

    LOOP AT item_table ASSIGNING FIELD-SYMBOL(<row>).
      CLEAR ls_item.
      MOVE-CORRESPONDING <row> TO ls_item.
      IF ls_item-item_name IS INITIAL
          OR ls_item-class < item_class_text
          OR ls_item-class > item_class_link
          OR ( ls_item-class <> item_class_checkbox
               AND ( ls_item-chosen IS NOT INITIAL OR ls_item-editable IS NOT INITIAL ) ).
        RETURN.
      ENDIF.
    ENDLOOP.
    result = abap_true.
  ENDMETHOD.

  METHOD insert_item_rows.
    DATA ls_item TYPE ty_item_row.
    DATA lt_items TYPE STANDARD TABLE OF ty_item_row WITH DEFAULT KEY.

    LOOP AT item_table ASSIGNING FIELD-SYMBOL(<row>).
      CLEAR ls_item.
      MOVE-CORRESPONDING <row> TO ls_item.
      IF node_key IS NOT INITIAL.
        ls_item-node_key = node_key.
      ENDIF.
      IF find( ls_item-node_key ) = 0.
        result = 'NODE_NOT_FOUND'.
        RETURN.
      ENDIF.
      ls_item-node_key = view_key( ls_item-node_key ).
      APPEND ls_item TO lt_items.
    ENDLOOP.
    IF items_are_valid( item_table ) = abap_false.
      result = 'ERROR_IN_ITEM_TABLE'.
      RETURN.
    ENDIF.
    mo_items->insert_items( lt_items ).
  ENDMETHOD.

  METHOD update_item_rows.
    DATA ls_key TYPE treemikey.

    LOOP AT item_table ASSIGNING FIELD-SYMBOL(<row>).
      MOVE-CORRESPONDING <row> TO ls_key.
      DATA(lv_view_key) = view_key( ls_key-node_key ).
      IF NOT line_exists( mo_items->mt_html_items[ node_key  = lv_view_key
                                                   item_name = ls_key-item_name ] ).
        RETURN.
      ENDIF.
    ENDLOOP.
    LOOP AT item_table ASSIGNING <row>.
      MOVE-CORRESPONDING <row> TO ls_key.
      mo_items->update_item_fields( node_key  = view_key( ls_key-node_key )
                                    item_name = CONV #( ls_key-item_name )
                                    row       = <row> ).
    ENDLOOP.
    result = abap_true.
  ENDMETHOD.

  METHOD item_rows.
    DATA ls_row TYPE ty_item_row.

    LOOP AT mo_items->mt_html_items INTO DATA(ls_item) WHERE node_key = view_key.
      MOVE-CORRESPONDING ls_item TO ls_row.
      ls_row-node_key = model_key( view_key ).
      APPEND ls_row TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD view_event_id.
    result = SWITCH #( eventid
                       WHEN eventid_button_click THEN cl_item_tree_control=>eventid_button_click
                       WHEN eventid_checkbox_change THEN cl_item_tree_control=>eventid_checkbox_change
                       WHEN eventid_header_click THEN cl_item_tree_control=>eventid_header_click
                       WHEN eventid_header_context_men_req THEN cl_item_tree_control=>eventid_header_context_men_req
                       WHEN eventid_item_context_menu_req THEN cl_item_tree_control=>eventid_item_context_menu_req
                       WHEN eventid_item_double_click THEN cl_item_tree_control=>eventid_item_double_click
                       WHEN eventid_item_keypress THEN cl_item_tree_control=>eventid_item_keypress
                       WHEN eventid_link_click THEN cl_item_tree_control=>eventid_link_click
                       ELSE super->view_event_id( eventid ) ).
  ENDMETHOD.

  METHOD node_matches.
    CLEAR mt_search_hits.
    LOOP AT item_rows( view_key ) INTO DATA(ls_item).
      IF ( mt_search_names IS INITIAL OR line_exists( mt_search_names[ table_line = ls_item-item_name ] ) )
          AND text_matches( ls_item-text ) = abap_true.
        APPEND VALUE #( node_key  = ls_item-node_key
                        item_name = ls_item-item_name ) TO mt_search_hits.
      ENDIF.
    ENDLOOP.
    result = xsdbool( mt_search_hits IS NOT INITIAL ).
  ENDMETHOD.

  METHOD on_button_click.
    RAISE EVENT button_click
      EXPORTING
        node_key  = model_key( CONV #( node_key ) )
        item_name = item_name.
  ENDMETHOD.

  METHOD on_checkbox_change.
    RAISE EVENT checkbox_change
      EXPORTING
        node_key  = model_key( CONV #( node_key ) )
        item_name = item_name
        checked   = checked.
  ENDMETHOD.

  METHOD on_link_click.
    RAISE EVENT link_click
      EXPORTING
        node_key  = model_key( CONV #( node_key ) )
        item_name = item_name.
  ENDMETHOD.

  METHOD on_item_double_click.
    RAISE EVENT item_double_click
      EXPORTING
        node_key  = model_key( CONV #( node_key ) )
        item_name = item_name.
  ENDMETHOD.

  METHOD on_item_keypress.
    RAISE EVENT item_keypress
      EXPORTING
        node_key  = model_key( CONV #( node_key ) )
        item_name = item_name
        key       = key.
  ENDMETHOD.

  METHOD on_item_context_menu_request.
    RAISE EVENT item_context_menu_request
      EXPORTING
        node_key  = model_key( CONV #( node_key ) )
        item_name = item_name
        menu      = menu.
  ENDMETHOD.

  METHOD on_item_context_menu_select.
    RAISE EVENT item_context_menu_select
      EXPORTING
        node_key  = model_key( CONV #( node_key ) )
        item_name = item_name
        fcode     = fcode.
  ENDMETHOD.

  METHOD on_header_click.
    RAISE EVENT header_click
      EXPORTING
        header_name = header_name.
  ENDMETHOD.

  METHOD on_header_context_menu_request.
    RAISE EVENT header_context_menu_request
      EXPORTING
        header_name = header_name
        menu        = menu.
  ENDMETHOD.

  METHOD on_header_context_menu_select.
    RAISE EVENT header_context_menu_select
      EXPORTING
        header_name = header_name
        fcode       = fcode.
  ENDMETHOD.

  METHOD on_drag.
    RAISE EVENT drag
      EXPORTING
        node_key         = model_key( CONV #( node_key ) )
        item_name        = item_name
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

  METHOD on_drag_multiple.
    RAISE EVENT drag_multiple
      EXPORTING
        node_key_table   = model_keys( node_key_table )
        item_name        = item_name
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

  METHOD on_drop_complete.
    RAISE EVENT drop_complete
      EXPORTING
        node_key         = model_key( CONV #( node_key ) )
        item_name        = item_name
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

  METHOD on_drop_complete_multiple.
    RAISE EVENT drop_complete_multiple
      EXPORTING
        node_key_table   = model_keys( node_key_table )
        item_name        = item_name
        drag_drop_object = drag_drop_object.
  ENDMETHOD.

ENDCLASS.

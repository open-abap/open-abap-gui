CLASS cl_gui_list_tree DEFINITION PUBLIC INHERITING FROM cl_item_tree_control GLOBAL FRIENDS cl_list_tree_model.
  PUBLIC SECTION.
    CONSTANTS align_auto TYPE i VALUE 3.

    METHODS constructor
      IMPORTING
        parent              TYPE REF TO cl_gui_container
        node_selection_mode TYPE i OPTIONAL
        hide_selection      TYPE abap_bool OPTIONAL
        item_selection      TYPE abap_bool OPTIONAL
        with_headers        TYPE abap_bool OPTIONAL
        hierarchy_header    TYPE treev_hhdr OPTIONAL
        list_header         TYPE any OPTIONAL
        shellstyle          TYPE any OPTIONAL
        lifetime            TYPE any OPTIONAL
        name                TYPE any OPTIONAL
      EXCEPTIONS
        lifetime_error
        cntl_system_error
        create_error
        failed
        illegal_node_selection_mode.

    METHODS hierarchy_header_set_text
      IMPORTING
        text TYPE tv_heading
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS hierarchy_header_set_tooltip
      IMPORTING
        tooltip TYPE tv_heading
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS hierarchy_header_set_t_image
      IMPORTING
        t_image TYPE tv_image
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS hierarchy_header_set_width
      IMPORTING
        width     TYPE i
        width_pix TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS hierarchy_header_get_width
      IMPORTING
        width_pix TYPE abap_bool DEFAULT abap_true
      EXPORTING
        width     TYPE i
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS hierarchy_header_adjust_width
      IMPORTING
        include_heading TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS list_header_set_text
      IMPORTING
        text TYPE tv_heading
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS list_header_set_tooltip
      IMPORTING
        tooltip TYPE tv_heading
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS list_header_set_t_image
      IMPORTING
        t_image TYPE tv_image
      EXCEPTIONS
        failed
        cntl_system_error
        tree_has_no_headers.

    METHODS item_set_alignment
      IMPORTING
        node_key  TYPE tv_nodekey
        item_name TYPE tv_itmname
        alignment TYPE i
      EXCEPTIONS
        failed
        cntl_system_error
        node_not_found
        item_not_found
        illegal_alignment.

    METHODS item_set_length
      IMPORTING
        node_key   TYPE tv_nodekey
        item_name  TYPE tv_itmname
        length     TYPE i
        length_pix TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        node_not_found
        item_not_found.

* The last item of the node that is shown below the hierarchy header.
    METHODS node_set_last_hierarchy_item
      IMPORTING
        node_key            TYPE tv_nodekey
        last_hierarchy_item TYPE tv_itmname
      EXCEPTIONS
        failed
        cntl_system_error
        node_not_found
        tree_has_no_headers.

  PROTECTED SECTION.
    METHODS header_html REDEFINITION.
    METHODS node_content_html REDEFINITION.
    METHODS node_tail_html REDEFINITION.
    METHODS cell_attributes REDEFINITION.

  PRIVATE SECTION.
* The name of the header over the items in the header events.
    CONSTANTS c_list_header TYPE string VALUE `ListHeader`.

    TYPES: BEGIN OF ty_header,
             t_image   TYPE string,
             heading   TYPE string,
             tooltip   TYPE string,
             width     TYPE i,
             width_pix TYPE abap_bool,
           END OF ty_header.

    DATA mv_with_headers TYPE abap_bool.
    DATA ms_hierarchy_header TYPE ty_header.
    DATA ms_list_header TYPE ty_header.

* The items of a node, either those below the hierarchy header or the rest;
* without headers all of them follow the node.
    METHODS items_html
      IMPORTING
        node          TYPE ty_html_node_state
        in_hierarchy  TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.

    METHODS header_cell_html
      IMPORTING
        name          TYPE string
        header        TYPE ty_header
        style         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS cl_gui_list_tree IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    IF setup( parent              = parent
              kind                = 'LIST_TREE'
              node_selection_mode = node_selection_mode ) = abap_false.
      RAISE illegal_node_selection_mode.
    ENDIF.
    mv_item_selection = xsdbool( item_selection IS NOT INITIAL ).
    mv_with_headers = xsdbool( with_headers IS NOT INITIAL ).
    MOVE-CORRESPONDING hierarchy_header TO ms_hierarchy_header.
    IF list_header IS SUPPLIED.
      MOVE-CORRESPONDING list_header TO ms_list_header.
    ENDIF.
  ENDMETHOD.

  METHOD header_cell_html.
    result = |<div class="gg-tree-header-cell" role="columnheader"{ style }{ header_attributes( name ) }|
             && COND string( WHEN header-tooltip IS NOT INITIAL THEN | title="{ escape_html( header-tooltip ) }"| )
             && |>{ header_content_html( image = header-t_image
                                         text  = header-heading ) }{ open_menu_html( kind = 'HEADER'
                                                                                     name = name ) }</div>|.
  ENDMETHOD.

  METHOD header_html.
    IF mv_with_headers = abap_false.
      RETURN.
    ENDIF.
    DATA(lv_width) = COND string( WHEN ms_hierarchy_header-width > 0
                                  THEN | style="{ width_style( width     = ms_hierarchy_header-width
                                                               width_pix = ms_hierarchy_header-width_pix ) }"| ).
    result = |<div class="gg-tree-header">|
             && header_cell_html( name   = c_hierarchy_header
                                  header = ms_hierarchy_header
                                  style  = lv_width )
             && header_cell_html( name   = c_list_header
                                  header = ms_list_header )
             && `</div>`.
  ENDMETHOD.

  METHOD cell_attributes.
    IF mv_with_headers = abap_true AND ms_hierarchy_header-width > 0.
      result = | style="flex:none;width:calc({ ms_hierarchy_header-width }{ COND string( WHEN ms_hierarchy_header-width_pix = abap_true THEN 'px' ELSE 'ch' ) }|
               && | - { ( level - 1 ) * 18 }px)"|.
    ENDIF.
  ENDMETHOD.

  METHOD items_html.
    DATA(lv_label) = label_item( node )-item_name.
    DATA(lv_last) = COND string( WHEN node-last_hitem IS INITIAL THEN lv_label ELSE node-last_hitem ).
    DATA(lv_hierarchy) = abap_true.
    LOOP AT mt_html_items INTO DATA(ls_item) WHERE node_key = node-node_key.
      IF ls_item-hidden = abap_false
          AND ( mv_with_headers = abap_false OR lv_hierarchy = in_hierarchy ).
        result = result && item_html( node  = node
                                      item  = ls_item
                                      class = COND #( WHEN ls_item-item_name = lv_label THEN `gg-tree-label` ELSE `gg-tree-item` ) ).
      ENDIF.
      IF ls_item-item_name = lv_last.
        lv_hierarchy = abap_false.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD node_content_html.
    result = items_html( node         = node
                         in_hierarchy = abap_true ).
  ENDMETHOD.

  METHOD node_tail_html.
    IF mv_with_headers = abap_true.
      result = |<span class="gg-tree-list">{ items_html( node         = node
                                                         in_hierarchy = abap_false ) }</span>|.
    ENDIF.
  ENDMETHOD.

  METHOD hierarchy_header_set_text.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    ms_hierarchy_header-heading = text.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_set_tooltip.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    ms_hierarchy_header-tooltip = tooltip.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_set_t_image.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    ms_hierarchy_header-t_image = t_image.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD list_header_set_text.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    ms_list_header-heading = text.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD list_header_set_tooltip.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    ms_list_header-tooltip = tooltip.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD list_header_set_t_image.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    ms_list_header-t_image = t_image.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_set_width.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    ms_hierarchy_header-width = width.
    ms_hierarchy_header-width_pix = width_pix.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_get_width.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    width = convert_width( width    = ms_hierarchy_header-width
                           from_pix = ms_hierarchy_header-width_pix
                           to_pix   = width_pix ).
  ENDMETHOD.

  METHOD hierarchy_header_adjust_width.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    DATA(lv_width) = COND i( WHEN include_heading IS NOT INITIAL THEN strlen( ms_hierarchy_header-heading ) + 2 ).
    LOOP AT shown_nodes( ) INTO DATA(ls_shown) WHERE visible = abap_true.
      lv_width = nmax( val1 = lv_width
                       val2 = hierarchy_width( ls_shown ) ).
    ENDLOOP.
    ms_hierarchy_header-width = lv_width.
    ms_hierarchy_header-width_pix = abap_false.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD item_set_alignment.
    IF alignment < align_left OR alignment > align_auto.
      RAISE illegal_alignment.
    ENDIF.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'ALIGNMENT'
        value          = alignment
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

  METHOD item_set_length.
    change_item(
      EXPORTING
        node_key       = node_key
        item_name      = item_name
        field          = 'LENGTH'
        value          = length
      EXCEPTIONS
        node_not_found = 1
        item_not_found = 2 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
    ENDCASE.
    change_item( node_key  = node_key
                 item_name = item_name
                 field     = 'LENGTH_PIX'
                 value     = length_pix ).
  ENDMETHOD.

  METHOD node_set_last_hierarchy_item.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    IF change_node( node_key = node_key
                    field    = 'LAST_HITEM'
                    value    = last_hierarchy_item ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

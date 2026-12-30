CLASS cl_list_tree_model DEFINITION PUBLIC INHERITING FROM cl_item_tree_model.
  PUBLIC SECTION.
    CONSTANTS align_auto TYPE i VALUE 3.

    METHODS constructor
      IMPORTING
        node_selection_mode TYPE i
        hide_selection      TYPE abap_bool OPTIONAL
        item_selection      TYPE abap_bool OPTIONAL
        with_headers        TYPE abap_bool
        hierarchy_header    TYPE treemhhdr OPTIONAL
        list_header         TYPE treemlhdr OPTIONAL
      EXCEPTIONS
        illegal_node_selection_mode.

    METHODS add_node
      IMPORTING
        node_key          TYPE tm_nodekey
        relative_node_key TYPE tm_nodekey OPTIONAL
        relationship      TYPE i OPTIONAL
        isfolder          TYPE abap_bool OPTIONAL
        hidden            TYPE abap_bool OPTIONAL
        disabled          TYPE abap_bool OPTIONAL
        style             TYPE i OPTIONAL
        no_branch         TYPE abap_bool OPTIONAL
        expander          TYPE abap_bool OPTIONAL
        image             TYPE tv_image OPTIONAL
        expanded_image    TYPE tv_image OPTIONAL
        drag_drop_id      TYPE i OPTIONAL
        user_object       TYPE REF TO object OPTIONAL
        items_incomplete  TYPE abap_bool OPTIONAL
        item_table        TYPE treemlitab OPTIONAL
        last_hitem        TYPE tv_itmname OPTIONAL
      EXCEPTIONS
        node_key_exists
        node_key_empty
        illegal_relationship
        relative_node_not_found
        error_in_item_table.

    METHODS add_nodes
      IMPORTING
        node_table TYPE treemlnota
      EXCEPTIONS
        error_in_node_table.

    METHODS update_nodes
      IMPORTING
        node_table TYPE treemlunot
      EXCEPTIONS
        error_in_node_table.

    METHODS node_get_properties
      IMPORTING
        node_key   TYPE tm_nodekey
      EXPORTING
        properties TYPE treemlnodt
      EXCEPTIONS
        node_not_found.

    METHODS add_items
      IMPORTING
        item_table TYPE treemlitac
      EXCEPTIONS
        node_not_found
        error_in_item_table.

    METHODS update_items
      IMPORTING
        item_table TYPE treemlitad
      EXCEPTIONS
        error_in_item_table.

    METHODS node_get_item
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
      EXPORTING
        item      TYPE treemlitem
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS node_get_items
      IMPORTING
        node_key   TYPE tm_nodekey
      EXPORTING
        item_table TYPE treemlitab
      EXCEPTIONS
        node_not_found.

    METHODS get_tree
      IMPORTING
        root_node_key TYPE tm_nodekey OPTIONAL
      EXPORTING
        node_table    TYPE treemlnota
        item_table    TYPE treemlitac
      EXCEPTIONS
        root_node_not_found.

    METHODS get_with_headers
      EXPORTING
        with_headers TYPE abap_bool.

    METHODS hierarchy_header_set_text
      IMPORTING
        text TYPE tv_heading
      EXCEPTIONS
        tree_has_no_headers.

    METHODS hierarchy_header_set_tooltip
      IMPORTING
        tooltip TYPE tv_heading
      EXCEPTIONS
        tree_has_no_headers.

    METHODS hierarchy_header_set_t_image
      IMPORTING
        t_image TYPE tv_image
      EXCEPTIONS
        tree_has_no_headers.

    METHODS list_header_set_text
      IMPORTING
        text TYPE tv_heading
      EXCEPTIONS
        tree_has_no_headers.

    METHODS list_header_set_tooltip
      IMPORTING
        tooltip TYPE tv_heading
      EXCEPTIONS
        tree_has_no_headers.

    METHODS list_header_set_t_image
      IMPORTING
        t_image TYPE tv_image
      EXCEPTIONS
        tree_has_no_headers.

    METHODS hierarchy_header_set_width
      IMPORTING
        width TYPE i
      EXCEPTIONS
        tree_has_no_headers.

    METHODS hierarchy_header_get_width
      EXPORTING
        width TYPE i
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        tree_has_no_headers.

    METHODS hierarchy_header_adjust_width
      IMPORTING
        include_heading TYPE abap_bool OPTIONAL
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed.

    METHODS hierarchy_header_get_props
      EXPORTING
        properties TYPE treemhhdr
      EXCEPTIONS
        tree_has_no_headers.

    METHODS list_header_get_properties
      EXPORTING
        properties TYPE treemlhdr
      EXCEPTIONS
        tree_has_no_headers.

    METHODS item_set_alignment
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        alignment TYPE i
      EXCEPTIONS
        node_not_found
        item_not_found
        illegal_alignment.

    METHODS item_set_length
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
        length    TYPE i
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS node_set_last_hierarchy_item
      IMPORTING
        node_key            TYPE tm_nodekey
        last_hierarchy_item TYPE tv_itmname
      EXCEPTIONS
        node_not_found.

  PRIVATE SECTION.
    DATA mo_list TYPE REF TO cl_gui_list_tree.
    DATA mv_with_headers TYPE abap_bool.
ENDCLASS.

CLASS cl_list_tree_model IMPLEMENTATION.

  METHOD constructor.
    DATA lo_no_parent TYPE REF TO cl_gui_container.
    DATA ls_hierarchy_header TYPE treev_hhdr.

    super->constructor(
      EXPORTING
        node_selection_mode         = node_selection_mode
        hide_selection              = hide_selection
        item_selection              = item_selection
      EXCEPTIONS
        illegal_node_selection_mode = 1 ).
    IF sy-subrc <> 0.
      RAISE illegal_node_selection_mode.
    ENDIF.
    mv_with_headers = xsdbool( with_headers IS NOT INITIAL ).
    MOVE-CORRESPONDING hierarchy_header TO ls_hierarchy_header.
    mo_list = NEW #( parent              = lo_no_parent
                     node_selection_mode = node_selection_mode
                     hide_selection      = hide_selection
                     item_selection      = item_selection
                     with_headers        = with_headers
                     hierarchy_header    = ls_hierarchy_header
                     list_header         = list_header ).
    set_item_tree( mo_list ).
  ENDMETHOD.

  METHOD add_node.
    IF items_are_valid( item_table ) = abap_false.
      RAISE error_in_item_table.
    ENDIF.
    CASE insert_row( VALUE #( node_key   = node_key
                              relatkey   = relative_node_key
                              relatship  = relationship
                              hidden     = hidden
                              disabled   = disabled
                              isfolder   = isfolder
                              n_image    = image
                              exp_image  = expanded_image
                              style      = style
                              no_branch  = no_branch
                              expander   = expander
                              dragdropid = drag_drop_id
                              userobject = user_object
                              itemsincom = items_incomplete
                              last_hitem = last_hitem ) ).
      WHEN 'NODE_KEY_EXISTS'.
        RAISE node_key_exists.
      WHEN 'NODE_KEY_EMPTY'.
        RAISE node_key_empty.
      WHEN 'ILLEGAL_RELATIONSHIP'.
        RAISE illegal_relationship.
      WHEN 'RELATIVE_NODE_NOT_FOUND'.
        RAISE relative_node_not_found.
    ENDCASE.
    insert_item_rows( item_table = item_table
                      node_key   = node_key ).
  ENDMETHOD.

  METHOD add_nodes.
    IF insert_rows( node_table ) = abap_false.
      RAISE error_in_node_table.
    ENDIF.
  ENDMETHOD.

  METHOD update_nodes.
    IF update_rows( node_table ) = abap_false.
      RAISE error_in_node_table.
    ENDIF.
  ENDMETHOD.

  METHOD node_get_properties.
    CLEAR properties.
    DATA(lv_index) = find( node_key ).
    IF lv_index = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(ls_row) = node_row( lv_index ).
    MOVE-CORRESPONDING ls_row TO properties.
  ENDMETHOD.

  METHOD add_items.
    CASE insert_item_rows( item_table ).
      WHEN 'NODE_NOT_FOUND'.
        RAISE node_not_found.
      WHEN 'ERROR_IN_ITEM_TABLE'.
        RAISE error_in_item_table.
    ENDCASE.
  ENDMETHOD.

  METHOD update_items.
    IF update_item_rows( item_table ) = abap_false.
      RAISE error_in_item_table.
    ENDIF.
  ENDMETHOD.

  METHOD node_get_item.
    CLEAR item.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    DATA(lv_view_key) = view_key( node_key ).
    READ TABLE mo_items->mt_html_items INTO DATA(ls_item) WITH KEY node_key  = lv_view_key
                                                                   item_name = item_name.
    IF sy-subrc <> 0.
      RAISE item_not_found.
    ENDIF.
    MOVE-CORRESPONDING ls_item TO item.
  ENDMETHOD.

  METHOD node_get_items.
    CLEAR item_table.
    IF find( node_key ) = 0.
      RAISE node_not_found.
    ENDIF.
    LOOP AT item_rows( view_key( node_key ) ) INTO DATA(ls_row).
      APPEND INITIAL LINE TO item_table ASSIGNING FIELD-SYMBOL(<item>).
      MOVE-CORRESPONDING ls_row TO <item>.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_tree.
    CLEAR: node_table, item_table.
    IF root_node_key IS NOT INITIAL AND find( root_node_key ) = 0.
      RAISE root_node_not_found.
    ENDIF.
    LOOP AT tree_rows( root_node_key ) INTO DATA(ls_row).
      APPEND INITIAL LINE TO node_table ASSIGNING FIELD-SYMBOL(<node>).
      MOVE-CORRESPONDING ls_row TO <node>.
      LOOP AT item_rows( view_key( ls_row-node_key ) ) INTO DATA(ls_item).
        APPEND INITIAL LINE TO item_table ASSIGNING FIELD-SYMBOL(<item>).
        MOVE-CORRESPONDING ls_item TO <item>.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_with_headers.
    with_headers = mv_with_headers.
  ENDMETHOD.

  METHOD hierarchy_header_set_text.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    mo_list->hierarchy_header_set_text( text ).
  ENDMETHOD.

  METHOD hierarchy_header_set_tooltip.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    mo_list->hierarchy_header_set_tooltip( tooltip ).
  ENDMETHOD.

  METHOD hierarchy_header_set_t_image.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    mo_list->hierarchy_header_set_t_image( t_image ).
  ENDMETHOD.

  METHOD list_header_set_text.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    mo_list->list_header_set_text( text ).
  ENDMETHOD.

  METHOD list_header_set_tooltip.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    mo_list->list_header_set_tooltip( tooltip ).
  ENDMETHOD.

  METHOD list_header_set_t_image.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    mo_list->list_header_set_t_image( t_image ).
  ENDMETHOD.

  METHOD hierarchy_header_set_width.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    mo_list->hierarchy_header_set_width( width ).
  ENDMETHOD.

  METHOD hierarchy_header_get_width.
    CLEAR width.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    mo_list->hierarchy_header_get_width(
      EXPORTING
        width_pix = abap_false
      IMPORTING
        width     = width ).
  ENDMETHOD.

  METHOD hierarchy_header_adjust_width.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    IF mv_with_headers = abap_true.
      mo_list->hierarchy_header_adjust_width( include_heading ).
    ENDIF.
  ENDMETHOD.

  METHOD hierarchy_header_get_props.
    CLEAR properties.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    MOVE-CORRESPONDING mo_list->ms_hierarchy_header TO properties.
  ENDMETHOD.

  METHOD list_header_get_properties.
    CLEAR properties.
    IF mv_with_headers = abap_false.
      RAISE tree_has_no_headers.
    ENDIF.
    MOVE-CORRESPONDING mo_list->ms_list_header TO properties.
  ENDMETHOD.

  METHOD item_set_alignment.
    mo_list->item_set_alignment(
      EXPORTING
        node_key          = CONV #( view_key( node_key ) )
        item_name         = item_name
        alignment         = alignment
      EXCEPTIONS
        node_not_found    = 1
        item_not_found    = 2
        illegal_alignment = 3 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE node_not_found.
      WHEN 2.
        RAISE item_not_found.
      WHEN 3.
        RAISE illegal_alignment.
    ENDCASE.
  ENDMETHOD.

  METHOD item_set_length.
    mo_list->item_set_length(
      EXPORTING
        node_key       = CONV #( view_key( node_key ) )
        item_name      = item_name
        length         = length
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

  METHOD node_set_last_hierarchy_item.
    IF change( node_key = node_key
               field    = 'LAST_HITEM'
               value    = last_hierarchy_item ) = abap_false.
      RAISE node_not_found.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

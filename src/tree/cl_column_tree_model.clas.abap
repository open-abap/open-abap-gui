CLASS cl_column_tree_model DEFINITION PUBLIC INHERITING FROM cl_item_tree_model.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        node_selection_mode   TYPE i
        hide_selection        TYPE abap_bool OPTIONAL
        item_selection        TYPE abap_bool OPTIONAL
        hierarchy_column_name TYPE tv_itmname
        hierarchy_header      TYPE treemhhdr
      EXCEPTIONS
        illegal_node_selection_mode
        illegal_column_name.

    METHODS add_column
      IMPORTING
        name           TYPE tv_itmname
        hidden         TYPE abap_bool OPTIONAL
        disabled       TYPE abap_bool OPTIONAL
        alignment      TYPE i OPTIONAL
        width          TYPE i
        header_image   TYPE tv_image OPTIONAL
        header_text    TYPE tv_heading
        header_tooltip TYPE tv_heading OPTIONAL
      EXCEPTIONS
        column_exists
        illegal_column_name
        too_many_columns
        illegal_alignment.

    METHODS insert_column
      IMPORTING
        name               TYPE tv_itmname
        predecessor_column TYPE tv_itmname OPTIONAL
        hidden             TYPE abap_bool OPTIONAL
        disabled           TYPE abap_bool OPTIONAL
        alignment          TYPE i OPTIONAL
        width              TYPE i
        header_image       TYPE tv_image OPTIONAL
        header_text        TYPE tv_heading
        header_tooltip     TYPE tv_heading OPTIONAL
      EXCEPTIONS
        column_exists
        illegal_column_name
        too_many_columns
        illegal_alignment
        predecessor_column_not_found
        different_column_types.

    METHODS add_hierarchy_column
      IMPORTING
        name     TYPE tv_itmname
        hidden   TYPE abap_bool OPTIONAL
        disabled TYPE abap_bool OPTIONAL
      EXCEPTIONS
        column_exists
        illegal_column_name
        too_many_columns.

    METHODS insert_hierarchy_column
      IMPORTING
        name               TYPE tv_itmname
        predecessor_column TYPE tv_itmname OPTIONAL
        hidden             TYPE abap_bool OPTIONAL
        disabled           TYPE abap_bool OPTIONAL
      EXCEPTIONS
        column_exists
        illegal_column_name
        too_many_columns
        predecessor_column_not_found
        different_column_types.

    METHODS delete_column
      IMPORTING
        column_name TYPE tv_itmname
      EXCEPTIONS
        column_not_found.

    METHODS column_set_alignment
      IMPORTING
        column_name TYPE tv_itmname
        alignment   TYPE i
      EXCEPTIONS
        column_not_found
        hierarchy_column
        illegal_alignment.

    METHODS column_set_disabled
      IMPORTING
        column_name TYPE tv_itmname
        disabled    TYPE abap_bool
      EXCEPTIONS
        column_not_found.

    METHODS column_set_hidden
      IMPORTING
        column_name TYPE tv_itmname
        hidden      TYPE abap_bool
      EXCEPTIONS
        column_not_found.

    METHODS column_set_width
      IMPORTING
        column_name TYPE tv_itmname
        width       TYPE i
      EXCEPTIONS
        column_not_found
        hierarchy_column.

    METHODS column_set_heading_image
      IMPORTING
        column_name TYPE tv_itmname
        image       TYPE tv_image
      EXCEPTIONS
        column_not_found
        hierarchy_column.

    METHODS column_set_heading_text
      IMPORTING
        column_name TYPE tv_itmname
        text        TYPE tv_heading
      EXCEPTIONS
        column_not_found
        hierarchy_column.

    METHODS column_set_heading_tooltip
      IMPORTING
        column_name TYPE tv_itmname
        tooltip     TYPE tv_heading
      EXCEPTIONS
        column_not_found
        hierarchy_column.

    METHODS column_get_width
      IMPORTING
        column_name TYPE tv_itmname
      EXPORTING
        width       TYPE i
      EXCEPTIONS
        column_not_found
        column_is_hierarchy_column
        control_not_existing
        control_dead
        cntl_system_error
        failed.

    METHODS column_get_properties
      IMPORTING
        column_name TYPE tv_itmname
      EXPORTING
        properties  TYPE treemccol
      EXCEPTIONS
        column_not_found
        column_is_hierarchy_column.

    METHODS column_get_next_sibling
      IMPORTING
        column_name         TYPE tv_itmname
      EXPORTING
        sibling_column_name TYPE tv_itmname
      EXCEPTIONS
        column_not_found
        column_is_hierarchy_column.

    METHODS column_get_prev_sibling
      IMPORTING
        column_name         TYPE tv_itmname
      EXPORTING
        sibling_column_name TYPE tv_itmname
      EXCEPTIONS
        column_not_found
        column_is_hierarchy_column.

    METHODS get_first_column
      RETURNING
        VALUE(column_name) TYPE tv_itmname.

    METHODS get_last_column
      RETURNING
        VALUE(column_name) TYPE tv_itmname.

* The columns of the hierarchy do not count.
    METHODS get_nr_of_columns
      RETURNING
        VALUE(nr_of_columns) TYPE i.

    METHODS get_hierarchy_columns
      EXPORTING
        column_table TYPE treemchcls.

    METHODS get_column_order
      EXPORTING
        columns TYPE treev_cona
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed.

    METHODS set_column_order
      IMPORTING
        columns TYPE treev_cona
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        column_not_found
        hierarchy_column
        wrong_column_set.

    METHODS set_column_order_frozen
      IMPORTING
        frozen TYPE abap_bool.

    METHODS get_widths_of_columns
      EXPORTING
        widths_of_columns TYPE treev_cowt
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed.

    METHODS adjust_column_width
      IMPORTING
        start_column    TYPE tv_itmname OPTIONAL
        end_column      TYPE tv_itmname OPTIONAL
        all_columns     TYPE abap_bool OPTIONAL
        include_heading TYPE abap_bool OPTIONAL
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed
        start_column_not_found
        end_column_not_found
        start_column_in_hierarchy
        end_column_in_hierarchy
        start_column_empty.

    METHODS update_column
      IMPORTING
        name                  TYPE tv_itmname
        hidden                TYPE abap_bool OPTIONAL
        disabled              TYPE abap_bool OPTIONAL
        alignment             TYPE i OPTIONAL
        header_image          TYPE tv_image OPTIONAL
        header_text           TYPE tv_heading OPTIONAL
        header_tooltip        TYPE tv_heading OPTIONAL
        width                 TYPE i OPTIONAL
        update_hidden         TYPE abap_bool OPTIONAL
        update_disabled       TYPE abap_bool OPTIONAL
        update_alignment      TYPE abap_bool OPTIONAL
        update_header_image   TYPE abap_bool OPTIONAL
        update_header_text    TYPE abap_bool OPTIONAL
        update_header_tooltip TYPE abap_bool OPTIONAL
        update_width          TYPE abap_bool OPTIONAL
      EXCEPTIONS
        column_not_found
        column_is_hierarchy_column
        illegal_alignment.

    METHODS hierarchy_header_set_text
      IMPORTING
        text TYPE tv_heading.

    METHODS hierarchy_header_set_tooltip
      IMPORTING
        tooltip TYPE tv_heading.

    METHODS hierarchy_header_set_t_image
      IMPORTING
        t_image TYPE tv_image.

    METHODS hierarchy_header_set_width
      IMPORTING
        width TYPE i.

    METHODS hierarchy_header_get_width
      EXPORTING
        width TYPE i
      EXCEPTIONS
        control_not_existing
        control_dead
        cntl_system_error
        failed.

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
        properties TYPE treemhhdr.

    METHODS update_hierarchy_header
      IMPORTING
        t_image        TYPE tv_image OPTIONAL
        width          TYPE i OPTIONAL
        heading        TYPE tv_heading OPTIONAL
        tooltip        TYPE tv_heading OPTIONAL
        update_t_image TYPE abap_bool OPTIONAL
        update_width   TYPE abap_bool OPTIONAL
        update_heading TYPE abap_bool OPTIONAL
        update_tooltip TYPE abap_bool OPTIONAL.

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
        item_table        TYPE treemcitab OPTIONAL
      EXCEPTIONS
        node_key_exists
        node_key_empty
        illegal_relationship
        relative_node_not_found
        error_in_item_table.

    METHODS add_nodes
      IMPORTING
        node_table TYPE treemcnota
      EXCEPTIONS
        error_in_node_table.

    METHODS update_nodes
      IMPORTING
        node_table TYPE treemcunot
      EXCEPTIONS
        error_in_node_table.

    METHODS node_get_properties
      IMPORTING
        node_key   TYPE tm_nodekey
      EXPORTING
        properties TYPE treemcnodt
      EXCEPTIONS
        node_not_found.

    METHODS add_items
      IMPORTING
        item_table TYPE treemcitac
      EXCEPTIONS
        node_not_found
        error_in_item_table.

    METHODS update_items
      IMPORTING
        item_table TYPE treemcitad
      EXCEPTIONS
        error_in_item_table.

    METHODS node_get_item
      IMPORTING
        node_key  TYPE tm_nodekey
        item_name TYPE tv_itmname
      EXPORTING
        item      TYPE treemcitem
      EXCEPTIONS
        node_not_found
        item_not_found.

    METHODS node_get_items
      IMPORTING
        node_key   TYPE tm_nodekey
      EXPORTING
        item_table TYPE treemcitab
      EXCEPTIONS
        node_not_found.

    METHODS get_tree
      IMPORTING
        root_node_key TYPE tm_nodekey OPTIONAL
      EXPORTING
        node_table    TYPE treemcnota
        item_table    TYPE treemcitac
      EXCEPTIONS
        root_node_not_found.

  PRIVATE SECTION.
    CONSTANTS c_column TYPE i VALUE 0.
    CONSTANTS c_no_column TYPE i VALUE 1.
    CONSTANTS c_hierarchy_column TYPE i VALUE 2.

    DATA mo_columns TYPE REF TO cl_gui_column_tree.

    METHODS column_kind
      IMPORTING
        name          TYPE tv_itmname
      RETURNING
        VALUE(result) TYPE i.

    METHODS columns
      RETURNING
        VALUE(result) TYPE treev_cona.
ENDCLASS.

CLASS cl_column_tree_model IMPLEMENTATION.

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
    IF hierarchy_column_name IS INITIAL.
      RAISE illegal_column_name.
    ENDIF.
    MOVE-CORRESPONDING hierarchy_header TO ls_hierarchy_header.
    mo_columns = NEW #( parent                = lo_no_parent
                        node_selection_mode   = node_selection_mode
                        hide_selection        = hide_selection
                        item_selection        = mv_item_selection
                        hierarchy_column_name = hierarchy_column_name
                        hierarchy_header      = ls_hierarchy_header ).
    set_item_tree( mo_columns ).
  ENDMETHOD.

  METHOD add_column.
    mo_columns->add_column(
      EXPORTING
        name                = name
        hidden              = hidden
        disabled            = disabled
        alignment           = alignment
        width               = width
        header_image        = header_image
        header_text         = header_text
        header_tooltip      = header_tooltip
      EXCEPTIONS
        column_exists       = 1
        illegal_column_name = 2
        too_many_columns    = 3
        illegal_alignment   = 4 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE column_exists.
      WHEN 2.
        RAISE illegal_column_name.
      WHEN 3.
        RAISE too_many_columns.
      WHEN 4.
        RAISE illegal_alignment.
    ENDCASE.
  ENDMETHOD.

  METHOD insert_column.
    mo_columns->insert_column(
      EXPORTING
        name                         = name
        predecessor_column           = predecessor_column
        hidden                       = hidden
        disabled                     = disabled
        alignment                    = alignment
        width                        = width
        header_image                 = header_image
        header_text                  = header_text
        header_tooltip               = header_tooltip
      EXCEPTIONS
        column_exists                = 1
        illegal_column_name          = 2
        too_many_columns             = 3
        illegal_alignment            = 4
        predecessor_column_not_found = 5
        different_column_types       = 6 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE column_exists.
      WHEN 2.
        RAISE illegal_column_name.
      WHEN 3.
        RAISE too_many_columns.
      WHEN 4.
        RAISE illegal_alignment.
      WHEN 5.
        RAISE predecessor_column_not_found.
      WHEN 6.
        RAISE different_column_types.
    ENDCASE.
  ENDMETHOD.

  METHOD add_hierarchy_column.
    mo_columns->add_hierarchy_column(
      EXPORTING
        name                = name
        hidden              = hidden
        disabled            = disabled
      EXCEPTIONS
        column_exists       = 1
        illegal_column_name = 2
        too_many_columns    = 3 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE column_exists.
      WHEN 2.
        RAISE illegal_column_name.
      WHEN 3.
        RAISE too_many_columns.
    ENDCASE.
  ENDMETHOD.

  METHOD insert_hierarchy_column.
    mo_columns->insert_hierarchy_column(
      EXPORTING
        name                         = name
        predecessor_column           = predecessor_column
        hidden                       = hidden
        disabled                     = disabled
      EXCEPTIONS
        column_exists                = 1
        illegal_column_name          = 2
        too_many_columns             = 3
        predecessor_column_not_found = 4
        different_column_types       = 5 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE column_exists.
      WHEN 2.
        RAISE illegal_column_name.
      WHEN 3.
        RAISE too_many_columns.
      WHEN 4.
        RAISE predecessor_column_not_found.
      WHEN 5.
        RAISE different_column_types.
    ENDCASE.
  ENDMETHOD.

  METHOD delete_column.
    mo_columns->delete_column(
      EXPORTING
        column_name      = column_name
      EXCEPTIONS
        column_not_found = 1 ).
    IF sy-subrc <> 0.
      RAISE column_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD column_set_alignment.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE hierarchy_column.
    ENDCASE.
    IF alignment < align_left OR alignment > align_right.
      RAISE illegal_alignment.
    ENDIF.
    mo_columns->column_set_alignment( column_name = column_name
                                      alignment   = alignment ).
  ENDMETHOD.

  METHOD column_set_disabled.
    IF column_kind( column_name ) = c_no_column.
      RAISE column_not_found.
    ENDIF.
    mo_columns->column_set_disabled( column_name = column_name
                                     disabled    = disabled ).
  ENDMETHOD.

  METHOD column_set_hidden.
    IF column_kind( column_name ) = c_no_column.
      RAISE column_not_found.
    ENDIF.
    mo_columns->column_set_hidden( column_name = column_name
                                   hidden      = hidden ).
  ENDMETHOD.

  METHOD column_set_width.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE hierarchy_column.
    ENDCASE.
    mo_columns->column_set_width( column_name = column_name
                                  width       = width ).
  ENDMETHOD.

  METHOD column_set_heading_image.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE hierarchy_column.
    ENDCASE.
    mo_columns->column_set_heading_image( column_name = column_name
                                          image       = image ).
  ENDMETHOD.

  METHOD column_set_heading_text.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE hierarchy_column.
    ENDCASE.
    mo_columns->column_set_heading_text( column_name = column_name
                                         text        = text ).
  ENDMETHOD.

  METHOD column_set_heading_tooltip.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE hierarchy_column.
    ENDCASE.
    mo_columns->column_set_heading_tooltip( column_name = column_name
                                            tooltip     = tooltip ).
  ENDMETHOD.

  METHOD column_get_width.
    CLEAR width.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE column_is_hierarchy_column.
    ENDCASE.
    mo_columns->column_get_width(
      EXPORTING
        column_name = column_name
        width_pix   = abap_false
      IMPORTING
        width       = width ).
  ENDMETHOD.

  METHOD column_get_properties.
    CLEAR properties.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE column_is_hierarchy_column.
    ENDCASE.
    DATA(ls_column) = mo_columns->mt_columns[ name = column_name ].
    properties = VALUE #( name       = ls_column-name
                          hidden     = ls_column-hidden
                          disabled   = ls_column-disabled
                          alignment  = ls_column-alignment
                          headerimag = ls_column-header_image
                          headertext = ls_column-header_text
                          headerttip = ls_column-header_tooltip
                          width      = ls_column-width ).
  ENDMETHOD.

  METHOD column_get_next_sibling.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE column_is_hierarchy_column.
    ENDCASE.
    DATA(lt_columns) = columns( ).
    DATA(lv_index) = line_index( lt_columns[ table_line = column_name ] ) + 1.
    sibling_column_name = VALUE #( lt_columns[ lv_index ] OPTIONAL ).
  ENDMETHOD.

  METHOD column_get_prev_sibling.
    CASE column_kind( column_name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE column_is_hierarchy_column.
    ENDCASE.
    DATA(lt_columns) = columns( ).
    DATA(lv_index) = line_index( lt_columns[ table_line = column_name ] ) - 1.
    sibling_column_name = VALUE #( lt_columns[ lv_index ] OPTIONAL ).
  ENDMETHOD.

  METHOD get_first_column.
    DATA(lt_columns) = columns( ).
    column_name = VALUE #( lt_columns[ 1 ] OPTIONAL ).
  ENDMETHOD.

  METHOD get_last_column.
    DATA(lt_columns) = columns( ).
    column_name = VALUE #( lt_columns[ lines( lt_columns ) ] OPTIONAL ).
  ENDMETHOD.

  METHOD get_nr_of_columns.
    nr_of_columns = lines( columns( ) ).
  ENDMETHOD.

  METHOD get_hierarchy_columns.
    CLEAR column_table.
    LOOP AT mo_columns->mt_columns INTO DATA(ls_column) WHERE in_hierarchy = abap_true.
      APPEND VALUE #( name     = ls_column-name
                      hidden   = ls_column-hidden
                      disabled = ls_column-disabled ) TO column_table.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_column_order.
    CLEAR columns.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    columns = columns( ).
  ENDMETHOD.

  METHOD set_column_order.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    LOOP AT columns INTO DATA(lv_name).
      CASE column_kind( lv_name ).
        WHEN c_no_column.
          RAISE column_not_found.
        WHEN c_hierarchy_column.
          RAISE hierarchy_column.
      ENDCASE.
    ENDLOOP.
    mo_columns->set_column_order(
      EXPORTING
        columns          = columns
      EXCEPTIONS
        error_in_columns = 1
        OTHERS           = 2 ).
    IF sy-subrc <> 0.
      RAISE wrong_column_set.
    ENDIF.
  ENDMETHOD.

  METHOD set_column_order_frozen.
    mo_columns->set_column_order_frozen( frozen ).
  ENDMETHOD.

  METHOD get_widths_of_columns.
    CLEAR widths_of_columns.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    mo_columns->get_widths_of_columns( CHANGING widths_of_columns = widths_of_columns ).
  ENDMETHOD.

  METHOD adjust_column_width.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    mo_columns->adjust_column_width(
      EXPORTING
        start_column              = start_column
        end_column                = end_column
        all_columns               = all_columns
        include_heading           = include_heading
      EXCEPTIONS
        start_column_not_found    = 1
        end_column_not_found      = 2
        start_column_in_hierarchy = 3
        end_column_in_hierarchy   = 4
        start_column_empty        = 5 ).
    CASE sy-subrc.
      WHEN 1.
        RAISE start_column_not_found.
      WHEN 2.
        RAISE end_column_not_found.
      WHEN 3.
        RAISE start_column_in_hierarchy.
      WHEN 4.
        RAISE end_column_in_hierarchy.
      WHEN 5.
        RAISE start_column_empty.
    ENDCASE.
  ENDMETHOD.

  METHOD update_column.
    CASE column_kind( name ).
      WHEN c_no_column.
        RAISE column_not_found.
      WHEN c_hierarchy_column.
        RAISE column_is_hierarchy_column.
    ENDCASE.
    IF update_alignment IS NOT INITIAL AND ( alignment < align_left OR alignment > align_right ).
      RAISE illegal_alignment.
    ENDIF.
    READ TABLE mo_columns->mt_columns ASSIGNING FIELD-SYMBOL(<column>) WITH KEY name = name.
    IF update_hidden IS NOT INITIAL.
      <column>-hidden = hidden.
    ENDIF.
    IF update_disabled IS NOT INITIAL.
      <column>-disabled = disabled.
    ENDIF.
    IF update_alignment IS NOT INITIAL.
      <column>-alignment = alignment.
    ENDIF.
    IF update_header_image IS NOT INITIAL.
      <column>-header_image = header_image.
    ENDIF.
    IF update_header_text IS NOT INITIAL.
      <column>-header_text = header_text.
    ENDIF.
    IF update_header_tooltip IS NOT INITIAL.
      <column>-header_tooltip = header_tooltip.
    ENDIF.
    IF update_width IS NOT INITIAL.
      <column>-width = width.
    ENDIF.
    mo_columns->refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_set_text.
    mo_columns->hierarchy_header_set_text( text ).
  ENDMETHOD.

  METHOD hierarchy_header_set_tooltip.
    mo_columns->hierarchy_header_set_tooltip( tooltip ).
  ENDMETHOD.

  METHOD hierarchy_header_set_t_image.
    mo_columns->hierarchy_header_set_t_image( t_image ).
  ENDMETHOD.

  METHOD hierarchy_header_set_width.
    mo_columns->hierarchy_header_set_width( width ).
  ENDMETHOD.

  METHOD hierarchy_header_get_width.
    CLEAR width.
    CASE control_state( ).
      WHEN c_not_existing.
        RAISE control_not_existing.
      WHEN c_dead.
        RAISE control_dead.
    ENDCASE.
    mo_columns->hierarchy_header_get_width(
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
    mo_columns->hierarchy_header_adjust_width( include_heading ).
  ENDMETHOD.

  METHOD hierarchy_header_get_props.
    CLEAR properties.
    MOVE-CORRESPONDING mo_columns->ms_hierarchy_header TO properties.
  ENDMETHOD.

  METHOD update_hierarchy_header.
    IF update_t_image IS NOT INITIAL.
      mo_columns->hierarchy_header_set_t_image( t_image ).
    ENDIF.
    IF update_width IS NOT INITIAL.
      mo_columns->hierarchy_header_set_width( width ).
    ENDIF.
    IF update_heading IS NOT INITIAL.
      mo_columns->hierarchy_header_set_text( heading ).
    ENDIF.
    IF update_tooltip IS NOT INITIAL.
      mo_columns->hierarchy_header_set_tooltip( tooltip ).
    ENDIF.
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
                              itemsincom = items_incomplete ) ).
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

  METHOD column_kind.
    READ TABLE mo_columns->mt_columns INTO DATA(ls_column) WITH KEY name = name.
    IF sy-subrc <> 0.
      result = c_no_column.
    ELSEIF ls_column-in_hierarchy = abap_true.
      result = c_hierarchy_column.
    ENDIF.
  ENDMETHOD.

  METHOD columns.
    mo_columns->get_column_order( CHANGING columns = result ).
  ENDMETHOD.

ENDCLASS.

CLASS cl_gui_column_tree DEFINITION PUBLIC INHERITING FROM cl_item_tree_control GLOBAL FRIENDS cl_column_tree_model.
  PUBLIC SECTION.
    CONSTANTS max_column_count TYPE i VALUE 250.

    METHODS constructor
      IMPORTING
        parent                TYPE REF TO cl_gui_container
        node_selection_mode   TYPE i
        item_selection        TYPE abap_bool
        hierarchy_column_name TYPE clike
        hierarchy_header      TYPE treev_hhdr
        hide_selection        TYPE abap_bool OPTIONAL
        shellstyle            TYPE i OPTIONAL
        lifetime              TYPE i OPTIONAL
        name                  TYPE string OPTIONAL
      EXCEPTIONS
        lifetime_error
        cntl_system_error
        create_error
        failed
        illegal_node_selection_mode
        illegal_column_name.

    METHODS hierarchy_header_set_text
      IMPORTING
        text TYPE tv_heading
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS hierarchy_header_set_tooltip
      IMPORTING
        tooltip TYPE tv_heading
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS hierarchy_header_set_t_image
      IMPORTING
        t_image TYPE tv_image
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS hierarchy_header_set_width
      IMPORTING
        width     TYPE i
        width_pix TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS hierarchy_header_get_width
      IMPORTING
        width_pix TYPE abap_bool DEFAULT abap_true
      EXPORTING
        width     TYPE i
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS hierarchy_header_adjust_width
      IMPORTING
        include_heading TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error.

    METHODS add_column
      IMPORTING
        name           TYPE clike
        hidden         TYPE abap_bool OPTIONAL
        disabled       TYPE abap_bool OPTIONAL
        alignment      TYPE i OPTIONAL
        width          TYPE i
        width_pix      TYPE abap_bool OPTIONAL
        header_image   TYPE clike OPTIONAL
        header_text    TYPE clike
        header_tooltip TYPE clike OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        column_exists
        different_column_types
        illegal_alignment
        illegal_column_name
        predecessor_column_not_found
        too_many_columns.

* PREDECESSOR_COLUMN is the column before the new one; empty for the first place.
    METHODS insert_column
      IMPORTING
        name               TYPE clike
        predecessor_column TYPE clike OPTIONAL
        hidden             TYPE abap_bool OPTIONAL
        disabled           TYPE abap_bool OPTIONAL
        alignment          TYPE i OPTIONAL
        width              TYPE i
        width_pix          TYPE abap_bool OPTIONAL
        header_image       TYPE clike OPTIONAL
        header_text        TYPE clike
        header_tooltip     TYPE clike OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        column_exists
        different_column_types
        illegal_alignment
        illegal_column_name
        predecessor_column_not_found
        too_many_columns.

* The columns of the hierarchy area share the hierarchy header.
    METHODS add_hierarchy_column
      IMPORTING
        name     TYPE clike
        hidden   TYPE abap_bool OPTIONAL
        disabled TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        column_exists
        illegal_column_name
        too_many_columns.

    METHODS insert_hierarchy_column
      IMPORTING
        name               TYPE clike
        predecessor_column TYPE clike OPTIONAL
        hidden             TYPE abap_bool OPTIONAL
        disabled           TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        column_exists
        illegal_column_name
        too_many_columns
        different_column_types
        predecessor_column_not_found.

    METHODS update_column
      IMPORTING
        name           TYPE clike
        hidden         TYPE abap_bool
        disabled       TYPE abap_bool
        alignment      TYPE i
        header_image   TYPE clike
        header_text    TYPE clike
        header_tooltip TYPE clike
        update_width   TYPE abap_bool OPTIONAL
        width          TYPE i OPTIONAL
        width_pix      TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found
        hierarchy_column
        illegal_alignment.

    METHODS delete_column
      IMPORTING
        column_name TYPE clike
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found.

    METHODS column_set_hidden
      IMPORTING
        column_name TYPE tv_itmname
        hidden      TYPE abap_bool
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found.

    METHODS column_set_disabled
      IMPORTING
        column_name TYPE tv_itmname
        disabled    TYPE abap_bool
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found.

    METHODS column_set_heading_text
      IMPORTING
        column_name TYPE tv_itmname
        text        TYPE tv_heading
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found
        hierarchy_column.

    METHODS column_set_heading_tooltip
      IMPORTING
        column_name TYPE tv_itmname
        tooltip     TYPE tv_heading
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found
        hierarchy_column.

    METHODS column_set_heading_image
      IMPORTING
        column_name TYPE tv_itmname
        image       TYPE tv_image
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found
        hierarchy_column.

    METHODS column_set_alignment
      IMPORTING
        column_name TYPE tv_itmname
        alignment   TYPE i
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found
        hierarchy_column
        illegal_alignment.

    METHODS column_set_width
      IMPORTING
        column_name TYPE tv_itmname
        width       TYPE i
        width_pix   TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found
        hierarchy_column.

    METHODS column_get_width
      IMPORTING
        column_name TYPE clike
        width_pix   TYPE abap_bool DEFAULT abap_true
      EXPORTING
        width       TYPE i
      EXCEPTIONS
        failed
        cntl_system_error
        column_not_found
        hierarchy_column.

    METHODS get_widths_of_columns
      CHANGING
        widths_of_columns TYPE treev_cowt
      EXCEPTIONS
        cntl_system_error
        dp_error
        failed.

    METHODS adjust_column_width
      IMPORTING
        start_column    TYPE clike OPTIONAL
        end_column      TYPE clike OPTIONAL
        all_columns     TYPE abap_bool OPTIONAL
        include_heading TYPE abap_bool OPTIONAL
      EXCEPTIONS
        failed
        cntl_system_error
        start_column_empty
        start_column_not_found
        start_column_in_hierarchy
        end_column_not_found
        end_column_in_hierarchy.

    METHODS get_column_order
      CHANGING
        columns TYPE treev_cona
      EXCEPTIONS
        failed
        cntl_system_error
        dp_error.

    METHODS set_column_order
      IMPORTING
        columns TYPE treev_cona
      EXCEPTIONS
        failed
        cntl_system_error
        dp_error
        column_not_found
        hierarchy_column
        wrong_column_set.

* Whether the user can move columns; the page offers no way to do so.
    METHODS set_column_order_frozen
      IMPORTING
        frozen TYPE abap_bool
      EXCEPTIONS
        failed
        cntl_system_error.

  PROTECTED SECTION.
    METHODS tree_html REDEFINITION.
    METHODS label_item REDEFINITION.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_column,
             name           TYPE string,
             in_hierarchy   TYPE abap_bool,
             hidden         TYPE abap_bool,
             disabled       TYPE abap_bool,
             alignment      TYPE i,
             width          TYPE i,
             width_pix      TYPE abap_bool,
             header_image   TYPE string,
             header_text    TYPE string,
             header_tooltip TYPE string,
           END OF ty_column.
    TYPES ty_columns TYPE STANDARD TABLE OF ty_column WITH DEFAULT KEY.
    TYPES ty_items_by_name TYPE HASHED TABLE OF ty_html_item WITH UNIQUE KEY node_key item_name.

* The columns of the hierarchy area come first.
    DATA mt_columns TYPE ty_columns.
    DATA ms_hierarchy_header TYPE treev_hhdr.

* Adds a column behind the column AFTER, or first in its area. The result is
* the exception to raise, empty when the column was added.
    METHODS place_column
      IMPORTING
        column        TYPE ty_column
        after         TYPE string
        append        TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    METHODS change_column
      IMPORTING
        name          TYPE clike
        field         TYPE string
        value         TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS is_hierarchy_column
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS fit_column
      IMPORTING
        name            TYPE string
        include_heading TYPE abap_bool.

    METHODS headings_html
      RETURNING
        VALUE(result) TYPE string.

    METHODS row_html
      IMPORTING
        shown         TYPE ty_shown_node
        items         TYPE ty_items_by_name
      RETURNING
        VALUE(result) TYPE string.

    METHODS column_item_html
      IMPORTING
        node          TYPE ty_html_node_state
        column        TYPE ty_column
        items         TYPE ty_items_by_name
        class         TYPE string DEFAULT `gg-tree-item`
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS cl_gui_column_tree IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    IF hierarchy_column_name IS INITIAL.
      RAISE illegal_column_name.
    ENDIF.
    IF setup( parent              = parent
              kind                = 'COLUMN_TREE'
              node_selection_mode = node_selection_mode ) = abap_false.
      RAISE illegal_node_selection_mode.
    ENDIF.
    mv_item_selection = xsdbool( item_selection IS NOT INITIAL ).
    ms_hierarchy_header = hierarchy_header.
    APPEND VALUE #( name         = hierarchy_column_name
                    in_hierarchy = abap_true ) TO mt_columns.
  ENDMETHOD.

  METHOD label_item.
    LOOP AT mt_columns INTO DATA(ls_column) WHERE in_hierarchy = abap_true AND hidden = abap_false.
      READ TABLE mt_html_items INTO result WITH KEY node_key  = node-node_key
                                                    item_name = ls_column-name.
      IF sy-subrc = 0.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD hierarchy_header_set_text.
    ms_hierarchy_header-heading = text.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_set_tooltip.
    ms_hierarchy_header-tooltip = tooltip.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_set_t_image.
    ms_hierarchy_header-t_image = t_image.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_set_width.
    ms_hierarchy_header-width = width.
    ms_hierarchy_header-width_pix = width_pix.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD hierarchy_header_get_width.
    width = convert_width( width    = ms_hierarchy_header-width
                           from_pix = ms_hierarchy_header-width_pix
                           to_pix   = width_pix ).
  ENDMETHOD.

  METHOD hierarchy_header_adjust_width.
    DATA(lv_width) = COND i( WHEN include_heading IS NOT INITIAL THEN strlen( ms_hierarchy_header-heading ) + 2 ).
    LOOP AT shown_nodes( ) INTO DATA(ls_shown) WHERE visible = abap_true.
      lv_width = nmax( val1 = lv_width
                       val2 = hierarchy_width( ls_shown ) ).
    ENDLOOP.
    hierarchy_header_set_width( lv_width ).
  ENDMETHOD.

  METHOD place_column.
    DATA(lv_position) = 1.
    DATA(lv_last) = 0.

    IF column-name IS INITIAL.
      result = 'ILLEGAL_COLUMN_NAME'.
    ELSEIF column-alignment < align_left OR column-alignment > align_right.
      result = 'ILLEGAL_ALIGNMENT'.
    ELSEIF line_exists( mt_columns[ name = column-name ] ).
      result = 'COLUMN_EXISTS'.
    ELSEIF lines( mt_columns ) >= max_column_count.
      result = 'TOO_MANY_COLUMNS'.
    ENDIF.
    IF result IS NOT INITIAL.
      RETURN.
    ENDIF.
    LOOP AT mt_columns INTO DATA(ls_column).
      IF ls_column-name = after AND after IS NOT INITIAL.
        IF ls_column-in_hierarchy <> column-in_hierarchy.
          result = 'DIFFERENT_COLUMN_TYPES'.
          RETURN.
        ENDIF.
        lv_position = sy-tabix + 1.
      ENDIF.
      IF ls_column-in_hierarchy = abap_true.
        lv_last = sy-tabix.
      ENDIF.
    ENDLOOP.
    IF append = abap_true.
      lv_position = COND #( WHEN column-in_hierarchy = abap_true THEN lv_last + 1 ELSE lines( mt_columns ) + 1 ).
    ELSEIF after IS NOT INITIAL AND lv_position = 1.
      result = 'PREDECESSOR_COLUMN_NOT_FOUND'.
      RETURN.
    ELSEIF after IS INITIAL AND column-in_hierarchy = abap_false.
      lv_position = lv_last + 1.
    ENDIF.
    INSERT column INTO mt_columns INDEX lv_position.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD add_column.
    DATA(ls_column) = VALUE ty_column( name           = name
                                       hidden         = hidden
                                       disabled       = disabled
                                       alignment      = alignment
                                       width          = width
                                       width_pix      = width_pix
                                       header_image   = header_image
                                       header_text    = header_text
                                       header_tooltip = header_tooltip ).
    CASE place_column( column = ls_column
                       after  = ``
                       append = abap_true ).
      WHEN 'ILLEGAL_COLUMN_NAME'.
        RAISE illegal_column_name.
      WHEN 'ILLEGAL_ALIGNMENT'.
        RAISE illegal_alignment.
      WHEN 'COLUMN_EXISTS'.
        RAISE column_exists.
      WHEN 'TOO_MANY_COLUMNS'.
        RAISE too_many_columns.
    ENDCASE.
  ENDMETHOD.

  METHOD insert_column.
    DATA(ls_column) = VALUE ty_column( name           = name
                                       hidden         = hidden
                                       disabled       = disabled
                                       alignment      = alignment
                                       width          = width
                                       width_pix      = width_pix
                                       header_image   = header_image
                                       header_text    = header_text
                                       header_tooltip = header_tooltip ).
    CASE place_column( column = ls_column
                       after  = CONV #( predecessor_column ) ).
      WHEN 'ILLEGAL_COLUMN_NAME'.
        RAISE illegal_column_name.
      WHEN 'ILLEGAL_ALIGNMENT'.
        RAISE illegal_alignment.
      WHEN 'COLUMN_EXISTS'.
        RAISE column_exists.
      WHEN 'TOO_MANY_COLUMNS'.
        RAISE too_many_columns.
      WHEN 'DIFFERENT_COLUMN_TYPES'.
        RAISE different_column_types.
      WHEN 'PREDECESSOR_COLUMN_NOT_FOUND'.
        RAISE predecessor_column_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD add_hierarchy_column.
    DATA(ls_column) = VALUE ty_column( name         = name
                                       in_hierarchy = abap_true
                                       hidden       = hidden
                                       disabled     = disabled ).
    CASE place_column( column = ls_column
                       after  = ``
                       append = abap_true ).
      WHEN 'ILLEGAL_COLUMN_NAME'.
        RAISE illegal_column_name.
      WHEN 'COLUMN_EXISTS'.
        RAISE column_exists.
      WHEN 'TOO_MANY_COLUMNS'.
        RAISE too_many_columns.
    ENDCASE.
  ENDMETHOD.

  METHOD insert_hierarchy_column.
    DATA(ls_column) = VALUE ty_column( name         = name
                                       in_hierarchy = abap_true
                                       hidden       = hidden
                                       disabled     = disabled ).
    CASE place_column( column = ls_column
                       after  = CONV #( predecessor_column ) ).
      WHEN 'ILLEGAL_COLUMN_NAME'.
        RAISE illegal_column_name.
      WHEN 'COLUMN_EXISTS'.
        RAISE column_exists.
      WHEN 'TOO_MANY_COLUMNS'.
        RAISE too_many_columns.
      WHEN 'DIFFERENT_COLUMN_TYPES'.
        RAISE different_column_types.
      WHEN 'PREDECESSOR_COLUMN_NOT_FOUND'.
        RAISE predecessor_column_not_found.
    ENDCASE.
  ENDMETHOD.

  METHOD update_column.
    IF is_hierarchy_column( name ) = abap_true.
      RAISE hierarchy_column.
    ENDIF.
    IF alignment < align_left OR alignment > align_right.
      RAISE illegal_alignment.
    ENDIF.
    READ TABLE mt_columns ASSIGNING FIELD-SYMBOL(<column>) WITH KEY name = name.
    IF sy-subrc <> 0.
      RAISE column_not_found.
    ENDIF.
    <column>-hidden = hidden.
    <column>-disabled = disabled.
    <column>-alignment = alignment.
    <column>-header_image = header_image.
    <column>-header_text = header_text.
    <column>-header_tooltip = header_tooltip.
    IF update_width IS NOT INITIAL.
      <column>-width = width.
      <column>-width_pix = width_pix.
    ENDIF.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD delete_column.
    DELETE mt_columns WHERE name = column_name.
    IF sy-subrc <> 0.
      RAISE column_not_found.
    ENDIF.
    DELETE mt_html_items WHERE item_name = column_name.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD change_column.
    FIELD-SYMBOLS <value> TYPE any.

    READ TABLE mt_columns ASSIGNING FIELD-SYMBOL(<column>) WITH KEY name = name.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT field OF STRUCTURE <column> TO <value>.
    <value> = value.
    refresh_tree_html( ).
    result = abap_true.
  ENDMETHOD.

  METHOD is_hierarchy_column.
    result = xsdbool( line_exists( mt_columns[ name         = name
                                               in_hierarchy = abap_true ] ) ).
  ENDMETHOD.

  METHOD column_set_hidden.
    IF change_column( name  = column_name
                      field = 'HIDDEN'
                      value = hidden ) = abap_false.
      RAISE column_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD column_set_disabled.
    IF change_column( name  = column_name
                      field = 'DISABLED'
                      value = disabled ) = abap_false.
      RAISE column_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD column_set_heading_text.
    IF is_hierarchy_column( column_name ) = abap_true.
      RAISE hierarchy_column.
    ENDIF.
    IF change_column( name  = column_name
                      field = 'HEADER_TEXT'
                      value = text ) = abap_false.
      RAISE column_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD column_set_heading_tooltip.
    IF is_hierarchy_column( column_name ) = abap_true.
      RAISE hierarchy_column.
    ENDIF.
    IF change_column( name  = column_name
                      field = 'HEADER_TOOLTIP'
                      value = tooltip ) = abap_false.
      RAISE column_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD column_set_heading_image.
    IF is_hierarchy_column( column_name ) = abap_true.
      RAISE hierarchy_column.
    ENDIF.
    IF change_column( name  = column_name
                      field = 'HEADER_IMAGE'
                      value = image ) = abap_false.
      RAISE column_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD column_set_alignment.
    IF is_hierarchy_column( column_name ) = abap_true.
      RAISE hierarchy_column.
    ENDIF.
    IF alignment < align_left OR alignment > align_right.
      RAISE illegal_alignment.
    ENDIF.
    IF change_column( name  = column_name
                      field = 'ALIGNMENT'
                      value = alignment ) = abap_false.
      RAISE column_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD column_set_width.
    IF is_hierarchy_column( column_name ) = abap_true.
      RAISE hierarchy_column.
    ENDIF.
    IF change_column( name  = column_name
                      field = 'WIDTH'
                      value = width ) = abap_false.
      RAISE column_not_found.
    ENDIF.
    change_column( name  = column_name
                   field = 'WIDTH_PIX'
                   value = width_pix ).
  ENDMETHOD.

  METHOD column_get_width.
    CLEAR width.
    IF is_hierarchy_column( column_name ) = abap_true.
      RAISE hierarchy_column.
    ENDIF.
    READ TABLE mt_columns INTO DATA(ls_column) WITH KEY name = column_name.
    IF sy-subrc <> 0.
      RAISE column_not_found.
    ENDIF.
    width = convert_width( width    = ls_column-width
                           from_pix = ls_column-width_pix
                           to_pix   = width_pix ).
  ENDMETHOD.

  METHOD get_widths_of_columns.
    CLEAR widths_of_columns.
    LOOP AT mt_columns INTO DATA(ls_column) WHERE in_hierarchy = abap_false.
      APPEND VALUE #( name       = ls_column-name
                      width_pix  = convert_width( width    = ls_column-width
                                                  from_pix = ls_column-width_pix
                                                  to_pix   = abap_true )
                      width_char = convert_width( width    = ls_column-width
                                                  from_pix = ls_column-width_pix
                                                  to_pix   = abap_false ) ) TO widths_of_columns.
    ENDLOOP.
  ENDMETHOD.

  METHOD fit_column.
    READ TABLE mt_columns ASSIGNING FIELD-SYMBOL(<column>) WITH KEY name = name.
    DATA(lv_width) = COND i( WHEN include_heading IS NOT INITIAL THEN strlen( <column>-header_text ) ).
    LOOP AT mt_html_items INTO DATA(ls_item) WHERE item_name = name.
      lv_width = nmax( val1 = lv_width
                       val2 = strlen( ls_item-text )
                              + COND i( WHEN ls_item-t_image IS NOT INITIAL THEN 3 )
                              + COND i( WHEN ls_item-class = item_class_checkbox THEN 3 ) ).
    ENDLOOP.
    <column>-width = lv_width + 2.
    <column>-width_pix = abap_false.
  ENDMETHOD.

  METHOD adjust_column_width.
    IF all_columns IS NOT INITIAL.
      hierarchy_header_adjust_width( include_heading ).
      LOOP AT mt_columns INTO DATA(ls_column) WHERE in_hierarchy = abap_false.
        fit_column( name            = ls_column-name
                    include_heading = include_heading ).
      ENDLOOP.
      RETURN.
    ENDIF.
    IF start_column IS INITIAL.
      RAISE start_column_empty.
    ENDIF.
    READ TABLE mt_columns INTO ls_column WITH KEY name = start_column.
    IF sy-subrc <> 0.
      RAISE start_column_not_found.
    ENDIF.
    DATA(lv_from) = sy-tabix.
    IF ls_column-in_hierarchy = abap_true.
      RAISE start_column_in_hierarchy.
    ENDIF.
    DATA(lv_to) = lv_from.
    IF end_column IS NOT INITIAL.
      READ TABLE mt_columns INTO ls_column WITH KEY name = end_column.
      IF sy-subrc <> 0.
        RAISE end_column_not_found.
      ENDIF.
      lv_to = sy-tabix.
      IF ls_column-in_hierarchy = abap_true.
        RAISE end_column_in_hierarchy.
      ENDIF.
    ENDIF.
    LOOP AT mt_columns INTO ls_column FROM lv_from TO lv_to.
      fit_column( name            = ls_column-name
                  include_heading = include_heading ).
    ENDLOOP.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD get_column_order.
    CLEAR columns.
    LOOP AT mt_columns INTO DATA(ls_column) WHERE in_hierarchy = abap_false.
      APPEND ls_column-name TO columns.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_column_order.
    DATA lt_columns TYPE ty_columns.

    LOOP AT mt_columns INTO DATA(ls_column) WHERE in_hierarchy = abap_true.
      APPEND ls_column TO lt_columns.
    ENDLOOP.
    LOOP AT columns INTO DATA(lv_name).
      READ TABLE mt_columns INTO ls_column WITH KEY name = lv_name.
      IF sy-subrc <> 0.
        RAISE column_not_found.
      ENDIF.
      IF ls_column-in_hierarchy = abap_true.
        RAISE hierarchy_column.
      ENDIF.
      IF line_exists( lt_columns[ name = lv_name ] ).
        RAISE wrong_column_set.
      ENDIF.
      APPEND ls_column TO lt_columns.
    ENDLOOP.
    IF lines( lt_columns ) <> lines( mt_columns ).
      RAISE wrong_column_set.
    ENDIF.
    mt_columns = lt_columns.
    refresh_tree_html( ).
  ENDMETHOD.

  METHOD set_column_order_frozen.
    RETURN.
  ENDMETHOD.

  METHOD headings_html.
    DATA(ls_header) = ms_hierarchy_header.
    result = |<th scope="col" class="gg-tree-hierarchy"{ header_attributes( c_hierarchy_header ) }|
             && COND string( WHEN ls_header-width > 0 THEN | style="{ width_style( width     = ls_header-width
                                                                                   width_pix = ls_header-width_pix ) }"| )
             && COND string( WHEN ls_header-tooltip IS NOT INITIAL THEN | title="{ escape_html( CONV string( ls_header-tooltip ) ) }"| )
             && |>{ header_content_html( image = ls_header-t_image
                                         text  = ls_header-heading ) }{ open_menu_html( kind = 'HEADER'
                                                                                        name = c_hierarchy_header ) }</th>|.
    LOOP AT mt_columns INTO DATA(ls_column) WHERE in_hierarchy = abap_false AND hidden = abap_false.
      DATA(lv_class) = SWITCH string( ls_column-alignment
                                      WHEN align_right THEN ` class="gg-tree-align-right"`
                                      WHEN align_center THEN ` class="gg-tree-align-center"` ).
      result = result
               && |<th scope="col"{ lv_class } data-column-name="{ escape_html( ls_column-name ) }"{ header_attributes( ls_column-name ) }|
               && COND string( WHEN ls_column-width > 0 THEN | style="{ width_style( width     = ls_column-width
                                                                                     width_pix = ls_column-width_pix ) }"| )
               && COND string( WHEN ls_column-header_tooltip IS NOT INITIAL THEN | title="{ escape_html( ls_column-header_tooltip ) }"| )
               && |>{ header_content_html( image = ls_column-header_image
                                           text  = ls_column-header_text ) }{ open_menu_html( kind = 'HEADER'
                                                                                              name = ls_column-name ) }</th>|.
    ENDLOOP.
  ENDMETHOD.

  METHOD column_item_html.
    READ TABLE items INTO DATA(ls_item) WITH TABLE KEY node_key  = node-node_key
                                                       item_name = column-name.
    IF sy-subrc <> 0 OR ls_item-hidden = abap_true.
      RETURN.
    ENDIF.
* The column decides the alignment of its items, not the item.
    ls_item-alignment = column-alignment.
    CLEAR ls_item-length.
    IF column-disabled = abap_true.
      ls_item-disabled = abap_true.
    ENDIF.
    result = item_html( node  = node
                        item  = ls_item
                        class = class ).
  ENDMETHOD.

  METHOD row_html.
    DATA(lv_class) = `gg-tree-label`.

    result = |<tr{ row_attributes( shown = shown
                                   class = 'gg-column-tree-node' ) }{ COND string( WHEN shown-visible = abap_false THEN ` hidden` ) }>|
             && |<th scope="row" class="gg-tree-hierarchy"><span class="gg-tree-cell" style="padding-left:{ ( shown-level - 1 ) * 18 }px">|
             && toggle_html( shown )
             && icon_html( shown ).
    LOOP AT mt_columns INTO DATA(ls_column) WHERE in_hierarchy = abap_true AND hidden = abap_false.
      DATA(lv_item) = column_item_html( node   = shown-node
                                        column = ls_column
                                        items  = items
                                        class  = lv_class ).
      IF lv_item IS NOT INITIAL.
        lv_class = `gg-tree-item`.
      ENDIF.
      result = result && lv_item.
    ENDLOOP.
    result = result && |</span>{ open_menu_html( kind     = 'NODE'
                                                 node_key = shown-node-node_key ) }</th>|.
    LOOP AT mt_columns INTO ls_column WHERE in_hierarchy = abap_false AND hidden = abap_false.
      result = result && |<td data-column-name="{ escape_html( ls_column-name ) }">{ column_item_html( node   = shown-node
                                                                                                       column = ls_column
                                                                                                       items  = items ) }</td>|.
    ENDLOOP.
    result = result && `<td class="gg-tree-filler"></td></tr>`.
  ENDMETHOD.

  METHOD tree_html.
    DATA lt_items TYPE ty_items_by_name.

    LOOP AT mt_html_items INTO DATA(ls_item).
      INSERT ls_item INTO TABLE lt_items.
    ENDLOOP.
    DATA(lt_shown) = shown_nodes( ).
    DATA(lv_html) = |<table class="gg-column-tree" role="treegrid" aria-label="Column tree"><thead><tr>{ headings_html( ) }<td class="gg-tree-filler" aria-hidden="true"></td></tr></thead><tbody>|.
    LOOP AT lt_shown INTO DATA(ls_shown).
      lv_html = lv_html && row_html( shown = ls_shown
                                     items = lt_items ).
    ENDLOOP.
    result = frame_html( nodes   = lt_shown
                         content = lv_html && `</tbody></table>` ).
  ENDMETHOD.

ENDCLASS.

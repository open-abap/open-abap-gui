CLASS cl_salv_selections DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_table.
  PUBLIC SECTION.

    INTERFACES if_salv_c_selection_mode.

    ALIASES cell FOR if_salv_c_selection_mode~cell.
    ALIASES multiple FOR if_salv_c_selection_mode~multiple.
    ALIASES none FOR if_salv_c_selection_mode~none.
    ALIASES row_column FOR if_salv_c_selection_mode~row_column.
    ALIASES single FOR if_salv_c_selection_mode~single.

    METHODS set_selection_mode
      IMPORTING
        value TYPE i DEFAULT if_salv_c_selection_mode=>none.

    METHODS get_selection_mode
      RETURNING
        VALUE(value) TYPE i.

    METHODS set_selected_rows
      IMPORTING
        value TYPE salv_t_row.

    METHODS get_selected_rows
      RETURNING
        VALUE(value) TYPE salv_t_row.

    METHODS set_selected_columns
      IMPORTING
        value TYPE salv_t_column.

    METHODS get_selected_columns
      RETURNING
        VALUE(value) TYPE salv_t_column.

    METHODS set_selected_cells
      IMPORTING
        value TYPE salv_t_cell.

    METHODS get_selected_cells
      RETURNING
        VALUE(value) TYPE salv_t_cell.

    METHODS set_current_cell
      IMPORTING
        value TYPE salv_s_cell.

    METHODS get_current_cell
      RETURNING
        VALUE(value) TYPE salv_s_cell.

  PRIVATE SECTION.
    DATA mv_selection_mode TYPE i.
    DATA mt_selected_rows TYPE salv_t_row.
    DATA mt_selected_columns TYPE salv_t_column.
    DATA mt_selected_cells TYPE salv_t_cell.
    DATA ms_current_cell TYPE salv_s_cell.
* The grid control of a SALV table in a container; its selection is the
* user's.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.

ENDCLASS.

CLASS cl_salv_selections IMPLEMENTATION.

  METHOD get_selection_mode.
    value = mv_selection_mode.
  ENDMETHOD.

  METHOD set_selection_mode.
    mv_selection_mode = value.
  ENDMETHOD.

  METHOD get_selected_rows.
    DATA lt_rows TYPE lvc_t_row.
    IF mo_grid IS BOUND.
      mo_grid->get_selected_rows( IMPORTING et_index_rows = lt_rows ).
      mt_selected_rows = VALUE #( FOR ls_row IN lt_rows ( CONV #( ls_row-index ) ) ).
    ENDIF.
    value = mt_selected_rows.
  ENDMETHOD.

  METHOD set_selected_rows.
    DATA lt_rows TYPE lvc_t_row.
    mt_selected_rows = value.
    IF mo_grid IS BOUND.
      lt_rows = VALUE #( FOR lv_row IN value ( index = lv_row ) ).
      mo_grid->set_selected_rows( it_index_rows            = lt_rows
                                  is_keep_other_selections = abap_true ).
    ENDIF.
  ENDMETHOD.

  METHOD get_selected_columns.
    DATA lt_columns TYPE lvc_t_col.
    IF mo_grid IS BOUND.
      mo_grid->get_selected_columns( IMPORTING et_index_columns = lt_columns ).
      mt_selected_columns = VALUE #( FOR ls_column IN lt_columns ( ls_column-fieldname ) ).
    ENDIF.
    value = mt_selected_columns.
  ENDMETHOD.

  METHOD set_selected_columns.
    DATA lt_columns TYPE lvc_t_col.
    mt_selected_columns = value.
    IF mo_grid IS BOUND.
      lt_columns = VALUE #( FOR lv_column IN value ( fieldname = lv_column ) ).
      mo_grid->set_selected_columns( it_col_table             = lt_columns
                                     is_keep_other_selections = abap_true ).
    ENDIF.
  ENDMETHOD.

  METHOD get_selected_cells.
    DATA lt_cells TYPE lvc_t_cell.
    IF mo_grid IS BOUND.
      mo_grid->get_selected_cells( IMPORTING et_cell = lt_cells ).
      mt_selected_cells = VALUE #( FOR ls_cell IN lt_cells ( row        = ls_cell-row_id-index
                                                             columnname = ls_cell-col_id-fieldname
                                                             value      = ls_cell-value ) ).
    ENDIF.
    value = mt_selected_cells.
  ENDMETHOD.

  METHOD set_selected_cells.
    DATA lt_cells TYPE lvc_t_cell.
    mt_selected_cells = value.
    IF mo_grid IS BOUND.
      lt_cells = VALUE #( FOR ls_cell IN value ( row_id-index     = ls_cell-row
                                                 col_id-fieldname = ls_cell-columnname
                                                 value            = ls_cell-value ) ).
      mo_grid->set_selected_cells( it_cells = lt_cells ).
    ENDIF.
  ENDMETHOD.

  METHOD get_current_cell.
    DATA ls_row TYPE lvc_s_row.
    DATA ls_column TYPE lvc_s_col.
    DATA lv_value TYPE lvc_value.
    IF mo_grid IS BOUND.
      mo_grid->get_current_cell( IMPORTING e_value   = lv_value
                                           es_row_id = ls_row
                                           es_col_id = ls_column ).
      ms_current_cell = VALUE #( row        = ls_row-index
                                 columnname = ls_column-fieldname
                                 value      = lv_value ).
    ENDIF.
    value = ms_current_cell.
  ENDMETHOD.

  METHOD set_current_cell.
    ms_current_cell = value.
    IF mo_grid IS BOUND.
      mo_grid->set_current_cell_via_id( is_row_id    = VALUE #( index = value-row )
                                        is_column_id = VALUE #( fieldname = value-columnname ) ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.

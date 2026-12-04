CLASS cl_salv_gui_om_edit_restricted DEFINITION PUBLIC FINAL.
  PUBLIC SECTION.
    INTERFACES if_salv_gui_om_edit_restricted.

    TYPES: BEGIN OF ty_column_attributes,
             columnname                  TYPE lvc_fname,
             drop_down_handle_columnname TYPE lvc_fname,
             urge_foreign_key_check      TYPE abap_bool,
             all_cells_input_enabled     TYPE abap_bool,
           END OF ty_column_attributes.
    TYPES ty_column_attributes_tab TYPE SORTED TABLE OF ty_column_attributes WITH UNIQUE KEY columnname.

    METHODS constructor
      IMPORTING
        columns TYPE REF TO cl_salv_columns_table.

    METHODS get_column_attributes
      RETURNING
        VALUE(value) TYPE ty_column_attributes_tab.

  PRIVATE SECTION.
    DATA mo_columns TYPE REF TO cl_salv_columns_table.
    DATA mt_attributes TYPE ty_column_attributes_tab.
    DATA mv_celltab_columnname TYPE lvc_fname.
ENDCLASS.

CLASS cl_salv_gui_om_edit_restricted IMPLEMENTATION.

  METHOD constructor.
    mo_columns = columns.
  ENDMETHOD.

  METHOD get_column_attributes.
    value = mt_attributes.
  ENDMETHOD.

  METHOD if_salv_gui_om_edit_restricted~set_attributes_for_columnname.
    DATA ls_attributes TYPE ty_column_attributes.
* Like SAP, an unknown column raises CX_SALV_NOT_FOUND.
    mo_columns->get_column( columnname ).
    ls_attributes-columnname = columnname.
    ls_attributes-drop_down_handle_columnname = drop_down_handle_columnname.
    ls_attributes-urge_foreign_key_check = urge_foreign_key_check.
    ls_attributes-all_cells_input_enabled = all_cells_input_enabled.
    DELETE mt_attributes WHERE columnname = columnname.
    INSERT ls_attributes INTO TABLE mt_attributes.
  ENDMETHOD.

  METHOD if_salv_gui_om_edit_restricted~set_t_celltab_columnname.
    mv_celltab_columnname = t_celltab_columnname.
  ENDMETHOD.

  METHOD if_salv_gui_om_edit_restricted~validate_changed_data.
* Cells are not edited in the browser, so there is never invalid input.
    is_input_data_valid = abap_true.
  ENDMETHOD.

ENDCLASS.

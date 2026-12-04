CLASS cl_salv_gui_om_extend_grid_api DEFINITION PUBLIC FINAL.
  PUBLIC SECTION.
    INTERFACES if_salv_gui_om_extend_grid_api.

    METHODS constructor
      IMPORTING
        columns TYPE REF TO cl_salv_columns_table.

  PRIVATE SECTION.
    DATA mo_columns TYPE REF TO cl_salv_columns_table.
    DATA mo_editable TYPE REF TO if_salv_gui_om_edit_restricted.
ENDCLASS.

CLASS cl_salv_gui_om_extend_grid_api IMPLEMENTATION.

  METHOD constructor.
    mo_columns = columns.
  ENDMETHOD.

  METHOD if_salv_gui_om_extend_grid_api~editable_restricted.
    IF mo_editable IS NOT BOUND.
      mo_editable = NEW cl_salv_gui_om_edit_restricted( mo_columns ).
    ENDIF.
    value = mo_editable.
  ENDMETHOD.

ENDCLASS.

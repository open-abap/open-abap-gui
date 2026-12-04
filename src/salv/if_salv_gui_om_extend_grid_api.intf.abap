INTERFACE if_salv_gui_om_extend_grid_api PUBLIC.

  METHODS editable_restricted
    RETURNING
      VALUE(value) TYPE REF TO if_salv_gui_om_edit_restricted.

ENDINTERFACE.

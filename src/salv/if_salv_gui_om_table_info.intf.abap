INTERFACE if_salv_gui_om_table_info PUBLIC.

* Restricted use (maintained development packages) of the extended grid API.
  METHODS extended_grid_api
    RETURNING
      VALUE(value) TYPE REF TO if_salv_gui_om_extend_grid_api.

ENDINTERFACE.

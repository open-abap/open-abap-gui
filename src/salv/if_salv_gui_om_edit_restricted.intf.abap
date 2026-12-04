INTERFACE if_salv_gui_om_edit_restricted PUBLIC.

* SAP does not publish the components of this structure; the stub keeps the
* type so that declarations referring to it compile.
  TYPES: BEGIN OF ys_f4_help_attributes,
           register TYPE abap_bool,
         END OF ys_f4_help_attributes.

  METHODS set_attributes_for_columnname
    IMPORTING
      columnname                  TYPE lvc_fname
      drop_down_handle_columnname TYPE lvc_fname OPTIONAL
      s_register_f4_help          TYPE ys_f4_help_attributes OPTIONAL
      urge_foreign_key_check      TYPE abap_bool DEFAULT abap_false
      all_cells_input_enabled     TYPE abap_bool DEFAULT abap_false
    RAISING
      cx_salv_not_found.

  METHODS set_t_celltab_columnname
    IMPORTING
      t_celltab_columnname TYPE lvc_fname.

  METHODS validate_changed_data
    EXPORTING
      is_input_data_valid TYPE abap_bool.

ENDINTERFACE.

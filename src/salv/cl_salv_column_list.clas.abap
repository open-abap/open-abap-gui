CLASS cl_salv_column_list DEFINITION PUBLIC INHERITING FROM cl_salv_column.
  PUBLIC SECTION.
    METHODS set_icon
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_cell_type
      IMPORTING
        value TYPE any OPTIONAL.

    METHODS set_key
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_color
      IMPORTING
        value TYPE lvc_s_colo.

    METHODS set_f4
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS is_icon
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS get_cell_type
      RETURNING
        VALUE(value) TYPE i.

    METHODS is_key
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS get_color
      RETURNING
        VALUE(value) TYPE lvc_s_colo.

    METHODS has_f4
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_specific_group
      IMPORTING
        id TYPE clike.

    METHODS get_specific_group
      RETURNING
        VALUE(value) TYPE cl_salv_specific_groups=>y_id.

    METHODS is_symbol
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_symbol
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS get_text_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set_text_column
      IMPORTING
        value TYPE lvc_fname
      RAISING
        cx_salv_not_found
        cx_salv_data_error.

    METHODS get_f4_checktable
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-checktable.

    METHODS set_f4_checktable
      IMPORTING
        value TYPE lvc_s_fcat-checktable.

    METHODS is_active_for_rep_interface
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_active_for_rep_interface
      IMPORTING
        value TYPE abap_bool.

    METHODS is_key_presence_required
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_key_presence_required
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_dropdown_entry
      IMPORTING
        value TYPE salv_de_constant.

    METHODS set_hyperlink_entry
      IMPORTING
        value TYPE salv_de_hyperlink_handle.

  PROTECTED SECTION.
    METHODS format_fieldcat REDEFINITION.

  PRIVATE SECTION.
    DATA mv_icon TYPE abap_bool.
    DATA mv_cell_type TYPE i.
    DATA mv_key TYPE abap_bool.
    DATA ms_color TYPE lvc_s_colo.
    DATA mv_f4 TYPE abap_bool.
    DATA mv_specific_group TYPE cl_salv_specific_groups=>y_id.
    DATA mv_symbol TYPE abap_bool.
    DATA mv_text_column TYPE lvc_fname.
    DATA mv_f4_checktable TYPE lvc_s_fcat-checktable.
    DATA mv_active_for_rep TYPE abap_bool.
    DATA mv_key_presence_required TYPE abap_bool.
    DATA mv_dropdown_entry TYPE salv_de_constant.
    DATA mv_hyperlink_entry TYPE salv_de_hyperlink_handle.
ENDCLASS.

CLASS cl_salv_column_list IMPLEMENTATION.
  METHOD format_fieldcat.
    super->format_fieldcat( CHANGING cs_fieldcat = cs_fieldcat ).
    cs_fieldcat-icon = mv_icon.
    cs_fieldcat-symbol = mv_symbol.
    cs_fieldcat-key = mv_key.
    cs_fieldcat-href_hndl = mv_hyperlink_entry.
    cs_fieldcat-txt_field = mv_text_column.
    cs_fieldcat-checktable = mv_f4_checktable.
    cs_fieldcat-sp_group = mv_specific_group.
    IF ms_color-col <> 0.
      cs_fieldcat-emphasize = |C{ ms_color-col }{ ms_color-int }{ ms_color-inv }|.
    ENDIF.
    CASE mv_cell_type.
      WHEN if_salv_c_cell_type=>checkbox.
        cs_fieldcat-checkbox = abap_true.
      WHEN if_salv_c_cell_type=>checkbox_hotspot.
        cs_fieldcat-checkbox = abap_true.
        cs_fieldcat-hotspot = abap_true.
      WHEN if_salv_c_cell_type=>button.
        cs_fieldcat-style = cl_gui_alv_grid=>mc_style_button.
      WHEN if_salv_c_cell_type=>hotspot OR if_salv_c_cell_type=>link.
        cs_fieldcat-hotspot = abap_true.
    ENDCASE.
  ENDMETHOD.

  METHOD set_color.
    ms_color = value.
  ENDMETHOD.

  METHOD set_f4.
    mv_f4 = value.
  ENDMETHOD.

  METHOD set_key.
    mv_key = value.
  ENDMETHOD.

  METHOD set_cell_type.
    mv_cell_type = value.
  ENDMETHOD.

  METHOD set_icon.
    mv_icon = value.
  ENDMETHOD.

  METHOD is_icon.
    value = mv_icon.
  ENDMETHOD.

  METHOD get_cell_type.
    value = mv_cell_type.
  ENDMETHOD.

  METHOD is_key.
    value = mv_key.
  ENDMETHOD.

  METHOD get_color.
    value = ms_color.
  ENDMETHOD.

  METHOD has_f4.
    value = mv_f4.
  ENDMETHOD.

  METHOD set_specific_group.
    mv_specific_group = id.
  ENDMETHOD.

  METHOD get_specific_group.
    value = mv_specific_group.
  ENDMETHOD.

  METHOD is_symbol.
    value = mv_symbol.
  ENDMETHOD.

  METHOD set_symbol.
    mv_symbol = value.
  ENDMETHOD.

  METHOD get_text_column.
    value = mv_text_column.
  ENDMETHOD.

  METHOD set_text_column.
    mv_text_column = value.
  ENDMETHOD.

  METHOD get_f4_checktable.
    value = mv_f4_checktable.
  ENDMETHOD.

  METHOD set_f4_checktable.
    mv_f4_checktable = value.
  ENDMETHOD.

  METHOD is_active_for_rep_interface.
    value = mv_active_for_rep.
  ENDMETHOD.

  METHOD set_active_for_rep_interface.
    mv_active_for_rep = value.
  ENDMETHOD.

  METHOD is_key_presence_required.
    value = mv_key_presence_required.
  ENDMETHOD.

  METHOD set_key_presence_required.
    mv_key_presence_required = value.
  ENDMETHOD.

  METHOD set_dropdown_entry.
    mv_dropdown_entry = value.
  ENDMETHOD.

  METHOD set_hyperlink_entry.
    mv_hyperlink_entry = value.
  ENDMETHOD.

ENDCLASS.

CLASS cl_salv_columns_list DEFINITION PUBLIC INHERITING FROM cl_salv_columns.
  PUBLIC SECTION.

    METHODS set_key_fixation
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS has_key_fixation
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_color_column
      IMPORTING
        value TYPE clike.

    METHODS get_color_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set_exception_column
      IMPORTING
        value     TYPE clike
        group     TYPE clike OPTIONAL
        condensed TYPE abap_bool DEFAULT abap_false.

    METHODS get_exception_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set_count_column
      IMPORTING
        value TYPE clike.

    METHODS get_count_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set_enabled_column
      IMPORTING
        value TYPE lvc_fname
      RAISING
        cx_salv_data_error.

    METHODS get_exception_settings
      EXPORTING
        group     TYPE char1
        condensed TYPE abap_bool.

    METHODS set_headers_visible
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS is_headers_visible
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_cell_type_column
      IMPORTING
        value TYPE lvc_fname
      RAISING
        cx_salv_data_error.

    METHODS get_cell_type_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set_hyperlink_entry_column
      IMPORTING
        value TYPE lvc_fname
      RAISING
        cx_salv_data_error.

    METHODS get_hyperlink_entry_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set_dropdown_entry_column
      IMPORTING
        value TYPE lvc_fname
      RAISING
        cx_salv_data_error.

    METHODS get_dropdown_entry_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS get_enabled_column
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS is_exception_condensed
      RETURNING
        VALUE(value) TYPE abap_bool.

  PROTECTED SECTION.
    METHODS create_column REDEFINITION.

  PRIVATE SECTION.
    METHODS hide_column
      IMPORTING
        columnname TYPE lvc_fname.

    DATA mv_key_fixation TYPE abap_bool.
    DATA mv_color_column TYPE lvc_fname.
    DATA mv_exception_column TYPE lvc_fname.
    DATA mv_exception_group TYPE char1.
    DATA mv_exception_condensed TYPE abap_bool.
    DATA mv_count_column TYPE lvc_fname.
    DATA mv_headers_hidden TYPE abap_bool.
    DATA mv_cell_type_column TYPE lvc_fname.
    DATA mv_hyperlink_entry_column TYPE lvc_fname.
    DATA mv_dropdown_entry_column TYPE lvc_fname.
    DATA mv_enabled_column TYPE lvc_fname.
ENDCLASS.

CLASS cl_salv_columns_list IMPLEMENTATION.
  METHOD set_key_fixation.
    mv_key_fixation = value.
  ENDMETHOD.

  METHOD has_key_fixation.
    value = mv_key_fixation.
  ENDMETHOD.

  METHOD create_column.
    value = NEW cl_salv_column_list( columnname = columnname ).
  ENDMETHOD.

  METHOD set_color_column.
    mv_color_column = value.
    hide_column( mv_color_column ).
  ENDMETHOD.

  METHOD get_color_column.
    value = mv_color_column.
  ENDMETHOD.

  METHOD set_exception_column.
* The exception column stays on screen; the grid shows its values as lights.
    mv_exception_column = value.
    mv_exception_group = group.
    mv_exception_condensed = condensed.
  ENDMETHOD.

  METHOD get_exception_column.
    value = mv_exception_column.
  ENDMETHOD.

  METHOD set_count_column.
    mv_count_column = value.
  ENDMETHOD.

  METHOD get_count_column.
    value = mv_count_column.
  ENDMETHOD.

  METHOD set_headers_visible.
    mv_headers_hidden = xsdbool( value = abap_false ).
  ENDMETHOD.

  METHOD is_headers_visible.
    value = xsdbool( mv_headers_hidden = abap_false ).
  ENDMETHOD.

  METHOD set_cell_type_column.
    mv_cell_type_column = value.
    hide_column( mv_cell_type_column ).
  ENDMETHOD.

  METHOD get_cell_type_column.
    value = mv_cell_type_column.
  ENDMETHOD.

  METHOD set_hyperlink_entry_column.
    mv_hyperlink_entry_column = value.
    hide_column( mv_hyperlink_entry_column ).
  ENDMETHOD.

  METHOD get_hyperlink_entry_column.
    value = mv_hyperlink_entry_column.
  ENDMETHOD.

  METHOD set_dropdown_entry_column.
    mv_dropdown_entry_column = value.
    hide_column( mv_dropdown_entry_column ).
  ENDMETHOD.

  METHOD get_dropdown_entry_column.
    value = mv_dropdown_entry_column.
  ENDMETHOD.

  METHOD get_enabled_column.
    value = mv_enabled_column.
  ENDMETHOD.

  METHOD is_exception_condensed.
    value = mv_exception_condensed.
  ENDMETHOD.

  METHOD set_enabled_column.
    mv_enabled_column = value.
    hide_column( value ).
  ENDMETHOD.

  METHOD get_exception_settings.
    group = mv_exception_group.
    condensed = mv_exception_condensed.
  ENDMETHOD.

  METHOD hide_column.
* A column that holds data for the output, such as colors or cell types, is
* not displayed itself.
    TRY.
        get_column( columnname )->set_technical( abap_true ).
      CATCH cx_salv_not_found.
        RETURN.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

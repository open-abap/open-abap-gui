CLASS cl_salv_display_settings DEFINITION PUBLIC.
  PUBLIC SECTION.
    CONSTANTS true TYPE abap_bool VALUE abap_true.
    CONSTANTS false TYPE abap_bool VALUE abap_false.
    CONSTANTS c_header_size_large TYPE salv_de_header_size VALUE 0.
    CONSTANTS c_header_size_small TYPE salv_de_header_size VALUE 1.
    CONSTANTS c_header_size_medium TYPE salv_de_header_size VALUE 2.

    METHODS get_list_header
      RETURNING
        VALUE(value) TYPE lvc_title.

    METHODS set_list_header
      IMPORTING
        value TYPE lvc_title.

    METHODS get_list_header_size
      RETURNING
        VALUE(value) TYPE salv_de_header_size.

    METHODS set_list_header_size
      IMPORTING
        value TYPE salv_de_header_size DEFAULT 0.

    METHODS get_max_linesize
      RETURNING
        VALUE(value) TYPE i.

    METHODS set_max_linesize
      IMPORTING
        value TYPE i.

    METHODS get_min_linesize
      RETURNING
        VALUE(value) TYPE i.

    METHODS set_min_linesize
      IMPORTING
        value TYPE i.

    METHODS get_suppress_empty_data
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_suppress_empty_data
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS get_fit_column_to_table_size
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_fit_column_to_table_size
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS is_horizontal_lines
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_horizontal_lines
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS is_vertical_lines
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_vertical_lines
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS is_striped_pattern
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_striped_pattern
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS is_merged
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_no_merging
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

  PRIVATE SECTION.
    DATA mv_list_header TYPE lvc_title.
    DATA mv_list_header_size TYPE salv_de_header_size.
    DATA mv_max_linesize TYPE i.
    DATA mv_min_linesize TYPE i.
    DATA mv_suppress_empty_data TYPE abap_bool.
    DATA mv_fit_column TYPE abap_bool.
    DATA mv_horizontal_lines TYPE abap_bool VALUE abap_true.
    DATA mv_vertical_lines TYPE abap_bool VALUE abap_true.
    DATA mv_striped_pattern TYPE abap_bool.
    DATA mv_no_merging TYPE abap_bool.
ENDCLASS.

CLASS cl_salv_display_settings IMPLEMENTATION.
  METHOD get_list_header.
    value = mv_list_header.
  ENDMETHOD.

  METHOD set_list_header.
    mv_list_header = value.
  ENDMETHOD.

  METHOD get_list_header_size.
    value = mv_list_header_size.
  ENDMETHOD.

  METHOD set_list_header_size.
    mv_list_header_size = value.
  ENDMETHOD.

  METHOD get_max_linesize.
    value = mv_max_linesize.
  ENDMETHOD.

  METHOD set_max_linesize.
    mv_max_linesize = value.
  ENDMETHOD.

  METHOD get_min_linesize.
    value = mv_min_linesize.
  ENDMETHOD.

  METHOD set_min_linesize.
    mv_min_linesize = value.
  ENDMETHOD.

  METHOD get_suppress_empty_data.
    value = mv_suppress_empty_data.
  ENDMETHOD.

  METHOD set_suppress_empty_data.
    mv_suppress_empty_data = value.
  ENDMETHOD.

  METHOD get_fit_column_to_table_size.
    value = mv_fit_column.
  ENDMETHOD.

  METHOD set_fit_column_to_table_size.
    mv_fit_column = value.
  ENDMETHOD.

  METHOD is_horizontal_lines.
    value = mv_horizontal_lines.
  ENDMETHOD.

  METHOD set_horizontal_lines.
    mv_horizontal_lines = value.
  ENDMETHOD.

  METHOD is_vertical_lines.
    value = mv_vertical_lines.
  ENDMETHOD.

  METHOD set_vertical_lines.
    mv_vertical_lines = value.
  ENDMETHOD.

  METHOD is_striped_pattern.
    value = mv_striped_pattern.
  ENDMETHOD.

  METHOD set_striped_pattern.
    mv_striped_pattern = value.
  ENDMETHOD.

  METHOD is_merged.
    value = xsdbool( mv_no_merging = abap_false ).
  ENDMETHOD.

  METHOD set_no_merging.
    mv_no_merging = value.
  ENDMETHOD.

ENDCLASS.

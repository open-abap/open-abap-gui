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

    METHODS set_headers_visible
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS is_headers_visible
      RETURNING
        VALUE(value) TYPE abap_bool.

  PROTECTED SECTION.
    METHODS create_column REDEFINITION.

  PRIVATE SECTION.
    DATA mv_key_fixation TYPE abap_bool.
    DATA mv_color_column TYPE lvc_fname.
    DATA mv_exception_column TYPE lvc_fname.
    DATA mv_exception_group TYPE char1.
    DATA mv_exception_condensed TYPE abap_bool.
    DATA mv_count_column TYPE lvc_fname.
    DATA mv_headers_hidden TYPE abap_bool.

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
    TRY.
        get_column( mv_color_column )->set_technical( abap_true ).
      CATCH cx_salv_not_found.
        RETURN.
    ENDTRY.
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

ENDCLASS.

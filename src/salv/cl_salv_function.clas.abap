CLASS cl_salv_function DEFINITION PUBLIC.
  PUBLIC SECTION.

    METHODS get_name
      RETURNING
        VALUE(value) TYPE salv_de_function.

    METHODS set_name
      IMPORTING
        value TYPE clike.

    METHODS get_icon
      RETURNING
        VALUE(value) TYPE string.

    METHODS set_icon
      IMPORTING
        value TYPE clike.

    METHODS get_text
      RETURNING
        VALUE(value) TYPE string.

    METHODS set_text
      IMPORTING
        value TYPE clike.

    METHODS get_tooltip
      RETURNING
        VALUE(value) TYPE string.

    METHODS set_tooltip
      IMPORTING
        value TYPE clike.

    METHODS get_visible
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_visible
      IMPORTING
        value TYPE abap_bool.

    METHODS get_enable
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_enable
      IMPORTING
        value TYPE abap_bool.

    METHODS get_position
      RETURNING
        VALUE(value) TYPE salv_de_function_pos.

    METHODS set_position
      IMPORTING
        value TYPE salv_de_function_pos.

    METHODS get_group
      RETURNING
        VALUE(value) TYPE salv_de_function.

    METHODS set_group
      IMPORTING
        value TYPE clike.

    METHODS get_flavour
      RETURNING
        VALUE(value) TYPE salv_de_constant.

    METHODS set_flavour
      IMPORTING
        value TYPE salv_de_constant.

    METHODS get_salv_function
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_salv_function
      IMPORTING
        value TYPE abap_bool.

  PRIVATE SECTION.
    DATA mv_name TYPE salv_de_function.
    DATA mv_icon TYPE string.
    DATA mv_text TYPE string.
    DATA mv_tooltip TYPE string.
    DATA mv_visible TYPE abap_bool.
    DATA mv_enable TYPE abap_bool VALUE abap_true.
    DATA mv_position TYPE salv_de_function_pos.
    DATA mv_group TYPE salv_de_function.
    DATA mv_flavour TYPE salv_de_constant.
    DATA mv_salv_function TYPE abap_bool.
ENDCLASS.

CLASS cl_salv_function IMPLEMENTATION.
  METHOD get_name.
    value = mv_name.
  ENDMETHOD.

  METHOD set_name.
    mv_name = value.
  ENDMETHOD.

  METHOD get_icon.
    value = mv_icon.
  ENDMETHOD.

  METHOD set_icon.
    mv_icon = value.
  ENDMETHOD.

  METHOD get_text.
    value = mv_text.
  ENDMETHOD.

  METHOD set_text.
    mv_text = value.
  ENDMETHOD.

  METHOD get_tooltip.
    value = mv_tooltip.
  ENDMETHOD.

  METHOD set_tooltip.
    mv_tooltip = value.
  ENDMETHOD.

  METHOD get_visible.
    value = mv_visible.
  ENDMETHOD.

  METHOD set_visible.
    mv_visible = value.
  ENDMETHOD.

  METHOD get_enable.
    value = mv_enable.
  ENDMETHOD.

  METHOD set_enable.
    mv_enable = value.
  ENDMETHOD.

  METHOD get_position.
    value = mv_position.
  ENDMETHOD.

  METHOD set_position.
    mv_position = value.
  ENDMETHOD.

  METHOD get_group.
    value = mv_group.
  ENDMETHOD.

  METHOD set_group.
    mv_group = value.
  ENDMETHOD.

  METHOD get_flavour.
    value = mv_flavour.
  ENDMETHOD.

  METHOD set_flavour.
    mv_flavour = value.
  ENDMETHOD.

  METHOD get_salv_function.
    value = mv_salv_function.
  ENDMETHOD.

  METHOD set_salv_function.
    mv_salv_function = value.
  ENDMETHOD.

ENDCLASS.

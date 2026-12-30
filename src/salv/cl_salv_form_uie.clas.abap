CLASS cl_salv_form_uie DEFINITION PUBLIC INHERITING FROM cl_salv_form_element
  GLOBAL FRIENDS cl_salv_form_uie_layout_grid.
  PUBLIC SECTION.

    METHODS get_layout_data
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_form_layout_data.

  PROTECTED SECTION.
    METHODS set_layout_data
      IMPORTING
        value TYPE REF TO cl_salv_form_layout_data.

  PRIVATE SECTION.
    DATA mo_layout_data TYPE REF TO cl_salv_form_layout_data.
ENDCLASS.

CLASS cl_salv_form_uie IMPLEMENTATION.

  METHOD set_layout_data.
    mo_layout_data = value.
  ENDMETHOD.

  METHOD get_layout_data.
    value = mo_layout_data.
  ENDMETHOD.

ENDCLASS.

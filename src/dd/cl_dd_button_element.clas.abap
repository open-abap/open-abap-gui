CLASS cl_dd_button_element DEFINITION PUBLIC INHERITING FROM cl_dd_form_element
  GLOBAL FRIENDS cl_dd_form_area.
  PUBLIC SECTION.

    EVENTS clicked.

* The form area writes the button's HTML when it is added; disabling it later
* is recorded but does not change that HTML.
    METHODS disable_button.
    METHODS enable_button.

  PRIVATE SECTION.
    DATA label TYPE string.
    DATA tooltip TYPE string.
    DATA a11y_label TYPE string.
    DATA disabled TYPE abap_bool.

ENDCLASS.

CLASS cl_dd_button_element IMPLEMENTATION.
  METHOD disable_button.
    disabled = abap_true.
  ENDMETHOD.

  METHOD enable_button.
    disabled = abap_false.
  ENDMETHOD.

ENDCLASS.

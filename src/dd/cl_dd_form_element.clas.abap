CLASS cl_dd_form_element DEFINITION PUBLIC INHERITING FROM cl_dd_element
  GLOBAL FRIENDS cl_dd_document cl_dd_form_area.
  PUBLIC SECTION.
* The element is not shown, but keeps its value.
    DATA display_suppressed TYPE sdydo_flag READ-ONLY.

    METHODS set_focus.

  PROTECTED SECTION.
    DATA a11y_label TYPE string.

    METHODS common_attributes REDEFINITION.

* A button nobody sees: the page presses it for a key or a new selection.
    METHODS hidden_button
      IMPORTING
        iv_action     TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
* One element has the focus: the one that asked last.
    CLASS-DATA go_focus TYPE REF TO cl_dd_form_element.
ENDCLASS.

CLASS cl_dd_form_element IMPLEMENTATION.
  METHOD set_focus.
    go_focus = me.
  ENDMETHOD.

  METHOD common_attributes.
    result = super->common_attributes( )
      && COND string( WHEN a11y_label IS NOT INITIAL THEN | aria-label="{ escape_html( a11y_label ) }"| )
      && COND string( WHEN display_suppressed = abap_true THEN ` hidden` )
      && COND string( WHEN go_focus = me THEN ` data-gg-focus="X"` ).
  ENDMETHOD.

  METHOD hidden_button.
    result = |<button type="submit" hidden data-gg-for="{ mv_id }-{ iv_action }" formaction="{ action( iv_action ) }"></button>|.
  ENDMETHOD.
ENDCLASS.

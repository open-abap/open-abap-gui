CLASS cl_dd_button_element DEFINITION PUBLIC INHERITING FROM cl_dd_form_element
  GLOBAL FRIENDS cl_dd_form_area.
  PUBLIC SECTION.

    EVENTS clicked.

    METHODS disable_button.
    METHODS enable_button.

  PROTECTED SECTION.
    METHODS render_html REDEFINITION.
    METHODS handle REDEFINITION.

  PRIVATE SECTION.
    DATA label TYPE string.
    DATA icon_html TYPE string.
    DATA disabled TYPE abap_bool.

ENDCLASS.

CLASS cl_dd_button_element IMPLEMENTATION.
  METHOD disable_button.
    disabled = abap_true.
  ENDMETHOD.

  METHOD enable_button.
    disabled = abap_false.
  ENDMETHOD.

  METHOD handle.
    IF disabled = abap_false.
      RAISE EVENT clicked.
    ENDIF.
  ENDMETHOD.

  METHOD render_html.
    result = |<button type="submit" class="gg-dd-button" formaction="{ action( `CLICK` ) }"{ common_attributes( ) }{ COND string( WHEN disabled = abap_true THEN ` disabled` ) }>|
      && |{ icon_html }{ COND string( WHEN label IS NOT INITIAL THEN |<span>{ escape_html( label ) }</span>| ) }</button>|.
  ENDMETHOD.
ENDCLASS.

CLASS cl_dd_input_element DEFINITION PUBLIC INHERITING FROM cl_dd_form_element
  GLOBAL FRIENDS cl_dd_form_area.
  PUBLIC SECTION.

    DATA value TYPE sdydo_value.

    EVENTS entered.

    EVENTS help_f1.

    METHODS set_value
      IMPORTING
        value TYPE sdydo_value OPTIONAL.

    METHODS set_display
      IMPORTING
        size             TYPE i OPTIONAL
        suppress_display TYPE sdydo_flag OPTIONAL.

  PROTECTED SECTION.
    METHODS render_html REDEFINITION.
    METHODS handle REDEFINITION.
    METHODS receive REDEFINITION.

  PRIVATE SECTION.
    DATA size TYPE i.
    DATA maxlength TYPE i.
ENDCLASS.

CLASS cl_dd_input_element IMPLEMENTATION.
  METHOD set_value.
    me->value = value.
  ENDMETHOD.

  METHOD set_display.
    IF size IS SUPPLIED.
      me->size = size.
    ENDIF.
    IF suppress_display IS SUPPLIED.
      display_suppressed = suppress_display.
    ENDIF.
  ENDMETHOD.

  METHOD receive.
    value = iv_value.
  ENDMETHOD.

  METHOD handle.
    CASE iv_action.
      WHEN 'ENTER'.
        RAISE EVENT entered.
      WHEN 'F1'.
        RAISE EVENT help_f1.
    ENDCASE.
  ENDMETHOD.

  METHOD render_html.
    result = |<input type="text" name="{ mv_id }" value="{ escape_html( value ) }"{ COND string( WHEN size > 0 THEN | size="{ size }"| ) }{ COND string( WHEN maxlength > 0 THEN | maxlength="{ maxlength }"| ) }|
      && | data-gg-enter="{ mv_id }-ENTER" data-gg-f1="{ mv_id }-F1"{ common_attributes( ) }>{ hidden_button( `ENTER` ) }{ hidden_button( `F1` ) }|.
  ENDMETHOD.
ENDCLASS.

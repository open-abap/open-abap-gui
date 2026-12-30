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
        maxlength        TYPE i OPTIONAL
        disabled         TYPE sdydo_flag OPTIONAL
        read_only        TYPE sdydo_flag OPTIONAL
        suppress_display TYPE sdydo_flag OPTIONAL.

  PROTECTED SECTION.
    METHODS render_html REDEFINITION.
    METHODS handle REDEFINITION.
    METHODS receive REDEFINITION.

  PRIVATE SECTION.
    DATA size TYPE i.
    DATA maxlength TYPE i.
    DATA disabled TYPE sdydo_flag.
    DATA read_only TYPE sdydo_flag.
ENDCLASS.

CLASS cl_dd_input_element IMPLEMENTATION.
  METHOD set_value.
    me->value = value.
  ENDMETHOD.

  METHOD set_display.
    IF size IS SUPPLIED.
      me->size = size.
    ENDIF.
    IF maxlength IS SUPPLIED.
      me->maxlength = maxlength.
    ENDIF.
    IF disabled IS SUPPLIED.
      me->disabled = disabled.
    ENDIF.
    IF read_only IS SUPPLIED.
      me->read_only = read_only.
    ENDIF.
    IF suppress_display IS SUPPLIED.
      display_suppressed = suppress_display.
    ENDIF.
  ENDMETHOD.

  METHOD receive.
    IF disabled IS INITIAL AND read_only IS INITIAL.
      value = iv_value.
    ENDIF.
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
      && |{ COND string( WHEN disabled IS NOT INITIAL THEN ` disabled` ) }{ COND string( WHEN read_only IS NOT INITIAL THEN ` readonly` ) }|
      && | data-gg-enter="{ mv_id }-ENTER" data-gg-f1="{ mv_id }-F1"{ common_attributes( ) }>{ hidden_button( `ENTER` ) }{ hidden_button( `F1` ) }|.
  ENDMETHOD.
ENDCLASS.

CLASS cl_dd_select_element DEFINITION PUBLIC INHERITING FROM cl_dd_form_element
  GLOBAL FRIENDS cl_dd_form_area.
  PUBLIC SECTION.

    DATA options TYPE sdydo_option_tab.
    DATA value TYPE sdydo_value.

    EVENTS selected.

    METHODS set_value
      IMPORTING
        value TYPE sdydo_value.

    METHODS set_display
      IMPORTING
        disabled         TYPE sdydo_flag OPTIONAL
        suppress_display TYPE sdydo_flag OPTIONAL.

  PROTECTED SECTION.
    METHODS render_html REDEFINITION.
    METHODS handle REDEFINITION.
    METHODS receive REDEFINITION.

  PRIVATE SECTION.
    DATA disabled TYPE sdydo_flag.
ENDCLASS.

CLASS cl_dd_select_element IMPLEMENTATION.
  METHOD set_value.
    me->value = value.
  ENDMETHOD.

  METHOD set_display.
    IF disabled IS SUPPLIED.
      me->disabled = disabled.
    ENDIF.
    IF suppress_display IS SUPPLIED.
      display_suppressed = suppress_display.
    ENDIF.
  ENDMETHOD.

  METHOD receive.
    IF disabled IS INITIAL.
      value = iv_value.
    ENDIF.
  ENDMETHOD.

  METHOD handle.
    RAISE EVENT selected.
  ENDMETHOD.

  METHOD render_html.
    result = |<select name="{ mv_id }" data-gg-select="{ mv_id }-SELECT"{ common_attributes( ) }{ COND string( WHEN disabled IS NOT INITIAL THEN ` disabled` ) }>|.
    LOOP AT options INTO DATA(ls_option).
      result = result && |<option value="{ escape_html( ls_option-value ) }"{ COND string( WHEN ls_option-value = value THEN ` selected` ) }>{ escape_html( ls_option-text ) }</option>|.
    ENDLOOP.
    result = result && |</select>{ hidden_button( `SELECT` ) }|.
  ENDMETHOD.
ENDCLASS.

CLASS cl_dd_link_element DEFINITION PUBLIC INHERITING FROM cl_dd_element
  GLOBAL FRIENDS cl_dd_area.
  PUBLIC SECTION.
    EVENTS clicked.

  PROTECTED SECTION.
    METHODS render_html REDEFINITION.
    METHODS handle REDEFINITION.

  PRIVATE SECTION.
    DATA url TYPE string.
    DATA text TYPE string.
    DATA target TYPE string.
    DATA position TYPE string.

ENDCLASS.

CLASS cl_dd_link_element IMPLEMENTATION.
  METHOD handle.
    RAISE EVENT clicked.
  ENDMETHOD.

  METHOD render_html.
    IF position IS NOT INITIAL.
      result = |<a id="{ escape_html( position ) }"></a>|.
    ENDIF.
    IF text IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_attributes) = | class="gg-dd-link"{ common_attributes( ) }|.
    IF target IS NOT INITIAL OR url IS NOT INITIAL.
      result = result && |<a href="{ COND string( WHEN target IS NOT INITIAL THEN |#{ escape_html( target ) }| ELSE escape_html( url ) ) }"{ lv_attributes }>{ escape_html( text ) }</a>|.
    ELSEIF iv_in_form = abap_true.
      result = result && |<button type="submit" role="link" formaction="{ action( `CLICK` ) }"{ lv_attributes }>{ escape_html( text ) }</button>|.
    ELSE.
      result = result && |<a role="link" href="{ action( `CLICK` ) }"{ lv_attributes }>{ escape_html( text ) }</a>|.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

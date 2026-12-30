CLASS cl_salv_tooltips DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS add_tooltip
      IMPORTING
        type             TYPE salv_de_constant DEFAULT cl_salv_tooltip=>c_type_exception
        value            TYPE lvc_value
        tooltip          TYPE lvc_tip
      RETURNING
        VALUE(r_tooltip) TYPE REF TO cl_salv_tooltip
      RAISING
        cx_salv_existing.

    METHODS get_tooltip
      IMPORTING
        type             TYPE salv_de_constant DEFAULT cl_salv_tooltip=>c_type_exception
        value            TYPE lvc_value
      RETURNING
        VALUE(r_tooltip) TYPE REF TO cl_salv_tooltip.

    METHODS remove_tooltip
      IMPORTING
        type  TYPE salv_de_constant DEFAULT cl_salv_tooltip=>c_type_exception
        value TYPE lvc_value.

    METHODS clear.

    METHODS get
      RETURNING
        VALUE(value) TYPE salv_t_tooltip_ref.

  PRIVATE SECTION.
    DATA t_tooltips TYPE STANDARD TABLE OF REF TO cl_salv_tooltip WITH DEFAULT KEY.
ENDCLASS.

CLASS cl_salv_tooltips IMPLEMENTATION.
  METHOD add_tooltip.
    IF get_tooltip( type  = type
                    value = value ) IS BOUND.
      RAISE EXCEPTION TYPE cx_salv_existing.
    ENDIF.
    r_tooltip = NEW #( tooltip = tooltip
                       type    = type
                       value   = value ).
    APPEND r_tooltip TO t_tooltips.
  ENDMETHOD.

  METHOD get_tooltip.
    LOOP AT t_tooltips INTO DATA(lo_tooltip).
      IF lo_tooltip->get_type( ) = type AND lo_tooltip->get_value( ) = value.
        r_tooltip = lo_tooltip.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD remove_tooltip.
    DATA(lo_tooltip) = get_tooltip( type  = type
                                    value = value ).
    DELETE t_tooltips WHERE table_line = lo_tooltip.
  ENDMETHOD.

  METHOD get.
    LOOP AT t_tooltips INTO DATA(lo_tooltip).
      DATA(ls_tooltip) = VALUE salv_s_tooltip_ref( type      = lo_tooltip->get_type( )
                                                   value     = lo_tooltip->get_value( )
                                                   r_tooltip = lo_tooltip ).
      APPEND ls_tooltip TO value.
    ENDLOOP.
  ENDMETHOD.

  METHOD clear.
    CLEAR t_tooltips.
  ENDMETHOD.
ENDCLASS.

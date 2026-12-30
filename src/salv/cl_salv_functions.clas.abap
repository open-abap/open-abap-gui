* The functions of a SALV output: the generic ALV functions, which carry the
* function codes of the ALV control, and the ones the program adds.
CLASS cl_salv_functions DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_table cl_salv_tree.
  PUBLIC SECTION.

    METHODS add_function
      IMPORTING
        name              TYPE salv_de_function
        icon              TYPE string OPTIONAL
        text              TYPE string OPTIONAL
        tooltip           TYPE string
        position          TYPE salv_de_function_pos
      RETURNING
        VALUE(o_function) TYPE REF TO cl_salv_function
      RAISING
        cx_salv_existing
        cx_salv_wrong_call.

    METHODS set_function
      IMPORTING
        name    TYPE salv_de_function
        boolean TYPE abap_bool
      RAISING
        cx_salv_not_found
        cx_salv_wrong_call.

    METHODS enable_function
      IMPORTING
        name    TYPE salv_de_function
        boolean TYPE abap_bool
      RAISING
        cx_salv_wrong_call
        cx_salv_not_found.

    METHODS remove_function
      IMPORTING
        name TYPE salv_de_function
      RAISING
        cx_salv_not_found
        cx_salv_wrong_call.

    METHODS get_function
      IMPORTING
        function               TYPE salv_de_function
        include_salv_functions TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(o_function)      TYPE REF TO cl_salv_function
      RAISING
        cx_salv_wrong_call
        cx_salv_object_not_found.

    METHODS get_functions
      RETURNING
        VALUE(function_list) TYPE salv_t_ui_func.

    METHODS get_flavour
      RETURNING
        VALUE(value) TYPE salv_de_constant.

    METHODS is_enabled
      IMPORTING
        name         TYPE salv_de_function
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_item
      IMPORTING
        name         TYPE salv_de_function
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_salv_function
      IMPORTING
        name         TYPE salv_de_function
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_visible
      IMPORTING
        name         TYPE salv_de_function
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_all
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

  PROTECTED SECTION.
    TYPES: BEGIN OF ty_function_state,
             name     TYPE salv_de_function,
             function TYPE REF TO cl_salv_function,
           END OF ty_function_state.
    TYPES ty_function_states TYPE STANDARD TABLE OF ty_function_state WITH DEFAULT KEY.
    TYPES ty_names TYPE STANDARD TABLE OF salv_de_function WITH DEFAULT KEY.
    DATA mt_functions TYPE ty_function_states.
    DATA mv_flavour TYPE salv_de_constant.

* The generic functions this kind of output knows.
    METHODS generic_functions
      RETURNING
        VALUE(result) TYPE ty_names.

    METHODS set_generic
      IMPORTING
        names   TYPE ty_names
        value   TYPE abap_bool
        flavour TYPE salv_de_constant.

    METHODS find_function
      IMPORTING
        name          TYPE salv_de_function
      RETURNING
        VALUE(result) TYPE REF TO cl_salv_function.

ENDCLASS.

CLASS cl_salv_functions IMPLEMENTATION.
  METHOD add_function.
    IF find_function( name ) IS BOUND.
      RAISE EXCEPTION TYPE cx_salv_existing.
    ENDIF.
    o_function = NEW cl_salv_function( ).
    o_function->set_name( name ).
    o_function->set_icon( icon ).
    o_function->set_text( text ).
    o_function->set_tooltip( tooltip ).
    o_function->set_position( position ).
    o_function->set_visible( abap_true ).
    APPEND VALUE #( name     = name
                    function = o_function ) TO mt_functions.
  ENDMETHOD.

  METHOD set_function.
    DATA(lo_function) = find_function( name ).
    IF lo_function IS NOT BOUND.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    lo_function->set_visible( boolean ).
  ENDMETHOD.

  METHOD enable_function.
    DATA(lo_function) = find_function( name ).
    IF lo_function IS NOT BOUND.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    lo_function->set_enable( boolean ).
  ENDMETHOD.

  METHOD remove_function.
    DATA(lo_function) = find_function( name ).
    IF lo_function IS NOT BOUND.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    DELETE mt_functions WHERE function = lo_function.
  ENDMETHOD.

  METHOD get_function.
    o_function = find_function( function ).
    IF o_function IS BOUND AND o_function->get_salv_function( ) = abap_true AND include_salv_functions = abap_false.
      CLEAR o_function.
    ENDIF.
    IF o_function IS NOT BOUND.
      RAISE EXCEPTION TYPE cx_salv_object_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD get_functions.
    LOOP AT mt_functions INTO DATA(ls_function).
      APPEND VALUE #( r_function = ls_function-function ) TO function_list.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_flavour.
    value = mv_flavour.
  ENDMETHOD.

  METHOD is_enabled.
    DATA(lo_function) = find_function( name ).
    IF lo_function IS BOUND.
      value = lo_function->get_enable( ).
    ENDIF.
  ENDMETHOD.

  METHOD is_item.
    value = xsdbool( find_function( name ) IS BOUND ).
  ENDMETHOD.

  METHOD is_salv_function.
    DATA(lt_generic) = generic_functions( ).
    value = xsdbool( line_exists( lt_generic[ table_line = name ] ) ).
  ENDMETHOD.

  METHOD is_visible.
    DATA(lo_function) = find_function( name ).
    IF lo_function IS BOUND.
      value = lo_function->get_visible( ).
    ENDIF.
  ENDMETHOD.

  METHOD set_all.
* All generic functions; the program's own ones keep their state.
    set_generic( names   = generic_functions( )
                 value   = value
                 flavour = if_salv_c_flavour=>all ).
    IF value = abap_false.
      mv_flavour = if_salv_c_flavour=>none.
    ENDIF.
  ENDMETHOD.

  METHOD generic_functions.
    CLEAR result.
  ENDMETHOD.

  METHOD set_generic.
    LOOP AT names INTO DATA(lv_name).
      DATA(lo_function) = find_function( lv_name ).
      IF lo_function IS NOT BOUND.
        lo_function = NEW cl_salv_function( ).
        lo_function->set_name( lv_name ).
        lo_function->set_salv_function( abap_true ).
        lo_function->set_position( if_salv_c_function_position=>is_salv_function ).
        APPEND VALUE #( name     = lv_name
                        function = lo_function ) TO mt_functions.
      ENDIF.
      lo_function->set_flavour( flavour ).
      lo_function->set_visible( value ).
    ENDLOOP.
    mv_flavour = flavour.
  ENDMETHOD.

  METHOD find_function.
    READ TABLE mt_functions INTO DATA(ls_function) WITH KEY name = name.
    IF sy-subrc = 0.
      result = ls_function-function.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

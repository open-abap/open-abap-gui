CLASS cl_salv_model_base DEFINITION PUBLIC.
  PUBLIC SECTION.

    CONSTANTS c_functions_none TYPE i VALUE 0.
    CONSTANTS c_functions_default TYPE i VALUE 1.
    CONSTANTS c_functions_all TYPE i VALUE 2.

    METHODS set_screen_status
      IMPORTING
        pfstatus      TYPE any
        set_functions TYPE any OPTIONAL
        report        TYPE any.

  PROTECTED SECTION.
    DATA mv_status_program TYPE syrepid.
    DATA mv_status_name TYPE c LENGTH 20.

* The functions of the ALV that a status can offer are the enabled ones.
    METHODS enable_functions
      IMPORTING
        iv_functions TYPE i.

ENDCLASS.

CLASS cl_salv_model_base IMPLEMENTATION.

  METHOD set_screen_status.
    mv_status_program = report.
    mv_status_name = pfstatus.
    IF set_functions IS SUPPLIED.
      enable_functions( set_functions ).
    ENDIF.
  ENDMETHOD.

  METHOD enable_functions.
* Each kind of list has functions of its own.
    RETURN.
  ENDMETHOD.

ENDCLASS.

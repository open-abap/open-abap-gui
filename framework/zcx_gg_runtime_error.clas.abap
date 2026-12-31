CLASS zcx_gg_runtime_error DEFINITION PUBLIC INHERITING FROM cx_no_check FINAL CREATE PUBLIC.

* What ends a program with an ABAP runtime error in SAP and has no exception
* class there: the id of the runtime error and its short text.

  PUBLIC SECTION.
    CONSTANTS dynpro_not_found TYPE string VALUE 'DYNPRO_NOT_FOUND'.
    CONSTANTS raise_exception TYPE string VALUE 'RAISE_EXCEPTION'.

    DATA mv_error TYPE string READ-ONLY.
    DATA mv_text TYPE string READ-ONLY.

    METHODS constructor
      IMPORTING
        iv_error TYPE string
        iv_text  TYPE string.

ENDCLASS.

CLASS zcx_gg_runtime_error IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    mv_error = iv_error.
    mv_text = iv_text.
  ENDMETHOD.

ENDCLASS.

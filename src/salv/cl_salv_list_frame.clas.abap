CLASS cl_salv_list_frame DEFINITION PUBLIC.
* What a SALV output shows above and below its list. The printout has a frame
* of its own once the program sets one.
  PUBLIC SECTION.
    DATA mo_top TYPE REF TO cl_salv_form_element.
    DATA mo_end TYPE REF TO cl_salv_form_element.
    DATA mo_top_print TYPE REF TO cl_salv_form_element.
    DATA mo_end_print TYPE REF TO cl_salv_form_element.

    METHODS top_html
      RETURNING
        VALUE(result) TYPE string.

    METHODS end_html
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    METHODS html
      IMPORTING
        iv_class      TYPE string
        io_screen     TYPE REF TO cl_salv_form_element
        io_print      TYPE REF TO cl_salv_form_element
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS cl_salv_list_frame IMPLEMENTATION.
  METHOD top_html.
    result = html( iv_class  = `gg-salv-top-of-list`
                   io_screen = mo_top
                   io_print  = mo_top_print ).
  ENDMETHOD.

  METHOD end_html.
    result = html( iv_class  = `gg-salv-end-of-list`
                   io_screen = mo_end
                   io_print  = mo_end_print ).
  ENDMETHOD.

  METHOD html.
    IF io_screen IS BOUND.
      result = |<div class="{ iv_class }{ COND string( WHEN io_print IS BOUND THEN ` gg-screen-only` ) }">{ io_screen->render_html( ) }</div>|.
    ENDIF.
    IF io_print IS BOUND.
      result = |{ result }<div class="{ iv_class } gg-print-only">{ io_print->render_html( ) }</div>|.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

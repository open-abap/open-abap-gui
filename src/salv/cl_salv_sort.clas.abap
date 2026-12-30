CLASS cl_salv_sort DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_sorts.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        columnname TYPE lvc_fname
        sequence   TYPE i
        subtotal   TYPE abap_bool
        group      TYPE i
        obligatory TYPE abap_bool.

    METHODS get_columnname
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS get_sequence
      RETURNING
        VALUE(value) TYPE i.

    METHODS get_group
      RETURNING
        VALUE(value) TYPE i.

    METHODS is_obligatory
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_subtotalled
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_subtotal_compressed
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_group
      IMPORTING
        value TYPE i
      RAISING
        cx_salv_data_error.

    METHODS set_obligatory
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_sequence
      IMPORTING
        value TYPE i DEFAULT if_salv_c_sort=>sort_up
      RAISING
        cx_salv_data_error.

    METHODS set_subtotal
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true
      RAISING
        cx_salv_data_error.

* Compressing belongs to the whole list; see CL_SALV_SORTS.
    DATA mv_compressed TYPE abap_bool READ-ONLY.

  PRIVATE SECTION.
    DATA mv_columnname TYPE lvc_fname.
    DATA mv_sequence TYPE i.
    DATA mv_subtotal TYPE abap_bool.
    DATA mv_group TYPE i.
    DATA mv_obligatory TYPE abap_bool.
ENDCLASS.

CLASS cl_salv_sort IMPLEMENTATION.
  METHOD constructor.
    mv_columnname = columnname.
    mv_sequence = sequence.
    mv_subtotal = subtotal.
    mv_group = group.
    mv_obligatory = obligatory.
  ENDMETHOD.

  METHOD get_columnname.
    value = mv_columnname.
  ENDMETHOD.

  METHOD get_sequence.
    value = mv_sequence.
  ENDMETHOD.

  METHOD get_group.
    value = mv_group.
  ENDMETHOD.

  METHOD is_obligatory.
    value = mv_obligatory.
  ENDMETHOD.

  METHOD is_subtotalled.
    value = mv_subtotal.
  ENDMETHOD.

  METHOD is_subtotal_compressed.
    value = mv_compressed.
  ENDMETHOD.

  METHOD set_group.
    mv_group = value.
  ENDMETHOD.

  METHOD set_obligatory.
    mv_obligatory = value.
  ENDMETHOD.

  METHOD set_sequence.
    mv_sequence = value.
  ENDMETHOD.

  METHOD set_subtotal.
    mv_subtotal = value.
  ENDMETHOD.

ENDCLASS.

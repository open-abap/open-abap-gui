CLASS cl_salv_sorts DEFINITION PUBLIC.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        r_columns TYPE REF TO cl_salv_columns OPTIONAL.

    METHODS add_sort
      IMPORTING
        columnname   TYPE lvc_fname
        position     TYPE i OPTIONAL
        sequence     TYPE i DEFAULT if_salv_c_sort=>sort_up
        subtotal     TYPE abap_bool DEFAULT abap_false
        group        TYPE i DEFAULT if_salv_c_sort=>group_none
        obligatory   TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_sort
      RAISING
        cx_salv_not_found
        cx_salv_existing
        cx_salv_data_error.

    METHODS clear.

    METHODS get
      RETURNING
        VALUE(value) TYPE salv_t_sort_ref.

    METHODS get_compressed_subtotal
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS get_sort
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_sort
      RAISING
        cx_salv_not_found.

    METHODS is_group_active
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_sort_defined
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS remove_sort
      IMPORTING
        columnname TYPE lvc_fname
      RAISING
        cx_salv_not_found.

    METHODS set_compressed_subtotal
      IMPORTING
        value TYPE lvc_fname OPTIONAL.

    METHODS set_group_active
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_position
      IMPORTING
        columnname TYPE lvc_fname
        position   TYPE i OPTIONAL
      RAISING
        cx_salv_not_found.

  PRIVATE SECTION.
    DATA mo_columns TYPE REF TO cl_salv_columns.
    DATA mt_sorts TYPE salv_t_sort_ref.
    DATA mv_compressed_subtotal TYPE lvc_fname.
    DATA mv_group_active TYPE abap_bool.

    METHODS insert_at
      IMPORTING
        is_sort  TYPE salv_s_sort_ref
        position TYPE i.
ENDCLASS.

CLASS cl_salv_sorts IMPLEMENTATION.
  METHOD constructor.
    mo_columns = r_columns.
  ENDMETHOD.

  METHOD add_sort.
    IF columnname IS INITIAL.
      RAISE EXCEPTION TYPE cx_salv_data_error.
    ENDIF.
    IF mo_columns IS BOUND AND mo_columns->get_column_position( columnname ) = 0.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    IF line_exists( mt_sorts[ columnname = columnname ] ).
      RAISE EXCEPTION TYPE cx_salv_existing.
    ENDIF.
    value = NEW #( columnname = columnname
                   sequence   = sequence
                   subtotal   = subtotal
                   group      = group
                   obligatory = obligatory ).
    value->mv_compressed = xsdbool( columnname = mv_compressed_subtotal ).
    insert_at( is_sort  = VALUE #( columnname = columnname
                                   r_sort     = value )
               position = position ).
  ENDMETHOD.

  METHOD insert_at.
* Without a position the criterion goes last.
    IF position < 1 OR position > lines( mt_sorts ).
      APPEND is_sort TO mt_sorts.
    ELSE.
      INSERT is_sort INTO mt_sorts INDEX position.
    ENDIF.
  ENDMETHOD.

  METHOD clear.
    CLEAR mt_sorts.
    CLEAR mv_compressed_subtotal.
  ENDMETHOD.

  METHOD get.
    value = mt_sorts.
  ENDMETHOD.

  METHOD get_compressed_subtotal.
    value = mv_compressed_subtotal.
  ENDMETHOD.

  METHOD get_sort.
    READ TABLE mt_sorts INTO DATA(ls_sort) WITH KEY columnname = columnname.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    value = ls_sort-r_sort.
  ENDMETHOD.

  METHOD is_group_active.
    value = mv_group_active.
  ENDMETHOD.

  METHOD is_sort_defined.
    value = xsdbool( mt_sorts IS NOT INITIAL ).
  ENDMETHOD.

  METHOD remove_sort.
    DATA(lv_columnname) = columnname.
    DELETE mt_sorts WHERE columnname = lv_columnname.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD set_compressed_subtotal.
* The list opens with its groups closed down to the subtotals of the column.
    mv_compressed_subtotal = value.
    LOOP AT mt_sorts INTO DATA(ls_sort).
      ls_sort-r_sort->mv_compressed = xsdbool( ls_sort-columnname = value ).
    ENDLOOP.
  ENDMETHOD.

  METHOD set_group_active.
    mv_group_active = value.
  ENDMETHOD.

  METHOD set_position.
    DATA(lv_columnname) = columnname.
    READ TABLE mt_sorts INTO DATA(ls_sort) WITH KEY columnname = lv_columnname.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    DELETE mt_sorts WHERE columnname = lv_columnname.
    insert_at( is_sort  = ls_sort
               position = position ).
  ENDMETHOD.

ENDCLASS.

CLASS cl_salv_filters DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_table.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        r_columns TYPE REF TO cl_salv_columns.

    METHODS is_filter_allowed
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS set_filter_allowed
      IMPORTING
        columnname TYPE lvc_fname
        value      TYPE abap_bool DEFAULT abap_true
      RAISING
        cx_salv_not_found.


    METHODS clear.

    METHODS add_filter
      IMPORTING
        columnname   TYPE lvc_fname
        sign         TYPE salv_de_selopt_sign DEFAULT 'I'
        option       TYPE salv_de_selopt_option DEFAULT 'EQ'
        low          TYPE salv_de_selopt_low OPTIONAL
        high         TYPE salv_de_selopt_high OPTIONAL
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_filter
      RAISING
        cx_salv_not_found
        cx_salv_data_error
        cx_salv_existing.

    METHODS get
      RETURNING
        VALUE(value) TYPE salv_t_filter_ref.

    METHODS get_filter
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_filter
      RAISING
        cx_salv_not_found.

    METHODS is_filter_defined
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS remove_filter
      IMPORTING
        columnname TYPE lvc_fname
      RAISING
        cx_salv_not_found.

  PRIVATE SECTION.
    DATA mo_columns TYPE REF TO cl_salv_columns.
    DATA mt_not_allowed TYPE STANDARD TABLE OF lvc_fname WITH DEFAULT KEY.
    DATA mt_filters TYPE salv_t_filter_ref.

ENDCLASS.

CLASS cl_salv_filters IMPLEMENTATION.
  METHOD constructor.
    mo_columns = r_columns.
  ENDMETHOD.

  METHOD is_filter_allowed.
    value = xsdbool( NOT line_exists( mt_not_allowed[ table_line = columnname ] ) ).
  ENDMETHOD.

  METHOD set_filter_allowed.
    IF mo_columns IS BOUND.
      mo_columns->get_column_position( columnname ).
    ENDIF.
    DATA(lv_columnname) = columnname.
    DELETE mt_not_allowed WHERE table_line = lv_columnname.
    IF value = abap_false.
      APPEND lv_columnname TO mt_not_allowed.
      DELETE mt_filters WHERE columnname = lv_columnname.
    ENDIF.
  ENDMETHOD.


  METHOD add_filter.
    IF columnname IS INITIAL OR is_filter_allowed( columnname ) = abap_false.
      RAISE EXCEPTION TYPE cx_salv_data_error.
    ENDIF.
    IF mo_columns IS BOUND.
      mo_columns->get_column_position( columnname ).
    ENDIF.
    IF option IS INITIAL.
      RAISE EXCEPTION TYPE cx_salv_data_error.
    ENDIF.
    IF line_exists( mt_filters[ columnname = columnname ] ).
      RAISE EXCEPTION TYPE cx_salv_existing.
    ENDIF.
    value = NEW cl_salv_filter( columnname ).
    value->add_selopt( sign   = sign
                       option = option
                       low    = low
                       high   = high ).
    APPEND VALUE #( columnname = columnname
                    r_filter   = value ) TO mt_filters.
  ENDMETHOD.

  METHOD clear.
    CLEAR mt_filters.
  ENDMETHOD.

  METHOD get.
    value = mt_filters.
  ENDMETHOD.

  METHOD get_filter.
    READ TABLE mt_filters INTO DATA(ls_filter) WITH KEY columnname = columnname.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    value = ls_filter-r_filter.
  ENDMETHOD.

  METHOD is_filter_defined.
    value = xsdbool( mt_filters IS NOT INITIAL ).
  ENDMETHOD.

  METHOD remove_filter.
    IF NOT line_exists( mt_filters[ columnname = columnname ] ).
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    DELETE mt_filters WHERE columnname = columnname.
  ENDMETHOD.

ENDCLASS.

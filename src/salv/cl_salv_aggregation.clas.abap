CLASS cl_salv_aggregation DEFINITION PUBLIC.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        columnname  TYPE lvc_fname
        aggregation TYPE salv_de_aggregation
      RAISING
        cx_salv_data_error.

    METHODS clear.

    METHODS get
      RETURNING
        VALUE(value) TYPE salv_de_aggregation.

    METHODS get_columnname
      RETURNING
        VALUE(value) TYPE lvc_fname.

    METHODS set
      IMPORTING
        aggregation TYPE salv_de_aggregation DEFAULT if_salv_c_aggregation=>total
      RAISING
        cx_salv_data_error.

  PRIVATE SECTION.
    DATA mv_columnname TYPE lvc_fname.
    DATA mv_aggregation TYPE salv_de_aggregation.
ENDCLASS.

CLASS cl_salv_aggregation IMPLEMENTATION.
  METHOD constructor.
    mv_columnname = columnname.
    set( aggregation ).
  ENDMETHOD.

  METHOD clear.
    mv_aggregation = if_salv_c_aggregation=>none.
  ENDMETHOD.

  METHOD get.
    value = mv_aggregation.
  ENDMETHOD.

  METHOD get_columnname.
    value = mv_columnname.
  ENDMETHOD.

  METHOD set.
    IF aggregation < if_salv_c_aggregation=>none OR aggregation > if_salv_c_aggregation=>average.
      RAISE EXCEPTION TYPE cx_salv_data_error.
    ENDIF.
    mv_aggregation = aggregation.
  ENDMETHOD.

ENDCLASS.

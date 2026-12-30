CLASS cl_salv_aggregations DEFINITION PUBLIC GLOBAL FRIENDS cl_salv_tree cl_salv_table.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        r_columns TYPE REF TO cl_salv_columns.

    METHODS add_aggregation
      IMPORTING
        columnname   TYPE lvc_fname
        aggregation  TYPE salv_de_aggregation DEFAULT if_salv_c_aggregation=>total
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_aggregation
      RAISING
        cx_salv_data_error
        cx_salv_not_found
        cx_salv_existing.

    METHODS clear.

    METHODS get
      RETURNING
        VALUE(value) TYPE salv_t_aggregation.

    METHODS get_aggregation
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE REF TO cl_salv_aggregation
      RAISING
        cx_salv_not_found.

    METHODS is_aggregation_allowed
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_aggregation_before_items
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_aggregation_defined
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS is_numerical_aggregation_on
      RETURNING
        VALUE(value) TYPE abap_bool.

    METHODS remove_aggregation
      IMPORTING
        columnname TYPE lvc_fname
      RAISING
        cx_salv_not_found.

    METHODS set_aggregation_allowed
      IMPORTING
        columnname TYPE lvc_fname
        value      TYPE abap_bool DEFAULT abap_true
      RAISING
        cx_salv_not_found.

    METHODS set_aggregation_before_items
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

    METHODS set_numerical_aggregation
      IMPORTING
        value TYPE abap_bool DEFAULT abap_true.

  PRIVATE SECTION.
    DATA mo_columns TYPE REF TO cl_salv_columns.
    DATA mt_aggregations TYPE salv_t_aggregation.
    DATA mt_not_allowed TYPE STANDARD TABLE OF lvc_fname WITH DEFAULT KEY.
    DATA mv_before_items TYPE abap_bool.
    DATA mv_numerical_aggregation TYPE abap_bool.

* The DO_SUM code of the column's aggregation in an ALV field catalog.
    METHODS do_sum
      IMPORTING
        columnname   TYPE lvc_fname
      RETURNING
        VALUE(value) TYPE lvc_s_fcat-do_sum.

* Takes over the totals the user has set in the grid.
    METHODS adopt
      IMPORTING
        it_fieldcat TYPE lvc_t_fcat.
ENDCLASS.

CLASS cl_salv_aggregations IMPLEMENTATION.
  METHOD constructor.
    mo_columns = r_columns.
  ENDMETHOD.

  METHOD add_aggregation.
    IF columnname IS INITIAL OR is_aggregation_allowed( columnname ) = abap_false.
      RAISE EXCEPTION TYPE cx_salv_data_error.
    ENDIF.
    IF mo_columns IS BOUND.
      mo_columns->get_column_position( columnname ).
    ENDIF.
    IF line_exists( mt_aggregations[ columnname = columnname ] ).
      RAISE EXCEPTION TYPE cx_salv_existing.
    ENDIF.
    value = NEW #( columnname  = columnname
                   aggregation = aggregation ).
    APPEND VALUE #( columnname    = columnname
                    r_aggregation = value ) TO mt_aggregations.
  ENDMETHOD.

  METHOD clear.
    CLEAR mt_aggregations.
  ENDMETHOD.

  METHOD get.
    value = mt_aggregations.
  ENDMETHOD.

  METHOD get_aggregation.
    READ TABLE mt_aggregations INTO DATA(ls_aggregation) WITH KEY columnname = columnname.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
    value = ls_aggregation-r_aggregation.
  ENDMETHOD.

  METHOD is_aggregation_allowed.
    value = xsdbool( NOT line_exists( mt_not_allowed[ table_line = columnname ] ) ).
  ENDMETHOD.

  METHOD is_aggregation_before_items.
    value = mv_before_items.
  ENDMETHOD.

  METHOD is_aggregation_defined.
    value = xsdbool( mt_aggregations IS NOT INITIAL ).
  ENDMETHOD.

  METHOD is_numerical_aggregation_on.
    value = mv_numerical_aggregation.
  ENDMETHOD.

  METHOD remove_aggregation.
    DATA(lv_columnname) = columnname.
    DELETE mt_aggregations WHERE columnname = lv_columnname.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_salv_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD set_aggregation_allowed.
    IF mo_columns IS BOUND.
      mo_columns->get_column_position( columnname ).
    ENDIF.
    DATA(lv_columnname) = columnname.
    DELETE mt_not_allowed WHERE table_line = lv_columnname.
    IF value = abap_false.
      APPEND lv_columnname TO mt_not_allowed.
      DELETE mt_aggregations WHERE columnname = lv_columnname.
    ENDIF.
  ENDMETHOD.

  METHOD set_aggregation_before_items.
    mv_before_items = value.
  ENDMETHOD.

  METHOD set_numerical_aggregation.
    mv_numerical_aggregation = value.
  ENDMETHOD.

  METHOD do_sum.
    READ TABLE mt_aggregations INTO DATA(ls_aggregation) WITH KEY columnname = columnname.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    value = SWITCH #( ls_aggregation-r_aggregation->get( )
      WHEN if_salv_c_aggregation=>total THEN 'X'
      WHEN if_salv_c_aggregation=>minimum THEN 'A'
      WHEN if_salv_c_aggregation=>maximum THEN 'B'
      WHEN if_salv_c_aggregation=>average THEN 'C' ).
  ENDMETHOD.

  METHOD adopt.
    CLEAR mt_aggregations.
    LOOP AT it_fieldcat INTO DATA(ls_fieldcat) WHERE do_sum IS NOT INITIAL.
      TRY.
          add_aggregation( columnname  = ls_fieldcat-fieldname
                           aggregation = SWITCH #( ls_fieldcat-do_sum
                             WHEN 'A' THEN if_salv_c_aggregation=>minimum
                             WHEN 'B' THEN if_salv_c_aggregation=>maximum
                             WHEN 'C' THEN if_salv_c_aggregation=>average
                             ELSE if_salv_c_aggregation=>total ) ).
        CATCH cx_salv_data_error cx_salv_not_found cx_salv_existing.
          CONTINUE.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS cl_salv_controller_metadata DEFINITION PUBLIC CREATE PUBLIC.
* Turns the object model of a SALV output into the structures of the ALV grid
* and of the function modules REUSE_ALV_*.
  PUBLIC SECTION.
    CLASS-METHODS get_lvc_fieldcatalog
      IMPORTING
        r_columns             TYPE REF TO cl_salv_columns_list
        r_aggregations        TYPE REF TO cl_salv_aggregations
      RETURNING
        VALUE(t_fieldcatalog) TYPE lvc_t_fcat.

    CLASS-METHODS get_slis_fieldcatalog
      IMPORTING
        r_columns             TYPE REF TO cl_salv_columns_list
        r_aggregations        TYPE REF TO cl_salv_aggregations OPTIONAL
        r_columns_slave       TYPE REF TO cl_salv_columns_list OPTIONAL
        r_aggregations_slave  TYPE REF TO cl_salv_aggregations OPTIONAL
      RETURNING
        VALUE(t_fieldcatalog) TYPE slis_t_fieldcat_alv.
ENDCLASS.

CLASS cl_salv_controller_metadata IMPLEMENTATION.
  METHOD get_lvc_fieldcatalog.
    DATA lo_columns TYPE REF TO cl_salv_columns.

    lo_columns = r_columns.
    IF lo_columns IS NOT BOUND OR lo_columns->mo_table IS NOT BOUND.
      RETURN.
    ENDIF.
    t_fieldcatalog = lo_columns->mo_table->field_catalog( ).
    IF r_aggregations IS NOT BOUND.
      LOOP AT t_fieldcatalog ASSIGNING FIELD-SYMBOL(<ls_field>).
        CLEAR <ls_field>-do_sum.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD get_slis_fieldcatalog.
    DATA lt_columns TYPE lvc_t_fcat.
    DATA ls_field TYPE slis_fieldcat_alv.

    lt_columns = get_lvc_fieldcatalog( r_columns      = r_columns
                                       r_aggregations = r_aggregations ).
    IF r_columns_slave IS BOUND.
      APPEND LINES OF get_lvc_fieldcatalog( r_columns      = r_columns_slave
                                            r_aggregations = r_aggregations_slave ) TO lt_columns.
    ENDIF.
    LOOP AT lt_columns INTO DATA(ls_column).
      CLEAR ls_field.
      MOVE-CORRESPONDING ls_column TO ls_field.
      ls_field-seltext_l = ls_column-scrtext_l.
      ls_field-seltext_m = ls_column-scrtext_m.
      ls_field-seltext_s = ls_column-scrtext_s.
      ls_field-reptext_ddic = ls_column-reptext.
      ls_field-ref_fieldname = ls_column-ref_field.
      ls_field-ref_tabname = ls_column-ref_table.
      APPEND ls_field TO t_fieldcatalog.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

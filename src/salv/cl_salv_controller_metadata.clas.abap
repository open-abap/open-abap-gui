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

    CLASS-METHODS get_lvc_filter
      IMPORTING
        r_filters       TYPE REF TO cl_salv_filters
      RETURNING
        VALUE(t_filter) TYPE lvc_t_filt.

    CLASS-METHODS get_lvc_sort
      IMPORTING
        r_sorts       TYPE REF TO cl_salv_sorts
      RETURNING
        VALUE(t_sort) TYPE lvc_t_sort.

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

  METHOD get_lvc_filter.
    IF r_filters IS NOT BOUND.
      RETURN.
    ENDIF.
    LOOP AT r_filters->get( ) INTO DATA(ls_filter).
      LOOP AT ls_filter-r_filter->get( ) INTO DATA(lo_selopt).
        APPEND VALUE #( fieldname = ls_filter-columnname
                        sign      = lo_selopt->get_sign( )
                        option    = lo_selopt->get_option( )
                        low       = lo_selopt->get_low( )
                        high      = lo_selopt->get_high( ) ) TO t_filter.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_lvc_sort.
    IF r_sorts IS NOT BOUND.
      RETURN.
    ENDIF.
* The sorts become the grid's sort criteria, with their subtotals.
    LOOP AT r_sorts->get( ) INTO DATA(ls_sort).
      APPEND VALUE #( spos       = sy-tabix
                      fieldname  = ls_sort-columnname
                      up         = xsdbool( ls_sort-r_sort->get_sequence( ) <> if_salv_c_sort=>sort_down )
                      down       = xsdbool( ls_sort-r_sort->get_sequence( ) = if_salv_c_sort=>sort_down )
                      subtot     = ls_sort-r_sort->is_subtotalled( )
                      comp       = ls_sort-r_sort->is_subtotal_compressed( )
                      obligatory = ls_sort-r_sort->is_obligatory( )
                      group      = SWITCH #( ls_sort-r_sort->get_group( )
                        WHEN if_salv_c_sort=>group_with_newpage THEN '*'
                        WHEN if_salv_c_sort=>group_with_underline THEN 'UL' ) ) TO t_sort.
    ENDLOOP.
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

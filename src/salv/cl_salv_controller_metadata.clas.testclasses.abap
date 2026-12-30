CLASS ltcl_metadata DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS filters_become_criteria FOR TESTING RAISING cx_static_check.
    METHODS sorts_become_criteria FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_metadata IMPLEMENTATION.
  METHOD filters_become_criteria.
    DATA(lo_filters) = NEW cl_salv_filters( ).
    cl_abap_unit_assert=>assert_initial( cl_salv_controller_metadata=>get_lvc_filter( lo_filters ) ).
    lo_filters->add_filter( columnname = 'CARRID'
                            low        = 'LH' ).
    DATA(lt_filter) = cl_salv_controller_metadata=>get_lvc_filter( lo_filters ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_filter )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = |{ lt_filter[ 1 ]-fieldname } { lt_filter[ 1 ]-sign }{ lt_filter[ 1 ]-option } { lt_filter[ 1 ]-low }|
                                        exp = `CARRID IEQ LH` ).
  ENDMETHOD.

  METHOD sorts_become_criteria.
    DATA(lo_sorts) = NEW cl_salv_sorts( ).
    lo_sorts->add_sort( columnname = 'CARRID'
                        sequence   = if_salv_c_sort=>sort_down ).
    DATA(lt_sort) = cl_salv_controller_metadata=>get_lvc_sort( lo_sorts ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_sort )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_sort[ 1 ]-down
                                        exp = abap_true ).
  ENDMETHOD.
ENDCLASS.

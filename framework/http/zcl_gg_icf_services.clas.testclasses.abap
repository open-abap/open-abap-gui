CLASS ltcl_icf_services DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS list
      RETURNING
        VALUE(rt_list) TYPE zcl_gg_icf_services=>ty_list.

    METHODS leaves_out_own_and_inactive FOR TESTING.
    METHODS none_when_served_elsewhere FOR TESTING.

ENDCLASS.

CLASS ltcl_icf_services IMPLEMENTATION.

  METHOD list.
    rt_list = VALUE #( ( url = `/sap/zapi/` docu = `An API` active = abap_true )
                       ( url = `/sap/ZGG_GUI/` docu = `The GUI` active = abap_true )
                       ( url = `/sap/zoff/` docu = `Inactive` active = abap_false ) ).
  ENDMETHOD.

  METHOD leaves_out_own_and_inactive.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_gg_icf_services=>others_in( it_list = list( )
                                            iv_base = `/sap/zgg_gui` )
      exp = VALUE zcl_gg_icf_services=>ty_services( ( url         = `/sap/zapi/`
                                                      description = `An API` ) ) ).
  ENDMETHOD.

  METHOD none_when_served_elsewhere.
    cl_abap_unit_assert=>assert_initial( zcl_gg_icf_services=>others_in( it_list = list( )
                                                                         iv_base = `/other` ) ).
    cl_abap_unit_assert=>assert_initial( zcl_gg_icf_services=>others( `` ) ).
  ENDMETHOD.

ENDCLASS.

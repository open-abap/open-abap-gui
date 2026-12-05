CLASS ltcl_custom_service DEFINITION INHERITING FROM cl_gos_service FINAL FOR TESTING.
  PUBLIC SECTION.
    DATA mv_executed TYPE abap_bool.
    METHODS execute REDEFINITION.
  PROTECTED SECTION.
    METHODS check_status REDEFINITION.
ENDCLASS.

CLASS ltcl_custom_service IMPLEMENTATION.
  METHOD execute.
    mv_executed = abap_true.
  ENDMETHOD.

  METHOD check_status.
    ep_icon = '@0J@'.
    IF is_object-objtype = 'BUS2032'.
      ep_status = mp_status_active.
    ELSE.
      ep_status = mp_status_invisible.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_gos_service DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mv_changed_status TYPE sgs_status.
    DATA mv_changed TYPE i.
    METHODS on_service_changed FOR EVENT service_changed OF cl_gos_service
      IMPORTING ep_status.
    METHODS default_status_active FOR TESTING.
    METHODS redefined_service FOR TESTING.
    METHODS update_raises_event FOR TESTING.
ENDCLASS.

CLASS ltcl_gos_service IMPLEMENTATION.
  METHOD on_service_changed.
    mv_changed = mv_changed + 1.
    mv_changed_status = ep_status.
  ENDMETHOD.

  METHOD default_status_active.
    DATA lv_status TYPE sgs_status.
    DATA(lo_service) = NEW cl_gos_service( ).
    lo_service->set_object( EXPORTING is_object = VALUE #( objtype = 'BUS2032'
                                                           objkey  = '0000004711' )
                            IMPORTING ep_status = lv_status ).
    cl_abap_unit_assert=>assert_equals( act = lv_status
                                        exp = cl_gos_service=>mp_status_active ).
  ENDMETHOD.

  METHOD redefined_service.
    DATA lv_status TYPE sgs_status.
    DATA lv_icon TYPE sgs_icon.
    DATA(lo_service) = NEW ltcl_custom_service( ).

    lo_service->set_object( EXPORTING is_lporb  = VALUE #( typeid = 'VBAK'
                                                           instid = '1' )
                            IMPORTING ep_icon   = lv_icon
                                      ep_status = lv_status ).
    cl_abap_unit_assert=>assert_equals( act = lv_status
                                        exp = cl_gos_service=>mp_status_invisible ).
    cl_abap_unit_assert=>assert_equals( act = lv_icon
                                        exp = '@0J@' ).

    lo_service->execute( EXCEPTIONS OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_true( lo_service->mv_executed ).
  ENDMETHOD.

  METHOD update_raises_event.
    DATA(lo_service) = NEW cl_gos_service( ).
    SET HANDLER on_service_changed FOR lo_service.
    lo_service->update_service( ip_status = cl_gos_service=>mp_status_inactive ).
    cl_abap_unit_assert=>assert_equals( act = mv_changed
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mv_changed_status
                                        exp = cl_gos_service=>mp_status_inactive ).
  ENDMETHOD.
ENDCLASS.

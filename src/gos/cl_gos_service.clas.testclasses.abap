CLASS ltcl_default_service DEFINITION INHERITING FROM cl_gos_service FINAL FOR TESTING.
  PUBLIC SECTION.
    METHODS execute REDEFINITION.
ENDCLASS.

CLASS ltcl_default_service IMPLEMENTATION.
  METHOD execute.
    RETURN.
  ENDMETHOD.
ENDCLASS.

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

CLASS ltcl_lporb_service DEFINITION INHERITING FROM cl_gos_service FINAL FOR TESTING.
  PUBLIC SECTION.
    DATA mv_typeid TYPE sibftypeid.
    DATA mv_instid TYPE sibfboriid.
    DATA mv_objtype_typeid TYPE sibftypeid.
    DATA mv_objtype_catid TYPE sibfcatid.
    METHODS execute REDEFINITION.
  PROTECTED SECTION.
    METHODS check_status REDEFINITION.
ENDCLASS.

CLASS ltcl_lporb_service IMPLEMENTATION.
  METHOD execute.
    RETURN.
  ENDMETHOD.

  METHOD check_status.
    DATA lv_objtype TYPE c LENGTH 34.
    mv_typeid = is_lporb-typeid.
    mv_instid = is_lporb-instid.
    mv_objtype_typeid = is_lporb-objtype-typeid.
    mv_objtype_catid = is_lporb-objtype-catid.
    lv_objtype = 'BUS2032'.
    lv_objtype+32 = 'BO'.
    IF is_lporb-objtype = lv_objtype.
      ep_status = mp_status_active.
    ELSE.
      ep_status = mp_status_invisible.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_multiple_service DEFINITION INHERITING FROM cl_gos_service FINAL FOR TESTING.
  PUBLIC SECTION.
    INTERFACES if_gos_service_multiple.
    METHODS execute REDEFINITION.
  PROTECTED SECTION.
    METHODS check_status REDEFINITION.
ENDCLASS.

CLASS ltcl_multiple_service IMPLEMENTATION.
  METHOD execute.
    RETURN.
  ENDMETHOD.

  METHOD check_status.
    ep_status = cl_gos_service=>mp_status_active.
    me->if_gos_service_multiple~gp_active = abap_true.
  ENDMETHOD.

  METHOD if_gos_service_multiple~execute_function.
    RETURN.
  ENDMETHOD.

  METHOD if_gos_service_multiple~get_function_list.
    RETURN.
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
    METHODS lporb_objtype_group FOR TESTING.
    METHODS multiple_service_active FOR TESTING.
ENDCLASS.

CLASS ltcl_gos_service IMPLEMENTATION.
  METHOD on_service_changed.
    mv_changed = mv_changed + 1.
    mv_changed_status = ep_status.
  ENDMETHOD.

  METHOD default_status_active.
    DATA lv_status TYPE sgs_status.
    DATA(lo_service) = NEW ltcl_default_service( ).
    lo_service->set_object(
      EXPORTING
        ip_default_attribute = VALUE #( )
        is_lporb             = VALUE #( instid = '0000004711' typeid = 'BUS2032' catid = 'BO' )
      IMPORTING
        ep_status            = lv_status ).
    cl_abap_unit_assert=>assert_equals( act = lv_status
                                        exp = cl_gos_service=>mp_status_active ).
  ENDMETHOD.

  METHOD redefined_service.
    DATA lv_status TYPE sgs_status.
    DATA lv_icon TYPE sgs_icon.
    DATA(lo_service) = NEW ltcl_custom_service( ).

    lo_service->set_object(
      EXPORTING
        ip_default_attribute = VALUE #( )
        is_lporb             = VALUE #( typeid = 'VBAK' instid = '1' )
      IMPORTING
        ep_icon              = lv_icon
        ep_status            = lv_status ).
    cl_abap_unit_assert=>assert_equals( act = lv_status
                                        exp = cl_gos_service=>mp_status_invisible ).
    cl_abap_unit_assert=>assert_equals( act = lv_icon
                                        exp = '@0J@' ).

    lo_service->execute( EXCEPTIONS OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_true( lo_service->mv_executed ).
  ENDMETHOD.

  METHOD update_raises_event.
    DATA(lo_service) = NEW ltcl_default_service( ).
    SET HANDLER on_service_changed FOR lo_service.
    lo_service->update_service( ip_event  = 1
                                ip_icon   = '@0J@'
                                ip_status = cl_gos_service=>mp_status_inactive ).
    cl_abap_unit_assert=>assert_equals( act = mv_changed
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mv_changed_status
                                        exp = cl_gos_service=>mp_status_inactive ).
  ENDMETHOD.

  METHOD lporb_objtype_group.
    DATA lv_status TYPE sgs_status.
    DATA(lo_service) = NEW ltcl_lporb_service( ).

    lo_service->set_object(
      EXPORTING
        ip_default_attribute = VALUE #( )
        is_lporb             = VALUE #( instid = '0000004711' typeid = 'BUS2032' catid = 'BO' )
      IMPORTING
        ep_status            = lv_status ).
    cl_abap_unit_assert=>assert_equals( act = lo_service->mv_typeid
                                        exp = 'BUS2032' ).
    cl_abap_unit_assert=>assert_equals( act = lo_service->mv_instid
                                        exp = '0000004711' ).
    cl_abap_unit_assert=>assert_equals( act = lo_service->mv_objtype_typeid
                                        exp = 'BUS2032' ).
    cl_abap_unit_assert=>assert_equals( act = lo_service->mv_objtype_catid
                                        exp = 'BO' ).
    cl_abap_unit_assert=>assert_equals( act = lv_status
                                        exp = cl_gos_service=>mp_status_active ).
  ENDMETHOD.

  METHOD multiple_service_active.
    DATA lv_status TYPE sgs_status.
    DATA(lo_service) = NEW ltcl_multiple_service( ).

    lo_service->set_object(
      EXPORTING
        ip_default_attribute = VALUE #( )
        is_lporb             = VALUE #( instid = '0000004711' typeid = 'BUS2032' catid = 'BO' )
      IMPORTING
        ep_status            = lv_status ).
    cl_abap_unit_assert=>assert_equals( act = lv_status
                                        exp = cl_gos_service=>mp_status_active ).
    cl_abap_unit_assert=>assert_true( lo_service->if_gos_service_multiple~gp_active ).
  ENDMETHOD.
ENDCLASS.

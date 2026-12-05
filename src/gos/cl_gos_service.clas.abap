CLASS cl_gos_service DEFINITION PUBLIC.
  PUBLIC SECTION.

    CONSTANTS mp_mode_read TYPE sgs_rwmod VALUE 'D'.
    CONSTANTS mp_mode_write TYPE sgs_rwmod VALUE 'E'.
    CONSTANTS mp_status_active TYPE sgs_status VALUE 0.
    CONSTANTS mp_status_inactive TYPE sgs_status VALUE 1.
    CONSTANTS mp_status_invisible TYPE sgs_status VALUE 2.

    DATA gp_changed TYPE sgs_commit.
    DATA gp_titlebar TYPE sytitle.

    EVENTS commit_required.
    EVENTS service_changed
      EXPORTING
        VALUE(eo_service) TYPE REF TO cl_gos_service
        VALUE(ep_icon)    TYPE sgs_icon
        VALUE(ep_status)  TYPE sgs_status.
    EVENTS service_succeeded
      EXPORTING
        VALUE(eo_service) TYPE REF TO object.

    METHODS constructor.

    METHODS set_object
      IMPORTING
        io_model             TYPE REF TO cl_gos_toolbox_model OPTIONAL
        ip_cmode             TYPE sgs_cmode OPTIONAL
        ip_default_attribute TYPE swc_value OPTIONAL
        ip_mode              TYPE sgs_rwmod DEFAULT mp_mode_write
        is_lporb             TYPE sibflporb OPTIONAL
        is_object            TYPE borident OPTIONAL
      EXPORTING
        ep_icon              TYPE sgs_icon
        ep_status            TYPE sgs_status.

    METHODS execute
      IMPORTING
        io_container TYPE REF TO cl_gui_container OPTIONAL
      EXCEPTIONS
        container_ignored
        execution_failed.

    METHODS execute_its
      IMPORTING
        ip_frontend TYPE string DEFAULT 'ITS'
      EXCEPTIONS
        execution_failed.

    METHODS update_service
      IMPORTING
        ip_event  TYPE i OPTIONAL
        ip_icon   TYPE sgs_icon OPTIONAL
        ip_status TYPE sgs_status OPTIONAL.

    METHODS on_service_succeeded
      FOR EVENT service_succeeded OF cl_gos_service
      IMPORTING
        eo_service.

  PROTECTED SECTION.
    DATA go_model TYPE REF TO cl_gos_toolbox_model.
    DATA gp_cmode TYPE sgs_cmode.
    DATA gp_def_attrib TYPE swc_value.
    DATA gp_mode TYPE sgs_rwmod.
    DATA gp_status TYPE sgs_status VALUE 0.
    DATA gs_lporb TYPE sibflporb.
    DATA gs_object TYPE borident.

    METHODS check_status
      IMPORTING
        is_lporb  TYPE sibflporb
        is_object TYPE borident
      EXPORTING
        ep_icon   TYPE sgs_icon
        ep_status TYPE sgs_status.

    METHODS get_default_attribute
      EXPORTING
        ep_def_attribute TYPE swo_verb.

  PRIVATE SECTION.
ENDCLASS.

CLASS cl_gos_service IMPLEMENTATION.

  METHOD constructor.
    gp_status = mp_status_active.
  ENDMETHOD.

  METHOD set_object.
    go_model = io_model.
    gp_cmode = ip_cmode.
    gp_def_attrib = ip_default_attribute.
    gp_mode = ip_mode.
    gs_lporb = is_lporb.
    gs_object = is_object.
    IF gs_object IS INITIAL AND gs_lporb IS NOT INITIAL.
      gs_object-objkey = gs_lporb-instid.
      gs_object-objtype = gs_lporb-typeid.
    ELSEIF gs_lporb IS INITIAL AND gs_object IS NOT INITIAL.
      gs_lporb-instid = gs_object-objkey.
      gs_lporb-typeid = gs_object-objtype.
      gs_lporb-catid = 'BO'.
    ENDIF.

    check_status(
      EXPORTING
        is_lporb  = gs_lporb
        is_object = gs_object
      IMPORTING
        ep_icon   = ep_icon
        ep_status = ep_status ).
    gp_status = ep_status.
  ENDMETHOD.

  METHOD execute.
    " Redefined by the concrete services
    RETURN.
  ENDMETHOD.

  METHOD execute_its.
    RAISE execution_failed.
  ENDMETHOD.

  METHOD update_service.
    gp_status = ip_status.
    RAISE EVENT service_changed
      EXPORTING
        eo_service = me
        ep_icon    = ip_icon
        ep_status  = ip_status.
  ENDMETHOD.

  METHOD on_service_succeeded.
    RETURN.
  ENDMETHOD.

  METHOD check_status.
    CLEAR ep_icon.
    ep_status = mp_status_active.
  ENDMETHOD.

  METHOD get_default_attribute.
    ep_def_attribute = gp_def_attrib.
  ENDMETHOD.

ENDCLASS.

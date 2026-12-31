REPORT zgg_ex_275.

* A service of the generic object services tells its toolbox when its state
* changes. The graphic controls of the older GUI report that they do not run.
CLASS lcl_service DEFINITION INHERITING FROM cl_gos_service.
  PUBLIC SECTION.
    METHODS execute REDEFINITION.

  PROTECTED SECTION.
    METHODS check_status REDEFINITION.
ENDCLASS.

CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS service.
    METHODS lock.
    METHODS web.
    METHODS chart.
    METHODS proxy.
    METHODS drag.

  PRIVATE SECTION.
    DATA mo_service TYPE REF TO lcl_service.
    DATA mv_changed TYPE string.

    METHODS on_changed FOR EVENT service_changed OF cl_gos_service
      IMPORTING ep_icon ep_status.
ENDCLASS.

DATA go_model TYPE REF TO lcl_model.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_model IS INITIAL.
    go_model = NEW #( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'SERVICE'.
      go_model->service( ).
    WHEN 'LOCK'.
      go_model->lock( ).
    WHEN 'WEB'.
      go_model->web( ).
    WHEN 'CHART'.
      go_model->chart( ).
    WHEN 'PROXY'.
      go_model->proxy( ).
    WHEN 'DRAG'.
      go_model->drag( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_service IMPLEMENTATION.
  METHOD execute.
* The program only shows the state of the service, it never runs it.
    RETURN.
  ENDMETHOD.

  METHOD check_status.
* Only an object with a key has the service.
    ep_icon = icon_attachment.
    ep_status = COND #( WHEN is_object-objkey IS INITIAL THEN mp_status_inactive ELSE mp_status_active ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_service = NEW #( ).
    SET HANDLER on_changed FOR mo_service.
    gv_state = 'Ready'.
  ENDMETHOD.

  METHOD service.
    DATA lv_status TYPE sgs_status.

    mo_service->set_object(
      EXPORTING
        ip_default_attribute = VALUE #( )
        is_lporb             = VALUE #( typeid = 'BUS2032' catid = 'BO' )
        is_object            = VALUE #( objtype = 'BUS2032' )
      IMPORTING
        ep_status            = lv_status ).
    gv_state = |Without a key: { CONV i( lv_status ) }|.
    mo_service->set_object(
      EXPORTING
        ip_default_attribute = VALUE #( )
        is_lporb             = VALUE #( instid = '4711' typeid = 'BUS2032' catid = 'BO' )
        is_object            = VALUE #( objtype = 'BUS2032' objkey = '4711' )
      IMPORTING
        ep_status            = lv_status ).
    gv_state = |{ gv_state }, with a key: { CONV i( lv_status ) }|.
  ENDMETHOD.

  METHOD lock.
    mo_service->update_service( ip_event  = 1
                                ip_icon   = CONV #( icon_locked )
                                ip_status = cl_gos_service=>mp_status_inactive ).
    gv_state = mv_changed.
  ENDMETHOD.

  METHOD on_changed.
    mv_changed = |Status { CONV i( ep_status ) }, { COND string( WHEN ep_icon = icon_locked THEN `locked` ELSE `free` ) }|.
  ENDMETHOD.

  METHOD web.
    mo_service->execute_its(
      EXCEPTIONS
        execution_failed = 1 ).
    gv_state = COND string( WHEN sy-subrc = 1 THEN `The service does not run in a browser` ELSE `The service ran` ).
  ENDMETHOD.

  METHOD chart.
    DATA lv_command TYPE net_graph-gr_mes.
    DATA lv_handle TYPE cntl_handle.

    DATA(lo_chart) = NEW cl_gui_barchart( parent = NEW cl_gui_custom_container( container_name = 'CC_CHART' ) ).
    lo_chart->graphic_pbo( status_text = 'Plan' ).
    lo_chart->graphic_pai( IMPORTING graph_cmd = lv_command ).
    lo_chart->get_control_handle( IMPORTING control_handle = lv_handle ).
    gv_state = COND string( WHEN lv_command IS INITIAL AND lv_handle IS INITIAL THEN `The chart has no command` ELSE `The chart answered` ).
    lo_chart->free( ).
  ENDMETHOD.

  METHOD proxy.
    DATA lv_return TYPE symsgno.

    DATA(lo_proxy) = NEW cl_gui_gp_pres( ).
    lo_proxy->set_dc_names(
      EXPORTING
        obj_id = 'SALES'
        dim1   = 'YEAR'
        dim2   = 'REGION'
      IMPORTING
        retval = lv_return ).
    gv_state = |The proxy returned { lv_return }|.
    lo_proxy->free( ).
  ENDMETHOD.

  METHOD drag.
    DATA lv_source TYPE c LENGTH 1.
    DATA lv_target TYPE c LENGTH 1.

    DATA(lo_flavors) = NEW cl_dragdrop( ).
    lo_flavors->add( flavor     = 'LINE'
                     dragsrc    = abap_true
                     droptarget = abap_false ).
    lo_flavors->add( flavor     = 'FILE'
                     dragsrc    = abap_false
                     droptarget = abap_true ).
    lo_flavors->get(
      EXPORTING
        flavor    = 'LINE'
      IMPORTING
        isdragsrc = lv_source ).
    lo_flavors->get(
      EXPORTING
        flavor       = 'FILE'
      IMPORTING
        isdroptarget = lv_target ).
    DATA(lo_object) = NEW cl_dragdropobject( ).
    lo_object->abort( ).
    gv_state = |LINE drags: { lv_source }, FILE drops: { lv_target }, state { lo_object->state }|.
  ENDMETHOD.
ENDCLASS.

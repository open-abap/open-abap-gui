* A request and its response, as the ICF layer hands them to the handler:
* header fields, form fields and a body.
CLASS ltcl_entity DEFINITION FINAL FOR TESTING.

  PUBLIC SECTION.
    INTERFACES if_http_request PARTIALLY IMPLEMENTED.
    INTERFACES if_http_response PARTIALLY IMPLEMENTED.

    DATA mt_headers TYPE tihttpnvp.
    DATA mt_fields TYPE tihttpnvp.
    DATA mv_method TYPE string.
    DATA mv_cdata TYPE string.
    DATA mv_status TYPE i.
    DATA mv_reason TYPE string.

ENDCLASS.

CLASS ltcl_entity IMPLEMENTATION.

  METHOD if_http_entity~get_header_field.
    READ TABLE mt_headers INTO DATA(ls_header) WITH KEY name = to_lower( name ).
    IF sy-subrc = 0.
      value = ls_header-value.
    ENDIF.
  ENDMETHOD.

  METHOD if_http_entity~set_header_field.
    DELETE mt_headers WHERE name = to_lower( name ).
    INSERT VALUE #( name  = to_lower( name )
                    value = value ) INTO TABLE mt_headers.
  ENDMETHOD.

  METHOD if_http_entity~get_form_fields_cs.
    fields = mt_fields.
  ENDMETHOD.

  METHOD if_http_entity~get_cdata.
    data = mv_cdata.
  ENDMETHOD.

  METHOD if_http_entity~set_cdata.
    mv_cdata = data.
  ENDMETHOD.

  METHOD if_http_request~get_method.
    method = mv_method.
  ENDMETHOD.

  METHOD if_http_response~set_status.
    mv_status = code.
    mv_reason = reason.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_server DEFINITION FINAL FOR TESTING.

  PUBLIC SECTION.
    INTERFACES if_http_server PARTIALLY IMPLEMENTED.

    DATA mv_stateful TYPE i VALUE -1.

ENDCLASS.

CLASS ltcl_server IMPLEMENTATION.

  METHOD if_http_server~set_session_stateful.
    mv_stateful = stateful.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_handler DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mo_request TYPE REF TO ltcl_entity.
    DATA mo_response TYPE REF TO ltcl_entity.
    DATA mo_server TYPE REF TO ltcl_server.

    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS teardown.
    METHODS run.

    METHODS request_reaches_the_router FOR TESTING.
    METHODS response_comes_back FOR TESTING.
    METHODS session_is_stateful FOR TESTING.

ENDCLASS.

CLASS ltcl_handler IMPLEMENTATION.

  METHOD class_teardown.
    zcl_gg_http_router=>shutdown( ).
  ENDMETHOD.

  METHOD setup.
    mo_request = NEW #( ).
    mo_response = NEW #( ).
    mo_server = NEW #( ).
    mo_server->if_http_server~request = mo_request.
    mo_server->if_http_server~response = mo_response.
  ENDMETHOD.

  METHOD teardown.
    zcl_gg_host_windows=>clear( ).
    zcl_gg_host_runtime=>restore_gui_state( ).
  ENDMETHOD.

  METHOD run.
    NEW zcl_gg_http_handler( )->if_http_extension~handle_request( mo_server ).
  ENDMETHOD.

* The method, the ~ header fields and the form fields reach the router: below
* a node, a transaction named in a form field starts and posts below the node.
  METHOD request_reaches_the_router.
    mo_request->mv_method = 'GET'.
    mo_request->mt_fields = VALUE #( ( name = 'tcode' value = 'ZGG_EX_001' ) ).
    mo_request->mt_headers = VALUE #(
      ( name = '~path' value = '/mount/gui/transaction' )
      ( name = '~path_info' value = '/transaction' )
      ( name = '~request_uri' value = '/mount/gui/transaction?tcode=ZGG_EX_001' )
      ( name = 'x-gg-window' value = zcl_gg_host_windows=>c_new_window ) ).
    run( ).

    cl_abap_unit_assert=>assert_equals( act = mo_response->mv_status
                                        exp = 200 ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( mo_response->mv_cdata CS 'action="/mount/gui/dispatch"' ) ).
  ENDMETHOD.

* Status, reason, header fields and body come back into the ICF response.
  METHOD response_comes_back.
    mo_request->mv_method = 'GET'.
    mo_request->mt_headers = VALUE #(
      ( name = '~path' value = '/' )
      ( name = '~request_uri' value = '/' )
      ( name = 'x-gg-window' value = zcl_gg_host_windows=>c_new_window ) ).
    run( ).

    cl_abap_unit_assert=>assert_equals( act = mo_response->mv_status
                                        exp = 200 ).
    cl_abap_unit_assert=>assert_equals( act = mo_response->mv_reason
                                        exp = 'OK' ).
    cl_abap_unit_assert=>assert_equals( act = mo_response->if_http_entity~get_header_field( 'content-type' )
                                        exp = 'text/html; charset=utf-8' ).
    cl_abap_unit_assert=>assert_not_initial( mo_response->if_http_entity~get_header_field( 'x-gg-window' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( mo_response->mv_cdata CS '<html' ) ).
  ENDMETHOD.

* The GUI state of a request must still be there for the next one, so every
* request asks for a stateful session.
  METHOD session_is_stateful.
    mo_request->mv_method = 'GET'.
    mo_request->mt_headers = VALUE #( ( name = '~path' value = '/' ) ( name = '~request_uri' value = '/' ) ).
    run( ).

    cl_abap_unit_assert=>assert_equals( act = mo_server->mv_stateful
                                        exp = if_http_server=>co_enabled ).
  ENDMETHOD.

ENDCLASS.

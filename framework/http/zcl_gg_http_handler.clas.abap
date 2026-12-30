* The ICF handler on premise: it copies the request into zcl_gg_http_router
* and the router's response back.
CLASS zcl_gg_http_handler DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_http_extension.
ENDCLASS.

CLASS zcl_gg_http_handler IMPLEMENTATION.

  METHOD if_http_extension~handle_request.
    DATA ls_request TYPE zcl_gg_http_router=>ty_request.
    DATA lt_fields TYPE tihttpnvp.

* GUI sessions, the programs running in them and their controls are static
* state (decision 10). On a system that state lasts only as long as the ICF
* session, so the session is stateful; a host that runs in one process keeps
* it anyway.
    server->set_session_stateful( ).

    ls_request-method = server->request->get_method( ).
    ls_request-body = server->request->get_cdata( ).
* The router keeps its own table type, with another key than the ICF one.
    server->request->get_form_fields_cs( CHANGING fields = lt_fields ).
    ls_request-fields = lt_fields.
    LOOP AT zcl_gg_http_router=>headers( ) INTO DATA(lv_name).
      APPEND VALUE #( name  = lv_name
                      value = server->request->get_header_field( lv_name ) ) TO ls_request-headers.
    ENDLOOP.

    DATA(ls_response) = zcl_gg_http_router=>handle( ls_request ).

    server->response->set_status( code   = ls_response-status
                                  reason = ls_response-reason ).
    LOOP AT ls_response-headers INTO DATA(ls_header).
      server->response->set_header_field( name  = ls_header-name
                                          value = ls_header-value ).
    ENDLOOP.
    server->response->set_cdata( ls_response-body ).
  ENDMETHOD.

ENDCLASS.

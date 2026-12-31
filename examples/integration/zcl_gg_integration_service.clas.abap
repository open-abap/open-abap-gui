* An ICF service beside the GUI, for the session shell to open. Its page shows
* the path it was asked for, below the node.
CLASS zcl_gg_integration_service DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_http_extension.
ENDCLASS.

CLASS zcl_gg_integration_service IMPLEMENTATION.

  METHOD if_http_extension~handle_request.
    DATA(lv_path) = server->request->get_header_field( '~path_info' ).
    DATA(lv_node) = server->request->get_header_field( '~script_name' ).
    server->response->set_status( code   = 200
                                  reason = 'OK' ).
    server->response->set_header_field( name  = 'content-type'
                                        value = 'text/html; charset=utf-8' ).
    server->response->set_cdata( |<!doctype html><html lang="en"><title>Service</title><h1>Integration service</h1>|
      && |<p id="path">{ cl_http_utility=>escape_html( lv_path ) }</p>|
      && |<a href="{ cl_http_utility=>escape_html( lv_node ) }/next">Next page</a></html>| ).
  ENDMETHOD.

ENDCLASS.

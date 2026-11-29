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

  METHOD if_http_entity~set_content_type.
    if_http_entity~set_header_field( name  = 'content-type'
                                     value = content_type ).
  ENDMETHOD.

  METHOD if_http_request~get_method.
    method = mv_method.
  ENDMETHOD.

  METHOD if_http_response~set_status.
    mv_status = code.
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

CLASS ltcl_mount DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CONSTANTS c_base TYPE string VALUE '/mount/gui'.

    DATA mo_request TYPE REF TO ltcl_entity.
    DATA mo_response TYPE REF TO ltcl_entity.
    DATA mo_server TYPE REF TO ltcl_server.

    CLASS-METHODS class_teardown.
    METHODS teardown.
    METHODS run
      IMPORTING
        iv_method      TYPE string DEFAULT 'GET'
        iv_path        TYPE string
        iv_info        TYPE string OPTIONAL
        iv_script      TYPE string OPTIONAL
        iv_query       TYPE string OPTIONAL
        iv_uri         TYPE string OPTIONAL
        iv_window      TYPE string OPTIONAL
        it_fields      TYPE tihttpnvp OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

    METHODS shell_at_the_root FOR TESTING.
    METHODS shell_without_path_info FOR TESTING.
    METHODS shell_below_a_mount FOR TESTING.
    METHODS workbench_below_a_mount FOR TESTING.
    METHODS transaction_below_a_mount FOR TESTING.
    METHODS unsafe_mount_is_not_echoed FOR TESTING.
    METHODS mount_of_another_host FOR TESTING.
    METHODS shell_at_a_node FOR TESTING.
    METHODS shell_with_a_logon_query FOR TESTING.
    METHODS query_of_its_own_is_no_shell FOR TESTING.
    METHODS bare_query_is_no_shell FOR TESTING.
    METHODS transaction_below_a_node FOR TESTING.
    METHODS command_error_keeps_screen FOR TESTING.
    METHODS session_is_stateful FOR TESTING.

ENDCLASS.

CLASS ltcl_mount IMPLEMENTATION.

  METHOD class_teardown.
    zcl_gg_http_handler=>shutdown( ).
  ENDMETHOD.

  METHOD teardown.
    zcl_gg_host_windows=>clear( ).
    zcl_gg_host_runtime=>restore_gui_state( ).
  ENDMETHOD.

* One request through the handler: ~path is the whole path, ~path_info the
* part below the service's node, as the ICF layer sets them.
  METHOD run.
    mo_request = NEW #( ).
    mo_response = NEW #( ).
    mo_request->mv_method = iv_method.
    mo_request->mt_fields = it_fields.
    mo_request->if_http_entity~set_header_field( name  = '~path'
                                                 value = iv_path ).
    IF iv_info IS SUPPLIED.
      mo_request->if_http_entity~set_header_field( name  = '~path_info'
                                                   value = iv_info ).
    ENDIF.
    IF iv_script IS SUPPLIED.
      mo_request->if_http_entity~set_header_field( name  = '~script_name'
                                                   value = iv_script ).
    ENDIF.
    mo_request->if_http_entity~set_header_field(
      name  = '~request_uri'
      value = COND string( WHEN iv_uri IS SUPPLIED THEN iv_uri
                           ELSE iv_path && COND string( WHEN iv_query IS NOT INITIAL THEN |?{ iv_query }| ) ) ).
    IF iv_window IS NOT INITIAL.
      mo_request->if_http_entity~set_header_field( name  = 'x-gg-window'
                                                   value = iv_window ).
    ENDIF.

    mo_server = NEW #( ).
    mo_server->if_http_server~request = mo_request.
    mo_server->if_http_server~response = mo_response.
    NEW zcl_gg_http_handler( )->if_http_extension~handle_request( mo_server ).
    rv_html = mo_response->mv_cdata.
  ENDMETHOD.

* At the root of the server the shell asks for the routes as it always has.
  METHOD shell_at_the_root.
    DATA(lv_html) = run( iv_path = '/'
                         iv_info = '/' ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'var BASE = "";' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS c_base ) ).
  ENDMETHOD.

* A host that sets no ~path_info routes on ~path, as before.
  METHOD shell_without_path_info.
    DATA(lv_html) = run( iv_path = '/' ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'var BASE = "";' ) ).
  ENDMETHOD.

* Below a node the handler routes on ~path_info, and the shell's own requests
* go to the node, read from the request.
  METHOD shell_below_a_mount.
    DATA(lv_html) = run( iv_path = |{ c_base }/|
                         iv_info = '/' ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |var BASE = "{ c_base }";| ) ).
  ENDMETHOD.

  METHOD workbench_below_a_mount.
    DATA(lv_html) = run( iv_path   = |{ c_base }/|
                         iv_info   = '/'
                         iv_window = zcl_gg_host_windows=>c_new_window ).

    cl_abap_unit_assert=>assert_equals( act = mo_response->mv_status
                                        exp = 200 ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |href="{ c_base }/transaction?tcode=| ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |action="{ c_base }/transaction"| ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'href="/transaction' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'action="/transaction"' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'action="/dispatch"' ) ).
  ENDMETHOD.

* A transaction started below the node posts its screen back below the node.
  METHOD transaction_below_a_mount.
    DATA(lv_html) = run( iv_path   = |{ c_base }/transaction|
                         iv_info   = '/transaction'
                         iv_query  = 'tcode=ZGG_EX_001'
                         iv_window = zcl_gg_host_windows=>c_new_window
                         it_fields = VALUE #( ( name = 'tcode' value = 'ZGG_EX_001' ) ) ).

    cl_abap_unit_assert=>assert_equals( act = mo_response->mv_status
                                        exp = 200 ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |action="{ c_base }/dispatch"| ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'action="/dispatch"' ) ).
  ENDMETHOD.

* A mount that is not a plain URL path is not written into a page or a script.
  METHOD unsafe_mount_is_not_echoed.
    DATA(lv_html) = run( iv_path = '/x"y/'
                         iv_info = '/' ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'var BASE = "";' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'x"y' ) ).
  ENDMETHOD.

* On a system the node itself has an empty ~path_info, and ~script_name is
* the node, with or without the slash after it.
  METHOD shell_at_a_node.
    DATA(lv_html) = run( iv_path   = c_base
                         iv_info   = ``
                         iv_script = c_base ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |var BASE = "{ c_base }";| ) ).

    lv_html = run( iv_path   = |{ c_base }/|
                   iv_info   = ``
                   iv_script = c_base ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |var BASE = "{ c_base }";| ) ).
  ENDMETHOD.

* A logon adds sap-client and the like to the address; it is still the shell.
  METHOD shell_with_a_logon_query.
    DATA(lv_html) = run( iv_path   = |{ c_base }/|
                         iv_info   = ``
                         iv_script = c_base
                         iv_query  = 'sap-client=001&sap-language=EN' ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
  ENDMETHOD.

  METHOD query_of_its_own_is_no_shell.
    DATA(lv_html) = run( iv_path  = '/'
                         iv_info  = '/'
                         iv_query = 'sap-client=001&x=1' ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
  ENDMETHOD.

* A browser sends a bare ? for the workbench's empty GET form outside the shell.
  METHOD bare_query_is_no_shell.
    DATA(lv_html) = run( iv_path   = |{ c_base }/|
                         iv_info   = ``
                         iv_script = c_base
                         iv_uri    = |{ c_base }/?| ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
  ENDMETHOD.

  METHOD transaction_below_a_node.
    DATA(lv_html) = run( iv_path   = |{ c_base }/transaction|
                         iv_info   = '/transaction'
                         iv_script = c_base
                         iv_query  = 'tcode=ZGG_EX_001&sap-client=001'
                         iv_window = zcl_gg_host_windows=>c_new_window
                         it_fields = VALUE #( ( name = 'tcode' value = 'ZGG_EX_001' ) ) ).

    cl_abap_unit_assert=>assert_equals( act = mo_response->mv_status
                                        exp = 200 ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |action="{ c_base }/dispatch"| ) ).
  ENDMETHOD.

* A command the command field cannot carry out answers with the running
* program's page and the error in the status bar, not with the workbench.
  METHOD command_error_keeps_screen.
    DATA lv_window TYPE string.
    DATA lv_session TYPE string.
    DATA lv_page TYPE string.
    DATA lv_command TYPE string.

    DATA(lv_html) = run( iv_path   = '/transaction'
                         iv_info   = '/transaction'
                         iv_query  = 'tcode=ZGG_EX_001'
                         iv_window = zcl_gg_host_windows=>c_new_window
                         it_fields = VALUE #( ( name = 'tcode' value = 'ZGG_EX_001' ) ) ).
    lv_window = mo_response->if_http_entity~get_header_field( 'x-gg-window' ).
    FIND FIRST OCCURRENCE OF REGEX 'data-session-id="([^"]+)"' IN lv_html SUBMATCHES lv_session.
    FIND FIRST OCCURRENCE OF REGEX 'data-page-id="([^"]+)"' IN lv_html SUBMATCHES lv_page.
    cl_abap_unit_assert=>assert_not_initial( lv_session ).

    LOOP AT VALUE string_table( ( `/xyz` ) ( `/nNOPE` ) ) INTO lv_command.
      lv_html = run( iv_method = 'POST'
                     iv_path   = '/transaction'
                     iv_info   = '/transaction'
                     iv_window = lv_window
                     it_fields = VALUE #( ( name = 'command' value = lv_command )
                                          ( name = 'session_id' value = lv_session )
                                          ( name = 'page_id' value = lv_page ) ) ).
      cl_abap_unit_assert=>assert_equals( act = mo_response->mv_status
                                          exp = 200 ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |data-session-id="{ lv_session }"| ) ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'class="wb-status-text"' ) ).
      cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'href="/transaction?tcode=' ) ).
      cl_abap_unit_assert=>assert_equals( act = mo_response->if_http_entity~get_header_field( 'x-gg-transaction' )
                                          exp = 'ZGG_EX_001' ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS COND string( WHEN lv_command = `/xyz`
                                                                                 THEN `Unsupported command`
                                                                                 ELSE `Unknown transaction code: NOPE` ) ) ).
    ENDLOOP.

* The page that came back is the program's current one: a command from it runs.
    FIND FIRST OCCURRENCE OF REGEX 'data-page-id="([^"]+)"' IN lv_html SUBMATCHES lv_page.
    lv_html = run( iv_method = 'POST'
                   iv_path   = '/transaction'
                   iv_info   = '/transaction'
                   iv_window = lv_window
                   it_fields = VALUE #( ( name = 'command' value = '/nZGG_EX_001' )
                                        ( name = 'session_id' value = lv_session )
                                        ( name = 'page_id' value = lv_page ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_response->mv_status
                                        exp = 200 ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'class="wb-status-text"' ) ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS |data-session-id="{ lv_session }"| ) ).
  ENDMETHOD.

* A mount that starts with // would make every link a URL of another host.
  METHOD mount_of_another_host.
    DATA(lv_html) = run( iv_path = '//mount/gui/'
                         iv_info = '/' ).

    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS '<div id="gg-frames"></div>' ) ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'var BASE = "";' ) ).
  ENDMETHOD.

* The GUI state of a request must still be there for the next one, so the
* shell and every request of a session ask for a stateful session.
  METHOD session_is_stateful.
    run( iv_path = '/'
         iv_info = '/' ).
    cl_abap_unit_assert=>assert_equals( act = mo_server->mv_stateful
                                        exp = if_http_server=>co_enabled ).

    run( iv_path   = '/transaction'
         iv_info   = '/transaction'
         iv_query  = 'tcode=ZGG_EX_001'
         iv_window = zcl_gg_host_windows=>c_new_window
         it_fields = VALUE #( ( name = 'tcode' value = 'ZGG_EX_001' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_server->mv_stateful
                                        exp = if_http_server=>co_enabled ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_mount DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CONSTANTS c_base TYPE string VALUE '/mount/gui'.

    DATA ms_response TYPE zcl_gg_http_router=>ty_response.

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
        it_fields      TYPE zcl_gg_http_router=>ty_fields OPTIONAL
        it_headers     TYPE zcl_gg_http_router=>ty_fields OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.
    METHODS response_header
      IMPORTING
        iv_name         TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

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
    METHODS headers_are_lower_case FOR TESTING.
    METHODS browser_tabs_keep_own_views FOR TESTING.

ENDCLASS.

CLASS ltcl_mount IMPLEMENTATION.

  METHOD class_teardown.
    zcl_gg_host_runtime=>clear( ).
  ENDMETHOD.

  METHOD teardown.
    zcl_gg_host_windows=>clear( ).
    zcl_gg_host_runtime=>restore_gui_state( ).
  ENDMETHOD.

* One request through the router: ~path is the whole path, ~path_info the
* part below the service's node, as the ICF layer sets them.
  METHOD run.
    DATA ls_request TYPE zcl_gg_http_router=>ty_request.

    ls_request-method = iv_method.
    ls_request-fields = it_fields.
    ls_request-headers = VALUE #(
      ( name = '~path' value = iv_path )
      ( name  = '~request_uri'
        value = COND #( WHEN iv_uri IS SUPPLIED THEN iv_uri
                        ELSE iv_path && COND string( WHEN iv_query IS NOT INITIAL THEN |?{ iv_query }| ) ) ) ).
    IF iv_info IS SUPPLIED.
      APPEND VALUE #( name = '~path_info' value = iv_info ) TO ls_request-headers.
    ENDIF.
    IF iv_script IS SUPPLIED.
      APPEND VALUE #( name = '~script_name' value = iv_script ) TO ls_request-headers.
    ENDIF.
    IF iv_window IS NOT INITIAL.
      APPEND VALUE #( name = 'x-gg-window' value = iv_window ) TO ls_request-headers.
    ENDIF.
    APPEND LINES OF it_headers TO ls_request-headers.

    ms_response = zcl_gg_http_router=>handle( ls_request ).
    rv_html = ms_response-body.
  ENDMETHOD.

  METHOD response_header.
    READ TABLE ms_response-headers INTO DATA(ls_header) WITH KEY name = iv_name.
    IF sy-subrc = 0.
      rv_value = ls_header-value.
    ENDIF.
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

    cl_abap_unit_assert=>assert_equals( act = ms_response-status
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

    cl_abap_unit_assert=>assert_equals( act = ms_response-status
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

    cl_abap_unit_assert=>assert_equals( act = ms_response-status
                                        exp = 200 ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |action="{ c_base }/dispatch"| ) ).
  ENDMETHOD.

* A command the command field cannot carry out answers with the running
* program's page and the error in the status bar, not with the workbench.
* Without the shell every browser tab shows the first window. A tab's reload
* shows its own program, never the one another tab posted to last, and no
* program that has ended.
  METHOD browser_tabs_keep_own_views.
    DATA lt_sessions TYPE string_table.
    DATA lt_keys TYPE string_table.
    DATA lv_session TYPE string.
    DATA lv_page TYPE string.
    DATA lv_key TYPE string.

    DO 2 TIMES.
      DATA(lv_html) = run( iv_path   = '/transaction'
                           iv_info   = '/transaction'
                           iv_query  = 'tcode=ZGG_EX_001'
                           it_fields = VALUE #( ( name = 'tcode' value = 'ZGG_EX_001' ) ) ).
      FIND FIRST OCCURRENCE OF REGEX 'data-session-id="([^"]+)"' IN lv_html SUBMATCHES lv_session.
      FIND FIRST OCCURRENCE OF REGEX 'data-page-id="([^"]+)"' IN lv_html SUBMATCHES lv_page.
      cl_abap_unit_assert=>assert_not_initial( lv_session ).
      run( iv_method  = 'POST'
           iv_path    = '/dispatch'
           iv_info    = '/dispatch'
           it_fields  = VALUE #( ( name = 'session_id' value = lv_session )
                                 ( name = 'page_id' value = lv_page )
                                 ( name = 'action' value = zif_gg_host_html_v1=>action_submit ) )
           it_headers = VALUE #( ( name = 'sec-fetch-mode' value = 'navigate' ) ) ).
      cl_abap_unit_assert=>assert_equals( act = ms_response-status
                                          exp = 303 ).
      FIND FIRST OCCURRENCE OF REGEX 'gg_key=([0-9A-Za-z]+)' IN response_header( 'location' ) SUBMATCHES lv_key.
      cl_abap_unit_assert=>assert_not_initial( lv_key ).
      APPEND lv_session TO lt_sessions.
      APPEND lv_key TO lt_keys.
    ENDDO.
    cl_abap_unit_assert=>assert_differs( act = lt_keys[ 2 ]
                                         exp = lt_keys[ 1 ] ).

    LOOP AT lt_keys INTO lv_key.
      lv_session = lt_sessions[ sy-tabix ].
      lv_html = run( iv_path   = '/current'
                     iv_info   = '/current'
                     it_fields = VALUE #( ( name = 'gg_window' value = zcl_gg_host_windows=>c_first_window )
                                          ( name = 'gg_key' value = lv_key ) ) ).
      cl_abap_unit_assert=>assert_equals( act = ms_response-status
                                          exp = 200 ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |data-session-id="{ lv_session }"| ) ).
    ENDLOOP.

    zcl_gg_host_runtime=>close( lt_sessions[ 1 ] ).
    run( iv_path   = '/current'
         iv_info   = '/current'
         it_fields = VALUE #( ( name = 'gg_window' value = zcl_gg_host_windows=>c_first_window )
                              ( name = 'gg_key' value = lt_keys[ 1 ] ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ms_response-status
                                        exp = 404 ).
  ENDMETHOD.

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
    lv_window = response_header( 'x-gg-window' ).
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
      cl_abap_unit_assert=>assert_equals( act = ms_response-status
                                          exp = 200 ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS |data-session-id="{ lv_session }"| ) ).
      cl_abap_unit_assert=>assert_true( act = xsdbool( lv_html CS 'class="wb-status-text"' ) ).
      cl_abap_unit_assert=>assert_false( act = xsdbool( lv_html CS 'href="/transaction?tcode=' ) ).
      cl_abap_unit_assert=>assert_equals( act = response_header( 'x-gg-transaction' )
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
    cl_abap_unit_assert=>assert_equals( act = ms_response-status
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

* A page names its content type and caching in lower-case header fields.
  METHOD headers_are_lower_case.
    run( iv_path = '/'
         iv_info = '/' ).

    cl_abap_unit_assert=>assert_equals( act = ms_response-status
                                        exp = 200 ).
    cl_abap_unit_assert=>assert_equals( act = response_header( 'content-type' )
                                        exp = 'text/html; charset=utf-8' ).
    cl_abap_unit_assert=>assert_equals( act = response_header( 'cache-control' )
                                        exp = 'no-store' ).
  ENDMETHOD.

ENDCLASS.

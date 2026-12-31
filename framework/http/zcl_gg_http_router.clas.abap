* The GUI's HTTP routes, free of any HTTP stack: a request comes in as a
* structure and its response goes out as one. An ICF handler, on premise
* (zcl_gg_http_handler) or in the cloud, only copies them from and to its own
* request and response objects.
CLASS zcl_gg_http_router DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_field,
             name  TYPE string,
             value TYPE string,
           END OF ty_field.
    TYPES ty_fields TYPE STANDARD TABLE OF ty_field WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_request,
             method  TYPE string,
* The header fields named by headers( ), names in lower case.
             headers TYPE ty_fields,
* The query string's fields and the urlencoded body's, names as sent.
             fields  TYPE ty_fields,
             body    TYPE string,
           END OF ty_request.

    TYPES: BEGIN OF ty_response,
             status  TYPE i,
             reason  TYPE string,
* Names in lower case; content-type among them.
             headers TYPE ty_fields,
             body    TYPE string,
           END OF ty_response.

* The request header fields the routes read, the ICF's ~ fields among them.
    CLASS-METHODS headers
      RETURNING
        VALUE(rt_names) TYPE string_table.

    CLASS-METHODS handle
      IMPORTING
        is_request         TYPE ty_request
      RETURNING
        VALUE(rs_response) TYPE ty_response.

  PRIVATE SECTION.
    CONSTANTS c_refresh_svg_path TYPE string VALUE '/assets/icons/refresh.svg'.

    TYPES: BEGIN OF ty_payload,
             session_id      TYPE string,
             page_id         TYPE string,
             action          TYPE string,
             direct_action   TYPE abap_bool,
             gg_action       TYPE string,
             ucomm           TYPE string,
             gg_ucomm        TYPE string,
             target          TYPE string,
             value           TYPE string,
             row             TYPE i,
             pf_key          TYPE i,
             token           TYPE string,
             gg_token        TYPE string,
             cursor_field    TYPE string,
             cursor_value    TYPE string,
             cursor_column   TYPE string,
             gg_tree_event   TYPE string,
             gg_tree_node    TYPE string,
             gg_tree_field   TYPE string,
             gg_tree_value   TYPE string,
             gg_tree_checked TYPE string,
             values          TYPE zif_gg_selection_screen_types=>ty_values,
             dynamic_action  TYPE string,
             dynamic_values  TYPE zif_gg_selection_screen_types=>ty_values,
             dynpro_values   TYPE zif_gg_dynpro_types_v1=>ty_values,
             gg_ctl_event    TYPE string,
             control_values  TYPE zif_gg_host_html_v1=>ty_control_values,
           END OF ty_payload.

    TYPES: BEGIN OF ty_error_response,
             valid TYPE abap_bool,
             error TYPE string,
           END OF ty_error_response.

    CLASS-DATA mv_environment_ready TYPE abap_bool.
* The request in progress and the response it gets.
    CLASS-DATA ms_request TYPE ty_request.
    CLASS-DATA ms_response TYPE ty_response.
* The route of the request in progress: its path below the service's node.
    CLASS-DATA mv_path TYPE string.
* The program whose page the response shows; its view is kept apart from
* other programs' in a host without the shell.
    CLASS-DATA mv_page_session TYPE string.

    CLASS-METHODS header
      IMPORTING
        iv_name         TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

    CLASS-METHODS set_header
      IMPORTING
        iv_name  TYPE string
        iv_value TYPE string.

    CLASS-METHODS send
      IMPORTING
        iv_status       TYPE i
        iv_reason       TYPE string
        iv_content_type TYPE string OPTIONAL
        iv_body         TYPE string OPTIONAL.

    CLASS-METHODS mount.

    CLASS-METHODS handle_get.

    CLASS-METHODS handle_post.
    CLASS-METHODS handle_current.

    CLASS-METHODS handle_delete.

    CLASS-METHODS request_from_http
      RETURNING
        VALUE(rs_request) TYPE zif_gg_host_html_v1=>ty_request.

    CLASS-METHODS request_from_payload
      IMPORTING
        is_payload        TYPE ty_payload
      RETURNING
        VALUE(rs_request) TYPE zif_gg_host_html_v1=>ty_request.

    CLASS-METHODS request_from_form
      RETURNING
        VALUE(rs_request) TYPE zif_gg_host_html_v1=>ty_request.

    CLASS-METHODS form_value
      IMPORTING
        it_fields       TYPE ty_fields
        iv_name         TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

    CLASS-METHODS values_from_fields
      IMPORTING
        it_fields        TYPE ty_fields
      RETURNING
        VALUE(rt_values) TYPE zif_gg_selection_screen_types=>ty_values.

    CLASS-METHODS dynpro_from_fields
      IMPORTING
        it_fields        TYPE ty_fields
      RETURNING
        VALUE(rt_values) TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS dynamic_values_from_fields
      IMPORTING
        it_fields        TYPE ty_fields
      RETURNING
        VALUE(rt_values) TYPE zif_gg_selection_screen_types=>ty_values.

    CLASS-METHODS add_dynpro_value
      IMPORTING
        iv_container TYPE string
        iv_name      TYPE string
        iv_row       TYPE i
        iv_value     TYPE string
      CHANGING
        ct_values    TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS ensure_environment.

    CLASS-METHODS start_program
      IMPORTING
        io_report          TYPE REF TO zif_gg_report_v1 OPTIONAL
        io_dynpro          TYPE REF TO zif_gg_dynpro_v1 OPTIONAL
        iv_program         TYPE zif_gg_session_types_v1=>ty_program OPTIONAL
        iv_tcode           TYPE string
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS create_transaction
      IMPORTING
        is_transaction   TYPE zcl_gg_transaction_registry=>ty_transaction
      RETURNING
        VALUE(ro_object) TYPE REF TO object.

    CLASS-METHODS launch_transaction
      IMPORTING
        is_transaction     TYPE zcl_gg_transaction_registry=>ty_transaction
        io_object          TYPE REF TO object OPTIONAL
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS send_runtime_response
      IMPORTING
        is_response TYPE zif_gg_host_html_v1=>ty_response.

* Opens a GUI session; the response shows in it.
    CLASS-METHODS open_window.

* Tells the shell the response shows in the new GUI session.
    CLASS-METHODS announce_window
      IMPORTING
        iv_window TYPE string.

* Ends a GUI session /o opened for a transaction that did not start, and
* goes back to the one the command was typed in.
    CLASS-METHODS abandon_window
      IMPORTING
        iv_opened   TYPE string
        iv_previous TYPE string.

* The address bar's /: the session shell, which is no GUI session itself.
    CLASS-METHODS is_shell_request
      RETURNING
        VALUE(rv_is_shell) TYPE abap_bool.

* The GUI session a request comes from: the preview shell's header, the
* gg_window field a browser tab's page sends, the session of the program the
* request is for, or else the first session.
    CLASS-METHODS window_of_request
      RETURNING
        VALUE(rv_window) TYPE string.

    CLASS-METHODS send_html
      IMPORTING
        iv_html        TYPE string
        iv_status      TYPE i DEFAULT 200
* A page of a GUI session names its session in what it sends; the shell
* itself is no session.
        iv_page_script TYPE abap_bool DEFAULT abap_true.

    CLASS-METHODS send_refresh_svg.

    CLASS-METHODS send_error
      IMPORTING
        iv_error  TYPE string
        iv_status TYPE i DEFAULT 400.

    CLASS-METHODS send_workbench_error
      IMPORTING
        iv_error      TYPE string
        iv_session_id TYPE string OPTIONAL
        iv_page_id    TYPE string OPTIONAL
        iv_status     TYPE i DEFAULT 200.

* A command the command field cannot carry out leaves the program on screen:
* its page again, with the error in the status bar. With no program running in
* the GUI session it goes to the workbench.
    CLASS-METHODS send_command_error
      IMPORTING
        iv_error      TYPE string
        iv_session_id TYPE string
        iv_page_id    TYPE string.

    CLASS-METHODS send_failure
      IMPORTING
        ix_error TYPE REF TO cx_root.

    CLASS-METHODS send_empty
      IMPORTING
        iv_status TYPE i.

    CLASS-METHODS send_method_not_allowed.

    CLASS-METHODS send_not_found.
ENDCLASS.

CLASS zcl_gg_http_router IMPLEMENTATION.

  METHOD headers.
    rt_names = VALUE #( ( `~path` ) ( `~path_info` ) ( `~script_name` ) ( `~request_uri` )
                        ( `content-type` ) ( `sec-fetch-mode` ) ( `x-gg-window` ) ( `x-gg-resume` ) ( `x-gg-preview` )
                        ( `x-gg-page` ) ).
  ENDMETHOD.

  METHOD header.
    READ TABLE ms_request-headers INTO DATA(ls_header) WITH KEY name = to_lower( iv_name ).
    IF sy-subrc = 0.
      rv_value = ls_header-value.
    ENDIF.
  ENDMETHOD.

  METHOD set_header.
    DELETE ms_response-headers WHERE name = iv_name.
    APPEND VALUE #( name  = iv_name
                    value = iv_value ) TO ms_response-headers.
  ENDMETHOD.

  METHOD send.
    IF iv_content_type IS NOT INITIAL.
      set_header( iv_name  = 'content-type'
                  iv_value = iv_content_type ).
    ENDIF.
    ms_response-status = iv_status.
    ms_response-reason = iv_reason.
    ms_response-body = iv_body.
  ENDMETHOD.

  METHOD handle.
    ms_request = is_request.
    CLEAR: ms_response, mv_page_session.
    mount( ).
* The host's own transaction errors show their message. Any other exception
* is one no program handled, and the request is answered with its
* explanation, so the server keeps serving.
    TRY.
* The GUI session each request comes from; its state goes in place before the
* request runs. A shell's first request asks for a new one; the shell's own
* page belongs to none.
        zcl_gg_host_windows=>expire_suspended_shells( ).
        IF mv_path = '/current'.
          handle_current( ).
        ELSE.
          IF is_shell_request( ) = abap_false.
            DATA(lv_window) = window_of_request( ).
            IF lv_window = zcl_gg_host_windows=>c_new_window.
              lv_window = zcl_gg_host_windows=>open( iv_own_shell = abap_true ).
              zcl_gg_host_windows=>claim( iv_window = lv_window
                                          iv_page   = header( 'x-gg-page' ) ).
              set_header( iv_name  = 'x-gg-window'
                          iv_value = lv_window ).
            ELSE.
              zcl_gg_host_windows=>enter( lv_window ).
            ENDIF.
          ENDIF.
          CASE to_upper( ms_request-method ).
            WHEN 'GET'.
              handle_get( ).
            WHEN 'POST'.
              handle_post( ).
            WHEN 'DELETE'.
              handle_delete( ).
            WHEN 'OPTIONS'.
              set_header( iv_name  = 'allow'
                          iv_value = 'GET, POST, DELETE, OPTIONS' ).
              send_empty( iv_status = 204 ).
            WHEN OTHERS.
              send_method_not_allowed( ).
          ENDCASE.
        ENDIF.
      CATCH zcx_gg_transaction_error INTO DATA(lx_transaction_error).
        send_workbench_error(
          iv_error  = lx_transaction_error->mv_message
          iv_status = 500 ).
      CATCH cx_root INTO DATA(lx_error).
        send_failure( ix_error = lx_error ).
    ENDTRY.
    zcl_gg_host_html=>set_base( `` ).
    rs_response = ms_response.
    CLEAR: ms_request, ms_response.
  ENDMETHOD.

  METHOD handle_current.
    DATA(lv_window) = window_of_request( ).
    DATA(lv_key) = header( 'x-gg-resume' ).
    IF lv_key IS INITIAL.
      lv_key = form_value( it_fields = ms_request-fields
                           iv_name   = 'gg_key' ).
    ENDIF.
    IF ms_request-method = 'POST' AND header( 'x-gg-window' ) IS NOT INITIAL.
      zcl_gg_host_windows=>suspend_shell( iv_key    = lv_key
                                          iv_window = lv_window
                                          iv_page   = header( 'x-gg-page' ) ).
      send_empty( iv_status = 204 ).
      RETURN.
    ENDIF.
    IF ms_request-method <> 'GET'.
      send_method_not_allowed( ).
      RETURN.
    ENDIF.
    DATA(ls_view) = zcl_gg_host_windows=>resume_view(
      iv_key    = lv_key
      iv_window = lv_window
      iv_page   = header( 'x-gg-page' ) ).
    IF ls_view IS INITIAL.
      IF header( 'sec-fetch-mode' ) = 'navigate'.
        set_header( iv_name  = 'location'
                    iv_value = zcl_gg_host_html=>url( `/` ) ).
        send_empty( iv_status = 303 ).
      ELSE.
        send_not_found( ).
      ENDIF.
      RETURN.
    ENDIF.
    set_header( iv_name  = 'cache-control'
                iv_value = 'no-store' ).
    set_header( iv_name  = 'referrer-policy'
                iv_value = 'no-referrer' ).
    set_header( iv_name  = 'x-gg-resume'
                iv_value = ls_view-key ).
    set_header( iv_name  = 'x-gg-transaction'
                iv_value = ls_view-tcode ).
    IF header( 'x-gg-window' ) IS INITIAL.
      DATA(lv_step) = form_value( it_fields = ms_request-fields
                                  iv_name   = 'gg_step' ).
      IF lv_step <> |{ ls_view-step }| AND ls_view-tcode IS NOT INITIAL.
        REPLACE FIRST OCCURRENCE OF '</body>' IN ls_view-html WITH
          '<script>if(performance.getEntriesByType("navigation")[0]?.type==="back_forward"){' &&
          'document.querySelector(".wb-command-button--back:not(:disabled)")?.click();}</script></body>'.
      ENDIF.
    ENDIF.
    send( iv_status       = 200
          iv_reason       = 'OK'
          iv_content_type = 'text/html; charset=utf-8'
          iv_body         = ls_view-html ).
  ENDMETHOD.

  METHOD mount.
    DATA lv_info TYPE string.
    DATA lv_base TYPE string.
    DATA lv_script TYPE string.

* The router routes on the path below the node it is served from, and the
* pages link and post below that node. On a system ~script_name is the node
* and ~path_info the rest, which is empty at the node itself; a host that sets
* no ~script_name has ~path without its ~path_info as the node. Served at the
* root, or by a host that sets neither, the routes are the paths themselves.
    mv_path = header( '~path' ).
    lv_info = header( '~path_info' ).
    lv_script = header( '~script_name' ).
    IF strlen( lv_script ) > 1 AND substring( val = lv_script
                                              off = strlen( lv_script ) - 1 ) = '/'.
      lv_script = substring( val = lv_script
                             len = strlen( lv_script ) - 1 ).
    ENDIF.
    IF strlen( lv_script ) > 1 AND strlen( mv_path ) >= strlen( lv_script )
        AND substring( val = mv_path
                       len = strlen( lv_script ) ) = lv_script
        AND ( strlen( mv_path ) = strlen( lv_script )
          OR substring( val = mv_path
                        off = strlen( lv_script )
                        len = 1 ) = '/' ).
      lv_base = lv_script.
      mv_path = substring( val = mv_path
                           off = strlen( lv_script ) ).
      IF mv_path IS INITIAL.
        mv_path = '/'.
      ENDIF.
    ELSEIF lv_info IS NOT INITIAL AND lv_info <> mv_path
        AND strlen( lv_info ) < strlen( mv_path )
        AND substring( val = mv_path
                       off = strlen( mv_path ) - strlen( lv_info ) ) = lv_info.
      lv_base = substring( val = mv_path
                           len = strlen( mv_path ) - strlen( lv_info ) ).
      mv_path = lv_info.
    ENDIF.
    zcl_gg_host_html=>set_base( lv_base ).
  ENDMETHOD.

  METHOD handle_get.
    DATA lv_path   TYPE string.
    DATA lv_tcode  TYPE string.
    DATA lt_fields TYPE ty_fields.
    DATA lt_transactions TYPE zcl_gg_transaction_registry=>ty_transactions.
    DATA ls_response TYPE zif_gg_host_html_v1=>ty_response.
    DATA lo_workbench TYPE REF TO zif_gg_raw_html_v1.
    DATA lv_class_name TYPE string.
    DATA ls_transaction TYPE zcl_gg_transaction_registry=>ty_transaction.
    DATA lv_program TYPE string.
    DATA ls_program TYPE zcl_gg_program_registry=>ty_program.
    DATA lo_program TYPE REF TO object.
    DATA lo_report TYPE REF TO zif_gg_report_v1.

    lv_path = mv_path.
    REPLACE FIRST OCCURRENCE OF '?' IN lv_path WITH ''.
    IF lv_path = c_refresh_svg_path.
      send_refresh_svg( ).
      RETURN.
    ENDIF.
* The address bar's / opens the session shell, which shows the workbench in
* its first session. The shell's requests name their session; a page's own
* form back to the workbench asks for /? , so it gets the workbench itself.
    IF is_shell_request( ) = abap_true.
      send_html( iv_html        = zcl_gg_shell=>render( zcl_gg_icf_services=>others( zcl_gg_host_html=>url( `` ) ) )
                 iv_page_script = abap_false ).
      RETURN.
    ENDIF.
    IF lv_path = '/'.
* Back at the workbench, the programs of this GUI session have ended; the
* other sessions of the shell keep theirs.
      IF zcl_gg_host_windows=>total( ) > 1.
        zcl_gg_host_runtime=>close_window( zcl_gg_host_windows=>current( ) ).
      ELSE.
        zcl_gg_host_runtime=>clear( ).
      ENDIF.
      lo_workbench = NEW zcl_gg_workbench( ).
      send_html( iv_html = lo_workbench->get_html( ) ).
      RETURN.
    ENDIF.
    IF lv_path = '/transaction'.
      lt_fields = ms_request-fields.
      lv_tcode = form_value( it_fields = lt_fields
                             iv_name   = 'tcode' ).
      ls_transaction = zcl_gg_transaction_registry=>lookup( iv_tcode = lv_tcode ).
      IF ls_transaction-tcode IS INITIAL.
        send_workbench_error( iv_error = |Unknown transaction code: { lv_tcode }| ).
        RETURN.
      ENDIF.
      TRY.
          ls_response = launch_transaction( is_transaction = ls_transaction ).
        CATCH zcx_gg_transaction_error INTO DATA(lx_launch_error).
          send_workbench_error(
            iv_error  = lx_launch_error->mv_message
            iv_status = 500 ).
          RETURN.
      ENDTRY.
      IF ls_response-valid = abap_false.
        send_workbench_error(
          iv_error  = ls_response-error
          iv_status = 500 ).
        RETURN.
      ENDIF.
      send_runtime_response( is_response = ls_response ).
      RETURN.
    ENDIF.
    IF lv_path = '/program'.
      lt_fields = ms_request-fields.
      lv_program = form_value( it_fields = lt_fields
                               iv_name   = 'name' ).
      ls_program = zcl_gg_program_registry=>lookup( iv_program = lv_program ).
      IF ls_program-program IS INITIAL.
        send_workbench_error( iv_error = |Unknown program: { lv_program }| ).
        RETURN.
      ENDIF.
* The catalog already created the class and checked it is a report.
      CREATE OBJECT lo_program TYPE (ls_program-class_name).
      lo_report ?= lo_program.
      ls_response = start_program(
        io_report  = lo_report
        iv_program = CONV #( ls_program-class_name )
        iv_tcode   = CONV #( ls_program-program ) ).
      IF ls_response-valid = abap_false.
        send_workbench_error(
          iv_error  = ls_response-error
          iv_status = 500 ).
        RETURN.
      ENDIF.
      send_runtime_response( is_response = ls_response ).
      RETURN.
    ENDIF.
    lv_class_name = substring( val = lv_path
                               off = 1 ).
    lv_class_name = to_upper( lv_class_name ).
    lt_transactions = zcl_gg_transaction_registry=>get_all( ).
    READ TABLE lt_transactions INTO ls_transaction
      WITH KEY class_name = lv_class_name.
    IF sy-subrc <> 0.
      send_not_found( ).
      RETURN.
    ENDIF.
    ls_response = launch_transaction( is_transaction = ls_transaction ).
    send_runtime_response( is_response = ls_response ).
  ENDMETHOD.

  METHOD handle_post.
    DATA lv_path TYPE string.
    DATA lv_content_type TYPE string.
    DATA lv_command TYPE string.
    DATA lv_session_id TYPE string.
    DATA lv_page_id TYPE string.
    DATA lv_close_error TYPE string.
    DATA lv_previous TYPE string.
    DATA lv_opened TYPE string.
    DATA lt_fields TYPE ty_fields.
    DATA ls_command TYPE zcl_gg_transaction_command=>ty_result.
    DATA ls_transaction TYPE zcl_gg_transaction_registry=>ty_transaction.
    DATA lo_transaction TYPE REF TO object.
    DATA lo_workbench TYPE REF TO zif_gg_raw_html_v1.
    DATA ls_response TYPE zif_gg_host_html_v1=>ty_response.

    lv_path = mv_path.
    IF lv_path = '/transaction'.
      lv_content_type = header( 'content-type' ).
      IF lv_content_type IS NOT INITIAL AND lv_content_type NP 'application/x-www-form-urlencoded*'.
        send_workbench_error(
          iv_error  = 'The transaction command requires form content.'
          iv_status = 415 ).
        RETURN.
      ENDIF.
      lt_fields = ms_request-fields.
      lv_command = form_value( it_fields = lt_fields
                               iv_name   = 'command' ).
      lv_session_id = form_value( it_fields = lt_fields
                                  iv_name   = 'session_id' ).
      lv_page_id = form_value( it_fields = lt_fields
                               iv_name   = 'page_id' ).
* System > Create Session and End Session send the commands they stand for.
* An explicit close ends every session in the shell.
      CASE form_value( it_fields = lt_fields
                       iv_name   = 'session' ).
        WHEN 'open'.
          lv_command = '/o'.
        WHEN 'end'.
          lv_command = '/i'.
        WHEN 'close'.
          zcl_gg_host_windows=>end_shell( zcl_gg_host_windows=>current( ) ).
          send_empty( iv_status = 204 ).
          RETURN.
      ENDCASE.
      ls_command = zcl_gg_transaction_command=>parse( iv_command = lv_command ).
      IF ls_command-valid = abap_false.
        send_command_error(
          iv_session_id = lv_session_id
          iv_page_id    = lv_page_id
          iv_error      = ls_command-error ).
        RETURN.
      ENDIF.
      IF ls_command-end_session = abap_true.
        lv_close_error = zcl_gg_host_windows=>end( zcl_gg_host_windows=>current( ) ).
        IF lv_close_error IS NOT INITIAL.
          send_command_error(
            iv_session_id = lv_session_id
            iv_page_id    = lv_page_id
            iv_error      = lv_close_error ).
          RETURN.
        ENDIF.
        set_header( iv_name  = 'x-gg-session'
                    iv_value = 'end' ).
* The preview's shell removes the session's frame; a browser tab is told the
* session ended, and closes when the browser lets a page close its tab.
        IF header( 'x-gg-window' ) IS NOT INITIAL.
          send_empty( iv_status = 204 ).
        ELSE.
          send_html( iv_html = |<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Session ended</title></head>| &&
                               |<body style="font:14px system-ui,sans-serif;padding:2rem"><p>This session has ended. You can close this tab.</p>| &&
                               |<script>window.close();</script></body></html>| ).
        ENDIF.
        RETURN.
      ENDIF.
      IF ls_command-menu = abap_true.
        IF ls_command-open_session = abap_true.
          open_window( ).
        ELSEIF lv_session_id IS NOT INITIAL.
          zcl_gg_host_runtime=>close( lv_session_id ).
        ENDIF.
        lo_workbench = NEW zcl_gg_workbench( ).
        send_html( iv_html = lo_workbench->get_html( ) ).
        RETURN.
      ENDIF.
      ls_transaction = zcl_gg_transaction_registry=>lookup( iv_tcode = CONV string( ls_command-tcode ) ).
      IF ls_transaction-tcode IS INITIAL.
        send_command_error(
          iv_session_id = lv_session_id
          iv_page_id    = lv_page_id
          iv_error      = |Unknown transaction code: { ls_command-tcode }| ).
        RETURN.
      ENDIF.
      TRY.
          lo_transaction = create_transaction( is_transaction = ls_transaction ).
        CATCH zcx_gg_transaction_error INTO DATA(lx_target_error).
          send_workbench_error(
            iv_session_id = lv_session_id
            iv_page_id    = lv_page_id
            iv_error      = lx_target_error->mv_message
            iv_status     = 500 ).
          RETURN.
      ENDTRY.
* /o leaves the current session as it is and starts the transaction in a new
* one, which the shell is told of once the transaction runs.
      IF ls_command-open_session = abap_true.
        lv_previous = zcl_gg_host_windows=>current( ).
        lv_opened = zcl_gg_host_windows=>open( ).
        CLEAR lv_close_error.
      ELSEIF lv_session_id IS INITIAL AND lv_page_id IS INITIAL.
        CLEAR lv_close_error.
      ELSEIF lv_session_id IS INITIAL OR lv_page_id IS INITIAL.
        lv_close_error = 'Both the current host session and page are required.'.
      ELSE.
        lv_close_error = zcl_gg_host_runtime=>close_current(
          iv_session_id = lv_session_id
          iv_page_id    = lv_page_id ).
      ENDIF.
      IF lv_close_error IS NOT INITIAL.
        send_workbench_error(
          iv_session_id = lv_session_id
          iv_page_id    = lv_page_id
          iv_error      = lv_close_error
          iv_status     = 409 ).
        RETURN.
      ENDIF.
      TRY.
          ls_response = launch_transaction(
            is_transaction = ls_transaction
            io_object      = lo_transaction ).
        CATCH zcx_gg_transaction_error INTO DATA(lx_launch_error).
          abandon_window( iv_opened   = lv_opened
                          iv_previous = lv_previous ).
          send_workbench_error(
            iv_session_id = lv_session_id
            iv_page_id    = lv_page_id
            iv_error      = lx_launch_error->mv_message
            iv_status     = 500 ).
          RETURN.
      ENDTRY.
      IF ls_response-valid = abap_false.
        abandon_window( iv_opened   = lv_opened
                        iv_previous = lv_previous ).
        send_workbench_error(
          iv_session_id = lv_session_id
          iv_page_id    = lv_page_id
          iv_error      = ls_response-error
          iv_status     = 500 ).
        RETURN.
      ENDIF.
      IF lv_opened IS NOT INITIAL.
        announce_window( iv_window = lv_opened ).
      ENDIF.
      send_runtime_response( is_response = ls_response ).
      RETURN.
    ENDIF.
    IF lv_path <> '/dispatch'.
      send_method_not_allowed( ).
      RETURN.
    ENDIF.

    ls_response = zcl_gg_host_runtime=>dispatch( is_request = request_from_http( ) ).
    send_runtime_response( is_response = ls_response ).
  ENDMETHOD.

  METHOD handle_delete.
    DATA lv_path       TYPE string.
    DATA lv_session_id TYPE string.

    lv_path = mv_path.
    IF lv_path NP '/session/*'.
      send_method_not_allowed( ).
      RETURN.
    ENDIF.

    lv_session_id = substring( val = lv_path
                               off = 9 ).
    IF lv_session_id IS INITIAL OR lv_session_id CS '/'.
      send_method_not_allowed( ).
      RETURN.
    ENDIF.
    lv_session_id = cl_http_utility=>unescape_url( lv_session_id ).
    zcl_gg_host_runtime=>close( lv_session_id ).
    send_empty( iv_status = 204 ).
  ENDMETHOD.

  METHOD request_from_http.
    DATA lv_content_type TYPE string.
    DATA lv_cdata        TYPE string.
    DATA ls_payload      TYPE ty_payload.

    lv_content_type = header( 'content-type' ).
    IF lv_content_type CS 'application/json'.
      lv_cdata = ms_request-body.
      /ui2/cl_json=>deserialize(
        EXPORTING
          json = lv_cdata
        CHANGING
          data = ls_payload ).
      ls_payload-direct_action = abap_true.
      rs_request = request_from_payload( ls_payload ).
    ELSE.
      rs_request = request_from_form( ).
    ENDIF.
  ENDMETHOD.

  METHOD request_from_form.
    DATA lt_fields       TYPE ty_fields.
    DATA ls_payload      TYPE ty_payload.

* The form fields already hold the urlencoded body next to the query string.
    lt_fields = ms_request-fields.
    ls_payload-session_id = form_value( it_fields = lt_fields
                                        iv_name   = 'session_id' ).
    ls_payload-page_id = form_value( it_fields = lt_fields
                                     iv_name   = 'page_id' ).
    ls_payload-action = form_value( it_fields = lt_fields
                                    iv_name   = 'action' ).
    ls_payload-gg_action = form_value( it_fields = lt_fields
                                       iv_name   = 'gg_action' ).
    ls_payload-ucomm = form_value( it_fields = lt_fields
                                   iv_name   = 'ucomm' ).
    ls_payload-gg_ucomm = form_value( it_fields = lt_fields
                                      iv_name   = 'gg_ucomm' ).
    ls_payload-target = form_value( it_fields = lt_fields
                                    iv_name   = 'target' ).
    ls_payload-value = form_value( it_fields = lt_fields
                                   iv_name   = 'value' ).
    ls_payload-row = form_value( it_fields = lt_fields
                                 iv_name   = 'row' ).
    ls_payload-pf_key = form_value( it_fields = lt_fields
                                    iv_name   = 'pf_key' ).
    ls_payload-token = form_value( it_fields = lt_fields
                                   iv_name   = 'token' ).
    ls_payload-gg_token = form_value( it_fields = lt_fields
                                      iv_name   = 'gg_token' ).
    ls_payload-cursor_field = form_value( it_fields = lt_fields
                                          iv_name   = 'cursor_field' ).
    ls_payload-cursor_value = form_value( it_fields = lt_fields
                                          iv_name   = 'cursor_value' ).
    ls_payload-cursor_column = form_value( it_fields = lt_fields
                                           iv_name   = 'cursor_column' ).
    ls_payload-gg_tree_event = form_value( it_fields = lt_fields
                                           iv_name   = 'gg_tree_event' ).
    ls_payload-gg_tree_node = form_value( it_fields = lt_fields
                                          iv_name   = 'gg_tree_node' ).
    ls_payload-gg_tree_field = form_value( it_fields = lt_fields
                                           iv_name   = 'gg_tree_field' ).
    ls_payload-gg_tree_value = form_value( it_fields = lt_fields
                                           iv_name   = 'gg_tree_value' ).
    ls_payload-gg_tree_checked = form_value( it_fields = lt_fields
                                             iv_name   = 'gg_tree_checked' ).
    ls_payload-values = values_from_fields( lt_fields ).
    ls_payload-dynamic_action = form_value( it_fields = lt_fields
                                            iv_name   = 'gg_free_action' ).
    ls_payload-dynamic_values = dynamic_values_from_fields( lt_fields ).
    ls_payload-dynpro_values = dynpro_from_fields( lt_fields ).
    ls_payload-gg_ctl_event = form_value( it_fields = lt_fields
                                          iv_name   = 'gg_control_event' ).
    LOOP AT lt_fields INTO DATA(ls_control_field) WHERE name CP 'gg-ctl:*'.
      APPEND VALUE #( name  = ls_control_field-name
                      value = replace( val  = ls_control_field-value
                                       sub  = '+'
                                       with = ` `
                                       occ  = 0 ) ) TO ls_payload-control_values.
    ENDLOOP.
    rs_request = request_from_payload( ls_payload ).
  ENDMETHOD.

  METHOD request_from_payload.
    DATA lv_action_value TYPE string.
    DATA lv_remainder    TYPE string.
    DATA lv_first        TYPE string.
    DATA lv_second       TYPE string.
    DATA lv_target       TYPE string.

    rs_request-session_id = is_payload-session_id.
    rs_request-page_id = is_payload-page_id.
    rs_request-action = is_payload-action.
    rs_request-direct_action = is_payload-direct_action.
    rs_request-ucomm = is_payload-ucomm.
    rs_request-target = is_payload-target.
    rs_request-value = is_payload-value.
    rs_request-row = is_payload-row.
    rs_request-pf_key = is_payload-pf_key.
    rs_request-token = is_payload-token.
    rs_request-cursor_field = is_payload-cursor_field.
    rs_request-cursor_value = is_payload-cursor_value.
    rs_request-cursor_column = COND #( WHEN is_payload-cursor_column CO '0123456789' THEN is_payload-cursor_column ).
    rs_request-tree_event = is_payload-gg_tree_event.
    rs_request-tree_node = is_payload-gg_tree_node.
    rs_request-tree_field = is_payload-gg_tree_field.
    rs_request-tree_value = is_payload-gg_tree_value.
    rs_request-tree_checked = xsdbool(
      is_payload-gg_tree_checked = 'X'
      OR is_payload-gg_tree_checked = 'x'
      OR is_payload-gg_tree_checked = '1'
      OR is_payload-gg_tree_checked = 'true' ).
    rs_request-values = is_payload-values.
    rs_request-dynamic_action = is_payload-dynamic_action.
    rs_request-dynamic_values = is_payload-dynamic_values.
    rs_request-dynpro_values = is_payload-dynpro_values.
    rs_request-control_values = is_payload-control_values.

    IF is_payload-gg_ucomm IS NOT INITIAL.
      rs_request-ucomm = is_payload-gg_ucomm.
    ENDIF.
    lv_action_value = is_payload-action.
    IF is_payload-gg_action IS NOT INITIAL.
      lv_action_value = is_payload-gg_action.
    ENDIF.

* A control event (a toolbar function of a grid, a hotspot) is named by the
* control's own submit button; the screen gets no function code from it.
    IF is_payload-gg_ctl_event IS NOT INITIAL.
      rs_request-action = zif_gg_host_html_v1=>action_control_event.
      rs_request-control_event = is_payload-gg_ctl_event.
    ELSEIF lv_action_value CP 'LINE:*'.
      rs_request-action = zif_gg_host_html_v1=>action_line.
      lv_remainder = substring( val = lv_action_value
                                off = 5 ).
      SPLIT lv_remainder AT '|' INTO lv_first lv_second.
      rs_request-row = lv_first.
      IF lv_second IS NOT INITIAL.
        rs_request-target = lv_second.
      ENDIF.
    ELSEIF lv_action_value CP 'VALUE_HELP:*'.
      rs_request-action = zif_gg_host_html_v1=>action_value_help.
      rs_request-target = substring( val = lv_action_value
                                     off = 11 ).
    ELSEIF lv_action_value CP 'HELP:*'.
      rs_request-action = zif_gg_host_html_v1=>action_help.
      rs_request-target = substring( val = lv_action_value
                                     off = 5 ).
    ELSEIF lv_action_value CP 'POPUP:*'.
      rs_request-action = zif_gg_host_html_v1=>action_popup.
      lv_remainder = substring( val = lv_action_value
                                off = 6 ).
      SPLIT lv_remainder AT ':' INTO lv_target lv_second.
      rs_request-target = lv_target.
      rs_request-value = lv_second.
    ELSEIF lv_action_value CP 'TAB:*'.
      rs_request-action = zif_gg_host_html_v1=>action_tab.
      lv_remainder = substring( val = lv_action_value
                                off = 4 ).
      SPLIT lv_remainder AT '|' INTO lv_target lv_second.
      rs_request-target = lv_target.
      IF lv_second IS NOT INITIAL.
        rs_request-ucomm = lv_second.
      ENDIF.
    ELSEIF lv_action_value CP 'SCREEN:*'.
      rs_request-action = zif_gg_host_html_v1=>action_screen.
      lv_remainder = substring( val = lv_action_value
                                off = 7 ).
      SPLIT lv_remainder AT '|' INTO lv_target lv_second.
      rs_request-target = lv_target.
      IF lv_second IS NOT INITIAL.
        rs_request-ucomm = lv_second.
      ENDIF.
    ELSEIF lv_action_value CP 'COMMAND:*'.
      rs_request-action = zif_gg_host_html_v1=>action_command.
      IF is_payload-gg_ucomm IS INITIAL.
        rs_request-ucomm = substring( val = lv_action_value
                                      off = 8 ).
      ENDIF.
    ELSEIF lv_action_value = zif_gg_host_html_v1=>action_tree_event.
      rs_request-action = zif_gg_host_html_v1=>action_tree_event.
      rs_request-ucomm = 'GG_TREE_EVENT'.
    ELSEIF lv_action_value IS NOT INITIAL AND rs_request-action IS INITIAL.
      rs_request-action = lv_action_value.
    ENDIF.

    IF is_payload-gg_token IS NOT INITIAL.
      rs_request-token = is_payload-gg_token.
    ENDIF.
    IF rs_request-token IS INITIAL AND rs_request-action = zif_gg_host_html_v1=>action_line.
      rs_request-token = rs_request-target.
    ENDIF.

    IF rs_request-dynpro_values IS INITIAL AND rs_request-values IS NOT INITIAL.
      LOOP AT rs_request-values INTO DATA(ls_value).
        INSERT VALUE #(
          container = ``
          name      = ls_value-name
          row       = 0
          value     = ls_value-value ) INTO TABLE rs_request-dynpro_values.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD form_value.
    LOOP AT it_fields INTO DATA(ls_field) WHERE name = iv_name.
      rv_value = ls_field-value.
      IF iv_name = 'gg_action' AND ls_field-value <> 'SUBMIT'.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD values_from_fields.
    DATA lv_name       TYPE string.
    DATA lv_suffix     TYPE string.
    DATA lv_value      TYPE string.
    DATA lv_range_index TYPE i.
    DATA lv_typed_name TYPE zif_gg_selection_screen_types=>ty_name.
    DATA lt_name_parts TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    FIELD-SYMBOLS <ls_value> TYPE zif_gg_selection_screen_types=>ty_value.
    FIELD-SYMBOLS <ls_range> TYPE zif_gg_selection_screen_types=>ty_range.

    LOOP AT it_fields INTO DATA(ls_field).
      lv_value = ls_field-value.
      REPLACE ALL OCCURRENCES OF '+' IN lv_value WITH ` `.
      IF ls_field-name CP 'gg-unchecked-*'.
        lv_name = substring(
          val = ls_field-name
          off = 13 ).
        INSERT VALUE #(
          name   = lv_name
          value  = ``
          ranges = VALUE #( ) ) INTO TABLE rt_values.
        CONTINUE.
      ENDIF.
      IF ls_field-name CP 'gg-radio-*'.
        lv_name = ls_field-value.
        INSERT VALUE #(
          name   = lv_name
          value  = 'X'
          ranges = VALUE #( ) ) INTO TABLE rt_values.
        CONTINUE.
      ENDIF.
      IF ls_field-name CP 'gg-cell-*'.
        CONTINUE.
      ENDIF.
      IF ls_field-name = 'session_id'
          OR ls_field-name = 'page_id'
          OR ls_field-name = 'action'
          OR ls_field-name = 'gg_action'
          OR ls_field-name = 'ucomm'
          OR ls_field-name = 'gg_ucomm'
          OR ls_field-name = 'target'
          OR ls_field-name = 'value'
          OR ls_field-name = 'row'
          OR ls_field-name = 'pf_key'
          OR ls_field-name = 'token'
          OR ls_field-name = 'gg_token'
          OR ls_field-name = 'cursor_field'
          OR ls_field-name = 'cursor_value'
          OR ls_field-name = 'cursor_column'
          OR ls_field-name CP 'gg_*'
          OR ls_field-name CP 'gg-*'.
        CONTINUE.
      ENDIF.

      lv_name = ls_field-name.
      CLEAR: lv_suffix, lv_range_index, lt_name_parts.
      SPLIT ls_field-name AT '-' INTO TABLE lt_name_parts.
      IF lines( lt_name_parts ) = 3
          AND lt_name_parts[ 2 ] CO '0123456789'.
        lv_name = lt_name_parts[ 1 ].
        lv_range_index = lt_name_parts[ 2 ].
        lv_suffix = lt_name_parts[ 3 ].
      ELSEIF ls_field-name CP '*-LOW'.
        REPLACE FIRST OCCURRENCE OF '-LOW' IN lv_name WITH ''.
        lv_suffix = 'LOW'.
      ELSEIF ls_field-name CP '*-HIGH'.
        REPLACE FIRST OCCURRENCE OF '-HIGH' IN lv_name WITH ''.
        lv_suffix = 'HIGH'.
      ELSEIF ls_field-name CP '*-SIGN'.
        REPLACE FIRST OCCURRENCE OF '-SIGN' IN lv_name WITH ''.
        lv_suffix = 'SIGN'.
      ELSEIF ls_field-name CP '*-OPTION'.
        REPLACE FIRST OCCURRENCE OF '-OPTION' IN lv_name WITH ''.
        lv_suffix = 'OPTION'.
      ENDIF.

      lv_typed_name = lv_name.
      READ TABLE rt_values ASSIGNING <ls_value> WITH KEY name = lv_typed_name.
      IF sy-subrc <> 0.
        INSERT VALUE #(
          name   = lv_typed_name
          value  = ``
          ranges = VALUE #( ) ) INTO TABLE rt_values.
        READ TABLE rt_values ASSIGNING <ls_value> WITH KEY name = lv_typed_name.
      ENDIF.
      IF lv_suffix IS INITIAL.
        <ls_value>-value = lv_value.
      ELSE.
        IF lv_range_index = 0.
          lv_range_index = 1.
        ENDIF.
        WHILE lines( <ls_value>-ranges ) < lv_range_index.
          APPEND VALUE #(
            sign   = zif_gg_selection_screen_types=>sign_include
            option = zif_gg_selection_screen_types=>option_eq ) TO <ls_value>-ranges.
        ENDWHILE.
        READ TABLE <ls_value>-ranges ASSIGNING <ls_range> INDEX lv_range_index.
        CASE lv_suffix.
          WHEN 'LOW'.
            <ls_range>-low = lv_value.
          WHEN 'HIGH'.
            <ls_range>-high = lv_value.
          WHEN 'SIGN'.
            <ls_range>-sign = lv_value.
          WHEN 'OPTION'.
            <ls_range>-option = lv_value.
        ENDCASE.
      ENDIF.
    ENDLOOP.
* A row nobody filled in is no condition: the range table stays without it.
    LOOP AT rt_values ASSIGNING <ls_value> WHERE ranges IS NOT INITIAL.
      DELETE <ls_value>-ranges WHERE low IS INITIAL AND high IS INITIAL
        AND sign = zif_gg_selection_screen_types=>sign_include
        AND option = zif_gg_selection_screen_types=>option_eq.
    ENDLOOP.
  ENDMETHOD.

  METHOD dynamic_values_from_fields.
    DATA lv_name TYPE string.
    DATA lv_value TYPE string.
    DATA lv_field_name TYPE string.
    DATA lv_suffix TYPE string.
    DATA lv_typed_name TYPE zif_gg_selection_screen_types=>ty_name.
    DATA lt_parts TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    FIELD-SYMBOLS <ls_value> TYPE zif_gg_selection_screen_types=>ty_value.
    FIELD-SYMBOLS <ls_range> TYPE zif_gg_selection_screen_types=>ty_range.

    LOOP AT it_fields INTO DATA(ls_field).
      lv_name = ls_field-name.
      lv_name = to_lower( lv_name ).
      IF lv_name NP 'gg-free-*'.
        CONTINUE.
      ENDIF.
      lv_value = ls_field-value.
      REPLACE ALL OCCURRENCES OF '+' IN lv_value WITH ` `.
      lv_name = substring(
        val = ls_field-name
        off = 8 ).
      CLEAR lt_parts.
      SPLIT lv_name AT '-' INTO TABLE lt_parts.
      IF lines( lt_parts ) < 2.
        CONTINUE.
      ENDIF.
      READ TABLE lt_parts INTO lv_field_name INDEX 1.
      READ TABLE lt_parts INTO lv_suffix INDEX 2.
      lv_typed_name = lv_field_name.
      READ TABLE rt_values ASSIGNING <ls_value> WITH KEY name = lv_typed_name.
      IF sy-subrc <> 0.
        INSERT VALUE #( name = lv_typed_name value = `` ranges = VALUE #( ) ) INTO TABLE rt_values.
        READ TABLE rt_values ASSIGNING <ls_value> WITH KEY name = lv_typed_name.
      ENDIF.
      IF lv_suffix = 'ACTIVE'.
        <ls_value>-value = lv_value.
        CONTINUE.
      ENDIF.
      IF lv_suffix <> 'LOW' AND lv_suffix <> 'HIGH'
          AND <ls_value>-ranges IS INITIAL.
        CONTINUE.
      ENDIF.
      IF <ls_value>-ranges IS INITIAL AND lv_value IS INITIAL.
        CONTINUE.
      ENDIF.
      IF <ls_value>-ranges IS INITIAL.
        APPEND VALUE #( sign = 'I' option = 'EQ' ) TO <ls_value>-ranges.
      ENDIF.
      READ TABLE <ls_value>-ranges ASSIGNING <ls_range> INDEX 1.
      CASE lv_suffix.
        WHEN 'LOW'.
          <ls_range>-low = lv_value.
        WHEN 'HIGH'.
          <ls_range>-high = lv_value.
        WHEN 'SIGN'.
          <ls_range>-sign = lv_value.
        WHEN 'OPTION'.
          <ls_range>-option = lv_value.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD dynpro_from_fields.
    DATA lv_cell      TYPE string.
    DATA lv_part      TYPE string.
    DATA lv_container TYPE string.
    DATA lv_name      TYPE string.
    DATA lv_row_text  TYPE string.
    DATA lv_value     TYPE string.
    DATA lv_row       TYPE i.
    DATA lv_last      TYPE i.
    DATA lt_parts     TYPE STANDARD TABLE OF string WITH DEFAULT KEY.

    LOOP AT it_fields INTO DATA(ls_field).
      lv_value = ls_field-value.
      REPLACE ALL OCCURRENCES OF '+' IN lv_value WITH ` `.
      IF ls_field-name CP 'gg-unchecked-*'.
        lv_name = substring(
          val = ls_field-name
          off = 13 ).
        add_dynpro_value(
          EXPORTING
            iv_container = ``
            iv_name      = lv_name
            iv_row       = 0
            iv_value     = ``
          CHANGING
            ct_values    = rt_values ).
        CONTINUE.
      ENDIF.
      IF ls_field-name CP 'gg-radio-*'.
*       A radio group posts the selected control name as its value; the field
*       name only carries the group. Selecting the group would name no control.
        add_dynpro_value(
          EXPORTING
            iv_container = ``
            iv_name      = lv_value
            iv_row       = 0
            iv_value     = 'X'
          CHANGING
            ct_values    = rt_values ).
        CONTINUE.
      ENDIF.
      IF ls_field-name CP 'gg-cell-*'.
        lv_cell = substring( val = ls_field-name
                             off = 8 ).
        CLEAR lt_parts.
        SPLIT lv_cell AT '-' INTO TABLE lt_parts.
        lv_last = lines( lt_parts ).
        IF lv_last >= 2.
          READ TABLE lt_parts INDEX lv_last INTO lv_row_text.
          READ TABLE lt_parts INDEX lv_last - 1 INTO lv_name.
          lv_row = lv_row_text.
          CLEAR lv_container.
          LOOP AT lt_parts INTO lv_part.
            IF sy-tabix = lv_last OR sy-tabix = lv_last - 1.
              CONTINUE.
            ENDIF.
            IF lv_container IS INITIAL.
              lv_container = lv_part.
            ELSE.
              lv_container = lv_container && '-' && lv_part.
            ENDIF.
          ENDLOOP.
          add_dynpro_value(
            EXPORTING
              iv_container = lv_container
              iv_name      = lv_name
              iv_row       = lv_row
              iv_value     = lv_value
            CHANGING
              ct_values    = rt_values ).
        ENDIF.
        CONTINUE.
      ENDIF.
      IF ls_field-name CP 'gg-popup-*'.
        lv_name = substring(
          val = ls_field-name
          off = 9 ).
        add_dynpro_value(
          EXPORTING
            iv_container = ``
            iv_name      = lv_name
            iv_row       = 0
            iv_value     = lv_value
          CHANGING
            ct_values    = rt_values ).
        CONTINUE.
      ENDIF.
      IF ls_field-name = 'session_id'
          OR ls_field-name = 'page_id'
          OR ls_field-name = 'action'
          OR ls_field-name = 'gg_action'
          OR ls_field-name = 'ucomm'
          OR ls_field-name = 'gg_ucomm'
          OR ls_field-name = 'target'
          OR ls_field-name = 'value'
          OR ls_field-name = 'row'
          OR ls_field-name = 'pf_key'
          OR ls_field-name = 'token'
          OR ls_field-name = 'gg_token'
          OR ls_field-name = 'cursor_field'
          OR ls_field-name = 'cursor_value'
          OR ls_field-name = 'cursor_column'
          OR ls_field-name CP 'gg-popup-*'
          OR ls_field-name CP 'gg-ctl:*'
          OR ls_field-name CP 'gg_*'.
        CONTINUE.
      ENDIF.
      add_dynpro_value(
        EXPORTING
          iv_container = ``
          iv_name      = ls_field-name
          iv_row       = 0
          iv_value     = lv_value
        CHANGING
          ct_values    = rt_values ).
    ENDLOOP.
  ENDMETHOD.

  METHOD add_dynpro_value.
    DATA lv_container TYPE zif_gg_dynpro_types_v1=>ty_field_name.
    DATA lv_name      TYPE zif_gg_dynpro_types_v1=>ty_field_name.
    FIELD-SYMBOLS <ls_value> TYPE zif_gg_dynpro_types_v1=>ty_value.

    lv_container = iv_container.
    lv_name = iv_name.
    READ TABLE ct_values ASSIGNING <ls_value>
      WITH KEY container = lv_container name = lv_name row = iv_row.
    IF sy-subrc <> 0.
      INSERT VALUE #(
        container = lv_container
        name      = lv_name
        row       = iv_row
        value     = iv_value ) INTO TABLE ct_values.
    ELSE.
      <ls_value>-value = iv_value.
    ENDIF.
  ENDMETHOD.

  METHOD ensure_environment.
    DATA lt_names TYPE string_table.
    DATA lv_class_name TYPE string.
    DATA lo_object TYPE REF TO object.
    DATA lo_environment TYPE REF TO zif_gg_host_environment_v1.

    IF mv_environment_ready = abap_true.
      RETURN.
    ENDIF.
    lt_names = zcl_gg_class_discovery=>implementations_of( `ZIF_GG_HOST_ENVIRONMENT_V1` ).
    LOOP AT lt_names INTO lv_class_name.
      CREATE OBJECT lo_object TYPE (lv_class_name).
      lo_environment ?= lo_object.
      lo_environment->setup( ).
    ENDLOOP.
    mv_environment_ready = abap_true.
  ENDMETHOD.

  METHOD start_program.
    ensure_environment( ).
    IF io_dynpro IS BOUND.
      rs_response = zcl_gg_host_runtime=>start(
        io_dynpro_program = io_dynpro
        iv_program        = iv_program
        iv_tcode          = iv_tcode ).
    ELSEIF io_report IS BOUND.
      rs_response = zcl_gg_host_runtime=>start(
        io_report  = io_report
        iv_program = iv_program
        iv_tcode   = iv_tcode ).
    ELSE.
      rs_response-valid = abap_false.
      rs_response-error = 'A report or dynpro program is required'.
    ENDIF.
  ENDMETHOD.

  METHOD create_transaction.
    DATA lo_report TYPE REF TO zif_gg_report_v1.
    DATA lo_dynpro TYPE REF TO zif_gg_dynpro_v1.

* The catalog already created the class and derived its kind from the
* interfaces it implements, so a failure here is an application crash.
    CREATE OBJECT ro_object TYPE (is_transaction-class_name).

    CASE is_transaction-kind.
      WHEN zcl_gg_transaction_registry=>kind_report.
        lo_report ?= ro_object.
      WHEN zcl_gg_transaction_registry=>kind_dynpro.
        lo_dynpro ?= ro_object.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zcx_gg_transaction_error EXPORTING
          iv_message = |Transaction { is_transaction-tcode } has an unsupported executable kind|.
    ENDCASE.
  ENDMETHOD.

  METHOD launch_transaction.
    DATA lo_object TYPE REF TO object.
    DATA lo_report TYPE REF TO zif_gg_report_v1.
    DATA lo_dynpro TYPE REF TO zif_gg_dynpro_v1.

    IF io_object IS BOUND.
      lo_object = io_object.
    ELSE.
      lo_object = create_transaction( is_transaction = is_transaction ).
    ENDIF.

    CASE is_transaction-kind.
      WHEN zcl_gg_transaction_registry=>kind_report.
        lo_report ?= lo_object.
        rs_response = start_program(
          io_report  = lo_report
          iv_program = CONV #( is_transaction-class_name )
          iv_tcode   = CONV #( is_transaction-tcode ) ).
      WHEN zcl_gg_transaction_registry=>kind_dynpro.
        lo_dynpro ?= lo_object.
        rs_response = start_program(
          io_dynpro  = lo_dynpro
          iv_program = CONV #( is_transaction-class_name )
          iv_tcode   = CONV #( is_transaction-tcode ) ).
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zcx_gg_transaction_error EXPORTING
          iv_message = |Transaction { is_transaction-tcode } has an unsupported executable kind|.
    ENDCASE.
  ENDMETHOD.

  METHOD send_runtime_response.
* A program the user started from the workbench has ended, so the user is
* back at the workbench, with the program's last message.
    IF is_response-valid = abap_true AND is_response-ended = abap_true.
      zcl_gg_host_runtime=>close( is_response-session_id ).
      send_html( iv_html = zcl_gg_workbench=>render_message( is_response-messages ) ).
    ELSEIF is_response-valid = abap_true.
* The session shell lists the GUI session under the program on screen, which
* changes with CALL TRANSACTION, SUBMIT and the return from them.
      DATA(lv_tcode) = zcl_gg_host_runtime=>transaction_of( is_response-session_id ).
      IF lv_tcode IS NOT INITIAL.
        set_header( iv_name  = 'x-gg-transaction'
                    iv_value = lv_tcode ).
      ENDIF.
      mv_page_session = is_response-session_id.
      send_html( iv_html = is_response-html ).
    ELSEIF is_response-error CS 'Stale'.
      send_error(
        iv_error  = is_response-error
        iv_status = 409 ).
* A page the browser posted shows why the step failed in the shell; the
* program's session stays as it was, so going back returns to it.
    ELSEIF header( 'content-type' ) NS 'application/json'
        AND ms_request-method = 'POST'.
      send_workbench_error(
        iv_error  = is_response-error
        iv_status = 400 ).
    ELSE.
      send_error( iv_error = is_response-error ).
    ENDIF.
  ENDMETHOD.

  METHOD window_of_request.
    DATA lt_fields TYPE ty_fields.
    DATA ls_payload TYPE ty_payload.
    DATA lv_path TYPE string.

    rv_window = header( 'x-gg-window' ).
    IF rv_window = zcl_gg_host_windows=>c_new_window.
      RETURN.
    ENDIF.
    IF rv_window IS INITIAL.
      lv_path = mv_path.
      IF header( 'content-type' ) CS 'application/json'.
* A script's JSON names the program it is for in its body.
        /ui2/cl_json=>deserialize(
          EXPORTING
            json = ms_request-body
          CHANGING
            data = ls_payload ).
        rv_window = zcl_gg_host_runtime=>window_of( ls_payload-session_id ).
      ELSEIF lv_path CP '/session/*'.
* DELETE /session/{id} names it in the path.
        rv_window = zcl_gg_host_runtime=>window_of( cl_http_utility=>unescape_url(
          substring( val = lv_path
                     off = 9 ) ) ).
      ELSE.
        lt_fields = ms_request-fields.
        rv_window = form_value( it_fields = lt_fields
                                iv_name   = zcl_gg_host_windows=>c_parameter ).
        IF rv_window IS INITIAL.
          rv_window = zcl_gg_host_runtime=>window_of( form_value( it_fields = lt_fields
                                                                  iv_name   = 'session_id' ) ).
        ENDIF.
      ENDIF.
    ENDIF.
    rv_window = zcl_gg_host_windows=>normalize( rv_window ).
  ENDMETHOD.

  METHOD open_window.
    announce_window( iv_window = zcl_gg_host_windows=>open( ) ).
  ENDMETHOD.

  METHOD announce_window.
    set_header( iv_name  = 'x-gg-session'
                iv_value = 'new' ).
    set_header( iv_name  = 'x-gg-window'
                iv_value = iv_window ).
  ENDMETHOD.

  METHOD abandon_window.
    IF iv_opened IS INITIAL.
      RETURN.
    ENDIF.
    zcl_gg_host_windows=>end( iv_opened ).
    zcl_gg_host_windows=>enter( iv_previous ).
  ENDMETHOD.

  METHOD is_shell_request.
    DATA lv_method TYPE string.
    DATA lv_uri TYPE string.
    DATA lv_query TYPE string.
    DATA lt_parameters TYPE string_table.
    DATA lv_parameter TYPE string.

    lv_method = ms_request-method.
    lv_method = to_upper( lv_method ).
    IF lv_method <> 'GET' OR mv_path <> '/'
        OR header( 'x-gg-window' ) IS NOT INITIAL.
      RETURN.
    ENDIF.
* The shell is the node's address with no query of its own. A system's logon
* adds sap-client and the like to it, which are not the shell's.
    lv_uri = header( '~request_uri' ).
    IF lv_uri CS '?'.
      SPLIT lv_uri AT '?' INTO lv_uri lv_query.
      IF lv_query IS INITIAL.
        RETURN.
      ENDIF.
      SPLIT lv_query AT '&' INTO TABLE lt_parameters.
      LOOP AT lt_parameters INTO lv_parameter.
        IF lv_parameter NP 'sap-*'.
          RETURN.
        ENDIF.
      ENDLOOP.
    ENDIF.
    rv_is_shell = xsdbool( lv_uri = header( '~path' ) ).
  ENDMETHOD.

  METHOD send_command_error.
    DATA ls_response TYPE zif_gg_host_html_v1=>ty_response.

    IF iv_session_id IS NOT INITIAL
        AND zcl_gg_host_runtime=>window_of( iv_session_id ) = zcl_gg_host_windows=>current( ).
      ls_response = zcl_gg_host_runtime=>current_response( iv_session_id ).
    ENDIF.
    IF ls_response-valid = abap_false.
      send_workbench_error(
        iv_session_id = iv_session_id
        iv_page_id    = iv_page_id
        iv_error      = iv_error ).
      RETURN.
    ENDIF.
    ls_response-html = zcl_gg_workbench_utility=>with_status_message(
      iv_html    = ls_response-html
      iv_message = iv_error ).
    send_runtime_response( is_response = ls_response ).
  ENDMETHOD.

  METHOD send_workbench_error.
    send_html(
      iv_html   = zcl_gg_workbench=>render_error(
                    iv_error      = iv_error
                    iv_session_id = iv_session_id
                    iv_page_id    = iv_page_id )
      iv_status = iv_status ).
  ENDMETHOD.

  METHOD send_html.
    set_header( iv_name  = 'cache-control'
                iv_value = 'no-store' ).
* A page names its GUI session in what it sends next.
    DATA(lv_html) = iv_html.
    DATA(lv_script) = COND string( WHEN iv_page_script = abap_true THEN zcl_gg_host_windows=>script( ) ).
    FIND FIRST OCCURRENCE OF '</head>' IN lv_html IGNORING CASE MATCH OFFSET DATA(lv_head).
    IF sy-subrc = 0.
      lv_html = substring( val = lv_html
                           len = lv_head ) && lv_script && substring( val = lv_html
                                                                      off = lv_head ).
    ELSE.
      lv_html = lv_html && lv_script.
    ENDIF.
* The host's own asset goes into the page, so a page shows it in a host that
* serves no files, as the browser preview, and in a frame of the shell. Only
* an image source is the asset: the same text in a field's value is data.
    IF lv_html CS c_refresh_svg_path.
      REPLACE ALL OCCURRENCES OF | src="{ c_refresh_svg_path }"| IN lv_html
        WITH | src="data:image/svg+xml;base64,{ cl_http_utility=>encode_base64( zcl_gg_host_icons=>refresh_svg( ) ) }"|.
    ENDIF.
* A page carries the icons it shows, not the whole icon set.
    lv_html = zcl_gg_host_icons=>prune_sprite( lv_html ).
    IF iv_page_script = abap_true AND iv_status = 200.
      DATA(lv_browser_post) = xsdbool( mv_path = '/dispatch' AND ms_request-method = 'POST'
                                      AND header( 'sec-fetch-mode' ) = 'navigate'
                                      AND header( 'x-gg-window' ) IS INITIAL
                                      AND lv_html NS '<script data-gg-once>' ).
      IF lv_browser_post = abap_true
          OR ( header( 'x-gg-window' ) IS NOT INITIAL AND header( 'x-gg-preview' ) IS INITIAL ).
        DATA(lv_tcode) = VALUE string( ms_response-headers[ name = 'x-gg-transaction' ]-value OPTIONAL ).
* The browser tabs of a host without the shell share the first window; each
* program there has a view of its own, so one tab's reload never shows
* another tab's screen, nor the screen of a program that has ended.
        DATA(ls_view) = zcl_gg_host_windows=>save_view(
          iv_html    = lv_html
          iv_tcode   = lv_tcode
          iv_session = COND #( WHEN lv_browser_post = abap_true THEN mv_page_session ) ).
        IF ls_view-key IS NOT INITIAL.
          set_header( iv_name  = 'x-gg-resume'
                      iv_value = ls_view-key ).
          IF lv_browser_post = abap_true.
            DATA(lv_target) = zcl_gg_host_html=>url( |/current?gg_window={ zcl_gg_host_windows=>current( ) }&gg_key={ ls_view-key }&gg_step={ ls_view-step }| ).
            set_header( iv_name  = 'location'
                        iv_value = lv_target ).
            send_empty( iv_status = 303 ).
            RETURN.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
    send( iv_status       = iv_status
          iv_reason       = COND #( WHEN iv_status = 200 THEN `OK` ELSE `Error` )
          iv_content_type = 'text/html; charset=utf-8'
          iv_body         = lv_html ).
  ENDMETHOD.

  METHOD send_refresh_svg.
    set_header( iv_name  = 'cache-control'
                iv_value = 'public, max-age=3600' ).
    send( iv_status       = 200
          iv_reason       = 'OK'
          iv_content_type = 'image/svg+xml; charset=utf-8'
          iv_body         = zcl_gg_host_icons=>refresh_svg( ) ).
  ENDMETHOD.

  METHOD send_error.
    DATA ls_error TYPE ty_error_response.
    DATA lv_json  TYPE string.

    ls_error-valid = abap_false.
    ls_error-error = iv_error.
    lv_json = /ui2/cl_json=>serialize(
      data        = ls_error
      pretty_name = /ui2/cl_json=>pretty_mode-low_case ).
    set_header( iv_name  = 'cache-control'
                iv_value = 'no-store' ).
    send( iv_status       = iv_status
          iv_reason       = 'Error'
          iv_content_type = 'application/json; charset=utf-8'
          iv_body         = lv_json ).
  ENDMETHOD.

  METHOD send_failure.
* A script that posted JSON gets the error as JSON; the browser shows the
* exception's details inside the shell.
    IF header( 'content-type' ) CS 'application/json'.
      send_error( iv_error  = zcl_gg_exception_text=>describe( ix_error )
                  iv_status = 500 ).
    ELSE.
      send_html( iv_html   = zcl_gg_workbench=>render_exception( ix_error )
                 iv_status = 500 ).
    ENDIF.
  ENDMETHOD.

  METHOD send_empty.
    set_header( iv_name  = 'cache-control'
                iv_value = 'no-store' ).
    send( iv_status = iv_status
          iv_reason = COND #( WHEN iv_status = 204 THEN `No Content` ELSE `Error` ) ).
  ENDMETHOD.

  METHOD send_method_not_allowed.
    set_header( iv_name  = 'allow'
                iv_value = 'GET, POST, DELETE, OPTIONS' ).
    send_error(
      iv_error  = 'Method not allowed'
      iv_status = 405 ).
  ENDMETHOD.

  METHOD send_not_found.
    send_error(
      iv_error  = 'Not found'
      iv_status = 404 ).
  ENDMETHOD.

ENDCLASS.

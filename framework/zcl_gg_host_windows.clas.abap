CLASS zcl_gg_host_windows DEFINITION PUBLIC FINAL CREATE PRIVATE.

* The GUI sessions of the host, each one SAP GUI session: a window of the
* browser preview's shell, or a browser tab of a host that serves the pages
* directly. The host keeps the controls,
* ALV trees and screen attributes of the running program statically, so a
* session has its own copy of them here, like the roll area of a session in
* SAP, and the copy of the window a request comes from is put in place before
* the request runs. The host programs a window starts belong to it, and end
* with it.
*
* The shell names the window of each request in a header. A browser tab
* sends it as the form field or query parameter gg_window, which script() on
* every page adds; a request that names none belongs to the first window.
* Only the unit tests enter no window at all: nothing is swapped then.

  PUBLIC SECTION.
    CONSTANTS c_first_window TYPE string VALUE 'W0'.
    CONSTANTS c_parameter TYPE string VALUE 'gg_window'.
* What a shell sends for its first window: the host opens a new one, so the
* shells of several browser tabs never share a window.
    CONSTANTS c_new_window TYPE string VALUE 'new'.

* The window a request names, or the first one. The name goes into the page
* script, so anything but letters, digits, _ and - names the first window.
    CLASS-METHODS normalize
      IMPORTING
        iv_window        TYPE string
      RETURNING
        VALUE(rv_window) TYPE string.

* The script a page served to a browser tab carries: it names the current
* window in every form and same-site link of the page, and sends /o to a new
* tab, where the new session shows.
    CLASS-METHODS script
      RETURNING
        VALUE(rv_html) TYPE string.

* Puts the state of the window in place. A window the host has not seen yet
* starts empty.
    CLASS-METHODS enter
      IMPORTING
        iv_window TYPE string.

* Opens a new window, empty, and makes it the current one. It belongs to the
* same shell as the current window, or starts a shell of its own.
    CLASS-METHODS open
      IMPORTING
        iv_own_shell     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(rv_window) TYPE string.

* Ends the window and every host program running in it. The last window of
* a shell stays open.
    CLASS-METHODS end
      IMPORTING
        iv_window       TYPE string
      RETURNING
        VALUE(rv_error) TYPE string.

* Ends every window of the window's shell and the host programs running in
* them, the last one included.
    CLASS-METHODS end_shell
      IMPORTING
        iv_window TYPE string.

* The page a window showed last, which a reload shows again without
* repeating the step that led to it. The key names it in the reload.
    TYPES: BEGIN OF ty_view,
             key   TYPE string,
             step  TYPE i,
             tcode TYPE string,
             html  TYPE string,
           END OF ty_view.

* Keeps the page as the current window's view. A shell's window has one view.
* The browser tabs of a host without the shell all show the first window, so
* there each program shows in a view of its own: iv_session names the
* program, and its view goes when the program ends.
    CLASS-METHODS save_view
      IMPORTING
        iv_html        TYPE string
        iv_tcode       TYPE string
        iv_session     TYPE string OPTIONAL
      RETURNING
        VALUE(rs_view) TYPE ty_view.

* The view the key names in the window; initial for an unknown key or a
* program that has ended. The shell page iv_page now owns the window's shell,
* which is no longer suspended.
    CLASS-METHODS resume_view
      IMPORTING
        iv_key         TYPE string
        iv_window      TYPE string
        iv_page        TYPE string OPTIONAL
      RETURNING
        VALUE(rs_view) TYPE ty_view.

* The shell page iv_page takes over the window's shell, and only it can suspend
* the shell from now on. Clears any suspension of the shell.
    CLASS-METHODS claim
      IMPORTING
        iv_window TYPE string
        iv_page   TYPE string.

* A shell page that goes, by a reload or a closed tab, suspends its shell; a
* reload resumes it, and expire_suspended_shells ends a shell suspended for
* five minutes. The suspension of a page that no longer owns the shell, as
* the old page of a reload that arrives after the new page resumed, is
* ignored.
    CLASS-METHODS suspend_shell
      IMPORTING
        iv_key    TYPE string
        iv_window TYPE string
        iv_page   TYPE string OPTIONAL.

    CLASS-METHODS expire_suspended_shells.

    CLASS-METHODS current
      RETURNING
        VALUE(rv_window) TYPE string.

* The shell of the current window; initial outside of one.
    CLASS-METHODS shell
      RETURNING
        VALUE(rv_shell) TYPE string.

* Whether the request named a GUI session, so several can be open.
    CLASS-METHODS enabled
      RETURNING
        VALUE(rv_enabled) TYPE abap_bool.

* The windows of the current window's shell.
    CLASS-METHODS count
      RETURNING
        VALUE(rv_count) TYPE i.

* The windows of all shells.
    CLASS-METHODS total
      RETURNING
        VALUE(rv_total) TYPE i.

    CLASS-METHODS clear.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_window,
             window TYPE string,
* The shell or browser tab the window shows in; a shell's id is never used
* again, so a window opened later never joins the group of an ended one.
             shell  TYPE string,
* The shell page that owns the shell, see claim.
             page   TYPE string,
             state  TYPE REF TO data,
           END OF ty_window.
    TYPES ty_windows TYPE STANDARD TABLE OF ty_window WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_saved_view,
             window  TYPE string,
             session TYPE string,
             key     TYPE string,
             step    TYPE i,
             tcode   TYPE string,
             html    TYPE string,
           END OF ty_saved_view.

    CLASS-DATA mt_windows TYPE ty_windows.
    CLASS-DATA mv_current TYPE string.
    CLASS-DATA mv_next TYPE i.
    CLASS-DATA mv_next_shell TYPE i.
    TYPES: BEGIN OF ty_suspension,
             window  TYPE string,
             expires TYPE timestamp,
           END OF ty_suspension.
    CLASS-DATA mt_suspended TYPE SORTED TABLE OF ty_suspension WITH UNIQUE KEY window.
    CLASS-DATA mt_views TYPE STANDARD TABLE OF ty_saved_view WITH DEFAULT KEY.

    CLASS-METHODS drop_ended_views
      IMPORTING
        iv_window TYPE string.

    CLASS-METHODS save.

    CLASS-METHODS new_shell
      RETURNING
        VALUE(rv_shell) TYPE string.

    CLASS-METHODS reset.

    CLASS-METHODS current_timestamp
      RETURNING
        VALUE(rv_timestamp) TYPE timestamp.

ENDCLASS.

CLASS zcl_gg_host_windows IMPLEMENTATION.

  METHOD enter.
    IF iv_window IS INITIAL.
      CLEAR mv_current.
      RETURN.
    ENDIF.
    IF iv_window = mv_current.
      RETURN.
    ENDIF.
    save( ).
    mv_current = iv_window.
    READ TABLE mt_windows INTO DATA(ls_window) WITH KEY window = iv_window.
    IF sy-subrc <> 0.
      reset( ).
      APPEND VALUE #( window = iv_window shell = new_shell( ) ) TO mt_windows.
      RETURN.
    ENDIF.
    zcl_gg_host_runtime=>restore_gui_state( ls_window-state ).
  ENDMETHOD.

  METHOD open.
    DATA lv_shell TYPE string.
    DATA lv_page TYPE string.

    IF iv_own_shell = abap_false.
      READ TABLE mt_windows INTO DATA(ls_current) WITH KEY window = mv_current.
      IF sy-subrc = 0.
        lv_shell = ls_current-shell.
        lv_page = ls_current-page.
      ENDIF.
    ENDIF.
    save( ).
    DO.
      mv_next = mv_next + 1.
      rv_window = |W{ mv_next }|.
      IF NOT line_exists( mt_windows[ window = rv_window ] ).
        EXIT.
      ENDIF.
    ENDDO.
    reset( ).
    IF lv_shell IS INITIAL.
      lv_shell = new_shell( ).
    ENDIF.
    APPEND VALUE #( window = rv_window shell = lv_shell page = lv_page ) TO mt_windows.
    mv_current = rv_window.
  ENDMETHOD.

  METHOD end.
    DATA lv_shell TYPE string.
    DATA lv_windows TYPE i.

    lv_shell = VALUE #( mt_windows[ window = iv_window ]-shell OPTIONAL ).
    LOOP AT mt_windows TRANSPORTING NO FIELDS WHERE shell = lv_shell.
      lv_windows = lv_windows + 1.
    ENDLOOP.
    IF lv_windows <= 1.
      rv_error = 'The last session cannot be ended.'.
      RETURN.
    ENDIF.
    zcl_gg_host_runtime=>close_window( iv_window ).
    DELETE mt_windows WHERE window = iv_window.
    DELETE mt_views WHERE window = iv_window.
    IF mv_current = iv_window.
      reset( ).
      CLEAR mv_current.
    ENDIF.
  ENDMETHOD.

  METHOD end_shell.
    DATA lt_windows TYPE string_table.

    DELETE TABLE mt_suspended WITH TABLE KEY window = iv_window.
    READ TABLE mt_windows INTO DATA(ls_window) WITH KEY window = iv_window.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT mt_windows INTO DATA(ls_member) WHERE shell = ls_window-shell.
      APPEND ls_member-window TO lt_windows.
    ENDLOOP.
    zcl_gg_host_files=>drop( ls_window-shell ).
    LOOP AT lt_windows INTO DATA(lv_window).
      DELETE TABLE mt_suspended WITH TABLE KEY window = lv_window.
      zcl_gg_host_runtime=>close_window( lv_window ).
      DELETE mt_windows WHERE window = lv_window.
      DELETE mt_views WHERE window = lv_window.
      IF mv_current = lv_window.
        reset( ).
        CLEAR mv_current.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD save_view.
    DATA lv_key TYPE string.
    FIELD-SYMBOLS <ls_view> TYPE ty_saved_view.

    IF NOT line_exists( mt_windows[ window = mv_current ] ).
      RETURN.
    ENDIF.
    drop_ended_views( mv_current ).
    READ TABLE mt_views ASSIGNING <ls_view> WITH KEY window = mv_current session = iv_session.
    IF sy-subrc <> 0.
      TRY.
          lv_key = cl_system_uuid=>create_uuid_c32_static( ).
        CATCH cx_uuid_error.
          RETURN.
      ENDTRY.
      APPEND VALUE #( window = mv_current session = iv_session key = lv_key ) TO mt_views ASSIGNING <ls_view>.
    ENDIF.
    <ls_view>-step = <ls_view>-step + 1.
    <ls_view>-tcode = iv_tcode.
    <ls_view>-html = iv_html.
    REPLACE ALL OCCURRENCES OF '<script data-gg-once>' IN <ls_view>-html WITH '<script type="application/x-open-abap-consumed">'.
    rs_view = CORRESPONDING #( <ls_view> ).
  ENDMETHOD.

  METHOD resume_view.
    IF iv_key IS INITIAL.
      RETURN.
    ENDIF.
    drop_ended_views( iv_window ).
    READ TABLE mt_views INTO DATA(ls_view) WITH KEY key = iv_key.
    IF sy-subrc <> 0 OR ls_view-window <> iv_window.
      RETURN.
    ENDIF.
    claim( iv_window = iv_window
           iv_page   = iv_page ).
    rs_view = CORRESPONDING #( ls_view ).
  ENDMETHOD.

  METHOD claim.
    READ TABLE mt_windows INTO DATA(ls_window) WITH KEY window = iv_window.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT mt_windows ASSIGNING FIELD-SYMBOL(<ls_member>) WHERE shell = ls_window-shell.
      DELETE TABLE mt_suspended WITH TABLE KEY window = <ls_member>-window.
      IF iv_page IS NOT INITIAL.
        <ls_member>-page = iv_page.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD drop_ended_views.
* A view of a program that has ended would show its screen with forms the
* program no longer answers.
    DATA lt_ended TYPE string_table.

    LOOP AT mt_views INTO DATA(ls_view) WHERE window = iv_window AND session IS NOT INITIAL.
      IF zcl_gg_host_runtime=>is_running( ls_view-session ) = abap_false.
        APPEND ls_view-key TO lt_ended.
      ENDIF.
    ENDLOOP.
    LOOP AT lt_ended INTO DATA(lv_key).
      DELETE mt_views WHERE key = lv_key.
    ENDLOOP.
  ENDMETHOD.

  METHOD suspend_shell.
    READ TABLE mt_views INTO DATA(ls_view) WITH KEY key = iv_key.
    IF iv_key IS INITIAL OR sy-subrc <> 0 OR ls_view-window <> iv_window.
      RETURN.
    ENDIF.
    READ TABLE mt_windows INTO DATA(ls_window) WITH KEY window = iv_window.
    IF sy-subrc <> 0 OR ( ls_window-page IS NOT INITIAL AND ls_window-page <> iv_page ).
      RETURN.
    ENDIF.
    DATA(lv_now) = current_timestamp( ).
    INSERT VALUE #( window  = iv_window
                    expires = cl_abap_tstmp=>add( tstmp = lv_now
                                                  secs  = 300 ) ) INTO TABLE mt_suspended.
  ENDMETHOD.

  METHOD expire_suspended_shells.
    DATA lt_expired TYPE string_table.

    IF mt_suspended IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_now) = current_timestamp( ).
    LOOP AT mt_suspended INTO DATA(ls_suspended) WHERE expires <= lv_now.
      APPEND ls_suspended-window TO lt_expired.
    ENDLOOP.
    LOOP AT lt_expired INTO DATA(lv_window).
      end_shell( lv_window ).
    ENDLOOP.
  ENDMETHOD.

  METHOD current_timestamp.
* The transpiled GET TIME STAMP also updates these system fields, which are
* application state and may have been fixed by the host.
    DATA(lv_datum) = sy-datum.
    DATA(lv_uzeit) = sy-uzeit.
    DATA(lv_datlo) = sy-datlo.
    DATA(lv_timlo) = sy-timlo.
    GET TIME STAMP FIELD rv_timestamp.
    sy-datum = lv_datum.
    sy-uzeit = lv_uzeit.
    sy-datlo = lv_datlo.
    sy-timlo = lv_timlo.
  ENDMETHOD.

  METHOD normalize.
    rv_window = iv_window.
    IF rv_window IS INITIAL
        OR strlen( rv_window ) > 32
        OR rv_window CN 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-'.
      rv_window = c_first_window.
    ENDIF.
  ENDMETHOD.

  METHOD script.
    IF mv_current IS INITIAL.
      RETURN.
    ENDIF.
* The first window is the one a request names by naming none, so its pages
* send nothing extra; the pages of other windows name theirs in every form
* and same-site link. form.submit() skips the submit event, so the forms are
* stamped on load and submit() stamps as well; the guard keeps a second page
* in the same window object, as in the shell's frames, from wrapping it
* again; the shell marks its own wrapper the same way. Download links and
* blob: URLs, which share the page's origin, are left alone.
    rv_html = |<meta name="gg-window" content="{ mv_current }">| &&
      '<script>(function(){var id="' && mv_current && '";var name="' && c_parameter && '";var named=id!=="' && c_first_window && '";' &&
      'var stamp=function(form){if(!named){return;}var field=form.querySelector("input[name=" + name + "]");if(!field){field=document["cr"+"eateElement"]("input");field.type="hidden";field.name=name;'
      && 'form.appendChild(field);}field.value=id;};' &&
      'var stampAll=function(){Array.prototype.forEach.call(document.forms,stamp);};' &&
      'if(document.readyState==="loading"){document.addEventListener("DOMContentLoaded",stampAll);}else{stampAll();}' &&
      'var proto=HTMLFormElement.prototype;if(named&&!proto.submit.ggWindow){var submit=proto.submit;proto.submit=function(){stamp(this);return submit.call(this);};proto.submit.ggWindow=true;}' &&
      'document.addEventListener("submit",function(event){var form=event.target;if(!form||form.tagName!=="FORM"){return;}stamp(form);' &&
      'var field=form.querySelector("input[name=command]");' &&
      'if(field&&!event.defaultPrevented&&/^\s*\/o/i.test(field.value)){form.target="_blank";setTimeout(function(){form.removeAttribute("target");field.value="";},0);}},true);' &&
      'document.addEventListener("click",function(event){if(!named){return;}var link=event.target&&event.target.closest?event.target.closest("a[href]"):null;if(!link){return;}' &&
      'var url=new URL(link.getAttribute("href"),location.href);if(link.hasAttribute("download")||!/^https?:$/.test(url.protocol)||url.origin!==location.origin){return;}' &&
      'url.searchParams.set(name,id);link.setAttribute("href",url.pathname+url.search+url.hash);},true);' &&
      '}());</script>'.
  ENDMETHOD.

  METHOD current.
    rv_window = mv_current.
  ENDMETHOD.

  METHOD shell.
    rv_shell = VALUE #( mt_windows[ window = mv_current ]-shell OPTIONAL ).
  ENDMETHOD.

  METHOD enabled.
    rv_enabled = xsdbool( mv_current IS NOT INITIAL ).
  ENDMETHOD.

  METHOD count.
    DATA lv_shell TYPE string.

    lv_shell = VALUE #( mt_windows[ window = mv_current ]-shell OPTIONAL ).
    LOOP AT mt_windows TRANSPORTING NO FIELDS WHERE shell = lv_shell.
      rv_count = rv_count + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD total.
    rv_total = lines( mt_windows ).
  ENDMETHOD.

  METHOD clear.
    CLEAR: mt_windows, mv_current, mv_next, mv_next_shell, mt_suspended, mt_views.
    zcl_gg_host_files=>clear( ).
  ENDMETHOD.

  METHOD new_shell.
    mv_next_shell = mv_next_shell + 1.
    rv_shell = |S{ mv_next_shell }|.
  ENDMETHOD.

  METHOD save.
    IF mv_current IS INITIAL.
      RETURN.
    ENDIF.
    READ TABLE mt_windows ASSIGNING FIELD-SYMBOL(<ls_window>) WITH KEY window = mv_current.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    <ls_window>-state = zcl_gg_host_runtime=>save_gui_state( ).
  ENDMETHOD.

  METHOD reset.
    zcl_gg_host_runtime=>restore_gui_state( ).
  ENDMETHOD.

ENDCLASS.

CLASS zcl_gg_host_html DEFINITION PUBLIC FINAL CREATE PUBLIC.

* Small, dependency-free HTML writer shared by the host page renderers.
* Dynamic values must enter HTML through escape_text or escape_attribute.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_attribute,
             name     TYPE string,
             value    TYPE string,
             optional TYPE abap_bool,
           END OF ty_attribute.
    TYPES ty_attributes TYPE STANDARD TABLE OF ty_attribute WITH DEFAULT KEY.

    CLASS-METHODS escape_text
      IMPORTING
        iv_text        TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.

    CLASS-METHODS escape_attribute
      IMPORTING
        iv_text        TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.

    CLASS-METHODS identifier
      IMPORTING
        iv_scope     TYPE string
        iv_program   TYPE string OPTIONAL
        iv_name      TYPE string OPTIONAL
        iv_index     TYPE i OPTIONAL
      RETURNING
        VALUE(rv_id) TYPE string.

    CLASS-METHODS attribute
      IMPORTING
        iv_name        TYPE string
        iv_value       TYPE string
        iv_optional    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(rv_attr) TYPE string.

    CLASS-METHODS attributes
      IMPORTING
        it_attributes   TYPE ty_attributes
      RETURNING
        VALUE(rv_attrs) TYPE string.

    CLASS-METHODS open_tag
      IMPORTING
        iv_name       TYPE string
        iv_attributes TYPE string OPTIONAL
      RETURNING
        VALUE(rv_tag) TYPE string.

    CLASS-METHODS close_tag
      IMPORTING
        iv_name       TYPE string
      RETURNING
        VALUE(rv_tag) TYPE string.

    CLASS-METHODS void_tag
      IMPORTING
        iv_name       TYPE string
        iv_attributes TYPE string OPTIONAL
      RETURNING
        VALUE(rv_tag) TYPE string.

    CLASS-METHODS text_node
      IMPORTING
        iv_text        TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.

    CLASS-METHODS document
      IMPORTING
        iv_session_id  TYPE string
        iv_page_id     TYPE string
        iv_kind        TYPE string
        iv_title       TYPE string
        iv_body        TYPE string
        iv_csp_nonce   TYPE string OPTIONAL
        is_status      TYPE zif_gg_session_types_v1=>ty_gui_status OPTIONAL
        it_messages    TYPE zif_gg_host_html_v1=>ty_messages OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

    "! The message the status bar shows: the last one sent, as each MESSAGE
    "! replaces the one before it. Its type is the
    "! DISPLAY LIKE type when there is one.
    CLASS-METHODS status_message
      IMPORTING
        it_messages       TYPE zif_gg_host_html_v1=>ty_messages
      RETURNING
        VALUE(rs_message) TYPE zif_gg_session_types_v1=>ty_message.

    CLASS-METHODS css_class
      IMPORTING
        is_format       TYPE zif_gg_list_proc_types_v1=>ty_format
      RETURNING
        VALUE(rv_class) TYPE string.

    CLASS-METHODS state_class
      IMPORTING
        iv_focused      TYPE abap_bool DEFAULT abap_false
        iv_selected     TYPE abap_bool DEFAULT abap_false
        iv_changed      TYPE abap_bool DEFAULT abap_false
        iv_disabled     TYPE abap_bool DEFAULT abap_false
        iv_required     TYPE abap_bool DEFAULT abap_false
        iv_error        TYPE abap_bool DEFAULT abap_false
        iv_warning      TYPE abap_bool DEFAULT abap_false
        iv_total        TYPE abap_bool DEFAULT abap_false
        iv_subtotal     TYPE abap_bool DEFAULT abap_false
        iv_hotspot      TYPE abap_bool DEFAULT abap_false
        iv_readonly     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(rv_class) TYPE string.

    CLASS-METHODS format_external_value
      IMPORTING
        iv_value        TYPE string
        iv_type         TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

    "! The path the host is served at, which the HTTP handler reads from each
    "! request: empty at the root of the server. Only a plain URL path is
    "! taken, so it goes into an attribute or a script string as it is.
    CLASS-METHODS set_base
      IMPORTING
        iv_base TYPE string.

    "! A route of the host, such as /dispatch, as a page links or posts to it.
    CLASS-METHODS url
      IMPORTING
        iv_path       TYPE string
      RETURNING
        VALUE(rv_url) TYPE string.

  PRIVATE SECTION.
    CONSTANTS c_path_characters TYPE string
      VALUE 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789/-_.~%'.

    CLASS-DATA mv_base TYPE string.

    CLASS-METHODS normalize_identifier
      IMPORTING
        iv_text        TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.
ENDCLASS.

CLASS zcl_gg_host_html IMPLEMENTATION.

  METHOD escape_text.
    rv_text = iv_text.
    REPLACE ALL OCCURRENCES OF '&' IN rv_text WITH '&amp;'.
    REPLACE ALL OCCURRENCES OF '<' IN rv_text WITH '&lt;'.
    REPLACE ALL OCCURRENCES OF '>' IN rv_text WITH '&gt;'.
    REPLACE ALL OCCURRENCES OF `"` IN rv_text WITH '&quot;'.
    REPLACE ALL OCCURRENCES OF `'` IN rv_text WITH '&#39;'.
  ENDMETHOD.

  METHOD escape_attribute.
    rv_text = escape_text( iv_text ).
  ENDMETHOD.

  METHOD set_base.
* No //, which would start a URL of another host.
    IF iv_base CO c_path_characters AND iv_base CP '/*' AND iv_base NS '//'.
      mv_base = iv_base.
    ELSE.
      CLEAR mv_base.
    ENDIF.
  ENDMETHOD.

  METHOD url.
    rv_url = mv_base && iv_path.
  ENDMETHOD.

  METHOD normalize_identifier.
    DATA lv_char TYPE c LENGTH 1.
    DATA lv_source TYPE string.

    lv_source = iv_text.
    DO strlen( lv_source ) TIMES.
      DATA(lv_offset) = sy-index - 1.
      lv_char = lv_source+lv_offset(1).
      IF ( lv_char >= 'A' AND lv_char <= 'Z' )
          OR ( lv_char >= 'a' AND lv_char <= 'z' )
          OR ( lv_char >= '0' AND lv_char <= '9' )
          OR lv_char = '-'
          OR lv_char = '_'.
        rv_text = rv_text && lv_char.
      ELSE.
        rv_text = rv_text && '-'.
      ENDIF.
    ENDDO.
    IF rv_text IS INITIAL.
      rv_text = 'x'.
    ENDIF.
  ENDMETHOD.

  METHOD identifier.
    rv_id = |gg-{ normalize_identifier( iv_scope ) }|.
    IF iv_program IS NOT INITIAL.
      rv_id = rv_id && |-p-{ normalize_identifier( iv_program ) }|.
    ENDIF.
    IF iv_name IS NOT INITIAL.
      rv_id = rv_id && |-n-{ normalize_identifier( iv_name ) }|.
    ENDIF.
    IF iv_index > 0.
      rv_id = rv_id && |-r-{ iv_index }|.
    ENDIF.
  ENDMETHOD.

  METHOD attribute.
    IF iv_optional = abap_true AND iv_value IS INITIAL.
      RETURN.
    ENDIF.
    rv_attr = | { normalize_identifier( iv_name ) }="{ escape_attribute( iv_value ) }"|.
  ENDMETHOD.

  METHOD attributes.
    DATA lt_attributes TYPE ty_attributes.

    lt_attributes = it_attributes.
    SORT lt_attributes BY name.
    LOOP AT lt_attributes INTO DATA(ls_attribute).
      rv_attrs = rv_attrs && attribute(
        iv_name     = ls_attribute-name
        iv_value    = ls_attribute-value
        iv_optional = ls_attribute-optional ).
    ENDLOOP.
  ENDMETHOD.

  METHOD open_tag.
    rv_tag = |<{ normalize_identifier( iv_name ) }{ iv_attributes }>|.
  ENDMETHOD.

  METHOD close_tag.
    rv_tag = |</{ normalize_identifier( iv_name ) }>|.
  ENDMETHOD.

  METHOD void_tag.
    rv_tag = |<{ normalize_identifier( iv_name ) }{ iv_attributes }>|.
  ENDMETHOD.

  METHOD text_node.
    rv_text = escape_text( iv_text ).
  ENDMETHOD.

  METHOD document.
    DATA lv_content_class TYPE string.
    DATA ls_message TYPE zif_gg_session_types_v1=>ty_message.

    lv_content_class = COND string( WHEN iv_kind = zif_gg_host_html_v1=>page_dynpro THEN ` wb-runtime-content--dynpro` ELSE `` ).
    rv_html = |<!doctype html><html lang="en"><head>|.
    rv_html = rv_html && |<meta charset="utf-8">|.
    rv_html = rv_html && |<meta name="viewport" content="width=device-width,initial-scale=1">|.
    rv_html = rv_html && |<title>{ escape_text( iv_title ) }</title>|.
    rv_html = rv_html && |<style{ attribute( iv_name     = `nonce`
                                             iv_value    = iv_csp_nonce
                                             iv_optional = abap_true ) }>|.
    rv_html = rv_html && zcl_gg_workbench_utility=>render_styles( ).
    rv_html = rv_html && |:root\{font-family:var(--gg-content-font);color-scheme:light;\}|.
    rv_html = rv_html && |body\{line-height:1.25;\}|.
    rv_html = rv_html && |main\{max-width:100%;overflow:auto;\}|.
    rv_html = rv_html && |.gg-message\{padding:.5rem;margin:.5rem 0;border:1px solid;\}|.
    rv_html = rv_html && |.gg-error\{color:#b00020;border-color:#b00020;\}|.
    rv_html = rv_html && |.gg-warning\{color:#8a5700;border-color:#8a5700;\}|.
    rv_html = rv_html && |.gg-success\{color:#146c2e;border-color:#146c2e;\}|.
    rv_html = rv_html && |.gg-list\{font-family:var(--gg-mono-font);font-size:18px;white-space:pre;overflow:auto;\}|.
    rv_html = rv_html && |.gg-list-line\{display:block;min-height:22px;line-height:22px;\}|
              && |.gg-list-heading-line\{min-height:22px;line-height:22px;\}|.
    rv_html = rv_html && |.gg-list-line button\{font:inherit;color:inherit;background:none;border:0;padding:0;text-align:left;\}|.
    rv_html = rv_html && |.gg-list-check\{width:1.4ch;height:1.4ch;margin:0 -.2ch;vertical-align:middle;\}|.
    rv_html = rv_html && |.gg-list-input\{box-sizing:border-box;height:20px;padding:0;border:0;border-bottom:1px solid var(--gg-border-dark);background:#fff;color:inherit;font:inherit;\}|.
    rv_html = rv_html && |.gg-list-page\{break-after:page;margin-bottom:1rem;\}|.
    rv_html = rv_html
              && |.gg-list-page-header\{display:flex;justify-content:space-between;gap:1rem;min-height:22px;margin:0;padding:0;border-bottom:1px solid var(--gg-border-dark);box-sizing:border-box;color:#075e9a;|
              && |font:inherit;font-weight:400;line-height:22px;\}|.
    rv_html = rv_html && |.gg-list-page-title\{min-width:0;overflow:hidden;text-overflow:ellipsis;\}|.
    rv_html = rv_html && |.gg-list-page-number\{flex:0 0 auto;\}|.
    rv_html = rv_html && |.gg-list-fragment\{white-space:pre;\}|.
* The colors of FORMAT COLOR; INVERSE colors the text instead of its background.
    rv_html = rv_html && |.gg-symbol\{display:inline-block;width:1ch;text-align:center;overflow:visible;\}|.
    rv_html = rv_html && |.gg-list .gg-format\{color:#000;font-weight:400;border-top:0;text-decoration:none;\}|.
    rv_html = rv_html && |.gg-list .gg-color-background.gg-intensified\{color:#003d84!important;\}|.
    rv_html = rv_html && |.gg-list .gg-color-heading\{background:#cfeaf2;\}|.
    rv_html = rv_html && |.gg-list .gg-color-normal\{background:#d9e5f0;\}|.
    rv_html = rv_html && |.gg-list .gg-color-total\{background:#fcf6b8;\}|.
    rv_html = rv_html && |.gg-list .gg-color-key\{background:#cce3e3;\}|.
    rv_html = rv_html && |.gg-list .gg-color-positive\{background:#c6f9c1;\}|.
    rv_html = rv_html && |.gg-list .gg-color-negative\{background:#ffc4bd;\}|.
    rv_html = rv_html && |.gg-list .gg-color-group\{background:#f6dcc0;\}|.
    rv_html = rv_html && |.gg-list .gg-intensified\{color:#000!important;\}|.
    rv_html = rv_html && |.gg-list .gg-color-heading.gg-intensified\{background:#a6e5f4;\}|.
    rv_html = rv_html && |.gg-list .gg-color-normal.gg-intensified\{background:#c3d6e6;\}|.
    rv_html = rv_html && |.gg-list .gg-color-total.gg-intensified\{background:#fbec6e;\}|.
    rv_html = rv_html && |.gg-list .gg-color-key.gg-intensified\{background:#a2c3ea;\}|.
    rv_html = rv_html && |.gg-list .gg-color-positive.gg-intensified\{background:#94e58c;\}|.
    rv_html = rv_html && |.gg-list .gg-color-negative.gg-intensified\{background:#ff9b91;\}|.
    rv_html = rv_html && |.gg-list .gg-color-group.gg-intensified\{background:#f0b987;\}|.
    rv_html = rv_html && |.gg-list .gg-inverse.gg-format\{background:none;\}|.
    rv_html = rv_html && |.gg-list .gg-inverse.gg-color-heading\{color:#00708a!important;\}|.
    rv_html = rv_html && |.gg-list .gg-inverse.gg-color-normal\{color:#456a8c!important;\}|.
    rv_html = rv_html && |.gg-list .gg-inverse.gg-color-total\{color:#8a7400!important;\}|.
    rv_html = rv_html && |.gg-list .gg-inverse.gg-color-key\{color:#2c618d!important;\}|.
    rv_html = rv_html && |.gg-list .gg-inverse.gg-color-positive\{color:#146c2e!important;\}|.
    rv_html = rv_html && |.gg-list .gg-inverse.gg-color-negative\{color:#b50004!important;\}|.
    rv_html = rv_html && |.gg-list .gg-inverse.gg-color-group\{color:#a05a14!important;\}|.
    rv_html = rv_html && |.gg-page\{display:flex;flex-direction:column;gap:8px;max-width:100%;\}|.
    rv_html = rv_html && |.gg-page--list\{height:100%;min-height:0;\}|.
    rv_html = rv_html && |.gg-page--list>form\{display:flex;flex-direction:column;flex:1 1 auto;min-height:0;\}|.
    rv_html = rv_html && |.gg-page--list>form>.gg-work-area\{flex:1 1 auto;min-height:0;overflow:auto;\}|.
* Docked containers take the sides of the window, see CL_GUI_CONTROL=>RENDER_DOCKS;
* --gg-dl, -dt, -dr and -db are what they take from the screen. The containers
* keep to the window; what the screen has beyond it is scrolled to.
    rv_html = rv_html && |.gg-page--docked\{height:100%;min-height:0;box-sizing:border-box;container-type:size;\}|.
    rv_html = rv_html && |.gg-page--docked>.gg-work-area\{display:flex;flex-direction:column;flex:1 1 auto;min-height:0;padding:0;\}|.
    rv_html = rv_html && |.gg-page--docked>.gg-work-area>.gg-dynpro\{display:flex;flex-direction:column;flex:1 1 0;min-width:0;min-height:0!important;overflow:visible;\}|.
    rv_html = rv_html && |.gg-page--docked>.gg-work-area>.gg-dynpro>form\{position:relative;flex:1 1 auto;margin:var(--gg-dt) var(--gg-dr) var(--gg-db) var(--gg-dl);\}|.
    rv_html = rv_html && |.gg-page--docked>.gg-selection>form,.gg-page--list.gg-page--docked>form\{position:relative;flex:1 1 auto;box-sizing:border-box;padding:var(--gg-dt) var(--gg-dr) var(--gg-db) var(--gg-dl);\}|.
* The window keeps its margin around the entry fields, not around the containers.
    rv_html = rv_html && |.wb-runtime-content:has(>main>.gg-page--docked)\{padding:0!important;\}|.
    rv_html = rv_html && |.gg-page--docked>.gg-selection>form\{padding:calc(var(--gg-dt) + 14px) calc(var(--gg-dr) + 18px) calc(var(--gg-db) + 14px) calc(var(--gg-dl) + 18px);\}|.
    rv_html = rv_html && |.gg-docks\{position:absolute;inset:0;z-index:4;pointer-events:none;\}.gg-docks>*\{pointer-events:auto;\}|.
    rv_html = rv_html && |.gg-page--docked>.gg-work-area>.gg-dynpro>form>.gg-docks\{inset:calc(-1 * var(--gg-dt)) calc(-1 * var(--gg-dr)) calc(-1 * var(--gg-db)) calc(-1 * var(--gg-dl));\}|.
    rv_html = rv_html && |.gg-dock\{position:absolute;box-sizing:border-box;overflow:auto;background:var(--gg-work-area);\}.gg-dock-sash\{position:absolute;\}|.
    rv_html = rv_html && |.gg-dock-sash[aria-orientation=vertical]\{cursor:col-resize;\}.gg-dock-sash[aria-orientation=horizontal]\{cursor:row-resize;\}|.
    rv_html = rv_html && |.gg-instruction-region,.gg-work-area,.gg-action-row\{min-width:0;box-sizing:border-box;\}|.
* Controls on the default screen cover the dynpro, and a dynpro holding them
* fills the scrolling main region, so they follow the window as it is resized.
    rv_html = rv_html && |.gg-page--screen\{height:100%;min-height:0;box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-page--screen>.gg-work-area\{display:flex;flex-direction:column;flex:1 1 auto;min-height:0;\}|.
    rv_html = rv_html && |.gg-page--screen>.gg-work-area>.gg-dynpro\{flex:1 1 auto;\}|.
    rv_html = rv_html && |.gg-controls-screen\{position:relative;min-height:240px;\}|.
    rv_html = rv_html && |.gg-work-area>.gg-dynpro>form>.gg-controls-screen\{position:absolute;inset:0;min-height:0;\}|.
    rv_html = rv_html && |.gg-controls-standalone\{display:flow-root;pointer-events:none;\}|.
    rv_html = rv_html && |.gg-controls-standalone>.gg-control\{pointer-events:none;\}|.
    rv_html = rv_html && |.gg-controls-standalone>.gg-control[title="HTML viewer"]\{pointer-events:auto;\}|.
    rv_html = rv_html
              && |.gg-controls-standalone>.gg-control input,.gg-controls-standalone>.gg-control select,.gg-controls-standalone>.gg-control textarea,.gg-controls-standalone>.gg-control button,.gg-controls-standalone>|
              && |.gg-control a,.gg-controls-standalone>.gg-control iframe,.gg-controls-standalone>.gg-control [role=button],.gg-controls-standalone>.gg-control [tabindex]\{pointer-events:auto;\}|.
    rv_html = rv_html && |.gg-controls-standalone .gg-external\{position:relative;z-index:1;pointer-events:auto;\}|.
    rv_html = rv_html && |.gg-controls-standalone .gg-control-toolbar\{z-index:2;\}|.
* An ALV on the full screen covers the work area, like in SAP GUI. A list with
* lines of its own shows the ALV below them.
    DATA(lv_alv_screen) = `.gg-list:not(:has(>:not(.gg-controls,script))):has(>.gg-controls>.gg-external)`.
    rv_html = rv_html
              && |.wb-runtime-content:has(.gg-list>.gg-controls>.gg-external):not(:has(.gg-list>:not(.gg-controls,script)))\{margin:0;padding:0;border-width:0;border-radius:0;\}|
              && |{ lv_alv_screen }\{height:100%;overflow:hidden;font-family:inherit;font-size:13px;white-space:normal;\}|
              && |{ lv_alv_screen }>.gg-controls\{height:100%;min-height:0 !important;\}|
              && |{ lv_alv_screen }>.gg-controls>.gg-external\{height:100%;margin:0 !important;\}|
              && |{ lv_alv_screen } .gg-external>.gg-alv\{display:flex;flex-direction:column;height:100%;box-sizing:border-box;overflow:hidden;\}|
              && |{ lv_alv_screen } .gg-external>.gg-alv>.gg-alv-grid-area\{flex:1 1 auto;min-height:0;overflow:auto;background:#cbdbea;\}|.
* Its functions are the application toolbar below the title, and what stands
* above and below the list is a pane of its own.
    rv_html = rv_html
              && |{ lv_alv_screen } .gg-external>.gg-alv\{border:0;padding:0;background:#e9f0f7;\}|
              && |{ lv_alv_screen } .gg-external>.gg-alv>.gg-alv-toolbar\{flex:0 0 auto;gap:2px;min-height:32px;padding:2px 14px;border:0;border-bottom:1px solid var(--gg-border-dark);background:#dce8f3;overflow-x:auto;|
              && |\}{ lv_alv_screen } .gg-external .gg-alv-toolbar button\{border-color:transparent;background:transparent;color:#15589a;\}|
              && |{ lv_alv_screen } .gg-external .gg-alv-toolbar button:hover:not(:disabled),{ lv_alv_screen } .gg-external .gg-alv-toolbar button:focus-visible\{border-color:#86a9cc;background:#d9e8f7;\}|
              && |{ lv_alv_screen } .gg-external .gg-alv-toolbar button:disabled\{background:transparent;color:#a8afb6;\}|
              && |{ lv_alv_screen } .gg-external .gg-alv-grid-area\{margin:0 4px;\}|
              && |{ lv_alv_screen } .gg-external .gg-salv-top-of-list,{ lv_alv_screen } .gg-external .gg-salv-end-of-list\{flex:0 0 auto;max-height:30%;overflow:auto;margin:4px;padding:6px 12px;border:1px solid #9fb6cb;|
              && |border-top-color:#5c738a;background:#edf3f9;\}|.
* A modeless dialog box floats over the screen at the position the program
* gives it, and everything in it can be used.
    rv_html = rv_html && |.gg-dialog-modeless\{z-index:20;display:flex;flex-direction:column;overflow:hidden;background:#fff;border:1px solid #526b91;box-shadow:4px 5px 14px rgba(24,48,78,.28);pointer-events:auto;\}|.
    rv_html = rv_html
              && |.gg-dialog-title\{flex:0 0 25px;display:flex;align-items:center;gap:8px;padding:0 2px 0 8px;background:linear-gradient(#8197bb,#657da9);color:#fff;font-size:12px;font-weight:600;box-sizing:border-box;|
              && |\}|.
    rv_html = rv_html && |.gg-dialog-title\{cursor:move;touch-action:none;user-select:none;\}.gg-dialog-modeless\{resize:both;min-width:80px;min-height:40px;\}|.
    rv_html = rv_html && |.gg-dialog-title>span\{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;\}|.
    rv_html = rv_html
              && |.gg-dialog-close\{display:flex;align-items:center;justify-content:center;width:21px;height:21px;padding:0;border:1px solid transparent;border-radius:2px;background:transparent;color:#fff;|
              && |cursor:pointer;\}|.
    rv_html = rv_html && |.gg-dialog-close:hover,.gg-dialog-close:focus-visible\{background:#c94b4b;border-color:#fff8;\}|.
    rv_html = rv_html && |.gg-dialog-body\{position:relative;flex:1;min-height:0;overflow:hidden;background:#fff;box-sizing:border-box;\}|.
* A modal one keeps everything behind it out of reach, without dimming it. The
* functions of its list are at the bottom.
    rv_html = rv_html && |.gg-dialog-shield\{position:fixed;inset:0;z-index:890;pointer-events:auto;\}.gg-dialog-modal\{z-index:895;\}|.
    rv_html = rv_html
              && |.gg-dialog-modal .gg-alv\{display:flex;flex-direction:column;height:100%;box-sizing:border-box;border:0;\}.gg-dialog-modal .gg-alv-grid-area\{flex:1 1 auto;min-height:0;overflow:auto;\}|
              && |.gg-dialog-modal .gg-alv-toolbar\{order:9;flex:0 0 auto;border-top:1px solid #8ca6c2;border-bottom:0;overflow:auto hidden;\}.gg-dialog-modal .gg-alv-toolbar>:first-child\{margin-left:auto;\}|
              && |.gg-dialog-modal .gg-external-list\{height:100%;overflow:auto;\}.gg-dialog-footer\{display:flex;justify-content:flex-end;padding:3px 6px;border-top:1px solid #8ca6c2;background:#dce8f3;\}|.
    rv_html = rv_html && |.gg-dialog-body>.gg-control\{position:relative!important;left:0!important;top:0!important;width:100%!important;height:100%!important;\}|.
    rv_html = rv_html && |.gg-instruction-region\{display:flex;flex-direction:column;gap:4px;\}|.
    rv_html = rv_html && |.gg-action-row\{position:relative;z-index:30;display:flex;align-items:center;gap:8px;min-height:28px;padding:4px 0;border-top:1px solid var(--gg-border);box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-state-focused:focus,.gg-state-focused:focus-visible\{outline:2px solid #2668a3;outline-offset:2px;\}|.
    rv_html = rv_html && |.gg-state-selected,[aria-selected=true],[aria-current=true]\{background:#c7dced;color:#102f4d;\}|.
    rv_html = rv_html && |.gg-state-changed,[data-state~="changed"]\{box-shadow:inset 3px 0 #d4a000;\}|.
    rv_html = rv_html && |.gg-state-disabled,[disabled],[aria-disabled=true]\{opacity:.62;cursor:default;\}|.
* A text, an output field and a custom control take no input, but their
* content is as readable as any other.
    rv_html = rv_html && |.gg-dynpro-control.gg-state-disabled:not(button,:has(>button)),.gg-dynpro input[disabled],.gg-dynpro textarea[disabled]\{opacity:1;\}|.
* An empty required field carries the ticked box drawn at its right edge.
* The browser does not enforce required (submits are formnovalidate), so
* :invalid means empty here; disabled and read-only fields never match it.
    rv_html = rv_html
              && |input[required]:is([type=text],[type=password]):invalid\{background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 12 12'%3E%3Crect x='.5' y='.5' width='11' |
              && |height='11' rx='1.5' fill='%23fff' stroke='%235b7790'/%3E%3Cpath d='M3 6.2l2 2 4-4.4' fill='none' stroke='%232c618d' stroke-width='1.6'/%3E%3C/svg%3E");background-repeat:no-repeat;|
              && |background-position:right 4px center;background-size:12px 12px;\}|.
    rv_html = rv_html && |.gg-state-error,[aria-invalid=true],[data-state~="error"]\{border-color:#b00020;color:#8f001b;\}|.
    rv_html = rv_html && |.gg-state-warning,[data-state~="warning"]\{border-color:#c08100;color:#704700;\}|.
    rv_html = rv_html && |.gg-state-total\{font-weight:700;border-top:1px solid #6f879b;\}|.
    rv_html = rv_html && |.gg-state-subtotal\{font-weight:600;border-top:1px solid #9eb5c8;\}|.
    rv_html = rv_html && |.gg-state-hotspot\{color:#075e9a;text-decoration:underline;text-decoration-style:dotted;cursor:pointer;\}|.
    rv_html = rv_html && |.gg-state-readonly\{color:#4f6476;\}|.
    rv_html = rv_html && |.gg-intensified\{color:#064b99 !important;font-weight:600;\}|.
    rv_html = rv_html && |.gg-list .gg-state-selected\{background:#c7dced;\}|.
    rv_html = rv_html && |.gg-list .gg-state-changed\{border-left:3px solid #d4a000;padding-left:4px;\}|.
    rv_html = rv_html && |.gg-alv table\{border-collapse:collapse;background:#fff;color:#123b64;font-size:13px;\}|.
    rv_html = rv_html && |.gg-alv\{max-width:100%;overflow:auto;\}|.
    rv_html = rv_html && |.gg-alv>header h2\{margin:0;padding:3px 4px;font-size:20px;line-height:28px;font-weight:400;color:#111;background:#cbdbea;\}|
              && |.gg-alv>header.gg-alv-small-title h2\{font-size:13px;line-height:18px;font-weight:700;\}|
              && |.gg-alv .gg-alv-selector button\{display:block;width:100%;height:19px;min-height:0;padding:0;border:0;background:none;box-shadow:none;color:#4a5a68;font-size:11px;\}|.
* A hotspot is underlined text; an input cell is white and fills its cell.
    rv_html = rv_html && |.gg-alv table td.gg-grid-cell button.gg-alv-hotspot\{display:inline;width:auto;min-width:0;height:auto;min-height:0;padding:0;border:0;background:none;color:inherit;font:inherit;|
              && |text-decoration:underline;cursor:pointer;box-shadow:none;\}|.
    rv_html = rv_html && |.gg-alv table td.gg-grid-cell:has(>input[type="text"],>select)\{padding:0;background:#fff;\}|
              && |.gg-alv table td.gg-grid-cell>input[type="text"],.gg-alv table td.gg-grid-cell>select\{width:100%;min-width:5ch;height:20px;min-height:0;margin:0;padding:0 4px;border:0;|
              && |border-radius:0;box-shadow:none;background:transparent;font:inherit;color:#111;text-align:inherit;box-sizing:border-box;\}|
              && |.gg-alv table td.gg-grid-cell>input:focus\{outline:1px solid #d79a00;outline-offset:-1px;background:#fff6d6;\}|
              && |.gg-alv table td.gg-grid-cell:has(>.gg-help-button)\{white-space:nowrap;\}.gg-alv table td.gg-grid-cell:has(>.gg-help-button):focus-within>input\{width:calc(100% - 22px);\}|
              && |.gg-alv table td.gg-grid-cell .gg-help-button\{width:22px;height:20px;min-height:0;padding:0;border-radius:0;\}.gg-alv table td.gg-grid-cell:not(:focus-within) .gg-help-button\{display:none;\}|.
    rv_html = rv_html && |.gg-alv table td.gg-grid-cell button.gg-alv-style-button\{height:19px;min-height:0;padding:0 8px !important;\}|.
    rv_html = rv_html && |.gg-alv tbody .gg-state-readonly\{color:#111;\}.gg-alv .gg-alv-selector\{width:22px;min-width:22px;\}|.
    rv_html = rv_html && |.gg-alv td.gg-alv-mark\{padding:0;width:22px;\}.gg-alv .gg-alv-row-selector\{display:block;width:100%;height:20px;min-height:0;border:0;border-radius:0;|
              && |background:linear-gradient(#eef1f4,#cfd6dc);color:transparent;\}.gg-alv .gg-grid-row.gg-state-selected .gg-alv-row-selector\{background:#ffc95c;\}|.
* In a control the grid fills the whole box, as an ALV grid fills its
* container: title and toolbar keep their height and the table area takes the
* rest, scrolling inside it while the toolbar stays in place.
    rv_html = rv_html && |.gg-control>.gg-alv\{display:flex;flex-direction:column;height:100%;box-sizing:border-box;overflow:hidden;\}|.
    rv_html = rv_html && |.gg-control>.gg-alv>header,.gg-control>.gg-alv>.gg-alv-toolbar\{flex:0 0 auto;\}|.
    rv_html = rv_html
              && |.gg-control>.gg-alv>.gg-alv-grid-area\{|
              && |flex:1 1 auto;min-height:0;overflow:auto;background:#cbdbea;border:1px solid #c1d2e0;box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-alv th,.gg-alv td\{height:21px;padding:1px 4px;border:1px solid #c1d2e0;box-sizing:border-box;white-space:nowrap;text-align:left;\}|.
    rv_html = rv_html && |.gg-alv th\{background:linear-gradient(#e9eef2,#cdd6de);border-color:#a9b8c5;font-weight:400;\}|.
    rv_html = rv_html && |.gg-alv .gg-grid-row td\{background:#dfebf5;\}.gg-alv .gg-grid-row td.gg-grid-key\{background:#a5e4f3;\}|.
    rv_html = rv_html && |.gg-alv table.gg-alv-no-headers thead\{position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%);\}.gg-alv table.gg-alv-fit\{width:100%;\}|
              && |.gg-alv table.gg-alv-no-hlines .gg-grid-row td\{border-top-color:transparent;border-bottom-color:transparent;\}|
              && |.gg-alv table.gg-alv-no-vlines .gg-grid-row td\{border-left-color:transparent;border-right-color:transparent;\}|
              && |.gg-alv table .gg-grid-row td.gg-alv-merged\{color:transparent;border-top-style:hidden;\}.gg-alv table .gg-grid-row td.gg-alv-merged>*\{visibility:hidden;\}|
              && |.gg-alv table td .gg-alv-link\{color:#0b5394;text-decoration:underline;\}|
              && |.gg-alv table td.gg-grid-cell button.gg-alv-box\{width:14px;min-width:14px;height:14px;line-height:12px;padding:0;border:1px solid #6d8397;background:#fff;color:#123b64;text-decoration:none;\}|.
* The list output of a grid looks like an ABAP list.
    rv_html = rv_html && |.gg-alv-list-output table\{font-family:Consolas,monospace;\}.gg-alv-list-output .gg-grid-row td.gg-grid-cell\{border-color:#d6e0e8;border-width:0 1px;background:#fff;\}|
              && |.gg-alv-list-output .gg-grid-row td.gg-grid-key\{background:#e0f3f8;\}|.
    rv_html = rv_html && |.gg-alv table[data-zebra="true"] .gg-grid-row:nth-child(even) td:not(.gg-grid-key)\{background:#f3f8fc;\}|.
    rv_html = rv_html && |.gg-alv .gg-grid-row.gg-state-selected td,.gg-alv .gg-grid-row td.gg-grid-cell.gg-state-selected\{background:#fcdd82;color:#111;\}|
              && |.gg-alv .gg-grid-row.gg-state-selected td\{border-top-color:#d2691e;border-bottom-color:#d2691e;\}|.
    rv_html = rv_html && |.gg-alv-grid-area>table .gg-frozen\{position:sticky;z-index:1;\}.gg-alv-grid-area>table>thead th.gg-frozen\{z-index:2;\}|
              && |.gg-alv-grid-area>table .gg-frozen-edge\{box-shadow:1px 0 0 #5d7a93;\}|.
    rv_html = rv_html && |.gg-alv td.gg-grid-cell:focus\{outline:1px dotted #5a4a00;outline-offset:-2px;\}|.
    rv_html = rv_html && |.gg-alv .gg-grid-row td.gg-grid-cell.gg-state-current\{background:#fef09e;\}.gg-alv th[data-gg-column-select]\{cursor:pointer;\}|.
    rv_html = rv_html && |.gg-alv th[aria-selected="true"]\{background:#ffc95c;\}|.
    rv_html = rv_html && |.gg-alv tfoot td,.gg-alv tr.gg-grid-total td\{background:#fff83f;font-weight:700;\}.gg-alv tr.gg-grid-subtotal td\{background:#fffdbf;font-weight:700;\}|
              && |.gg-alv .gg-grid-row td.gg-grid-cell.gg-state-subtotal\{background:#fffdbf;font-weight:400;\}|
              && |.gg-alv tr.gg-grid-subtotal td.gg-grid-cell:not([data-gg-marks])\{font-weight:400;\}|
              && |.gg-alv td[data-gg-marks]::before\{content:attr(data-gg-marks);float:left;margin-right:8px;color:#7d7400;font-weight:400;\}|
              && |.gg-alv th[data-gg-total]::before\{content:"\\03a3";float:left;margin-right:6px;font-size:10px;\}.gg-alv th[data-gg-total=average]::before\{content:"\\00d8";\}|
              && |.gg-alv th[data-gg-total=minimum]::before\{content:"\\2193";\}.gg-alv th[data-gg-total=maximum]::before\{content:"\\2191";\}|
              && |.gg-alv th[aria-sort]::after\{content:"";display:inline-block;margin-left:4px;vertical-align:top;border:4px solid transparent;border-top-width:0;border-bottom-color:#c00;\}|
              && |.gg-alv th[aria-sort=descending]::after\{border-top:4px solid #c00;border-bottom-width:0;\}|
              && |.gg-alv table td .gg-alv-group\{display:inline-block;width:16px;min-width:0;height:14px;min-height:0;margin:0 3px 0 0;padding:0;border:0;|
              && |background:none;box-shadow:none;vertical-align:middle;position:relative;\}|
              && |.gg-alv-group::before\{content:"";position:absolute;left:4px;top:1px;width:8px;height:6px;border:1px solid #333;border-bottom:0;background:#fff;\}|
              && |.gg-alv-group::after\{content:"";position:absolute;left:1px;top:8px;width:14px;height:4px;border:1px solid #333;background:#fff;box-sizing:border-box;\}|
              && |.gg-alv-group[aria-expanded=false]::before\{border-style:dotted;border-color:#999;\}|
              && |.gg-alv.gg-alv-3d-border\{border:2px inset #c5d3df;box-sizing:border-box;\}.gg-alv-grid-area>table>thead th\{position:sticky;top:0;z-index:1;\}|.
    rv_html = rv_html && |.gg-alv .gg-grid-cell.gg-state-hotspot\{color:#075e9a;text-decoration:underline;text-decoration-style:dotted;\}|.
    rv_html = rv_html && |.gg-alv-tree\{display:flex;flex-direction:column;height:100%;min-height:0;max-width:100%;overflow:hidden;background:#e5eff7;color:#123b64;\}|.
    rv_html = rv_html && |.gg-alv-tree-columns\{flex:1 1 auto;min-height:0;overflow:auto;border:1px solid #9eb7cd;background:#f7fbff;\}|.
    rv_html = rv_html && |.gg-alv-tree table\{width:auto;min-width:0;border-collapse:collapse;table-layout:auto;background:#f7fbff;color:#123b64;font-size:13px;\}|.
    rv_html = rv_html && |.gg-alv-tree th,.gg-alv-tree td\{height:22px;padding:1px 6px;border:1px solid #a9bfd3;white-space:nowrap;text-align:left;box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-alv-tree thead th\{height:23px;background:linear-gradient(#dfe3e7,#c9cfd6);border-color:#aab4bf;color:#000;font-weight:400;\}.gg-alv-tree thead th[data-gg-column-select]\{cursor:pointer;\}|.
    rv_html = rv_html && |.gg-alv-tree tbody th,.gg-alv-tree tbody td\{border:0;color:#000;\}.gg-alv-tree tbody th\{border-right:1px solid #96a2b0;\}|.
* Each level of the hierarchy has a shade of its own, the deepest one shown the
* lightest; a line separates a node from the subnodes shown below it.
    rv_html = rv_html
              && |.gg-alv-tree table:has(tr[aria-level="2"]:not([hidden])) tr[aria-level="1"] :is(th,td)\{background:#eef4fb;\}|
              && |.gg-alv-tree table:has(tr[aria-level="3"]:not([hidden])) tr[aria-level="1"] :is(th,td)\{background:#e2ecf8;\}|
              && |.gg-alv-tree table:has(tr[aria-level="3"]:not([hidden])) tr[aria-level="2"] :is(th,td)\{background:#eef4fb;\}|
              && |.gg-alv-tree tr[aria-level="1"]:not([hidden])+tr[aria-level="2"] :is(th,td),.gg-alv-tree tr[aria-level="2"]:not([hidden])+tr[aria-level="3"] :is(th,td),|
              && |.gg-alv-tree tr[aria-level="2"]:not([hidden])+tr[aria-level="1"] :is(th,td),.gg-alv-tree tr[aria-level="3"]:not([hidden])+tr[aria-level="2"] :is(th,td),|
              && |.gg-alv-tree tr[aria-level="3"]:not([hidden])+tr[aria-level="1"] :is(th,td)\{border-top:1px solid #9eb3c6;\}|.
    rv_html = rv_html && |.gg-alv-tree tbody tr.gg-state-selected :is(th,td),.gg-alv-tree tbody td.gg-state-selected,.gg-alv-tree thead th[aria-selected="true"]\{background:#ffd675 !important;\}|.
    rv_html = rv_html && |.gg-alv-tree tbody tr.gg-state-found th,.gg-alv-tree tbody tr.gg-state-found td\{background:#fff2a8 !important;\}|.
    rv_html = rv_html && |.gg-alv-tree tbody th\{font-weight:400;\}|.
    rv_html = rv_html && |.gg-alv-tree input[type=checkbox]\{accent-color:#6f9fc5;width:14px;height:14px;margin:0;vertical-align:middle;\}|.
    rv_html = rv_html && |@media print\{.gg-print-all .gg-alv-tree tr.gg-tree-node[hidden]\{display:table-row;\}\}|.
    rv_html = rv_html && |.gg-alv-tree-toolbar-spacer\{flex:0 0 32px;\}|.
    rv_html = rv_html && |.gg-alv-tree [role=tree]\{margin:0;padding:0;list-style:none;\}|.
    rv_html = rv_html && |.gg-alv-tree .gg-tree-indent\{display:flex;align-items:center;gap:3px;min-height:18px;box-sizing:border-box;\}|.
    rv_html = rv_html
              && |.gg-alv-tree .gg-tree-disclosure\{display:inline-flex;align-items:center;justify-content:center;width:12px;height:18px;min-height:0;padding:0;border:0;background:transparent;color:#1f2f3f;font:inherit;|
              && |line-height:1;cursor:pointer;\}|.
    rv_html = rv_html && |.gg-alv-tree .gg-tree-disclosure:hover,.gg-alv-tree .gg-tree-disclosure:focus\{background:#c7dced;outline:1px dotted #1f4f73;\}|.
    rv_html = rv_html && |.gg-alv-tree .gg-tree-node-icon\{display:inline-flex;align-items:center;justify-content:center;width:16px;height:16px;color:#2a6b9a;\}|
              && |.gg-tree-node-icon svg:has(use[href$="folder"],use[href$="folder-open"])\{width:16px;height:16px;color:#d9681d;|
              && |--wb-icon-fill:#fdc411;\}#wb-icon-folder,#wb-icon-folder-open\{fill:var(--wb-icon-fill,none);\}|.
    rv_html = rv_html && |.gg-alv-tree .gg-tree-item-link\{color:#075e9a;text-decoration:underline;text-decoration-style:dotted;\}|.
    rv_html = rv_html && |.gg-alv-tree .gg-tree-item-button\{min-height:20px;padding:1px 8px;border:1px solid #bca848;background:#fff2a8;color:#25384a;border-radius:2px;\}|.
    rv_html = rv_html && |.gg-alv-tree .gg-alv-tree-cell--number\{text-align:right;\}|.
    rv_html = rv_html && |.gg-alv-tree tbody td.gg-alv-tree-cell--total\{color:#0a4a94;\}|.
    rv_html = rv_html && |.gg-alv-tree .gg-alv-tree-filler\{border-right:0;\}|.
    rv_html = rv_html && |.gg-alv-tree-title\{flex:0 0 auto;margin:0;padding:4px 8px;font-size:14px;\}|.
    rv_html = rv_html && |.gg-tree-style-2\{font-weight:600;color:#064b99;\}.gg-tree-style-3\{color:#7a8794;\}.gg-tree-style-4\{font-weight:600;color:#b00020;\}|.
    rv_html = rv_html && |.gg-tree-style-5 th,.gg-tree-style-5 td,span.gg-tree-style-5\{background:#f5c4c4;\}.gg-tree-style-6 th,.gg-tree-style-6 td,span.gg-tree-style-6\{background:#cbe8c5;\}|.
    rv_html = rv_html && |.gg-tree-style-7 th,.gg-tree-style-7 td,span.gg-tree-style-7\{background:#fdf0a6;\}.gg-tree-style-8 th,.gg-tree-style-8 td,span.gg-tree-style-8\{background:#cfe3f5;\}|.
    rv_html = rv_html && |.gg-tree-style-9 th,.gg-tree-style-9 td,span.gg-tree-style-9\{background:#e6dcf3;\}.gg-tree-style-10 th,.gg-tree-style-10 td,span.gg-tree-style-10\{background:#fbdcbc;\}|.
    rv_html = rv_html && |.gg-calendar-week-scroll\{max-width:100%;overflow:auto;border:1px solid #9ab0c4;background:#fff;color:#123b64;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid\{border-collapse:collapse;table-layout:fixed;min-width:max-content;font:12px Arial,sans-serif;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid th,.gg-calendar-week-grid td\{min-width:30px;height:24px;padding:2px 4px;border:1px solid #c5d3df;text-align:center;box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-month-heading\{min-width:0;background:#e2edf6;color:#173c5e;font-weight:700;white-space:nowrap;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-week-number\{background:#f0f4f7;color:#4b647a;font-weight:600;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-weekday\{position:sticky;left:0;z-index:1;min-width:34px;background:#e8eef3;color:#3d586f;font-weight:600;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-weekend\{background:#f5f7f9;color:#748392;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid thead tr:first-child th:first-child\{position:sticky;left:0;z-index:2;background:#e2edf6;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-today\{outline:2px solid #c23b22;outline-offset:-2px;\}|
              && |.gg-calendar-week-grid td.gg-calendar-color-1\{background:#c8dbe9;\}|
              && |.gg-calendar-week-grid td.gg-calendar-color-2\{background:#eef2f5;\}|
              && |.gg-calendar-week-grid td.gg-calendar-color-3\{background:#fff6a6;\}|
              && |.gg-calendar-week-grid td.gg-calendar-color-4\{background:#b9dbf0;\}|
              && |.gg-calendar-week-grid td.gg-calendar-color-5\{background:#b5e3a1;\}|
              && |.gg-calendar-week-grid td.gg-calendar-color-6\{background:#f7a99b;\}|
              && |.gg-calendar-week-grid td.gg-calendar-color-7\{background:#fbc98a;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-selected\{background:#c5e3f7;color:#123b64;font-weight:700;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-marked\{box-shadow:inset 0 -3px #e0a126;\}|.
* A day the program listens to is a button that looks like the day cell.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-date>button\{all:unset;display:block;width:100%;height:100%;cursor:pointer;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-date:hover\{background:#e3f0fa;\}|.
    rv_html = rv_html && |.gg-calendar-week-grid .gg-calendar-date>button:focus-visible\{outline:2px solid #2668a3;outline-offset:-2px;\}|.
    rv_html = rv_html && |.gg-calendar-day-info\{display:none;\}|.
    rv_html = rv_html && |[role=tree]\{margin:0;padding:4px 8px;list-style:none;\}|.
    rv_html = rv_html && |.gg-tree-node\{display:block;min-height:22px;padding:2px 6px;box-sizing:border-box;\}|.
    rv_html = rv_html && |tr.gg-tree-node\{display:table-row;\}|.
    rv_html = rv_html && |.gg-tree-node[hidden]\{display:none;\}|.
    rv_html = rv_html && |.gg-tree-node.gg-state-selected\{background:#c7dced;color:#102f4d;font-weight:600;\}|.
* The simple, list and column trees: each level has its shade, and a line sets off a change of level.
* The selection marks the text only, as in SAP GUI.
    rv_html = rv_html && |.gg-tree-control\{position:relative;width:100%;height:100%;min-height:0;overflow:auto;box-sizing:border-box;border:1px solid #9eb3c6;color:#000;font-size:13px;\}|.
    rv_html = rv_html && |.gg-tree-control.gg-tree-no-frame\{border:0;\}|.
    rv_html = rv_html && |.gg-tree-shade-0\{background:#f7fafe;\}|.
    rv_html = rv_html && |.gg-tree-shade-1\{background:#eef4fb;\}|.
    rv_html = rv_html && |.gg-tree-shade-2\{background:#e2ecf8;\}|.
    rv_html = rv_html && |.gg-tree\{list-style:none;margin:0;padding:0;min-width:max-content;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-node\{position:relative;display:flex;align-items:center;min-height:20px;padding:0;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-node[hidden]\{display:none;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-node.gg-state-selected,.gg-tree-control .gg-state-selected\{color:inherit;font-weight:inherit;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-node.gg-tree-shade-0\{background:#f7fafe;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-node.gg-tree-shade-1\{background:#eef4fb;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-node.gg-tree-shade-2\{background:#e2ecf8;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-line,.gg-column-tree .gg-tree-line>*\{border-top:1px solid #9eb3c6;\}|.
    rv_html = rv_html && |.gg-tree-cell\{display:inline-flex;align-items:center;gap:3px;min-height:20px;box-sizing:border-box;white-space:nowrap;\}|.
    rv_html = rv_html
              && |.gg-tree-control .gg-tree-toggle\{display:inline-flex;align-items:center;justify-content:center;flex:0 0 14px;width:14px;height:16px;min-height:0;margin:0;padding:0;|
              && |border:0;background:transparent;color:#33506b;font-size:12px;line-height:1;\}|.
    rv_html = rv_html && |.gg-tree-control button.gg-tree-toggle\{cursor:pointer;\}|.
    rv_html = rv_html && |.gg-tree-control button.gg-tree-toggle:hover\{color:#d9681d;\}|.
    rv_html = rv_html
              && |.gg-tree-control .gg-tree-node-icon,.gg-tree-control .gg-tree-item-icon\{display:inline-flex;align-items:center;justify-content:center;flex:0 0 16px;width:16px;|
              && |height:16px;color:#33506b;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-node-icon svg,.gg-tree-control .gg-tree-item-icon svg\{width:16px;height:16px;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-node-icon svg:has(use[href$="folder"],use[href$="folder-open"])\{color:#c98d00;fill:#fdc411;\}|.
    rv_html = rv_html && |.gg-tree-label,.gg-tree-item\{display:inline-flex;align-items:center;gap:3px;min-height:18px;padding:0 3px;box-sizing:border-box;white-space:pre;\}|.
    rv_html = rv_html && |.gg-tree-control [data-gg-click-event]\{cursor:default;\}|.
    rv_html = rv_html && |.gg-tree-control [data-gg-click-event]:focus\{outline:1px dotted #1f4f73;outline-offset:-1px;\}|.
    rv_html = rv_html
              && |.gg-tree-control .gg-tree-node.gg-state-selected>.gg-tree-cell>.gg-tree-label,.gg-column-tree-node.gg-state-selected .gg-tree-label,|
              && |.gg-tree-item.gg-state-selected\{background:#ffd675;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-state-disabled,.gg-tree-control [aria-disabled=true]\{color:#7a8794;\}|.
    rv_html = rv_html && |.gg-tree-item-link\{color:#075e9a;text-decoration:underline;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-item-link[data-gg-click-event]\{cursor:pointer;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-item-button\{min-height:18px;padding:0 8px;border:1px solid #bca848;border-radius:2px;background:#ffee9f;color:#000;font:inherit;\}|.
    rv_html = rv_html
              && |.gg-tree-box\{display:inline-block;flex:0 0 12px;width:12px;height:12px;border:1px solid #6b8299;background:#fff;color:#123b64;font-size:12px;line-height:11px;|
              && |text-align:center;box-sizing:border-box;\}|.
* The check box and link items are buttons for the browser only.
    rv_html = rv_html && |.gg-tree-control button.gg-tree-item:not(.gg-tree-item-button)\{margin:0;padding:0 3px;min-width:0;min-height:18px;border:0;background:none;box-shadow:none;font:inherit;\}|.
    rv_html = rv_html && |.gg-tree-control button.gg-tree-item-checkbox\{color:inherit;\}.gg-tree-control button.gg-tree-item-link\{color:#075e9a;\}|.
    rv_html = rv_html && |.gg-tree-control button.gg-tree-item.gg-tree-item.gg-state-selected\{background:#ffd675;\}|.
    rv_html = rv_html && |.gg-tree-item-checkbox:disabled .gg-tree-box\{background:#e3e7ea;\}[aria-checked=true]>.gg-tree-box::after\{content:"\\2713";\}|.
    rv_html = rv_html && |.gg-control textarea\{resize:none;\}|.
    rv_html = rv_html && |.gg-tree-font-fixed\{font-family:Consolas,"Courier New",monospace;\}|.
    rv_html = rv_html && |.gg-tree-bgcolor\{background:#c0c0c0;\}|.
    rv_html = rv_html && |.gg-tree-list\{display:inline-flex;align-items:center;min-height:20px;white-space:nowrap;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-align-right\{justify-content:flex-end;text-align:right;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-align-center\{justify-content:center;text-align:center;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-tree-toggle-right\{flex-direction:row-reverse;\}|.
    rv_html = rv_html && |.gg-tree-header\{position:sticky;top:0;z-index:2;display:flex;min-width:max-content;\}|.
    rv_html = rv_html
              && |.gg-tree-header-cell,.gg-column-tree thead th,.gg-column-tree thead td\{height:22px;padding:0 4px;border:0;border-right:1px solid #b5bfc8;border-bottom:1px solid #9eb3c6;|
              && |background:linear-gradient(#f4f5f6,#dfe3e6);color:#000;font-weight:400;text-align:left;white-space:nowrap;box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-tree-header-cell\{position:relative;display:inline-flex;align-items:center;flex:0 0 auto;\}|.
    rv_html = rv_html && |.gg-column-tree\{border-collapse:separate;border-spacing:0;width:100%;table-layout:fixed;background:transparent;font-size:13px;\}|.
    rv_html = rv_html && |.gg-column-tree thead th,.gg-column-tree thead td\{position:sticky;top:0;z-index:2;\}|.
    rv_html = rv_html && |.gg-column-tree tbody th,.gg-column-tree tbody td\{height:20px;padding:0;border:0;background:transparent;color:inherit;font-weight:400;text-align:left;white-space:nowrap;\}|.
    rv_html = rv_html && |.gg-column-tree tbody th.gg-tree-hierarchy\{position:relative;border-right:1px solid #9eb3c6;\}|.
    rv_html = rv_html && |.gg-column-tree .gg-tree-shade-0\{background:#f7fafe;\}|.
    rv_html = rv_html && |.gg-column-tree .gg-tree-shade-1\{background:#eef4fb;\}|.
    rv_html = rv_html && |.gg-column-tree .gg-tree-shade-2\{background:#e2ecf8;\}|.
    rv_html = rv_html && |.gg-column-tree tbody td .gg-tree-item\{display:flex;\}|.
    rv_html = rv_html && |.gg-column-tree .gg-tree-filler\{border-right:0;\}.gg-column-tree .gg-tree-cell,.gg-column-tree tbody td .gg-tree-item\{max-width:100%;overflow:hidden;\}|.
    rv_html = rv_html && |.gg-column-tree tr[hidden]\{display:none;\}|.
    rv_html = rv_html && |.gg-tree-control .gg-context-popup\{position:absolute;left:32px;top:100%;z-index:20;\}|.
* The bar between two panes of a splitter, with the grip in its middle.
    rv_html = rv_html && |.gg-splitter-sash\{display:flex;align-items:center;justify-content:center;z-index:3;background:#dce6ee;touch-action:none;\}|.
    rv_html = rv_html && |.gg-splitter-sash[data-gg-sash=column]\{cursor:col-resize;\}.gg-splitter-sash[data-gg-sash=row]\{cursor:row-resize;\}|.
    rv_html = rv_html && |.gg-splitter-sash[data-gg-sash]::after,.gg-dock-sash::after\{content:"";width:2px;height:18px;|
              && |background:repeating-linear-gradient(#7f95a8 0 2px,transparent 2px 4px);\}|.
    rv_html = rv_html && |.gg-splitter-sash[data-gg-sash=row]::after,.gg-dock-sash[aria-orientation=horizontal]::after\{width:18px;height:2px;|
              && |background:repeating-linear-gradient(90deg,#7f95a8 0 2px,transparent 2px 4px);\}|.
    rv_html = rv_html && |.gg-splitter-sash:focus-visible,.gg-splitter-sash--active\{outline:0;background:#9fbcd8;\}|.
    rv_html = rv_html && |.gg-chart\{margin:0;padding:8px;background:#fff;color:#123b64;font-size:12px;\}|.
    rv_html = rv_html && |.gg-chart figcaption\{font-weight:700;font-size:14px;margin-bottom:4px;\}|.
    rv_html = rv_html && |.gg-chart svg\{max-width:100%;height:auto;\}|.
    rv_html = rv_html && |.gg-chart svg text\{fill:#123b64;font-size:11px;\}|.
    rv_html = rv_html && |.gg-chart-legend\{display:flex;gap:14px;list-style:none;margin:4px 0;padding:0;\}|.
    rv_html = rv_html && |.gg-chart-swatch\{display:inline-block;width:10px;height:10px;margin-right:4px;\}|.
    rv_html = rv_html && |.gg-chart-data\{border-collapse:collapse;margin-top:6px;\}|.
    rv_html = rv_html && |.gg-chart-data caption\{text-align:left;font-weight:600;\}|.
    rv_html = rv_html && |.gg-chart-data th,.gg-chart-data td\{border:1px solid #c1d2e0;padding:1px 8px;text-align:left;\}|.
    rv_html = rv_html && |.gg-salv-top-of-list,.gg-salv-end-of-list\{margin:6px 0;color:#123b64;\}|.
    rv_html = rv_html && |.gg-print-only\{display:none;\}@media print\{.gg-print-only\{display:block;\}.gg-screen-only\{display:none;\}\}|.
    rv_html = rv_html && |.gg-external .gg-salv-form-grid,.gg-external .gg-salv-form-grid td,.gg-salv-form-grid td\{border:0;background:transparent;\}.gg-salv-form-grid td\{padding:2px 12px 2px 0;\}|.
    rv_html = rv_html && |.gg-salv-form-header\{font-size:18px;font-weight:400;color:#000;\}|.
    rv_html = rv_html && |.gg-alv th[style*="max-width"],.gg-alv td[style*="max-width"]\{overflow:hidden;text-overflow:ellipsis;\}.gg-alv td[style*="max-width"]>input\{min-width:0!important;\}|
              && |.gg-alv th.gg-col-edge\{cursor:col-resize!important;\}.gg-alv th.gg-col-before\{box-shadow:inset 3px 0 0 #c00;\}.gg-alv th.gg-col-after\{box-shadow:inset -3px 0 0 #c00;\}|.
    rv_html = rv_html && |.gg-alv td.gg-state-error\{outline:2px solid #f2664f;outline-offset:-2px;\}.gg-alv td.gg-state-error,.gg-alv td.gg-state-error input\{color:#f2664f;font-weight:700;\}|.
* The dialogs of a grid or tree are windows over the page, as in SAP GUI: a title
* bar, and the buttons at the bottom right.
    rv_html = rv_html
              && |.gg-alv-layout-dialog\{position:fixed;left:50%;top:18vh;transform:translateX(-50%);z-index:896;display:flex;flex-direction:column;min-width:420px;max-width:92vw;max-height:76vh;|
              && |box-sizing:border-box;border:1px solid #526b91;border-radius:3px 3px 0 0;background:#e9f0f7;box-shadow:4px 5px 14px rgba(24,48,78,.35);font-size:12px;text-align:left;pointer-events:auto;\}|.
    rv_html = rv_html && |.gg-dialog-title h3\{flex:1;min-width:0;margin:0;font-size:12px;font-weight:600;color:inherit;\}|.
    rv_html = rv_html && |.gg-dialog-content\{display:flex;flex-direction:column;gap:8px;flex:1 1 auto;min-height:0;overflow:auto;padding:10px;\}|.
    rv_html = rv_html
              && |.gg-dialog-fields\{display:flex;flex-direction:column;gap:5px;\}.gg-alv-layout-dialog .gg-dialog-fields>label:not([class])\{display:grid;grid-template-columns:140px 1fr;\}|
              && |.gg-dialog-check,.gg-dialog-fields>.gg-dialog-option\{margin-left:146px;\}.gg-alv-layout-dialog .gg-dialog-message\{display:flex;align-items:center;gap:14px;margin-top:8px;\}|.
    rv_html = rv_html
              && |.gg-dialog-chooser\{display:flex;gap:12px;align-items:center;\}.gg-dialog-chooser-buttons\{display:flex;flex-direction:column;gap:4px;\}|
              && |.gg-dialog-columns\{flex:1 1 230px;min-width:230px;height:260px;overflow:auto;background:#cbdaea;\}.gg-dialog-columns h4\{margin:0;padding:6px 4px;font-size:18px;font-weight:400;color:#111;\}|
              && |.gg-dialog-column-head\{padding:2px 4px;background:#d5dbe1;border:1px solid #b9c6d3;\}.gg-dialog-columns ul\{margin:0;padding:0;list-style:none;\}|
              && |.gg-dialog-columns li\{background:#dfebf5;border-bottom:1px solid #c3d3e2;\}.gg-dialog-columns li label\{padding:2px 4px;cursor:pointer;\}.gg-dialog-columns li:has(label :checked)\{background:#fddb82\}|
              && |.gg-dialog-columns label input\{position:absolute;opacity:0;width:1px;height:1px;\}.gg-dialog-columns li:focus-within\{outline:1px dotted #333;outline-offset:-1px;\}|.
    rv_html = rv_html
              && |.gg-dialog-group\{border:1px solid #a9bfd6;background:#dde9f4;\}.gg-dialog-group h4\{margin:0;padding:2px 8px;font-size:12px;font-weight:400;background:linear-gradient(#cddfee,#b9cfe2);\}|
              && |.gg-dialog-ranges\{margin:6px 10px 12px;\}.gg-dialog-ranges th\{min-width:180px;font-weight:400;text-align:left;\}.gg-dialog-ranges td\{padding:2px 5px;\}|.
    rv_html = rv_html
              && |.gg-alv-layout-dialog button:not(.gg-dialog-close)\{display:inline-flex;align-items:center;justify-content:center;gap:5px;min-width:26px;height:24px;padding:1px 5px;\}|
              && |.gg-alv-layout-dialog button .wb-icon\{width:16px;height:16px;\}|.
    rv_html = rv_html && |.gg-alv-layout-dialog p\{margin:0;\}|.
    rv_html = rv_html
              && |.gg-dialog-tabs\{display:flex;gap:2px;margin-bottom:-8px;padding-left:10px;border-bottom:3px solid #8cb0d4;\}|
              && |.gg-alv-layout-dialog .gg-dialog-tabs button\{border:1px solid #9db4cc;border-bottom:0;border-radius:6px 6px 0 0;background:linear-gradient(#dbe7f3,#c3d6e8);color:#111;\}|
              && |.gg-alv-layout-dialog .gg-dialog-tabs button[aria-selected=true]\{background:#8cb0d4;\}|
              && |.gg-dialog-panel\{width:680px;max-width:100%;min-height:380px;box-sizing:border-box;padding:12px;border:1px solid #9db4cc;border-top:0;background:#dfebf5;\}|.
    rv_html = rv_html
              && |.gg-dialog-options\{display:flex;flex-direction:column;gap:6px;\}.gg-dialog-list-tools\{display:flex;gap:4px;min-height:26px;padding:2px 4px;\}|
              && |.gg-dialog-column-head\{display:flex;\}.gg-dialog-column-head span:first-child,.gg-dialog-columns li label\{flex:1;min-width:0;\}|
              && |.gg-dialog-column-head span+span\{flex:0 0 116px;\}.gg-dialog-columns li\{display:flex;align-items:stretch;\}|
              && |.gg-dialog-columns li select\{flex:0 0 116px;width:116px;height:22px;border:0;\}|
              && |.gg-dialog-chosen\{flex:1 1 330px;\}.gg-dialog-panel .gg-dialog-columns\{height:340px;\}.gg-dialog-panel p+.gg-dialog-chooser>.gg-dialog-columns\{height:300px;\}|
              && |.gg-alv-layout-dialog .gg-dialog-columns input.gg-dialog-subtotal\{flex:0 0 14px;height:14px;margin:4px 24px!important;\}|
              && |.gg-dialog-column-head span.gg-dialog-subtotal\{flex:0 0 62px;\}|.
    rv_html = rv_html
              && |.gg-dialog-layouts\{min-width:560px;height:250px;margin:8px 0;overflow:auto;background:#cbdaea;\}.gg-dialog-layouts h4\{margin:0;padding:6px 4px;font-size:18px;font-weight:400;color:#111;\}|
              && |.gg-alv-layout-dialog .gg-dialog-layouts table\{width:100%;border-collapse:collapse;\}|
              && |.gg-dialog-layouts th\{text-align:left;font-weight:400;\}.gg-dialog-layouts thead td,.gg-dialog-layouts th\{background:#d5dbe1;\}|
              && |.gg-dialog-layouts tbody td\{padding:1px 4px;background:#dfebf5;border-bottom:1px solid #c3d3e2;\}.gg-dialog-layouts tr:has(:checked) td\{background:#fddb82;\}|
              && |.gg-alv-layout-dialog .gg-dialog-layouts button\{height:20px;border:0;background:transparent;text-decoration:underline;\}|.
    rv_html = rv_html && |.gg-alv-layout-dialog label\{display:flex;align-items:center;gap:6px;\}|.
    rv_html = rv_html && |.gg-alv-layout-dialog footer\{display:flex;gap:4px;justify-content:flex-end;padding:5px 8px;border-top:1px solid #8ca6c2;background:#dce8f3;\}|.
    rv_html = rv_html && |.gg-alv-layout-dialog table\{min-width:0;\}|.
    rv_html = rv_html && |.gg-alv-layout-error\{color:#8a1f17;font-weight:600;\}|.
    rv_html = rv_html
              && |.gg-control-toolbar,.gg-alv-toolbar\{display:flex;align-items:center;gap:4px;min-height:26px;padding:2px 4px;background:linear-gradient(var(--gg-panel),var(--gg-work-area));border:1px solid |
              && |var(--gg-border-dark);box-sizing:border-box;\}|.
    rv_html = rv_html
              && |div.gg-control-toolbar button,div.gg-alv-toolbar button\{min-height:26px;padding:2px 8px;border:1px solid #8a8064;border-radius:1px;background:linear-gradient(#fffbdc,#ffee9f);color:#000;|
              && |font:inherit;cursor:pointer;\}.gg-control-toolbar button:disabled,.gg-alv-toolbar button:disabled\{background:#eee8cf;color:#8b8b80;cursor:default;\}|.
    rv_html = rv_html && |.gg-control-toolbar button,.gg-alv-toolbar button,.gg-textedit-tool-button\{display:inline-flex;align-items:center;justify-content:center;gap:3px;\}|.
    rv_html = rv_html && |div.gg-alv-toolbar .gg-alv-tool-button\{width:26px;padding:2px;\}|.
    rv_html = rv_html && |.gg-control-toolbar\{align-items:flex-start;align-content:flex-start;flex-wrap:wrap;\}|.
    rv_html = rv_html
              && |.gg-toolbar-split\{display:inline-flex;align-items:stretch;\}.gg-toolbar-dropdown\{position:relative;display:inline-block;\}|
              && |.gg-toolbar-dropdown>summary\{list-style:none;display:inline-flex;align-items:center;gap:3px;min-height:26px;box-sizing:border-box;padding:2px 5px;border:1px solid #8a8064;|
              && |border-radius:1px;background:linear-gradient(#fffbdc,#ffee9f);color:#000;cursor:pointer;\}.gg-toolbar-arrow\{font-size:10px;\}|
              && |div.gg-control .gg-toolbar-split .gg-toolbar-menu-button\{padding:2px 4px;\}|
              && |.gg-toolbar-dropdown>.gg-menu\{position:absolute;top:100%;left:0;z-index:40;\}.gg-control:has(details[open],.gg-context-popup)\{overflow:visible;z-index:30;\}|.
    rv_html = rv_html
              && |.gg-menu\{margin:0;padding:2px;min-width:170px;width:max-content;list-style:none;border:1px solid #6b8298;background:#fff;box-shadow:2px 3px 6px #0004;color:#1a2b3c;text-align:left;font-weight:400;\}|
              && |.gg-menu li\{margin:0;padding:0;position:relative;\}.gg-menu li>button,.gg-submenu>summary\{display:flex;align-items:center;gap:6px;width:100%;box-sizing:border-box;min-height:24px;|
              && |padding:3px 22px;border:0;background:transparent;color:inherit;font:inherit;text-align:left;justify-content:flex-start;cursor:pointer;white-space:nowrap;\}|
              && |.gg-menu li>button:hover,.gg-menu li>button:focus-visible,.gg-submenu>summary:hover,.gg-submenu[open]>summary\{background:#d9e8f5;\}|
              && |.gg-menu li>button:disabled\{color:#8b98a5;background:transparent;cursor:default;\}|.
    rv_html = rv_html
              && |.gg-menu li>button[aria-checked="true"]::before\{content:"\\2713";position:absolute;left:7px;\}.gg-submenu>summary\{list-style:none;\}.gg-submenu>summary::after\{content:"\\25B8";margin-left:auto;\}|
              && |.gg-submenu>.gg-menu\{position:absolute;left:100%;top:-3px;z-index:41;\}.gg-menu-separator\{height:1px;margin:3px 0 !important;background:#b8c6d3;\}|
              && |.gg-context-popup\{position:relative;height:0;z-index:40;\}.gg-context-popup>.gg-menu\{position:absolute;left:24px;top:0;\}|.
    rv_html = rv_html
              && |.gg-menu li>button.gg-menu-default\{font-weight:700;\}|
              && |.gg-control-toolbar button[aria-pressed="true"]\{background:#fce9b0;border-color:#c79a2b;box-shadow:inset 1px 1px 2px #0003;\}|
              && |.gg-toolbar-separator\{align-self:stretch;width:1px;min-height:18px;margin:2px 2px;background:#a9bccd;\}|
              && |.gg-toolbar-vertical\{flex-direction:column;flex-wrap:nowrap;align-items:stretch;width:max-content;\}.gg-toolbar-vertical>button\{justify-content:flex-start;\}|
              && |.gg-toolbar-vertical>.gg-toolbar-separator\{width:auto;min-height:1px;height:1px;\}|.
    rv_html = rv_html && |.gg-textedit-shell\{display:flex;flex-direction:column;box-sizing:border-box;\}.gg-textedit-toolbar\{display:flex;align-items:center;gap:2px;flex:0 0 auto;padding:2px 0;\}|.
    rv_html = rv_html && |.gg-textedit-gap\{width:8px;\}div.gg-textedit-toolbar .gg-textedit-tool-button\{min-width:26px;min-height:24px;padding:2px 4px;border:1px solid #8a8064;border-radius:1px;|.
    rv_html = rv_html && |background:linear-gradient(#fffbdc,#ffee9f);color:#000;cursor:pointer;\}div.gg-textedit-toolbar .gg-textedit-tool-button:disabled\{border-color:#c5bfa8;color:#a5a396;cursor:default;\}|.
    rv_html = rv_html && |.gg-textedit-body\{position:relative;display:flex;flex:1;min-height:0;background:#fff;border:1px solid #333;outline:1px solid #333;outline-offset:-3px;\}|.
    rv_html = rv_html
              && |.gg-textedit-body>.gg-textedit-text\{flex:1;width:100%;min-width:0;height:100%;margin:0;padding:3px 9px;border:0;border-radius:0;box-sizing:border-box;resize:none;background:none;|
              && |color:#000;position:relative;font:13px/18px Tahoma,Verdana,sans-serif;\}|.
    rv_html = rv_html
              && |.gg-textedit-body>.gg-textedit-text:focus\{outline:0;\}.gg-textedit-layer\{display:none;position:absolute;inset:0;padding:3px 9px;box-sizing:border-box;overflow:hidden;|
              && |white-space:pre-wrap;overflow-wrap:break-word;color:#000;font:13px/18px Tahoma,Verdana,sans-serif;\}|.
    rv_html = rv_html
              && |.gg-textedit-fixed>.gg-textedit-text,.gg-textedit-fixed>.gg-textedit-layer\{font-family:"Courier New",Consolas,monospace;|
              && |\}.gg-textedit-layer:has(+textarea[wrap="off"])\{white-space:pre;\}|.
    rv_html = rv_html
              && |.gg-textedit-colored>.gg-textedit-layer\{display:block;\}.gg-textedit-colored>.gg-textedit-text\{color:transparent;caret-color:#000;\}.gg-textedit-highlight\{color:#0b70b8;|
              && |\}.gg-textedit-breakpoint\{background:#ffd9d9;\}|.
    rv_html = rv_html
              && |.gg-textedit-statusbar\{display:flex;flex:0 0 auto;padding:2px 0;background:#f0f0f0;font:12px Tahoma,Verdana,sans-serif;color:#000;\}.gg-textedit-statusbar>span\{flex:0 0 170px;|
              && |padding:1px 6px;border-right:1px solid #c8c8c8;white-space:nowrap;overflow:hidden;\}|.
    rv_html = rv_html && |.gg-textedit-statusbar>.gg-textedit-message\{flex:1;min-width:0;text-overflow:ellipsis;\}|.
    rv_html = rv_html
              && |.gg-textedit-find\{position:absolute;left:60px;top:50px;z-index:30;display:grid;grid-template-columns:1fr auto;gap:8px 16px;padding:10px 14px;background:#f0f0f0;|
              && |border:1px solid #8a9bab;box-shadow:0 6px 18px #0004;color:#000;\}|.
    rv_html = rv_html
              && |.gg-textedit-find[hidden]\{display:none;\}.gg-textedit-find>h3\{grid-column:1/-1;margin:0;font:600 13px Tahoma,Verdana,sans-serif;\}.gg-textedit-find label\{display:block;margin:4px 0;|
              && |white-space:nowrap;\}|.
    rv_html = rv_html && |.gg-textedit-find p\{min-height:16px;margin:4px 0;\}.gg-textedit-find-buttons\{display:flex;flex-direction:column;gap:4px;\}|.
    rv_html = rv_html && |.gg-control-toolbar .wb-icon,.gg-alv-toolbar .wb-icon,.gg-textedit-toolbar .wb-icon\{width:16px;height:16px;flex:0 0 16px;\}|.
    rv_html = rv_html
              && |.gg-modal-backdrop\{position:fixed;inset:0;z-index:900;display:flex;align-items:center;justify-content:center;padding:24px;box-sizing:border-box;background:rgba(19,45,72,.48);backdrop-filter:blur(2px);|
              && |\}|.
    rv_html = rv_html
              && |.gg-modal-panel\{display:flex;flex-direction:column;width:min(760px,100%);max-height:calc(100vh - 48px);overflow:auto;background:#fff;border:1px solid #7594b2;border-radius:4px;box-shadow:0 18px 48px |
              && |rgba(18,52,84,.34);color:#1d2d3e;\}|.
    rv_html = rv_html
              && |.gg-modal-header\{display:flex;align-items:center;justify-content:space-between;gap:16px;padding:10px 14px;background:linear-gradient(#f8fbfe,#e2edf7);border-bottom:1px solid #b4c8db;color:#174a80;|
              && |font-size:14px;font-weight:650;\}|.
    rv_html = rv_html && |.gg-modal-kind\{font-size:11px;font-weight:400;color:#55738f;text-transform:uppercase;\}|.
    rv_html = rv_html && |.gg-modal-panel>.gg-page\{padding:12px 14px 16px;\}|.
    rv_html = rv_html && |.gg-modal-footer\{display:flex;gap:6px;padding:8px 14px;border-top:1px solid #b4c8db;background:#dce8f3;\}|.
    rv_html = rv_html
              && |.gg-free-selection-modal\{position:fixed;inset:0;z-index:950;display:flex;align-items:center;justify-content:center;padding:24px;box-sizing:border-box;background:rgba(19,45,72,.48);|
              && |backdrop-filter:blur(2px);\}|.
    rv_html = rv_html && |.gg-free-selection-modal--fullscreen\{align-items:stretch;justify-content:stretch;padding:12px;\}|.
    rv_html = rv_html
              && |.gg-free-selection-panel\{display:flex;flex-direction:column;width:min(900px,100%);max-height:calc(100vh - 48px);overflow:hidden;background:#fff;border:1px solid #7594b2;border-radius:4px;box-shadow:0 |
              && |18px 48px rgba(18,52,84,.34);color:#1d2d3e;\}|.
    rv_html = rv_html && |.gg-free-selection-modal--fullscreen .gg-free-selection-panel\{width:100%;max-height:none;\}|.
    rv_html = rv_html
              && |.gg-free-selection-header\{display:flex;align-items:center;justify-content:space-between;gap:16px;padding:10px 14px;background:linear-gradient(#f8fbfe,#e2edf7);border-bottom:1px solid #b4c8db;|
              && |color:#174a80;\}|.
    rv_html = rv_html && |.gg-free-selection-header h2\{margin:0;font-size:16px;font-weight:650;\}|.
    rv_html = rv_html && |.gg-free-selection-header span\{font-size:11px;color:#55738f;text-transform:uppercase;\}|.
    rv_html = rv_html && |.gg-free-selection-body\{display:grid;grid-template-columns:minmax(190px,.7fr) minmax(0,1.6fr);gap:0;min-height:0;overflow:auto;background:#f8fbfe;\}|.
    rv_html = rv_html && |.gg-free-selection-tree,.gg-free-selection-criteria\{padding:14px;\}|.
    rv_html = rv_html && |.gg-free-selection-tree\{border-right:1px solid #b4c8db;background:#e3eff8;\}|.
    rv_html = rv_html && |.gg-free-selection-tree h3,.gg-free-selection-criteria h3\{margin:0 0 10px;color:#174a80;font-size:13px;\}|.
    rv_html = rv_html && |.gg-free-selection-tree-item\{display:flex;align-items:center;gap:7px;min-height:28px;padding:3px 6px;border:1px solid transparent;color:#1d456c;cursor:pointer;\}|.
    rv_html = rv_html && |.gg-free-selection-tree-item:hover,.gg-free-selection-tree-item:focus-within\{border-color:#86a9cc;background:#eef6fd;\}|.
    rv_html = rv_html && |.gg-free-selection-row\{display:grid;grid-template-columns:minmax(9rem,1fr) 6.5rem 6.5rem minmax(7rem,1fr) minmax(7rem,1fr);gap:6px;align-items:center;margin-bottom:7px;\}|.
    rv_html = rv_html && |.gg-free-selection-row label\{color:#123b64;font-weight:600;\}|.
    rv_html = rv_html
              && |.gg-free-selection-row input,.gg-free-selection-row select\{height:26px;min-width:0;padding:2px 5px;border:1px solid #8daac4;border-radius:2px;background:var(--gg-input);color:#123b64;font:inherit;|
              && |box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-free-selection-row input:focus:not([readonly]),.gg-free-selection-row select:focus\{background-color:#fff1a6;\}|.
    rv_html = rv_html && |.gg-free-selection-actions\{display:flex;align-items:center;gap:8px;padding:10px 14px;border-top:1px solid #b4c8db;background:#e3eff8;\}|.
    rv_html = rv_html
              && |.gg-free-selection-actions button\{min-height:28px;padding:3px 14px;border:1px solid #8c8c8c;border-radius:2px;background:linear-gradient(#fffbd2,#fff3a3);color:#2b2a13;font:inherit;cursor:pointer;\}|.
    rv_html = rv_html && |.gg-free-selection-actions button:hover,.gg-free-selection-actions button:focus\{background:#fff;border-color:#5e8fbd;outline:0;\}|.
    rv_html = rv_html && |.wb-icon-sprite\{position:absolute;width:0;height:0;overflow:hidden;\}|.
    rv_html = rv_html && |.wb-icon\{display:inline-block;width:1em;height:1em;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round;vertical-align:middle;\}|.
    rv_html = rv_html && |.gg-selection\{max-width:100%;padding:0 0 16px;color:#123b64;\}|.
    rv_html = rv_html && |.gg-selection>form\{display:flex;flex-direction:column;gap:2px;\}|.
    rv_html = rv_html
              && |.gg-selection fieldset\{min-width:0;margin:.75rem 0;padding:.75rem;border:1px solid var(--gg-border-dark);border-radius:2px;background:linear-gradient(var(--gg-panel),var(--gg-work-area));box-shadow:0 |
              && |1px 4px rgba(34,67,102,.12);\}|.
    rv_html = rv_html && |.gg-selection>form>input[type=hidden]+fieldset\{margin-top:0;\}|.
    rv_html = rv_html && |.gg-selection fieldset>legend\{padding:0 7px;color:#123b64;font-size:13px;font-weight:600;\}|.
    rv_html = rv_html && |.gg-selection-line\{display:flex;align-items:center;gap:10px;min-height:28px;padding:1px 0;\}|.
    rv_html = rv_html && |.gg-selection-line .gg-field\{display:flex;align-items:center;min-height:26px;width:auto;margin:0;padding:0;\}|.
    rv_html = rv_html && |.gg-selection-line .gg-field>label\{min-width:0;margin:0 6px 0 0;white-space:nowrap;\}|.
    rv_html = rv_html && |.gg-selection-line .gg-parameter>input[type=text]\{width:20ch;min-width:0;\}|.
    rv_html = rv_html && |.gg-selection-comment\{margin:4px 0;color:#123b64;\}|.
    rv_html = rv_html && |.gg-selection-line .gg-selection-comment\{margin:0;\}|.
    rv_html = rv_html && |.gg-selection-uline\{width:70ch;max-width:100%;margin:4px 0;border:0;border-top:1px solid #315a7f;\}|.
    rv_html = rv_html && |.gg-selection-skip\{height:12px;\}|.
    rv_html = rv_html && |.gg-field\{display:flex;gap:.5rem;align-items:center;margin:.35rem 0;\}|.
    rv_html = rv_html && |.gg-selection .gg-field\{min-height:var(--gg-row);margin:0;padding:1px 0;box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-selection .gg-field label\{min-width:12rem;color:#123b64;font-weight:400;\}|.
* An input is sized by the size attribute the renderer derives from the
* declared type, so a date, an integer and a long text differ in width the way
* they do on a dynpro. Only the lower bound is fixed here.
    rv_html = rv_html && |.gg-selection .gg-parameter>input[type=text]\{width:auto;min-width:5rem;max-width:100%;\}|.
    rv_html = rv_html && |.gg-selection .gg-parameter>select\{width:auto;min-width:10rem;max-width:100%;\}|.
    rv_html = rv_html && |.gg-selection .gg-type-text,.gg-selection .gg-type-date,.gg-selection .gg-type-time\{text-align:left;\}|.
    rv_html = rv_html && |.gg-selection .gg-type-number,.gg-dynpro .gg-type-number,.gg-alv .gg-type-number,.gg-alv table .gg-align-right\{text-align:right;\}|.
    rv_html = rv_html && |.gg-alv table .gg-align-center\{text-align:center;\}.gg-alv table .gg-align-left\{text-align:left;\}|.
    rv_html = rv_html && |.gg-salv-hierseq tbody tr[data-level="1"] td\{background:#e8f0f7;font-weight:700;\}.gg-salv-hierseq tr[data-level="2"]>:first-child\{padding-left:24px;\}|.
    rv_html = rv_html
              && |.gg-selection input[type=text],.gg-selection select\{height:var(--gg-row);padding:2px 6px;border:1px solid var(--gg-border-dark);border-radius:1px;background:var(--gg-input);color:#123b64;|
              && |box-sizing:border-box;font:inherit;box-shadow:inset 0 1px 2px rgba(54,87,116,.18);\}|.
    rv_html = rv_html && |.gg-selection input[type=text]:focus,.gg-selection select:focus\{border-color:#5e8fbd;box-shadow:0 0 0 2px rgba(94,143,189,.25),inset 0 1px 2px rgba(54,87,116,.18);outline:0;\}|.
* Only the field holding the cursor is yellow.
    rv_html = rv_html && |.gg-selection input[type=text]:focus:not([readonly]),.gg-selection select:focus\{background-color:#fff1a6;\}|.
    rv_html = rv_html && |.gg-selection input[readonly]\{background:#dfebf5;\}|.
    rv_html = rv_html && |.gg-selection input:disabled,.gg-selection select:disabled\{background:#d1d1d1;color:#808080;cursor:default;\}|.
    rv_html = rv_html && |.gg-selection .gg-choice\{gap:8px;min-height:26px;padding:2px 0;\}|.
    rv_html = rv_html && |.gg-selection .gg-choice input[type=checkbox],.gg-selection .gg-choice input[type=radio]\{width:14px;height:14px;margin:0;accent-color:#28679e;\}|.
    rv_html = rv_html && |.gg-selection .gg-choice label\{min-width:0;cursor:pointer;\}|.
* A select-option is a row in the same label column as the parameters, so the
* group carries no frame of its own. Row numbers appear only once a range has
* more than one row to distinguish.
    rv_html = rv_html && |.gg-selection .gg-range\{align-items:flex-start;padding:1px 0;\}|.
    rv_html = rv_html && |.gg-range-name\{flex:0 0 auto;min-width:12rem;padding-top:3px;color:#123b64;\}|.
    rv_html = rv_html && |.gg-range-list\{flex:1 1 auto;min-width:0;display:grid;gap:2px;\}|.
* The columns are sized by their content, not stretched across the card, so a
* two character carrier range does not span the full width the way it did.
    rv_html = rv_html
              && |.gg-range-row\{display:grid;grid-template-columns:auto auto auto 22px 22px;justify-content:start;align-items:center;gap:5px;min-height:26px;padding:1px 0;border:0;background:transparent;|
              && |box-shadow:none;\}|.
    rv_html = rv_html && |.gg-range-list--numbered .gg-range-row\{grid-template-columns:24px auto auto auto 22px 22px;\}|.
    rv_html = rv_html && |.gg-range-list--numbered .gg-range-row--single\{grid-template-columns:24px auto 22px 22px;\}|.
    rv_html = rv_html
              && |.gg-range-index\{display:inline-flex;align-items:center;justify-content:center;width:20px;height:20px;border:1px solid #8daac4;border-radius:1px;background:#d5e6f3;color:#2c618d;font-size:11px;|
              && |font-weight:700;\}|.
* From and To sit next to their own input, so they must not take the 12rem
* label column that the field labels to their left occupy.
    rv_html = rv_html && |.gg-range-input\{width:auto;min-width:5rem;\}|.
    rv_html = rv_html && |.gg-range-to\{color:#315a7f;font-size:12px;\}|.
    rv_html = rv_html && |.gg-range-row--single\{grid-template-columns:auto 22px 22px;\}|.
    rv_html = rv_html
              && |.gg-selection button:not(.gg-help-button)\{min-height:26px;padding:2px 12px;border:1px solid #8c8c8c;border-radius:2px;background:linear-gradient(#fefefe,#d9d9d9);color:#163e6b;font:inherit;|
              && |cursor:pointer;box-shadow:none;\}|.
    rv_html = rv_html && |.gg-selection button:not(.gg-help-button):hover,.gg-selection button:not(.gg-help-button):focus\{background:linear-gradient(#fff,#c7dced);border-color:#5e8fbd;outline:0;\}|.
    rv_html = rv_html && |.gg-selection button:not(.gg-help-button):disabled\{background:#d1d1d1;color:#808080;cursor:default;\}|.
    rv_html = rv_html && |.gg-selection-line>button.gg-selection-button,|
              && |.gg-selection>form>button.gg-selection-button\{align-self:flex-start;width:auto;background:linear-gradient(#fffbd2,var(--gg-action));border-color:#a68e37;color:#2b2a13;\}|.
    rv_html = rv_html && |.gg-selection-button .wb-icon\{width:14px;height:14px;vertical-align:-2px;margin-right:5px;\}|.
* The tab strip stands on the page background. The panel below it is framed
* like a block, and the selected tab joins the panel by covering its top border.
    rv_html = rv_html && |.gg-selection nav[role=tablist]\{position:relative;z-index:1;display:flex;align-items:flex-end;gap:2px;padding:0 6px;background:transparent;\}|.
    rv_html = rv_html
              && |.gg-selection nav[role=tablist] button\{min-height:28px;margin:0;padding:3px 15px;border:1px solid var(--gg-border-dark);border-bottom:0;border-radius:3px 3px 0 0;background:linear-gradient(#e8f2fa,|
              && |#bfd5e8);color:#163e6b;white-space:nowrap;box-shadow:none;\}|.
    rv_html = rv_html && |.gg-selection nav[role=tablist] button[aria-selected=true]\{margin-bottom:-1px;padding-bottom:4px;background:var(--gg-panel);color:#102f4d;font-weight:600;\}|.
    rv_html = rv_html && |.gg-tabstrip\{min-width:0;margin:.75rem 0;\}|.
    rv_html = rv_html && |.gg-selection>form>input[type=hidden]+.gg-tabstrip\{margin-top:0;\}|.
    rv_html = rv_html
              && |.gg-tab-panel\{min-width:0;padding:.75rem;border:1px solid var(--gg-border-dark);border-radius:2px;background:linear-gradient(var(--gg-panel),var(--gg-work-area));box-shadow:0 1px 4px rgba(34,67,102,|
              && |.12);\}|.
    rv_html = rv_html && |.gg-selection .gg-message\{margin:0 0 8px;padding:8px 10px;border-radius:2px;box-shadow:none;\}|.
    rv_html = rv_html && |.gg-selection>form>p\{margin:4px 0;color:#315a7f;\}|.
    rv_html = rv_html && |.gg-selection>form>hr\{width:100%;margin:4px 0;border:0;border-top:1px solid #8daac4;\}|.
    rv_html = rv_html && |.gg-selection [hidden]\{display:none!important;\}|.
    rv_html = rv_html && |@media(max-width:720px)\{|.
    rv_html = rv_html && |.gg-selection\{padding-bottom:12px;\}|.
    rv_html = rv_html && |.gg-selection .gg-field\{display:grid;grid-template-columns:1fr;gap:4px;padding:4px 0;\}|.
    rv_html = rv_html && |.gg-selection .gg-field>label\{grid-column:1;min-width:0;\}|.
    rv_html = rv_html && |.gg-selection .gg-parameter>input[type=text],.gg-selection .gg-parameter>select\{width:100%;min-width:0;max-width:none;\}|.
    rv_html = rv_html && |.gg-selection .gg-range\{display:grid;grid-template-columns:1fr;gap:4px;\}|.
    rv_html = rv_html && |.gg-range-name\{min-width:0;padding-top:0;\}|.
    rv_html = rv_html && |.gg-selection fieldset\{padding:.6rem .5rem .7rem;\}|.
    rv_html = rv_html && |.gg-range-row,.gg-range-row--single\{grid-template-columns:minmax(0,1fr) minmax(0,2fr);gap:4px;\}|.
    rv_html = rv_html && |.gg-range-index\{grid-column:1 / -1;justify-self:start;\}|.
    rv_html = rv_html && |.gg-range-input\{grid-column:2;\}|.
    rv_html = rv_html && |.gg-range-to\{grid-column:2;\}|.
    rv_html = rv_html && |.gg-range-row--single .gg-range-input\{grid-column:2;\}|.
    rv_html = rv_html && |.gg-range-row .gg-help-button\{justify-self:start;\}|.
    rv_html = rv_html && |\}|.
* --gg-dynpro-width is the width the controls of a fixed layout screen take,
* set by the renderer; the main region scrolls sideways to what the window
* does not show.
    rv_html = rv_html && |.gg-dynpro\{position:relative;min-height:12rem;min-width:var(--gg-dynpro-width,0px);overflow:hidden;|
              && |background:linear-gradient(var(--gg-panel),var(--gg-work-area));box-sizing:border-box;color:#123b64;\}|.
    rv_html = rv_html && |.gg-context-menu\{position:fixed;z-index:1200;min-width:170px;padding:3px;background:#fff;border:1px solid #7594b2;box-shadow:0 4px 14px rgba(18,52,84,.28);color:#123b64;\}|.
    rv_html = rv_html && |.gg-context-menu[hidden]\{display:none;\}|.
    rv_html = rv_html && |.gg-context-menu-list\{display:grid;gap:1px;margin:0;padding:0;list-style:none;\}|.
    rv_html = rv_html && |.gg-context-menu-item\{display:block;width:100%;min-height:26px;padding:3px 12px;border:0;background:transparent;color:#123b64;text-align:left;font:inherit;cursor:pointer;\}|.
    rv_html = rv_html && |.gg-context-menu-item:hover,.gg-context-menu-item:focus\{background:#d9e8f7;outline:0;\}|.
    rv_html = rv_html && |.gg-context-menu-item:disabled\{background:#eee;color:#808080;cursor:default;\}|.
    rv_html = rv_html && |.gg-context-menu-separator\{height:1px;margin:3px 4px;background:#b4c8db;\}|.
    rv_html = rv_html && |.gg-context-menu-group\{padding:3px 0 0;\}|.
    rv_html = rv_html && |.gg-context-menu-group-label\{display:block;padding:2px 12px;color:#55738f;font-size:11px;font-weight:600;\}|.
    rv_html = rv_html && |.gg-dynpro-window\{width:max-content;max-width:100%;border:1px solid #526b91;box-shadow:4px 5px 14px rgba(24,48,78,.28);box-sizing:border-box;overflow:auto;\}|
              && |.gg-dynpro-window>.gg-dialog-title\{height:25px;cursor:default;\}|.
    rv_html = rv_html && |.gg-dynpro-control\{position:absolute;box-sizing:border-box;color:#123b64;font:inherit;\}|.
* A BOX is the group box the Screen Painter draws: a titled band across the top
* of the frame and a body a shade darker than the work area, rather than the
* browser default groove border a bare fieldset would carry.
* The box is an empty fieldset and the fields it encloses are absolutely
* positioned siblings, not children, so it takes the layer below every other
* control for its fill not to paint over them whatever the declaration order.
    rv_html = rv_html && |.gg-dynpro .gg-dynpro-control\{z-index:1;\}|.
    rv_html = rv_html && |.gg-dynpro fieldset.gg-dynpro-control\{z-index:0;min-width:0;margin:0;padding:0;border:1px solid #93b2d0;background:#deebf4;\}|.
* Floating the legend takes it out of the notched-border rendering, so it lays
* out as an ordinary block filling the width of the frame.
    rv_html = rv_html
              && |.gg-dynpro fieldset.gg-dynpro-control>legend\{float:left;width:100%;box-sizing:border-box;margin:0;padding:3px 10px;border-bottom:1px solid #87a3c0;background:linear-gradient(#cddfef,#c1d6ea);|
              && |color:#12314f;font-size:12px;line-height:15px;\}|.
    rv_html = rv_html && |.gg-dynpro input,.gg-dynpro select,.gg-dynpro button\{font:inherit;\}|.
    rv_html = rv_html
              && |.gg-dynpro input[type=text],.gg-dynpro input[type=password],.gg-dynpro select\{height:var(--gg-row);padding:2px 6px;border:1px solid var(--gg-border-dark);border-radius:1px;background:var(--gg-input);|
              && |color:#123b64;box-sizing:border-box;box-shadow:inset 0 1px 2px rgba(54,87,116,.18);\}|.
    rv_html = rv_html && |.gg-dynpro .gg-type-text,.gg-dynpro .gg-type-date,.gg-dynpro .gg-type-time\{text-align:left;\}|.
* Dates and times are fixed width masks, so their digits sit in a fixed pitch
* font that fills the size the renderer derives from the formatted length. The
* element in the selector outranks the font:inherit of the input rules above.
    rv_html = rv_html && |.gg-selection input.gg-type-date,.gg-selection input.gg-type-time,.gg-dynpro input.gg-type-date,.gg-dynpro input.gg-type-time\{font-family:var(--gg-mono-font);\}|.
    rv_html = rv_html && |.gg-dynpro input[type=checkbox],.gg-dynpro input[type=radio]\{width:14px;height:14px;margin:0;flex:0 0 auto;accent-color:#28679e;\}|.
* A checkbox or radio button sits centred on its text, a little apart from it.
* The text box is trimmed to cap height and baseline, so the letters are
* centred, not the line box with the font's extra ascent.
    rv_html = rv_html && |.gg-dynpro label.gg-dynpro-control\{display:flex;align-items:center;gap:6px;\}|.
    rv_html = rv_html && |.gg-dynpro label.gg-dynpro-control>span\{text-box:trim-both cap alphabetic;\}|.
    rv_html = rv_html && |.gg-dynpro-control>input[type=text],.gg-dynpro-control>input[type=password]\{width:100%;\}|.
    rv_html = rv_html && |.gg-dynpro input[type=text]:focus:not([readonly]),.gg-dynpro input[type=password]:focus:not([readonly]),.gg-dynpro select:focus\{background-color:#fff1a6;\}|.
    rv_html = rv_html && |.gg-dynpro button\{min-height:26px;padding:2px 12px;border:1px solid #8c8c8c;border-radius:2px;background:linear-gradient(#fefefe,#d9d9d9);color:#163e6b;cursor:pointer;\}|.
    rv_html = rv_html && |.gg-dynpro button:hover,.gg-dynpro button:focus\{background:linear-gradient(#fff,#c7dced);border-color:#5e8fbd;outline:0;\}|.
    rv_html = rv_html && |.gg-dynpro button:disabled\{background:#d1d1d1;color:#808080;cursor:default;\}|.
    rv_html = rv_html && |.gg-dynpro>form>button.gg-dynpro-control\{background:linear-gradient(#fffbd2,var(--gg-action));border-color:#a68e37;color:#2b2a13;\}|.
    rv_html = rv_html && |.gg-dynpro>form>button.gg-dynpro-control\{display:flex;align-items:center;justify-content:center;gap:8px;\}|.
    rv_html = rv_html && |.gg-dynpro>form>button.gg-dynpro-control .wb-icon\{width:16px;height:16px;\}|.
    rv_html = rv_html && |.gg-dynpro .gg-dynpro-field>label\{display:block;width:100%;height:100%;\}|.
    rv_html = rv_html && |.gg-dynpro .gg-dynpro-field>label>input\{width:100%;\}|.
    rv_html = rv_html && |.gg-dynpro>form>output.gg-dynpro-control\{display:block;overflow:hidden;white-space:nowrap;padding:2px 6px;border:1px solid #8daac4;background:#e4eff8;color:#123b64;box-sizing:border-box;\}|.
    rv_html = rv_html
              && |button.gg-help-button\{display:inline-flex;align-items:center;justify-content:center;min-height:0;width:22px;height:22px;padding:0;border:1px solid #7f9bb5;border-radius:50%;background:#fff;|
              && |color:#123b64;cursor:pointer;box-shadow:0 1px 3px rgba(18,59,100,.35);opacity:0;visibility:hidden;transition:opacity .08s linear;\}|.
    rv_html = rv_html && |button.gg-help-button:hover,button.gg-help-button:focus\{background:#d9eaf9;border-color:#3c74a6;outline:0;\}|.
    rv_html = rv_html && |button.gg-help-button .wb-icon\{width:14px;height:14px;\}|.
    rv_html = rv_html && |button.gg-range-editor-open\{opacity:1;visibility:visible;\}|.
    rv_html = rv_html && |.gg-grid-cell:focus-within .gg-help-button,.gg-field:focus-within .gg-help-button,|
              && |.gg-range:focus-within .gg-help-button,.gg-dynpro-field:focus-within .gg-help-button\{opacity:1;visibility:visible;\}|.
    rv_html = rv_html && |.gg-dynpro .gg-dynpro-field>.gg-help-button\{position:absolute;left:100%;top:2px;margin-left:5px;\}|.
    rv_html = rv_html
              && |.gg-value-help-modal\{position:fixed;inset:0;z-index:1000;display:flex;align-items:center;justify-content:center;padding:24px;box-sizing:border-box;background:rgba(19,45,72,.48);|
              && |backdrop-filter:blur(2px);animation:gg-value-help-in .12s ease-out;\}|.
    rv_html = rv_html && |.gg-value-help-modal[hidden]\{display:none;\}|.
    rv_html = rv_html
              && |.gg-popup-modal\{position:fixed;inset:0;z-index:1100;display:flex;align-items:center;justify-content:center;padding:24px;box-sizing:border-box;background:rgba(19,45,72,.48);backdrop-filter:blur(2px);|
              && |animation:gg-value-help-in .12s ease-out;\}|.
    rv_html = rv_html && |.gg-popup-modal[hidden]\{display:none;\}|.
    rv_html = rv_html && |.gg-popup-panel\{width:min(520px,100%);\}|.
    rv_html = rv_html && |.gg-execute-link\{overflow-wrap:anywhere;\}|.
    rv_html = rv_html && |.gg-popup-body\{display:grid;gap:10px;padding:16px;background:#f8fbfe;color:#1d2d3e;\}|.
    rv_html = rv_html && |.gg-popup-body p\{margin:0;line-height:1.4;\}|.
    rv_html = rv_html && |.gg-popup-field\{display:grid;grid-template-columns:minmax(8rem,auto) minmax(0,1fr);gap:10px;align-items:center;\}|.
    rv_html = rv_html
              && |.gg-popup-field input\{width:100%;height:26px;padding:2px 6px;border:1px solid var(--gg-border-dark);border-radius:2px;background:var(--gg-input);color:#123b64;box-sizing:border-box;font:inherit;\}|.
    rv_html = rv_html && |.gg-popup-actions\{display:flex;justify-content:flex-end;gap:8px;padding:10px 14px;background:#eef5fb;border-top:1px solid #b4c8db;\}|.
    rv_html = rv_html
              && |.gg-range-editor-modal\{position:fixed;inset:0;z-index:1000;display:flex;align-items:center;justify-content:center;padding:24px;box-sizing:border-box;background:rgba(19,45,72,.48);|
              && |backdrop-filter:blur(2px);animation:gg-value-help-in .12s ease-out;\}|.
    rv_html = rv_html && |.gg-range-editor-modal[hidden]\{display:none;\}|.
    rv_html = rv_html
              && |.gg-value-help-panel\{display:flex;flex-direction:column;width:min(430px,100%);max-height:min(560px,calc(100vh - 48px));overflow:hidden;background:#fff;border:1px solid #7594b2;border-radius:5px;|
              && |box-shadow:0 18px 48px rgba(18,52,84,.34);color:#1d2d3e;\}|.
    rv_html = rv_html && |.gg-value-help-header\{display:flex;align-items:center;justify-content:space-between;gap:16px;padding:12px 14px;background:linear-gradient(#f8fbfe,#e2edf7);border-bottom:1px solid #b4c8db;\}|.
    rv_html = rv_html && |.gg-value-help-header h2\{margin:0;color:#174a80;font-size:16px;font-weight:650;line-height:1.25;\}|.
    rv_html = rv_html
              && |.gg-value-help-modal .gg-value-help-close\{display:inline-flex;align-items:center;justify-content:center;width:28px;height:28px;min-height:28px;padding:0;border:1px solid transparent;border-radius:3px;|
              && |background:transparent;color:#315a7f;cursor:pointer;flex:0 0 auto;\}|.
    rv_html = rv_html && |.gg-value-help-modal .gg-value-help-close:hover,.gg-value-help-modal .gg-value-help-close:focus\{border-color:#86a9cc;background:#d9e8f7;color:#123b64;outline:0;\}|.
    rv_html = rv_html && |.gg-value-help-modal .gg-value-help-close .wb-icon\{width:17px;height:17px;\}|.
    rv_html = rv_html && |.gg-value-help-status\{display:flex;min-height:0;overflow:hidden;\}|.
    rv_html = rv_html && |.gg-value-help-search\{display:grid;gap:4px;padding:8px 14px;\}|.
    rv_html = rv_html && |.gg-value-help-search input\{box-sizing:border-box;width:100%;padding:5px 8px;\}|.
    rv_html = rv_html && |.gg-value-help\{flex:1;margin:0;padding:12px 14px;overflow:auto;background:#f8fbfe;\}|.
    rv_html = rv_html && |.gg-value-help ul\{display:table;width:100%;margin:0;padding:0;list-style:none;border-collapse:collapse;background:#fff;\}|.
    rv_html = rv_html && |.gg-value-help span\{display:table-cell;padding:4px 10px;border:1px solid #c6d6e5;overflow-wrap:anywhere;\}|.
    rv_html = rv_html && |.gg-value-help-count\{margin-right:auto;color:#315a7f;font-size:12px;\}|.
    rv_html = rv_html && |.gg-value-help-panel>.gg-range-editor-actions\{margin-top:0;padding:8px 14px;\}|.
    rv_html = rv_html && |.gg-value-help li\{display:table-row;color:#1d456c;line-height:1.3;\}|.
    rv_html = rv_html && |.gg-value-help li[hidden]\{display:none;\}|.
    rv_html = rv_html && |.gg-value-help li\{cursor:pointer;\}|.
    rv_html = rv_html && |.gg-value-help li:hover,.gg-value-help li:focus\{background:#eef6fd;outline:0;\}|.
    rv_html = rv_html && |.gg-value-help li[aria-selected="true"]\{background:#ffe5a0;\}|.
    rv_html = rv_html && |.gg-range-editor-panel\{width:min(760px,100%);\}|.
    rv_html = rv_html && |.gg-range-editor-body\{padding:12px 14px;background:#f8fbfe;overflow:auto;\}|.
    rv_html = rv_html && |.gg-range-editor-body>p\{margin:0 0 10px;color:#315a7f;font-size:12px;\}|.
    rv_html = rv_html && |.gg-range-editor-list\{display:grid;gap:5px;\}|.
    rv_html = rv_html && |.gg-range-editor-row\{display:grid;grid-template-columns:7rem 8rem minmax(8rem,1fr) minmax(8rem,1fr) 28px;gap:6px;align-items:center;\}|.
    rv_html = rv_html
              && |.gg-range-editor-row select,.gg-range-editor-row input\{width:100%;min-width:0;height:26px;padding:2px 6px;border:1px solid #8daac4;border-radius:2px;background:#fff;color:#123b64;|
              && |box-sizing:border-box;font:inherit;\}|.
    rv_html = rv_html
              && |.gg-range-editor-row button\{width:26px;min-height:26px;padding:0;border:1px solid #8c8c8c;border-radius:2px;background:linear-gradient(#fefefe,#d9d9d9);color:#163e6b;font:inherit;cursor:pointer;\}|.
    rv_html = rv_html && |.gg-range-editor-actions\{display:flex;align-items:center;gap:8px;margin-top:12px;padding-top:10px;border-top:1px solid #b4c8db;\}|.
    rv_html = rv_html && |.gg-range-editor-spacer\{flex:1 1 auto;\}|.
    rv_html = rv_html && |@keyframes gg-value-help-in\{from\{opacity:0\}to\{opacity:1\}\}|.
    rv_html = rv_html && |@media(prefers-reduced-motion:reduce)\{.gg-value-help-modal,.gg-popup-modal,.gg-range-editor-modal\{animation:none\}\}|.
    rv_html = rv_html && |@media(max-width:480px)\{.gg-value-help-modal\{padding:12px\}.gg-value-help-panel\{max-height:calc(100vh - 24px)\}\}|.
    rv_html = rv_html && |@media(max-width:760px)\{.gg-free-selection-modal\{padding:10px\}.gg-free-selection-body\{grid-template-columns:1fr\}.gg-free-selection-tree\{border-right:0;border-bottom:1px solid #b4c8db\}\}|.
    rv_html = rv_html && |@media(max-width:760px)\{.gg-free-selection-row\{grid-template-columns:1fr 1fr\}.gg-free-selection-row label\{grid-column:1\}\}|.
    rv_html = rv_html && |.gg-dynpro [data-table-control]\{overflow:auto;background:#e4eff8;border:1px solid #8daac4;box-sizing:border-box;scrollbar-color:#9eb5c8 #d6e5f0;\}|.
* The scroll bar of a table control is a strip of buttons on its right.
    rv_html = rv_html && |.gg-dynpro [data-table-control]:has(>.gg-table-scroll)\{display:flex;align-items:stretch;\}|.
    rv_html = rv_html
              && |.gg-dynpro [data-table-control]>.gg-table-scroll\{position:sticky;right:0;top:0;flex:0 0 auto;display:flex;flex-direction:column;gap:2px;padding:2px;background:#d6e5f0;border-left:1px solid #8daac4;\}|.
    rv_html = rv_html
              && |.gg-table-scroll button\{display:flex;align-items:center;justify-content:center;width:22px;height:22px;padding:0;border:1px solid #8daac4;border-radius:2px;background:#eef5fb;color:#123b64;|
              && |cursor:pointer;\}|.
    rv_html = rv_html && |.gg-table-scroll button:disabled\{opacity:.45;cursor:default;\}|.
    rv_html = rv_html && |.gg-dynpro [data-table-control] table\{border-collapse:collapse;table-layout:fixed;min-width:100%;width:max-content;background:#fff;color:#123b64;font-size:13px;\}|.
    rv_html = rv_html && |.gg-dynpro [data-table-control] caption\{position:absolute;width:1px;height:1px;padding:0;margin:-1px;overflow:hidden;clip:rect(0 0 0 0);white-space:nowrap;border:0;\}|.
    rv_html = rv_html
              && |.gg-dynpro [data-table-control] th\{height:28px;padding:4px 8px;text-align:left;white-space:nowrap;background:linear-gradient(#e9f3fa,#c7dae9);border:1px solid #8daac4;color:#123b64;font-weight:700;|
              && |box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-dynpro [data-table-control] td\{height:28px;padding:3px 8px;white-space:nowrap;background:#fff;border:1px solid #c1d2e0;color:#123b64;box-sizing:border-box;vertical-align:middle;\}|.
    rv_html = rv_html && |.gg-dynpro [data-table-control] tbody tr:nth-child(even) td\{background:#f3f8fc;\}|.
    rv_html = rv_html && |.gg-dynpro [data-table-control] td output\{display:block;white-space:nowrap;\}|.
    rv_html = rv_html && |.gg-dynpro [data-table-control] td input\{width:100%;box-sizing:border-box;\}|.
    rv_html = rv_html && |.gg-dynpro [role=tablist]\{display:flex;align-items:flex-start;gap:2px;padding:0 4px;border-bottom:2px solid #6f9ac1;background:#d0e1ef;\}|.
    rv_html = rv_html
              && |.gg-dynpro [role=tab]\{min-height:28px;margin:0;padding:3px 15px;border:1px solid #8eacc8;border-bottom:0;border-radius:3px 3px 0 0;background:linear-gradient(#e8f2fa,#bfd5e8);color:#163e6b;|
              && |white-space:nowrap;\}|.
    rv_html = rv_html && |.gg-dynpro [role=tab][aria-selected=true]\{background:#e3eff8;color:#102f4d;font-weight:600;position:relative;top:2px;\}|.
    rv_html = rv_html && |.gg-dynpro .gg-field\{margin:0;\}|.
    rv_html = rv_html && |.gg-dynpro>form> .gg-field\{position:absolute;\}|.
    rv_html = rv_html && |.gg-visually-hidden,.gg-sr-only\{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0);\}|.
    rv_html = rv_html
              && |@media(max-width:720px)\{.gg-page\{gap:6px\}.gg-action-row\{flex-wrap:wrap\}.gg-list\{overflow-x:auto\}.gg-alv\{overflow-x:auto\}|
              && |.gg-dynpro\{min-width:max(640px,var(--gg-dynpro-width,0px))\}.gg-dynpro [role=tablist],|
              && |.gg-control-toolbar,.gg-alv-toolbar\{overflow-x:auto;white-space:nowrap\}\}|.
    rv_html = rv_html && |</style></head><body><div class="wb-shell">|.
    rv_html = rv_html && '<a class="wb-sr-only wb-skip-link" href="#gg-main-content">Skip to application</a>'.
    rv_html = rv_html && zcl_gg_host_icons=>sprite( ).
    rv_html = rv_html && zcl_gg_workbench_utility=>render_top(
      iv_runtime      = abap_true
      iv_title        = iv_title
      iv_session_id   = iv_session_id
      iv_page_id      = iv_page_id
      is_status       = is_status
      iv_content_form = SWITCH string( iv_kind
                                       WHEN zif_gg_host_html_v1=>page_dynpro THEN `gg-dynpro-form`
                                       WHEN zif_gg_host_html_v1=>page_list THEN `gg-list-form` )
      iv_execute_form = COND string( WHEN iv_kind = zif_gg_host_html_v1=>page_selection THEN `gg-host-form` ELSE `` ) ).
    rv_html = rv_html
              && |<div class="wb-runtime-content{ lv_content_class }" data-session-id="{ escape_attribute( iv_session_id ) }" data-page-id="{ escape_attribute( iv_page_id ) }" |
              && |data-page-kind="{ escape_attribute( iv_kind ) }">|.
    rv_html = rv_html && |<main id="gg-main-content" aria-labelledby="wb-page-title">{ iv_body }</main></div>|.
* Every message of the page goes to the status bar, never into the page, so a
* message cannot move or shrink the screen below it.
    ls_message = status_message( it_messages ).
    rv_html = rv_html && zcl_gg_workbench_utility=>render_bottom(
      iv_message  = ls_message-text
      iv_type     = ls_message-type
      is_message  = VALUE #( it_messages[ lines( it_messages ) ] OPTIONAL )
      it_messages = it_messages ).
  ENDMETHOD.

  METHOD status_message.
    DATA(lv_index) = lines( it_messages ).
    IF lv_index = 0.
      RETURN.
    ENDIF.
    rs_message = it_messages[ lv_index ].
    IF rs_message-display_like IS NOT INITIAL.
      rs_message-type = rs_message-display_like.
    ENDIF.
  ENDMETHOD.

  METHOD css_class.
    DATA lv_total TYPE abap_bool.
    DATA lv_subtotal TYPE abap_bool.
    DATA lv_hotspot TYPE abap_bool.
    DATA lv_readonly TYPE abap_bool.

    rv_class = 'gg-format'.
    CASE is_format-color.
      WHEN zif_gg_list_proc_types_v1=>color_heading.
        rv_class = rv_class && ' gg-color-heading'.
      WHEN zif_gg_list_proc_types_v1=>color_total.
        rv_class = rv_class && ' gg-color-total'.
        lv_total = abap_true.
      WHEN zif_gg_list_proc_types_v1=>color_key.
        rv_class = rv_class && ' gg-color-key'.
      WHEN zif_gg_list_proc_types_v1=>color_positive.
        rv_class = rv_class && ' gg-color-positive'.
      WHEN zif_gg_list_proc_types_v1=>color_negative.
        rv_class = rv_class && ' gg-color-negative'.
      WHEN zif_gg_list_proc_types_v1=>color_group.
        rv_class = rv_class && ' gg-color-group'.
        lv_subtotal = abap_true.
      WHEN zif_gg_list_proc_types_v1=>color_normal.
        rv_class = rv_class && ' gg-color-normal'.
      WHEN OTHERS.
        rv_class = rv_class && ' gg-color-background'.
    ENDCASE.
    IF is_format-intensified = abap_true.
      rv_class = rv_class && ' gg-intensified'.
    ENDIF.
    IF is_format-inverse = abap_true.
      rv_class = rv_class && ' gg-inverse'.
    ENDIF.
    IF is_format-hotspot = abap_true.
      rv_class = rv_class && ' gg-hotspot'.
      lv_hotspot = abap_true.
    ENDIF.
    IF is_format-input = abap_true.
      rv_class = rv_class && ' gg-input'.
    ELSE.
      lv_readonly = abap_true.
    ENDIF.
    rv_class = rv_class && ` ` && state_class(
      iv_total    = lv_total
      iv_subtotal = lv_subtotal
      iv_hotspot  = lv_hotspot
      iv_readonly = lv_readonly ).
  ENDMETHOD.

  METHOD state_class.
    rv_class = `gg-state`.
    IF iv_focused = abap_true.
      rv_class = rv_class && ` gg-state-focused`.
    ENDIF.
    IF iv_selected = abap_true.
      rv_class = rv_class && ` gg-state-selected`.
    ENDIF.
    IF iv_changed = abap_true.
      rv_class = rv_class && ` gg-state-changed`.
    ENDIF.
    IF iv_disabled = abap_true.
      rv_class = rv_class && ` gg-state-disabled`.
    ENDIF.
    IF iv_required = abap_true.
      rv_class = rv_class && ` gg-state-required`.
    ENDIF.
    IF iv_error = abap_true.
      rv_class = rv_class && ` gg-state-error`.
    ENDIF.
    IF iv_warning = abap_true.
      rv_class = rv_class && ` gg-state-warning`.
    ENDIF.
    IF iv_total = abap_true.
      rv_class = rv_class && ` gg-state-total`.
    ENDIF.
    IF iv_subtotal = abap_true.
      rv_class = rv_class && ` gg-state-subtotal`.
    ENDIF.
    IF iv_hotspot = abap_true.
      rv_class = rv_class && ` gg-state-hotspot`.
    ENDIF.
    IF iv_readonly = abap_true.
      rv_class = rv_class && ` gg-state-readonly`.
    ENDIF.
  ENDMETHOD.

  METHOD format_external_value.
    DATA lv_first TYPE string.
    DATA lv_second TYPE string.
    DATA lv_third TYPE string.

    rv_value = iv_value.
    CASE to_upper( iv_type ).
      WHEN 'D'.
* An initial date is a blank field.
        IF iv_value = '00000000'.
          rv_value = ``.
        ELSEIF strlen( iv_value ) = 8 AND iv_value CO '0123456789'.
          lv_first = substring(
            val = iv_value
            off = 6
            len = 2 ).
          lv_second = substring(
            val = iv_value
            off = 4
            len = 2 ).
          lv_third = substring(
            val = iv_value
            off = 0
            len = 4 ).
          rv_value = |{ lv_first }.{ lv_second }.{ lv_third }|.
        ENDIF.
      WHEN 'T'.
* An initial time is still a time, midnight, and shows as such rather
* than as a blank field, unlike an initial date.
        IF iv_value IS INITIAL.
          rv_value = '00:00:00'.
        ELSEIF strlen( iv_value ) = 6 AND iv_value CO '0123456789'.
          lv_first = substring(
            val = iv_value
            off = 0
            len = 2 ).
          lv_second = substring(
            val = iv_value
            off = 2
            len = 2 ).
          lv_third = substring(
            val = iv_value
            off = 4
            len = 2 ).
          rv_value = |{ lv_first }:{ lv_second }:{ lv_third }|.
        ENDIF.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.

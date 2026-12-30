CLASS cl_dd_document DEFINITION PUBLIC INHERITING FROM cl_dd_area
  GLOBAL FRIENDS cl_dd_area.
  PUBLIC SECTION.

    DATA html_control TYPE REF TO cl_gui_html_viewer.

    METHODS constructor
      IMPORTING
        style            TYPE sdydo_attribute OPTIONAL
        background_color TYPE i OPTIONAL
        bds_stylesheet   TYPE any OPTIONAL
        no_margins       TYPE abap_bool OPTIONAL.

* Shows the document in a new viewer in the custom control CONTAINER or in
* PARENT, or with REUSE_CONTROL again in the viewer it has.
    METHODS display_document
      IMPORTING
        reuse_control      TYPE abap_bool OPTIONAL
        reuse_registration TYPE abap_bool OPTIONAL
        container          TYPE clike OPTIONAL
        parent             TYPE REF TO cl_gui_container OPTIONAL
      EXCEPTIONS
        html_display_error.

    METHODS set_document_background
      IMPORTING
        picture_id TYPE any OPTIONAL.

    METHODS merge_document.

    METHODS initialize_document
      IMPORTING
        background_color TYPE i OPTIONAL.

* From here on the content of SPLIT_AREA has two parts next to each other.
    METHODS vertical_split
      IMPORTING
        split_area  TYPE REF TO cl_dd_area
        split_width TYPE clike OPTIONAL
      EXPORTING
        right_area  TYPE REF TO cl_dd_area.

    METHODS print_document
      IMPORTING
        reuse_control TYPE sdydo_flag OPTIONAL
      EXCEPTIONS
        html_print_error.

  PRIVATE SECTION.
* The document keeps its URL, so showing it again is no new page for the
* history of the viewer.
    CONSTANTS c_url TYPE c LENGTH 30 VALUE 'dynamic_document.html'.

    DATA mv_background_color TYPE i.
    DATA mv_background_picture TYPE string.
    DATA mv_no_margins TYPE abap_bool.
    DATA mv_document_html TYPE string.
    DATA mo_handled TYPE REF TO cl_gui_html_viewer.

    METHODS render_document_styles
      RETURNING
        VALUE(result) TYPE string.

* Publishes the merged document through the public HTML_TABLE attribute, which
* is how callers read its content.
    METHODS fill_html_table.

    METHODS prepare_control
      IMPORTING
        iv_reuse_registration TYPE abap_bool.

    METHODS show.

    METHODS on_sapevent FOR EVENT sapevent OF cl_gui_html_viewer
      IMPORTING action query_table.

ENDCLASS.

CLASS cl_dd_document IMPLEMENTATION.
  METHOD constructor.
    super->constructor( ).
    mv_no_margins = no_margins.
    initialize_document( background_color = background_color ).
  ENDMETHOD.

  METHOD initialize_document.
    clear_parts( ).
    CLEAR: mv_document_html, html_table, mv_background_picture.
    IF background_color IS SUPPLIED.
      mv_background_color = background_color.
    ENDIF.
  ENDMETHOD.

  METHOD set_document_background.
    mv_background_picture = picture_id.
  ENDMETHOD.

  METHOD vertical_split.
    DATA lv_percent TYPE string.

    DATA(lo_area) = COND #( WHEN split_area IS BOUND THEN split_area ELSE me ).
    lo_area->mo_right_area = NEW cl_dd_area( ).
    lo_area->mv_split_after = lines( lo_area->mt_parts ).
    lo_area->mv_split_percent = 50.
    lv_percent = split_width.
    REPLACE ALL OCCURRENCES OF '%' IN lv_percent WITH ``.
    CONDENSE lv_percent NO-GAPS.
    IF lv_percent IS NOT INITIAL AND lv_percent CO '0123456789'.
      lo_area->mv_split_percent = nmin( val1 = 99
                                        val2 = nmax( val1 = 1
                                                     val2 = CONV i( lv_percent ) ) ).
    ENDIF.
    right_area = lo_area->mo_right_area.
  ENDMETHOD.

  METHOD merge_document.
    mv_document_html = |<section class="gg-dd-document" aria-label="Dynamic document" data-background="{ mv_background_color }"{ COND string( WHEN mv_no_margins = abap_true THEN ` data-margins="none"` ) }|
      && |{ COND string( WHEN mv_background_picture CA '/:' THEN | style="background-image:url({ escape_html( mv_background_picture ) })"| ) }>|
      && |{ zcl_gg_host_icons=>sprite( ) }<style>{ render_document_styles( ) }</style><div class="gg-dd-content">{ render_html( ) }</div></section>|.
    fill_html_table( ).
  ENDMETHOD.

  METHOD fill_html_table.
* The lines are fixed-length character fields, and callers join them with
* && or CONCATENATE, which drop trailing blanks. So no line ends in a blank;
* such blanks start the next line instead, where they are kept.
    DATA lv_offset TYPE i.
    DATA lv_chunk TYPE i.

    CLEAR html_table.
    WHILE lv_offset < strlen( mv_document_html ).
      lv_chunk = nmin( val1 = 255
                       val2 = strlen( mv_document_html ) - lv_offset ).
      WHILE lv_chunk > 1 AND substring( val = mv_document_html
                                        off = lv_offset + lv_chunk - 1
                                        len = 1 ) = ` `.
        lv_chunk = lv_chunk - 1.
      ENDWHILE.
      APPEND VALUE #( line = substring( val = mv_document_html
                                        off = lv_offset
                                        len = lv_chunk ) ) TO html_table.
      lv_offset = lv_offset + lv_chunk.
    ENDWHILE.
  ENDMETHOD.

  METHOD display_document.
    DATA lo_parent TYPE REF TO cl_gui_container.

    IF reuse_control = abap_false OR html_control IS NOT BOUND.
      lo_parent = parent.
      IF lo_parent IS NOT BOUND AND container IS NOT INITIAL.
        lo_parent = NEW cl_gui_custom_container( container_name = container ).
      ENDIF.
      IF lo_parent IS BOUND.
        html_control = NEW cl_gui_html_viewer( parent = lo_parent ).
      ENDIF.
    ENDIF.
    IF html_control IS NOT BOUND.
      RAISE html_display_error.
    ENDIF.
    prepare_control( reuse_registration ).
    show( ).
  ENDMETHOD.

  METHOD prepare_control.
    DATA lt_events TYPE cntl_simple_events.

    IF mo_handled = html_control.
      RETURN.
    ENDIF.
    IF iv_reuse_registration = abap_false.
      lt_events = VALUE #( ( eventid    = cl_gui_html_viewer=>m_id_sapevent
                             appl_event = abap_true ) ).
      html_control->set_registered_events( lt_events ).
    ENDIF.
    SET HANDLER on_sapevent FOR html_control.
    mo_handled = html_control.
  ENDMETHOD.

  METHOD show.
    DATA lt_html TYPE STANDARD TABLE OF string WITH DEFAULT KEY.

    merge_document( ).
    APPEND `<!doctype html>` && mv_document_html TO lt_html.
    html_control->load_data(
      EXPORTING
        url        = c_url
      CHANGING
        data_table = lt_html ).
    html_control->show_url( c_url ).
  ENDMETHOD.

  METHOD on_sapevent.
* The elements get what the user entered, then the one that was used raises its
* event. The page keeps the entries, as the control in the SAP GUI does.
    DATA lv_kind TYPE string.
    DATA lv_id TYPE string.

    IF action NP |{ cl_dd_element=>c_action }*|.
      RETURN.
    ENDIF.
    SPLIT substring( val = CONV string( action )
                     off = strlen( cl_dd_element=>c_action ) ) AT '_' INTO lv_kind lv_id.
    DATA(lt_elements) = collect_elements( ).
    LOOP AT lt_elements INTO DATA(lo_element).
      READ TABLE query_table INTO DATA(ls_field) WITH KEY name = lo_element->mv_id.
      IF sy-subrc = 0.
        lo_element->receive( CONV #( ls_field-value ) ).
      ENDIF.
    ENDLOOP.
    CLEAR cl_dd_form_element=>go_focus.
    show( ).
    LOOP AT lt_elements INTO lo_element WHERE table_line->mv_id = lv_id.
      lo_element->handle( lv_kind ).
    ENDLOOP.
  ENDMETHOD.

  METHOD print_document.
    IF html_control IS NOT BOUND AND mv_document_html IS INITIAL.
      RAISE html_print_error.
    ENDIF.
    zcl_gg_gui_runtime=>set_external_html( mv_document_html ).
  ENDMETHOD.

  METHOD render_document_styles.
    result = |html,body\{margin:0;\}|.
    result = result && |.gg-dd-document\{box-sizing:border-box;min-height:100vh;margin:0;padding:14px;background:#e8f0f7;color:#000;font:15px/20px Tahoma,Verdana,Arial,sans-serif;\}|.
    result = result && |.gg-dd-document[data-background="35"]\{background:#dfebf5;\}|.
    result = result && |.gg-dd-document[data-background="31"]\{background:#fff;\}|.
    result = result && |.gg-dd-document[data-margins="none"]\{padding:0;\}|.
    result = result && |.gg-dd-split\{display:grid;gap:12px;align-items:start;min-width:0;\}|.
    result = result && |.gg-dd-main,.gg-dd-right-area\{min-width:0;\}|.
    result = result && |.gg-dd-layout\{display:flex;align-items:center;white-space:nowrap;\}|.
    result = result && |.gg-dd-nobreak\{white-space:nowrap;\}|.
    result = result && |.gg-dd-heading\{margin:8px 0;font-weight:700;\}|.
    result = result && |.gg-dd-link,.gg-sapevent .gg-dd-link\{padding:0;border:0;background:none;color:#0000c8;font:inherit;text-align:left;text-decoration:underline;cursor:pointer;\}|.
    result = result && |.gg-sapevent\{display:inline;margin:0;\}|.
    result = result && |.gg-dd-underline\{height:0;margin:8px 0;border:0;border-top:1px solid #a0a0a0;\}|.
    result = result && |.gg-dd-table\{border:2px solid #4a5a7a;border-collapse:collapse;font:inherit;\}|.
    result = result && |.gg-dd-table th,.gg-dd-table td\{height:20px;padding:2px 3px;border:1px solid #4a5a7a;text-align:left;\}|.
    result = result && |.gg-dd-table td\{background:#fff;\}|.
    result = result && |.gg-dd-table th\{background:#6680b8;color:#fff;font-weight:400;\}|.
    result = result && |.gg-dd-transparent td\{background:transparent;\}|.
    result = result && |.gg-dd-borderless,.gg-dd-borderless th,.gg-dd-borderless td\{border:0;padding:0;\}|.
    result = result && |.gg-dd-table td>.gg-dd-text[data-gg-color]\{background:transparent;\}|.
    result = result && |.gg-dd-form\{margin:0;\}|.
    result = result && |.gg-dd-form input,.gg-dd-form select\{box-sizing:border-box;height:27px;padding:1px 2px;border:2px inset #a8a8a8;background:#fff;color:#000;font:inherit;\}|.
    result = result && |.gg-dd-button\{display:inline-flex;align-items:center;gap:4px;min-height:27px;padding:2px 8px;border:2px outset #e4e0d4;background:#ece9d8;color:#000;font:inherit;\}|.
    result = result && |.gg-dd-button:disabled\{color:#8a8a8a;\}|.
    result = result && |.gg-dd-button:disabled .gg-dd-icon\{opacity:.4;\}|.
    result = result && |[hidden]\{display:none!important;\}|.
    result = result && |.gg-dd-icon\{display:inline-flex;vertical-align:middle;color:#176c36;\}|.
    result = result && |.gg-dd-icon .wb-icon\{width:18px;height:18px;\}|.
    result = result && |.gg-dd-icon[data-gg-size="LARGE"] .wb-icon\{width:24px;height:24px;\}|.
    result = result && |.gg-dd-icon[data-gg-size="EXTRA_LARGE"] .wb-icon\{width:32px;height:32px;\}|.
    result = result && |.wb-icon-sprite\{position:absolute;width:0;height:0;overflow:hidden;\}|.
    result = result && |.wb-icon\{display:inline-block;width:1em;height:1em;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round;vertical-align:middle;\}|.
    result = result && |.gg-dd-document [data-gg-style="HEADING"]\{font-size:28px;line-height:36px;\}|.
    result = result && |.gg-dd-document [data-gg-style="KEY"]\{color:#14418b;background:#cce3e3;\}|.
    result = result && |.gg-dd-document [data-gg-style="SUCCESS"]\{color:#1b7a2b;\}|.
    result = result && |.gg-dd-document [data-gg-style="WARNING"]\{color:#c00000;\}|.
    result = result && |.gg-dd-document [data-gg-style="TABLE_HEADING"]\{color:#fff;background:#6680b8;\}|.
    result = result && |.gg-dd-document [data-gg-emphasis="STRONG"]\{font-weight:700;\}|.
    result = result && |.gg-dd-document [data-gg-emphasis="EMPHASIS"]\{font-style:italic;\}|.
    result = result && |.gg-dd-document [data-gg-fontsize="SMALL"]\{font-size:12px;\}|.
    result = result && |.gg-dd-document [data-gg-fontsize="MEDIUM"]\{font-size:15px;\}|.
    result = result && |.gg-dd-document [data-gg-fontsize="LARGE"]\{font-size:18px;\}|.
    result = result && |.gg-dd-document [data-gg-fontstyle="SERIF"]\{font-family:"Times New Roman",Times,serif;\}|.
    result = result && |.gg-dd-document [data-gg-fontstyle="SANS_SERIF"]\{font-family:Arial,sans-serif;\}|.
    result = result && |.gg-dd-document [data-gg-align="LEFT"]\{text-align:left;\}|.
    result = result && |.gg-dd-document [data-gg-align="CENTER"]\{text-align:center;\}|.
    result = result && |.gg-dd-document [data-gg-align="RIGHT"]\{text-align:right;\}|.
    result = result && |.gg-dd-document [data-gg-valign="TOP"]\{vertical-align:top;\}|.
    result = result && |.gg-dd-document [data-gg-valign="MIDDLE"]\{vertical-align:middle;\}|.
    result = result && |.gg-dd-document [data-gg-valign="BOTTOM"]\{vertical-align:bottom;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_BACKGROUND"],.gg-dd-document :where([data-gg-color="LIST_BACKGROUND"])>td\{background:#e8f0f7;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_BACKGROUND_INT"],.gg-dd-document :where([data-gg-color="LIST_BACKGROUND_INT"])>td\{background:#e8f0f7;color:#14418b;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_BACKGROUND_INV"],.gg-dd-document :where([data-gg-color="LIST_BACKGROUND_INV"])>td\{background:transparent;color:#4a6078;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_HEADING"],.gg-dd-document :where([data-gg-color="LIST_HEADING"])>td\{background:#c5dcec;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_HEADING_INT"],.gg-dd-document :where([data-gg-color="LIST_HEADING_INT"])>td\{background:#9dc3df;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_HEADING_INV"],.gg-dd-document :where([data-gg-color="LIST_HEADING_INV"])>td\{background:transparent;color:#2a6aa0;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_NORMAL"],.gg-dd-document :where([data-gg-color="LIST_NORMAL"])>td\{background:#f2f6fa;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_NORMAL_INT"],.gg-dd-document :where([data-gg-color="LIST_NORMAL_INT"])>td\{background:#dce7f1;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_NORMAL_INV"],.gg-dd-document :where([data-gg-color="LIST_NORMAL_INV"])>td\{background:transparent;color:#3c5a78;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_TOTAL"],.gg-dd-document :where([data-gg-color="LIST_TOTAL"])>td\{background:#fdf6b8;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_TOTAL_INT"],.gg-dd-document :where([data-gg-color="LIST_TOTAL_INT"])>td\{background:#fbe96a;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_TOTAL_INV"],.gg-dd-document :where([data-gg-color="LIST_TOTAL_INV"])>td\{background:transparent;color:#8a7400;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_KEY"],.gg-dd-document :where([data-gg-color="LIST_KEY"])>td\{background:#cce3e3;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_KEY_INT"],.gg-dd-document :where([data-gg-color="LIST_KEY_INT"])>td\{background:#a9d0d0;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_KEY_INV"],.gg-dd-document :where([data-gg-color="LIST_KEY_INV"])>td\{background:transparent;color:#1f6f6f;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_POSITIVE"],.gg-dd-document :where([data-gg-color="LIST_POSITIVE"])>td\{background:#cdecc4;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_POSITIVE_INT"],.gg-dd-document :where([data-gg-color="LIST_POSITIVE_INT"])>td\{background:#9bd98b;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_POSITIVE_INV"],.gg-dd-document :where([data-gg-color="LIST_POSITIVE_INV"])>td\{background:transparent;color:#1b7a2b;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_NEGATIVE"],.gg-dd-document :where([data-gg-color="LIST_NEGATIVE"])>td\{background:#f9cfc6;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_NEGATIVE_INT"],.gg-dd-document :where([data-gg-color="LIST_NEGATIVE_INT"])>td\{background:#f29a8a;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_NEGATIVE_INV"],.gg-dd-document :where([data-gg-color="LIST_NEGATIVE_INV"])>td\{background:transparent;color:#c00000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_GROUP"],.gg-dd-document :where([data-gg-color="LIST_GROUP"])>td\{background:#fbdcb4;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_GROUP_INT"],.gg-dd-document :where([data-gg-color="LIST_GROUP_INT"])>td\{background:#f6bc77;color:#000;\}|.
    result = result && |.gg-dd-document [data-gg-color="LIST_GROUP_INV"],.gg-dd-document :where([data-gg-color="LIST_GROUP_INV"])>td\{background:transparent;color:#b35a00;\}|.
  ENDMETHOD.

ENDCLASS.

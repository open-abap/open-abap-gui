CLASS cl_abap_browser DEFINITION PUBLIC.
  PUBLIC SECTION.
    CONSTANTS small TYPE string VALUE `S`.
    CONSTANTS medium TYPE string VALUE `M`.
    CONSTANTS large TYPE string VALUE `L`.
    CONSTANTS xlarge TYPE string VALUE `XL`.
    CONSTANTS landscape TYPE string VALUE `L`.
    CONSTANTS portrait TYPE string VALUE `P`.
    CONSTANTS topleft TYPE string VALUE `TL`.
    CONSTANTS middle TYPE string VALUE `M`.
    CONSTANTS navigate_html TYPE c LENGTH 1 VALUE 'X'.
    CONSTANTS navigate_html_after_sap_event LIKE navigate_html VALUE 'E'.
    CONSTANTS navigate_off LIKE navigate_html VALUE ' '.

    TYPES html_line TYPE c LENGTH 255.
    TYPES html_table TYPE STANDARD TABLE OF html_line WITH NON-UNIQUE KEY table_line.
    TYPES: BEGIN OF load_tab_line,
             name TYPE string,
             type TYPE string,
             dref TYPE REF TO data,
           END OF load_tab_line.
    TYPES load_tab TYPE HASHED TABLE OF load_tab_line WITH UNIQUE KEY name.
    TYPES title TYPE c LENGTH 255.

    CLASS-EVENTS closed.
    CLASS-EVENTS sapevent
      EXPORTING
        VALUE(action) TYPE string.

    CLASS-METHODS show_html
      IMPORTING
        html         TYPE html_table OPTIONAL
        html_string  TYPE string OPTIONAL
        html_xstring TYPE xstring OPTIONAL
        title        TYPE title OPTIONAL
        size         TYPE string DEFAULT medium
        modal        TYPE abap_bool DEFAULT abap_true
        printing     TYPE abap_bool DEFAULT abap_false
        buttons      LIKE navigate_html DEFAULT navigate_off
        format       TYPE string DEFAULT landscape
        position     TYPE string DEFAULT topleft
        context_menu TYPE abap_bool DEFAULT abap_false
        container    TYPE REF TO cl_gui_container OPTIONAL
        data_table   TYPE load_tab OPTIONAL
        anchor       TYPE string OPTIONAL
        check_html   TYPE abap_bool DEFAULT abap_true
        dialog       TYPE abap_bool DEFAULT abap_true
      EXPORTING
        html_errors  TYPE STANDARD TABLE.

    CLASS-METHODS show_url
      IMPORTING
        url          TYPE csequence
        title        TYPE title OPTIONAL
        size         TYPE string DEFAULT medium
        modal        TYPE abap_bool DEFAULT abap_true
        printing     TYPE abap_bool DEFAULT abap_false
        buttons      LIKE navigate_html DEFAULT navigate_off
        format       TYPE string DEFAULT landscape
        position     TYPE string DEFAULT topleft
        context_menu TYPE abap_bool DEFAULT abap_false
        container    TYPE REF TO cl_gui_container OPTIONAL
        dialog       TYPE abap_bool DEFAULT abap_true.

    CLASS-METHODS show_xml
      IMPORTING
        xml_string   TYPE string OPTIONAL
        xml_xstring  TYPE xstring OPTIONAL
        title        TYPE title OPTIONAL
        size         TYPE string DEFAULT medium
        modal        TYPE abap_bool DEFAULT abap_true
        printing     TYPE abap_bool DEFAULT abap_false
        buttons      LIKE navigate_html DEFAULT navigate_off
        format       TYPE string DEFAULT landscape
        position     TYPE string DEFAULT topleft
        context_menu TYPE abap_bool DEFAULT abap_false
        container    TYPE REF TO cl_gui_container OPTIONAL
        check_xml    TYPE abap_bool DEFAULT abap_true
        dialog       TYPE abap_bool DEFAULT abap_true.

    CLASS-METHODS close_browser.

  PRIVATE SECTION.
    CLASS-DATA go_viewer TYPE REF TO cl_gui_html_viewer.
    CLASS-DATA go_box TYPE REF TO cl_gui_dialogbox_container.

* The viewer in the container of the program, else in a window of its own.
    CLASS-METHODS open_viewer
      IMPORTING
        container TYPE REF TO cl_gui_container
        title     TYPE csequence
        size      TYPE string
        format    TYPE string
        position  TYPE string
        modal     TYPE abap_bool.

    CLASS-METHODS open_box
      IMPORTING
        title         TYPE csequence
        size          TYPE string
        format        TYPE string
        position      TYPE string
        modal         TYPE abap_bool
      RETURNING
        VALUE(result) TYPE REF TO cl_gui_container.

    CLASS-METHODS on_close
      FOR EVENT close OF cl_gui_dialogbox_container.

    CLASS-METHODS on_sapevent
      FOR EVENT sapevent OF cl_gui_html_viewer
      IMPORTING
        action.
ENDCLASS.

CLASS cl_abap_browser IMPLEMENTATION.
  METHOD show_xml.
    DATA(lv_xml) = xml_string.

    IF xml_xstring IS NOT INITIAL.
      lv_xml = cl_abap_codepage=>convert_from( xml_xstring ).
    ENDIF.
    show_html(
      html_string = |<pre>{ zcl_gg_gui_runtime=>escape_html( lv_xml ) }</pre>|
      title       = title
      size        = size
      modal       = modal
      format      = format
      position    = position
      container   = container
      dialog      = dialog
      printing    = printing ).
  ENDMETHOD.

  METHOD show_html.
    DATA lt_html TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_url TYPE c LENGTH 255.
    FIELD-SYMBOLS <data> TYPE STANDARD TABLE.

* The page is shown as it is; the browser corrects what is wrong in it.
    CLEAR html_errors.
    open_viewer(
      container = container
      title     = title
      size      = size
      format    = format
      position  = position
      modal     = modal ).
    LOOP AT data_table INTO DATA(ls_data).
      ASSIGN ls_data-dref->* TO <data>.
      lv_url = ls_data-name.
      go_viewer->load_data(
        EXPORTING
          url        = lv_url
          type       = 'image'
          subtype    = CONV char20( ls_data-type )
        CHANGING
          data_table = <data> ).
    ENDLOOP.
    IF html_xstring IS NOT INITIAL.
      APPEND cl_abap_codepage=>convert_from( html_xstring ) TO lt_html.
    ELSEIF html_string IS NOT INITIAL.
      APPEND html_string TO lt_html.
    ELSE.
      lt_html = html.
    ENDIF.
    CLEAR lv_url.
    go_viewer->load_data(
      IMPORTING
        assigned_url = lv_url
      CHANGING
        data_table   = lt_html ).
    go_viewer->show_url( lv_url ).
  ENDMETHOD.

  METHOD show_url.
    DATA lv_url TYPE c LENGTH 1024.

    open_viewer(
      container = container
      title     = title
      size      = size
      format    = format
      position  = position
      modal     = modal ).
    lv_url = url.
    go_viewer->show_url( lv_url ).
  ENDMETHOD.

  METHOD open_viewer.
    DATA lt_events TYPE cntl_simple_events.
    DATA(lo_parent) = container.
    IF go_viewer IS BOUND AND lo_parent IS BOUND
        AND go_viewer->parent = lo_parent AND go_viewer->is_alive( ) = cl_gui_control=>state_alive.
      go_viewer->close_document( ).
      RETURN.
    ENDIF.
    IF lo_parent IS NOT BOUND.
      close_browser( ).
      lo_parent = open_box( title    = title
                            size     = size
                            format   = format
                            position = position
                            modal    = modal ).
    ENDIF.
    go_viewer = NEW #( parent = lo_parent ).
    lt_events = VALUE #( ( eventid    = cl_gui_html_viewer=>m_id_sapevent
                           appl_event = abap_true ) ).
    go_viewer->set_registered_events( lt_events ).
    SET HANDLER on_sapevent FOR go_viewer.
  ENDMETHOD.

  METHOD open_box.
    DATA(lv_long) = SWITCH i( size
      WHEN small THEN 480
      WHEN large THEN 900
      WHEN xlarge THEN 1100
      ELSE 700 ).
    DATA(lv_short) = lv_long * 2 / 3.
    DATA(lv_offset) = COND i( WHEN position = middle THEN 120 ELSE 20 ).
    IF modal = abap_true.
      go_box = cl_gui_dialogbox_container=>open_modal(
        start_column = 1
        end_column   = 30
        start_line   = 1
        end_line     = 6
        caption      = CONV #( title ) ).
    ELSE.
      go_box = NEW #( caption = title ).
    ENDIF.
    go_box->set_position(
      height = COND i( WHEN format = portrait THEN lv_long ELSE lv_short )
      width  = COND i( WHEN format = portrait THEN lv_short ELSE lv_long )
      left   = lv_offset
      top    = lv_offset ).
    SET HANDLER on_close FOR go_box.
    result = go_box.
  ENDMETHOD.

  METHOD close_browser.
    IF go_box IS NOT BOUND.
      RETURN.
    ENDIF.
    go_box->free( ).
    CLEAR go_box.
    CLEAR go_viewer.
  ENDMETHOD.

  METHOD on_close.
    close_browser( ).
    RAISE EVENT closed.
  ENDMETHOD.

  METHOD on_sapevent.
    RAISE EVENT sapevent EXPORTING action = CONV #( action ).
  ENDMETHOD.
ENDCLASS.

CLASS cl_gui_html_viewer DEFINITION PUBLIC INHERITING FROM cl_gui_control.
  PUBLIC SECTION.

    CONSTANTS uiflag_noiemenu TYPE i VALUE 2.
    CONSTANTS uiflag_no3dborder TYPE i VALUE 4.
    CONSTANTS uiflag_use_sapgui_charset TYPE i VALUE 2097152.
    CONSTANTS m_id_sapevent TYPE i VALUE 1.

    EVENTS sapevent
      EXPORTING
        VALUE(action)      TYPE c OPTIONAL
        VALUE(frame)       TYPE c OPTIONAL
        VALUE(getdata)     TYPE c OPTIONAL
        VALUE(postdata)    TYPE cnht_post_data_tab OPTIONAL
        VALUE(query_table) TYPE cnht_query_table OPTIONAL.

    METHODS constructor
      IMPORTING
        parent               TYPE REF TO cl_gui_container
        query_table_disabled TYPE c OPTIONAL.

    METHODS set_registered_events REDEFINITION.

    METHODS go_back.

    METHODS go_forward
      EXCEPTIONS
        cntl_error.

    METHODS do_refresh
      EXCEPTIONS
        cntl_error.

    METHODS close_document.

    METHODS get_current_url
      EXPORTING
        url TYPE c.

    METHODS load_data
      IMPORTING
        url          TYPE c OPTIONAL
        type         TYPE c DEFAULT 'text'
        subtype      TYPE c DEFAULT 'html'
        size         TYPE i DEFAULT 0
      EXPORTING
        assigned_url TYPE c
      CHANGING
        data_table   TYPE STANDARD TABLE
      EXCEPTIONS
        dp_invalid_parameter
        dp_error_general
        cntl_error
        html_syntax_notcorrect.

    METHODS show_url
      IMPORTING
        in_place TYPE abap_bool OPTIONAL
        url      TYPE c
      EXCEPTIONS
        cntl_error
        cnht_error_not_allowed
        cnht_error_parameter
        dp_error_general.

    METHODS set_ui_flag
      IMPORTING
        uiflag TYPE i DEFAULT 0
      EXCEPTIONS
        cntl_error.

    METHODS enable_sapsso
      IMPORTING
        enabled     TYPE c
        in_protocol TYPE clike OPTIONAL
      EXCEPTIONS
        cntl_error.

    METHODS detach_url_in_browser
      IMPORTING
        url TYPE c
      EXCEPTIONS
        cntl_error
        dp_error_general.

    METHODS show_data
      IMPORTING
        url      TYPE c
        frame    TYPE c OPTIONAL
        in_place TYPE c DEFAULT 'X '
      EXCEPTIONS
        cntl_error
        cnht_error_not_allowed
        cnht_error_parameter
        dp_error_general.

  PROTECTED SECTION.
* An anchor or a form with the sapevent scheme posts SAPEVENT with what
* follows the scheme; the part after ? is the getdata of the event. The fields
* of a form arrive as frontend values just before, and become its postdata.
    METHODS receive_frontend_values REDEFINITION.
    METHODS dispatch_frontend_event REDEFINITION.
    METHODS is_application_event REDEFINITION.

  PRIVATE SECTION.
* What LOAD_DATA brought to the frontend: the pages, and the images and style
* sheets the pages name by the URL they were loaded with.
    TYPES: BEGIN OF ty_document,
             url     TYPE string,
             mime    TYPE string,
             content TYPE xstring,
           END OF ty_document.
    TYPES ty_documents TYPE STANDARD TABLE OF ty_document WITH DEFAULT KEY.

    CONSTANTS c_blank_page TYPE string VALUE `<!doctype html><html><body></body></html>`.
* A link of a page to another loaded page, see cl_gui_control.
    CONSTANTS c_navigate TYPE string VALUE `sapevent:gg-navigate:`.

* How many characters of postdata go into one line. The line type is 1024
* wide, but abapGit, the consumer this was measured against, redeclares the
* table with 256-character lines and converts the event's table into it line
* by line, and works on every real system; so a frontend never hands it more
* than 256 characters per line, or every long form would lose its tail there.
    CONSTANTS c_post_data_chunk TYPE i VALUE 256.

    DATA mt_documents TYPE ty_documents.
    DATA mv_last_url TYPE i.
    DATA mv_current_url TYPE string.
    DATA mv_ui_flag TYPE i.
    DATA mt_history TYPE string_table.
    DATA mv_history_index TYPE i.
    DATA mv_query_table_disabled TYPE abap_bool.
    DATA mt_form_fields TYPE zcl_gg_gui_runtime=>ty_fields.

* Shows the document of the URL, a loaded one or one of the web.
    METHODS navigate
      IMPORTING
        iv_url TYPE clike.

    METHODS publish_history.

* The page for the browser, with everything it names by a loaded URL.
    METHODS page
      IMPORTING
        is_document   TYPE ty_document
      RETURNING
        VALUE(result) TYPE string.

    METHODS resolve
      IMPORTING
        iv_text       TYPE string
        iv_nested     TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

* The lines of a data table: fixed-width lines are as wide as declared, so
* there is a blank between a short line and the next.
    CLASS-METHODS content_of
      IMPORTING
        it_data       TYPE STANDARD TABLE
        iv_size       TYPE i
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS escape_post_data
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS unescape_query
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS cl_gui_html_viewer IMPLEMENTATION.
  METHOD set_registered_events.
* sapevent is the only event this control raises, so registering events on it
* means the loaded document wants its sapevent anchors dispatched. The generic
* events table of the base class is not inspected any further.
    super->set_registered_events( events ).
    cl_gui_control=>set_sapevent( control    = me
                                  registered = abap_true ).
  ENDMETHOD.

  METHOD receive_frontend_values.
    mt_form_fields = values.
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    DATA lv_action      TYPE string.
    DATA lv_getdata     TYPE string.
    DATA lv_action_c    TYPE c LENGTH 256.
    DATA lv_getdata_c   TYPE c LENGTH 2048.
    DATA lv_body        TYPE string.
    DATA lv_offset      TYPE i.
    DATA lv_line        TYPE cnht_post_data_line.
    DATA lt_postdata    TYPE cnht_post_data_tab.
    DATA lt_query_table TYPE cnht_query_table.
    DATA ls_query       LIKE LINE OF lt_query_table.
    DATA lt_pairs       TYPE string_table.
    DATA lv_pair        TYPE string.
    DATA lv_name        TYPE string.
    DATA lv_value       TYPE string.
    DATA lt_fields      TYPE zcl_gg_gui_runtime=>ty_fields.
    DATA ls_field       TYPE zcl_gg_gui_runtime=>ty_field.

    lt_fields = mt_form_fields.
    CLEAR mt_form_fields.
    IF event = 'NAVIGATE'.
      navigate( concat_lines_of( table = params
                                 sep   = `|` ) ).
      RETURN.
    ENDIF.
    IF event <> 'SAPEVENT'
        OR NOT line_exists( mt_frontend_events[ eventid = m_id_sapevent ] ).
      RETURN.
    ENDIF.
    SPLIT concat_lines_of( table = params
                           sep   = `|` ) AT '?' INTO lv_action lv_getdata.

* postdata is the form as name=value pairs joined with "&", in lines of a
* fixed width, filled to the end, so that a consumer joins them back with the
* blanks kept. The text stays as typed, spaces and all: only the three
* characters the pairs are built from are escaped, so that a value can hold
* them, and those are among the escapes every consumer of this event undoes.
    LOOP AT lt_fields INTO ls_field.
      IF lv_body IS NOT INITIAL.
        lv_body = lv_body && `&`.
      ENDIF.
      lv_body = lv_body && escape_post_data( ls_field-name ) && `=` && escape_post_data( ls_field-value ).
    ENDLOOP.
    WHILE lv_offset < strlen( lv_body ).
      lv_line = substring( val = lv_body
                           off = lv_offset
                           len = nmin( val1 = c_post_data_chunk
                                       val2 = strlen( lv_body ) - lv_offset ) ).
      APPEND lv_line TO lt_postdata.
      lv_offset = lv_offset + c_post_data_chunk.
    ENDWHILE.

* query_table is the same data parsed, the pairs of getdata first, unless the
* viewer was constructed with query_table_disabled, as abapGit constructs it.
    IF mv_query_table_disabled = abap_false.
      SPLIT lv_getdata AT '&' INTO TABLE lt_pairs.
      LOOP AT lt_pairs INTO lv_pair.
        IF lv_pair IS INITIAL.
          CONTINUE.
        ENDIF.
        CLEAR lv_value.
        SPLIT lv_pair AT '=' INTO lv_name lv_value.
        ls_query-name = unescape_query( lv_name ).
        ls_query-value = unescape_query( lv_value ).
        APPEND ls_query TO lt_query_table.
      ENDLOOP.
      LOOP AT lt_fields INTO ls_field.
        ls_query-name = ls_field-name.
        ls_query-value = ls_field-value.
        APPEND ls_query TO lt_query_table.
      ENDLOOP.
    ENDIF.

* The event's ACTION and GETDATA are TYPE c: a string does not fit them.
    lv_action_c = lv_action.
    lv_getdata_c = lv_getdata.
    RAISE EVENT sapevent
      EXPORTING
        action      = lv_action_c
        getdata     = lv_getdata_c
        postdata    = lt_postdata
        query_table = lt_query_table.
  ENDMETHOD.

  METHOD escape_post_data.
    result = text.
    REPLACE ALL OCCURRENCES OF '%' IN result WITH '%25'.
    REPLACE ALL OCCURRENCES OF '&' IN result WITH '%26'.
    REPLACE ALL OCCURRENCES OF '=' IN result WITH '%3D'.
  ENDMETHOD.

  METHOD unescape_query.
* A plus sign is a blank and %XX a byte of UTF-8; a percent sign without two
* hex digits after it is kept as it is.
    DATA lv_text  TYPE string.
    DATA lv_index TYPE i.
    DATA lv_char  TYPE string.
    DATA lv_hex   TYPE string.
    DATA lv_byte  TYPE x LENGTH 1.
    DATA lv_bytes TYPE xstring.
    DATA lv_char_bytes TYPE xstring.

    lv_text = replace( val  = text
                       sub  = '+'
                       with = ` `
                       occ  = 0 ).
    WHILE lv_index < strlen( lv_text ).
      lv_char = substring( val = lv_text
                           off = lv_index
                           len = 1 ).
      CLEAR lv_hex.
      IF lv_char = '%' AND lv_index + 3 <= strlen( lv_text ).
        lv_hex = to_upper( substring( val = lv_text
                                      off = lv_index + 1
                                      len = 2 ) ).
      ENDIF.
      IF lv_hex IS NOT INITIAL AND lv_hex CO '0123456789ABCDEF'.
        lv_byte = lv_hex.
        CONCATENATE lv_bytes lv_byte INTO lv_bytes IN BYTE MODE.
        lv_index = lv_index + 3.
      ELSE.
        lv_char_bytes = cl_abap_codepage=>convert_to( lv_char ).
        CONCATENATE lv_bytes lv_char_bytes INTO lv_bytes IN BYTE MODE.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.
    result = cl_abap_codepage=>convert_from( lv_bytes ).
  ENDMETHOD.

  METHOD is_application_event.
    READ TABLE mt_frontend_events INTO DATA(ls_event) WITH KEY eventid = m_id_sapevent.
    result = xsdbool( sy-subrc = 0 AND event = 'SAPEVENT' AND ls_event-appl_event = abap_true ).
  ENDMETHOD.

  METHOD set_ui_flag.
    mv_ui_flag = uiflag.
  ENDMETHOD.

  METHOD enable_sapsso.
* Single sign-on belongs to the SAP GUI; the browser session is already the
* user's.
    RETURN.
  ENDMETHOD.

  METHOD detach_url_in_browser.
* A window of its own for a page of the web.
    cl_gui_frontend_services=>execute(
      EXPORTING
        document = CONV #( url )
      EXCEPTIONS
        OTHERS   = 1 ).
    IF sy-subrc <> 0.
      RAISE cntl_error.
    ENDIF.
  ENDMETHOD.

  METHOD show_data.
    navigate( url ).
  ENDMETHOD.

  METHOD show_url.
    navigate( url ).
  ENDMETHOD.

  METHOD load_data.
    DATA(ls_document) = VALUE ty_document( url     = url
                                           mime    = to_lower( |{ type }/{ subtype }| )
                                           content = content_of( it_data = data_table
                                                                 iv_size = size ) ).
    IF ls_document-url IS INITIAL.
      mv_last_url = mv_last_url + 1.
      ls_document-url = |document{ mv_last_url }.{ to_lower( subtype ) }|.
    ENDIF.
    DELETE mt_documents WHERE url = ls_document-url.
    APPEND ls_document TO mt_documents.
    assigned_url = ls_document-url.
  ENDMETHOD.

  METHOD content_of.
    DATA lv_text TYPE string.
    DATA lv_line TYPE string.
    DATA lv_type TYPE c LENGTH 1.
    DATA lv_length TYPE i.
    FIELD-SYMBOLS <line> TYPE any.

    LOOP AT it_data ASSIGNING <line>.
      DESCRIBE FIELD <line> TYPE lv_type.
      IF lv_type = 'X' OR lv_type = 'y'.
        CONCATENATE result <line> INTO result IN BYTE MODE.
        CONTINUE.
      ENDIF.
      lv_line = <line>.
      IF lv_type = 'C'.
        DESCRIBE FIELD <line> LENGTH lv_length IN CHARACTER MODE.
        IF strlen( lv_line ) < lv_length.
          lv_line = lv_line && ` `.
        ENDIF.
      ENDIF.
      lv_text = lv_text && lv_line.
    ENDLOOP.
    IF lv_text IS NOT INITIAL.
      result = cl_abap_codepage=>convert_to( lv_text ).
    ELSEIF iv_size > 0 AND iv_size < xstrlen( result ).
      result = result(iv_size).
    ENDIF.
  ENDMETHOD.

  METHOD get_current_url.
    url = mv_current_url.
  ENDMETHOD.

  METHOD close_document.
    CLEAR: mv_current_url, mt_history, mv_history_index.
    cl_gui_control=>set_payload( control = me
                                 payload = `` ).
    cl_gui_control=>set_html( control = me
                              html    = `` ).
  ENDMETHOD.

  METHOD go_back.
    IF mv_history_index > 1.
      mv_history_index = mv_history_index - 1.
      publish_history( ).
    ENDIF.
  ENDMETHOD.

  METHOD go_forward.
    IF mv_history_index < lines( mt_history ).
      mv_history_index = mv_history_index + 1.
      publish_history( ).
    ENDIF.
  ENDMETHOD.

  METHOD do_refresh.
    publish_history( ).
  ENDMETHOD.

  METHOD navigate.
* A new page ends the way forward; the same page again is no new entry.
    WHILE lines( mt_history ) > mv_history_index.
      DELETE mt_history INDEX lines( mt_history ).
    ENDWHILE.
    IF mt_history IS INITIAL OR mt_history[ lines( mt_history ) ] <> iv_url.
      APPEND iv_url TO mt_history.
    ENDIF.
    mv_history_index = lines( mt_history ).
    publish_history( ).
  ENDMETHOD.

  METHOD publish_history.
    READ TABLE mt_history INTO mv_current_url INDEX mv_history_index.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    READ TABLE mt_documents INTO DATA(ls_document) WITH KEY url = mv_current_url.
    DATA(lv_loaded) = xsdbool( sy-subrc = 0 ).
    cl_gui_control=>set_payload( control = me
                                 payload = mv_current_url ).
    cl_gui_control=>set_html( control = me
                              html    = COND #( WHEN lv_loaded = abap_true THEN page( ls_document ) ) ).
  ENDMETHOD.

  METHOD page.
    IF is_document-mime CP 'image/*'.
      result = |<!doctype html><html><body><img src="data:{ is_document-mime };base64,{ cl_http_utility=>encode_x_base64( is_document-content ) }" alt=""></body></html>|.
      RETURN.
    ENDIF.
    result = cl_abap_codepage=>convert_from( is_document-content ).
    IF is_document-mime CP 'text/*' AND is_document-mime <> 'text/html'.
      result = |<!doctype html><html><body><pre>{ zcl_gg_gui_runtime=>escape_html( result ) }</pre></body></html>|.
      RETURN.
    ENDIF.
    IF result IS INITIAL.
      result = c_blank_page.
    ELSE.
      result = resolve( result ).
    ENDIF.
  ENDMETHOD.

  METHOD resolve.
    result = iv_text.
    LOOP AT mt_documents INTO DATA(ls_document).
      IF result NS ls_document-url.
        CONTINUE.
      ENDIF.
      IF ls_document-mime = 'text/html'.
        result = replace( val  = result
                          sub  = |href="{ ls_document-url }"|
                          with = |href="{ c_navigate }{ ls_document-url }"|
                          occ  = 0 ).
        CONTINUE.
      ENDIF.
      DATA(lv_content) = ls_document-content.
      IF ls_document-mime = 'text/css' AND iv_nested = abap_false.
        lv_content = cl_abap_codepage=>convert_to( resolve( iv_text   = cl_abap_codepage=>convert_from( lv_content )
                                                            iv_nested = abap_true ) ).
      ENDIF.
      DATA(lv_data) = |data:{ ls_document-mime };base64,{ cl_http_utility=>encode_x_base64( lv_content ) }|.
      LOOP AT VALUE string_table( ( `""` ) ( `''` ) ( `()` ) ) INTO DATA(lv_quotes).
        result = replace( val  = result
                          sub  = |{ lv_quotes(1) }{ ls_document-url }{ lv_quotes+1(1) }|
                          with = |{ lv_quotes(1) }{ lv_data }{ lv_quotes+1(1) }|
                          occ  = 0 ).
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD constructor.
    super->constructor( ).
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = 'HTML_VIEWER' ).
    mv_query_table_disabled = xsdbool( query_table_disabled IS NOT INITIAL ).
  ENDMETHOD.

ENDCLASS.

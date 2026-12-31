CLASS zcl_gg_host_list DEFINITION PUBLIC FINAL CREATE PUBLIC.

* Classic list processor model. Text lines remain available for compatibility,
* while fragments retain enough information for an HTML page renderer.
*
* What is modelled: placement, the gap between fields, justification, page
* breaks with top_of_page and end_of_page, and reading or replacing a line.
*
* What is only recorded, having no meaning in text: FORMAT, the title and the
* GUI status, and SET BLANK LINES. Tests reach them through the getters.
*
* Interactive list processing is driven explicitly by the host and retains
* hidden fields, cursor context, list levels, and line formats.
*
* List levels: the basic list is level 0. An interactive event starts the
* next level (begin_event); what it writes goes there, and end_event keeps
* it as the list shown, or drops it when the event wrote nothing. A program
* that sets sy-lsind lower replaces that level. Each level has its own
* lines, pages and hidden fields; the levels below stay readable.

  PUBLIC SECTION.
    INTERFACES zif_gg_list_session_v1.
    INTERFACES zif_gg_list_writer_v1.

    TYPES ty_text_lines TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    TYPES ty_line_formats TYPE STANDARD TABLE OF zif_gg_list_proc_types_v1=>ty_format
      WITH DEFAULT KEY.
    TYPES ty_hidden_lines TYPE STANDARD TABLE OF zif_gg_list_proc_types_v1=>ty_hidden_fields
      WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_fragment,
             kind     TYPE string,
             name     TYPE zif_gg_list_proc_types_v1=>ty_name,
             text     TYPE string,
             position TYPE i,
             length   TYPE i,
             format   TYPE zif_gg_list_proc_types_v1=>ty_format,
* The blanks before a field have the format of FORMAT, not of the field.
             gap      TYPE zif_gg_list_proc_types_v1=>ty_format,
             hidden   TYPE zif_gg_list_proc_types_v1=>ty_hidden_fields,
           END OF ty_fragment.
    TYPES ty_fragments TYPE STANDARD TABLE OF ty_fragment WITH DEFAULT KEY.
* The two lines of the standard page heading once MODIFY LINE changed them.
    TYPES: BEGIN OF ty_heading_line,
             text   TYPE string,
             format TYPE zif_gg_list_proc_types_v1=>ty_format,
           END OF ty_heading_line.
    TYPES ty_heading_lines TYPE STANDARD TABLE OF ty_heading_line WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_render_line,
             level         TYPE i,
             page          TYPE i,
             index         TYPE i,
* The number the program knows the line by (sy-lilli, READ LINE): it counts the
* lines of the page headings as well.
             number        TYPE i,
             token         TYPE string,
             text          TYPE string,
* The page has the standard page heading, with this title.
             heading       TYPE abap_bool,
             title         TYPE string,
             heading_lines TYPE ty_heading_lines,
             format        TYPE zif_gg_list_proc_types_v1=>ty_format,
             fields        TYPE zif_gg_list_proc_types_v1=>ty_hidden_fields,
             fragments     TYPE ty_fragments,
             selected      TYPE abap_bool,
             changed       TYPE abap_bool,
           END OF ty_render_line.
    TYPES ty_render_lines TYPE STANDARD TABLE OF ty_render_line WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_model_event,
             kind       TYPE string,
             level      TYPE i,
             page       TYPE i,
             line       TYPE i,
             position   TYPE i,
             text       TYPE string,
             line_count TYPE i,
           END OF ty_model_event.
    TYPES ty_model_events TYPE STANDARD TABLE OF ty_model_event WITH DEFAULT KEY.

    CONSTANTS default_line_size TYPE i VALUE 132.

    METHODS set_handler
      IMPORTING
        io_session TYPE REF TO zif_gg_session_v1
        io_handler TYPE REF TO zif_gg_list_processing_v1 OPTIONAL.

    "! The list is one the user sees, so its pages start with the standard page
    "! heading unless the program turns it off. The heading keeps the title of
    "! the program, which SET TITLEBAR does not change.
    METHODS use_standard_heading
      IMPORTING
        iv_title TYPE string OPTIONAL.

    "! The number the program knows a line of the list shown by.
    METHODS line_number
      IMPORTING
        iv_index         TYPE i
      RETURNING
        VALUE(rv_number) TYPE i.

    METHODS apply_settings
      IMPORTING
        is_settings TYPE zif_gg_list_proc_types_v1=>ty_settings.

    METHODS activate_level
      IMPORTING
        iv_level TYPE i.

    METHODS finish_output
      RETURNING
        VALUE(rt_lines) TYPE ty_text_lines.

    METHODS get_context
      RETURNING
        VALUE(rs_context) TYPE zif_gg_session_types_v1=>ty_list_context.

    METHODS get_format
      RETURNING
        VALUE(rs_format) TYPE zif_gg_list_proc_types_v1=>ty_format.

    METHODS get_title
      RETURNING
        VALUE(rv_title) TYPE string.

    METHODS get_status
      RETURNING
        VALUE(rs_status) TYPE zif_gg_session_types_v1=>ty_gui_status.

    METHODS get_settings
      RETURNING
        VALUE(rs_settings) TYPE zif_gg_list_proc_types_v1=>ty_settings.

    METHODS get_line_formats
      RETURNING
        VALUE(rt_formats) TYPE ty_line_formats.

    METHODS get_blank_lines
      RETURNING
        VALUE(rv_enabled) TYPE abap_bool.

    METHODS get_render_lines
      RETURNING
        VALUE(rt_lines) TYPE ty_render_lines.

    METHODS get_model_events
      RETURNING
        VALUE(rt_events) TYPE ty_model_events.

    METHODS get_visible_page
      RETURNING
        VALUE(rv_page) TYPE i.

* The line with the first field ready for input, where the cursor starts.
    METHODS first_input_line
      RETURNING
        VALUE(rv_line) TYPE i.

    METHODS select_line
      IMPORTING
        iv_index  TYPE i
        iv_field  TYPE zif_gg_session_types_v1=>ty_name OPTIONAL
        iv_value  TYPE string OPTIONAL
        iv_column TYPE i OPTIONAL.

    "! LEAVE TO LIST-PROCESSING ran in this step.
    METHODS is_entered
      RETURNING
        VALUE(rv_entered) TYPE abap_bool.

    "! An interactive event on line iv_line of the list shown starts the next
    "! list level.
    METHODS begin_event
      IMPORTING
        iv_line TYPE i OPTIONAL.

    "! What the user ticked and typed in the list shown.
    METHODS accept_input
      IMPORTING
        it_values TYPE zif_gg_selection_screen_types=>ty_values.

    "! The event called a screen or a program and goes on when that returns,
    "! with the list it has written so far.
    METHODS suspend_event.

* Between the two, the program can write, but nothing of it is kept.
    METHODS begin_discard.

    METHODS end_discard.

    METHODS is_suspended
      RETURNING
        VALUE(rv_suspended) TYPE abap_bool.

    METHODS end_event.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_buffer,
             level             TYPE i,
             page              TYPE i,
             line              TYPE i,
             column            TYPE i,
             current           TYPE string,
             lines             TYPE ty_text_lines,
             line_formats      TYPE ty_line_formats,
             hidden_lines      TYPE ty_hidden_lines,
             current_hidden    TYPE zif_gg_list_proc_types_v1=>ty_hidden_fields,
             render_lines      TYPE ty_render_lines,
             current_fragments TYPE ty_fragments,
             visible_page      TYPE i,
             selected_line     TYPE i,
             cursor_field      TYPE zif_gg_session_types_v1=>ty_name,
             cursor_value      TYPE string,
             cursor_offset     TYPE i,
             no_gap            TYPE abap_bool,
             page_full         TYPE abap_bool,
             page_heading      TYPE abap_bool,
             heading_lines     TYPE i,
           END OF ty_buffer.
    TYPES ty_buffers TYPE STANDARD TABLE OF ty_buffer WITH DEFAULT KEY.

* The levels below the one being written, and the event that is running:
* the list it was triggered on (sy-listi), its line (sy-lilli) and the level
* it writes.
    DATA mt_buffers TYPE ty_buffers.
    DATA mv_event_active TYPE abap_bool.
    DATA mv_list_index TYPE i.
    DATA mv_event_line TYPE i.
    DATA mv_event_level TYPE i.

    METHODS save_buffer
      RETURNING
        VALUE(rs_buffer) TYPE ty_buffer.

    METHODS load_buffer
      IMPORTING
        is_buffer TYPE ty_buffer.

    DATA ms_kept TYPE ty_buffer.

    METHODS buffer_of
      IMPORTING
        iv_level         TYPE i
      RETURNING
        VALUE(rs_buffer) TYPE ty_buffer.

    DATA mo_session   TYPE REF TO zif_gg_session_v1.
    DATA mo_handler   TYPE REF TO zif_gg_list_processing_v1.
    DATA ms_settings  TYPE zif_gg_list_proc_types_v1=>ty_settings.
* Every event starts with INTENSIFIED ON.
    DATA ms_format    TYPE zif_gg_list_proc_types_v1=>ty_format.
    DATA ms_status    TYPE zif_gg_session_types_v1=>ty_gui_status.
    DATA mt_lines     TYPE ty_text_lines.
    DATA mt_line_formats TYPE ty_line_formats.
    DATA mv_entered TYPE abap_bool.
    DATA mv_suspended TYPE abap_bool.
    DATA mt_hidden_lines TYPE ty_hidden_lines.
    DATA mt_current_hidden TYPE zif_gg_list_proc_types_v1=>ty_hidden_fields.
    DATA mt_render_lines TYPE ty_render_lines.
    DATA mt_model_events TYPE ty_model_events.
    DATA mt_current_fragments TYPE ty_fragments.
    DATA mv_title     TYPE string.
    DATA mv_current   TYPE string.
    DATA mv_column    TYPE i VALUE 1.
    DATA mv_page      TYPE i.
    DATA mv_visible_page TYPE i.
    DATA mv_line      TYPE i.
    DATA mv_list_level TYPE i.
    DATA mv_no_gap    TYPE abap_bool.
    DATA mv_blank     TYPE abap_bool.
    DATA mv_in_event  TYPE abap_bool.
    DATA mv_breaking  TYPE abap_bool.
* Title and underline.
    CONSTANTS c_heading_lines TYPE i VALUE 2.
* sy-lisel: the text of the line an event or READ LINE worked on.
    DATA mv_line_text TYPE string.
    DATA mv_has_line_text TYPE abap_bool.
    DATA mv_standard_heading TYPE abap_bool.
    DATA mv_program_title TYPE string.
    DATA mv_no_title TYPE abap_bool.
* END-OF-PAGE is over; the next output starts the next page.
    DATA mv_page_full TYPE abap_bool.
    DATA mv_page_heading TYPE abap_bool.
    DATA mv_heading_lines TYPE i.
    DATA mv_selected_line TYPE i.
    DATA mv_cursor_field TYPE zif_gg_session_types_v1=>ty_name.
    DATA mv_cursor_value TYPE string.
    DATA mv_cursor_offset TYPE i.

    METHODS ensure_page.

    METHODS begin_page
      IMPORTING
        iv_no_heading TYPE abap_bool DEFAULT abap_false.

    METHODS end_line.

    METHODS flush.

    METHODS trimmed
      IMPORTING
        iv_text        TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.

* The text of a line from its fields. An icon leaves its columns blank.
    METHODS text_of
      IMPORTING
        it_fragments   TYPE ty_fragments
      RETURNING
        VALUE(rv_text) TYPE string.

* What MODIFY LINE makes of the format of a field: only what it changes.
    "! The title and the underline of the line's page.
    METHODS heading_of
      IMPORTING
        is_line         TYPE ty_render_line
      RETURNING
        VALUE(rt_lines) TYPE ty_heading_lines.

    METHODS modify_heading
      IMPORTING
        is_line TYPE zif_gg_list_proc_types_v1=>ty_line.

    METHODS with_text
      IMPORTING
        it_fragments        TYPE ty_fragments
        iv_text             TYPE string
      RETURNING
        VALUE(rt_fragments) TYPE ty_fragments.

    METHODS loose_text
      IMPORTING
        iv_text             TYPE string
        iv_position         TYPE i
        iv_length           TYPE i
        is_format           TYPE zif_gg_list_proc_types_v1=>ty_format OPTIONAL
      RETURNING
        VALUE(rt_fragments) TYPE ty_fragments.

    METHODS cut
      IMPORTING
        iv_text        TYPE string
        iv_position    TYPE i
        iv_length      TYPE i
      RETURNING
        VALUE(rv_text) TYPE string.

    METHODS changed_format
      IMPORTING
        is_format        TYPE zif_gg_list_proc_types_v1=>ty_format
        is_old           TYPE zif_gg_list_proc_types_v1=>ty_format
        is_new           TYPE zif_gg_list_proc_types_v1=>ty_format
      RETURNING
        VALUE(rs_format) TYPE zif_gg_list_proc_types_v1=>ty_format.

    METHODS check_page_full.

    METHODS trigger_page_break.

    METHODS place
      IMPORTING
        iv_text TYPE string.

    METHODS write_at
      IMPORTING
        is_placement TYPE zif_gg_list_proc_types_v1=>ty_placement
        iv_text      TYPE string
        iv_kind      TYPE string DEFAULT 'TEXT'
        iv_name      TYPE zif_gg_list_proc_types_v1=>ty_name OPTIONAL
        iv_length    TYPE i DEFAULT 0
        it_hidden    TYPE zif_gg_list_proc_types_v1=>ty_hidden_fields OPTIONAL.

* The field of the line at the column, its content and the offset in it.
    METHODS place_cursor
      IMPORTING
        iv_index  TYPE i
        iv_column TYPE i.

    METHODS set_quickinfo
      IMPORTING
        iv_quickinfo TYPE string.

    METHODS cut_wide
      IMPORTING
        iv_text        TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.

    METHODS is_wide
      IMPORTING
        iv_code        TYPE i
      RETURNING
        VALUE(rv_wide) TYPE abap_bool.

    METHODS fit
      IMPORTING
        iv_text          TYPE string
        iv_length        TYPE i
        iv_justification TYPE zif_gg_list_proc_types_v1=>ty_justification OPTIONAL
      RETURNING
        VALUE(rv_text)   TYPE string.

    METHODS format_write
      IMPORTING
        iv_text        TYPE string
        is_format      TYPE zif_gg_list_proc_types_v1=>ty_write_format
      RETURNING
        VALUE(rv_text) TYPE string.

    METHODS spaces
      IMPORTING
        iv_count       TYPE i
      RETURNING
        VALUE(rv_text) TYPE string.

    METHODS line_size
      RETURNING
        VALUE(rv_size) TYPE i.

    METHODS body_lines
      RETURNING
        VALUE(rv_lines) TYPE i.

ENDCLASS.

CLASS zcl_gg_host_list IMPLEMENTATION.

  METHOD set_handler.
    mo_session = io_session.
    mo_handler = io_handler.
  ENDMETHOD.

  METHOD use_standard_heading.
    ms_format = VALUE #( intensified = abap_true ).
    mv_standard_heading = abap_true.
    IF iv_title IS NOT INITIAL.
      mv_program_title = iv_title.
      IF mv_title IS INITIAL.
        mv_title = iv_title.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD line_number.
    rv_number = VALUE #( mt_render_lines[ index = iv_index ]-number DEFAULT iv_index ).
  ENDMETHOD.

  METHOD apply_settings.
    ms_settings = is_settings.
    IF is_settings-title IS NOT INITIAL.
      zif_gg_list_session_v1~set_title( is_settings-title ).
    ENDIF.
    IF is_settings-status IS NOT INITIAL.
      ms_status-status = is_settings-status.
    ENDIF.
  ENDMETHOD.

  METHOD finish_output.
    end_line( ).
    rt_lines = mt_lines.
  ENDMETHOD.

  METHOD get_context.
    rs_context-active = abap_true.
    rs_context-page   = mv_page.
    rs_context-line   = mv_line + 1.
    rs_context-column = mv_column.
    rs_context-level  = mv_list_level.
    rs_context-list_index = COND #( WHEN mv_event_active = abap_true THEN mv_list_index ELSE mv_list_level ).
    rs_context-selected_line = mv_event_line.
  ENDMETHOD.

  METHOD get_format.
    rs_format = ms_format.
  ENDMETHOD.

  METHOD get_title.
    rv_title = mv_title.
  ENDMETHOD.

  METHOD get_status.
    rs_status = ms_status.
  ENDMETHOD.

  METHOD get_settings.
    rs_settings = ms_settings.
  ENDMETHOD.

  METHOD get_line_formats.
    rt_formats = mt_line_formats.
  ENDMETHOD.

  METHOD get_blank_lines.
    rv_enabled = mv_blank.
  ENDMETHOD.

  METHOD get_render_lines.
    rt_lines = mt_render_lines.
  ENDMETHOD.

  METHOD get_model_events.
    rt_events = mt_model_events.
  ENDMETHOD.

  METHOD get_visible_page.
    rv_page = mv_visible_page.
  ENDMETHOD.

  METHOD select_line.
    mv_selected_line = iv_index.
    mv_cursor_field = iv_field.
    mv_cursor_value = iv_value.
    CLEAR mv_cursor_offset.
    LOOP AT mt_render_lines ASSIGNING FIELD-SYMBOL(<ls_render_line>).
      <ls_render_line>-selected = xsdbool( <ls_render_line>-index = iv_index ).
    ENDLOOP.
    DATA(lt_fragments) = VALUE ty_fragments( mt_render_lines[ index = iv_index ]-fragments OPTIONAL ).
    DELETE lt_fragments WHERE name IS INITIAL.
    IF mv_cursor_field IS INITIAL AND lt_fragments IS NOT INITIAL.
      place_cursor( iv_index  = iv_index
                    iv_column = iv_column ).
      RETURN.
    ENDIF.
    IF mv_cursor_field IS INITIAL AND iv_index > 0
        AND iv_index <= lines( mt_hidden_lines )
        AND lines( mt_hidden_lines[ iv_index ] ) > 0.
      mv_cursor_field = mt_hidden_lines[ iv_index ][ 1 ]-name.
      mv_cursor_value = mt_hidden_lines[ iv_index ][ 1 ]-value.
    ENDIF.
  ENDMETHOD.

  METHOD place_cursor.
    DATA(lt_fragments) = mt_render_lines[ index = iv_index ]-fragments.
    DATA(lv_column) = COND i( WHEN iv_column > 0 THEN iv_column ELSE lt_fragments[ 1 ]-position ).
    LOOP AT lt_fragments INTO DATA(ls_fragment)
        WHERE position <= lv_column.
      IF lv_column < ls_fragment-position + ls_fragment-length.
        mv_cursor_field  = ls_fragment-name.
        mv_cursor_value  = ls_fragment-text.
        mv_cursor_offset = lv_column - ls_fragment-position.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_entered.
    rv_entered = mv_entered.
  ENDMETHOD.

  METHOD begin_event.
    CLEAR mv_entered.
    IF mv_list_level >= 20.
      RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING iv_kind = zcx_gg_control_flow=>kind_unsupported
        iv_operation                                             = 'Maximum list level 20 exceeded'.
    ENDIF.
    end_line( ).
    mv_list_index = mv_list_level.
    mv_event_line = line_number( iv_line ).
    mv_has_line_text = xsdbool( line_exists( mt_lines[ iv_line ] ) ).
    mv_line_text = VALUE #( mt_lines[ iv_line ] OPTIONAL ).
    DELETE mt_buffers WHERE level >= mv_list_level.
    APPEND save_buffer( ) TO mt_buffers.
    mv_event_level = mv_list_level + 1.
    mv_event_active = abap_true.
    ms_format = VALUE #( intensified = abap_true ).
    load_buffer( VALUE #( level = mv_event_level column = 1 ) ).
  ENDMETHOD.

  METHOD end_event.
    DATA lv_level TYPE i.

    CLEAR mv_suspended.
    end_line( ).
    mv_event_active = abap_false.
* No output: no new list, the list the event ran on stays.
    IF mt_lines IS INITIAL.
      load_buffer( buffer_of( mv_list_index ) ).
      DELETE mt_buffers WHERE level >= mv_list_index.
      RETURN.
    ENDIF.
* sy-lsind set lower in the event: the new list replaces that level.
    lv_level = COND #( WHEN mv_list_level < mv_event_level AND mv_list_level >= 0
                       THEN mv_list_level ELSE mv_event_level ).
    DELETE mt_buffers WHERE level >= lv_level.
    mv_list_level = lv_level.
    LOOP AT mt_render_lines ASSIGNING FIELD-SYMBOL(<ls_line>).
      <ls_line>-level = lv_level.
    ENDLOOP.
  ENDMETHOD.

  METHOD save_buffer.
    rs_buffer = VALUE #(
      level             = mv_list_level
      page              = mv_page
      line              = mv_line
      column            = mv_column
      current           = mv_current
      lines             = mt_lines
      line_formats      = mt_line_formats
      hidden_lines      = mt_hidden_lines
      current_hidden    = mt_current_hidden
      render_lines      = mt_render_lines
      current_fragments = mt_current_fragments
      visible_page      = mv_visible_page
      selected_line     = mv_selected_line
      cursor_field      = mv_cursor_field
      cursor_value      = mv_cursor_value
      cursor_offset     = mv_cursor_offset
      no_gap            = mv_no_gap
      page_full         = mv_page_full
      page_heading      = mv_page_heading
      heading_lines     = mv_heading_lines ).
  ENDMETHOD.

  METHOD begin_discard.
    ms_kept = save_buffer( ).
  ENDMETHOD.

  METHOD end_discard.
    load_buffer( ms_kept ).
    CLEAR ms_kept.
  ENDMETHOD.

  METHOD load_buffer.
    mv_list_level = is_buffer-level.
    mv_page = is_buffer-page.
    mv_line = is_buffer-line.
    mv_column = is_buffer-column.
    mv_current = is_buffer-current.
    mt_lines = is_buffer-lines.
    mt_line_formats = is_buffer-line_formats.
    mt_hidden_lines = is_buffer-hidden_lines.
    mt_current_hidden = is_buffer-current_hidden.
    mt_render_lines = is_buffer-render_lines.
    mt_current_fragments = is_buffer-current_fragments.
    mv_visible_page = is_buffer-visible_page.
    mv_selected_line = is_buffer-selected_line.
    mv_cursor_field = is_buffer-cursor_field.
    mv_cursor_value = is_buffer-cursor_value.
    mv_cursor_offset = is_buffer-cursor_offset.
    mv_no_gap = is_buffer-no_gap.
    mv_page_full = is_buffer-page_full.
    mv_page_heading = is_buffer-page_heading.
    mv_heading_lines = is_buffer-heading_lines.
  ENDMETHOD.

  METHOD buffer_of.
    IF iv_level = mv_list_level.
      rs_buffer = save_buffer( ).
      RETURN.
    ENDIF.
    READ TABLE mt_buffers INTO rs_buffer WITH KEY level = iv_level.
  ENDMETHOD.

  METHOD ensure_page.
    IF mv_page = 0 OR ( mv_page_full = abap_true AND mv_in_event = abap_false ).
      begin_page( ).
    ENDIF.
  ENDMETHOD.

  METHOD begin_page.
    mv_page = mv_page + 1.
    mv_line = 0.
    mv_page_full = abap_false.
* Detail lists have no standard page heading.
    mv_page_heading = xsdbool( mv_standard_heading = abap_true
                               AND ms_settings-no_standard_page_head = abap_false
                               AND mv_no_title = abap_false
                               AND mv_list_level = 0 ).
    IF mv_page_heading = abap_true.
      mv_line = c_heading_lines.
      mv_heading_lines = mv_heading_lines + c_heading_lines.
    ENDIF.
    APPEND VALUE #( kind  = 'PAGE_BEGIN'
                    level = mv_list_level
                    page  = mv_page ) TO mt_model_events.
    IF iv_no_heading = abap_true OR mo_handler IS NOT BOUND.
      RETURN.
    ENDIF.
    mv_in_event = abap_true.
* A detail list's page header comes from TOP-OF-PAGE DURING LINE-SELECTION.
    IF mv_list_level > 0.
      mo_handler->top_of_page_during_line_sel(
        iv_level   = mv_list_level
        iv_page    = mv_page
        io_session = mo_session ).
    ELSE.
      mo_handler->top_of_page(
        iv_page    = mv_page
        io_session = mo_session ).
    ENDIF.
    mv_in_event = abap_false.
    end_line( ).
  ENDMETHOD.

  METHOD end_line.
    DATA lv_page TYPE i.
    DATA lv_line TYPE i.
    IF mv_current IS INITIAL AND mv_column <= 1.
      RETURN.
    ENDIF.
    lv_page = mv_page.
    lv_line = mv_line.
    flush( ).
    APPEND VALUE #( kind  = 'LINE_BREAK'
                    level = mv_list_level
                    page  = lv_page
                    line  = lv_line ) TO mt_model_events.
  ENDMETHOD.

  METHOD flush.
    DATA(lv_text) = trimmed( mv_current ).
    APPEND lv_text TO mt_lines.
    APPEND ms_format TO mt_line_formats.
    APPEND mt_current_hidden TO mt_hidden_lines.
    APPEND VALUE #( level     = mv_list_level
                    page      = mv_page
                    index     = lines( mt_lines )
                    number    = lines( mt_lines ) + mv_heading_lines
                    heading   = mv_page_heading
                    title     = mv_program_title
                    token     = |H-{ mv_page }-{ lines( mt_lines ) }|
                    text      = lv_text
                    format    = ms_format
                    fields    = mt_current_hidden
                    fragments = mt_current_fragments
                    selected  = xsdbool( lines( mt_lines ) = mv_selected_line ) ) TO mt_render_lines.
    CLEAR mv_current.
    CLEAR mt_current_hidden.
    CLEAR mt_current_fragments.
    mv_column = 1.
    mv_no_gap = abap_false.
    mv_line   = mv_line + 1.
    check_page_full( ).
  ENDMETHOD.

  METHOD trimmed.
    DATA(lv_length) = strlen( iv_text ).
    WHILE lv_length > 0.
      DATA(lv_last) = substring( val = iv_text
                                 off = lv_length - 1
                                 len = 1 ).
      IF lv_last <> ` `.
        EXIT.
      ENDIF.
      lv_length = lv_length - 1.
    ENDWHILE.
    rv_text = substring( val = iv_text
                         off = 0
                         len = lv_length ).
  ENDMETHOD.

  METHOD check_page_full.
* LINE-COUNT of the program holds for the basic list; detail lists have
* pages of unlimited length.
    IF mv_in_event = abap_true OR ms_settings-line_count <= 0 OR mv_list_level > 0.
      RETURN.
    ENDIF.
    IF mv_line < body_lines( ).
      RETURN.
    ENDIF.
    trigger_page_break( ).
  ENDMETHOD.

  METHOD trigger_page_break.
    IF mv_breaking = abap_true OR mv_page_full = abap_true.
      RETURN.
    ENDIF.
    mv_breaking = abap_true.
    APPEND VALUE #( kind  = 'PAGE_END'
                    level = mv_list_level
                    page  = mv_page
                    line  = mv_line ) TO mt_model_events.
    IF mo_handler IS BOUND.
      mv_in_event = abap_true.
      mo_handler->end_of_page(
        iv_page    = mv_page
        io_session = mo_session ).
      mv_in_event = abap_false.
      end_line( ).
    ENDIF.
    mv_page_full = abap_true.
    mv_breaking = abap_false.
  ENDMETHOD.

  METHOD place.
    DATA lv_pad TYPE i.

    ensure_page( ).
    lv_pad = mv_column - 1 - strlen( mv_current ).
    IF lv_pad > 0.
      mv_current = mv_current && spaces( lv_pad ).
    ENDIF.
    mv_current = mv_current && iv_text.
    mv_column  = strlen( mv_current ) + 1.
  ENDMETHOD.

  METHOD write_at.
    ensure_page( ).
    IF is_placement-new_line = abap_true.
      end_line( ).
      ensure_page( ).
    ENDIF.
    IF is_placement-position > 0.
      mv_column = is_placement-position.
    ELSEIF mv_column > 1 AND mv_no_gap = abap_false.
      mv_column = mv_column + 1.
    ENDIF.
    DATA(lv_position) = mv_column.
* An icon takes two columns and a symbol one, whatever its name.
    DATA(lv_output) = COND string( WHEN iv_kind = 'ICON' THEN `  `
                                   WHEN iv_kind = 'SYMBOL' THEN ` `
                                   ELSE iv_text ).
    place( lv_output ).
    DATA(lv_length) = COND i( WHEN iv_length > 0 THEN iv_length ELSE strlen( lv_output ) ).
    mv_column = lv_position + lv_length.
    APPEND VALUE #( kind     = iv_kind
                    name     = iv_name
                    text     = iv_text
                    position = lv_position
                    length   = lv_length
                    format   = ms_format
                    gap      = VALUE #( color       = ms_format-color
                                        intensified = ms_format-intensified
                                        inverse     = ms_format-inverse )
                    hidden   = it_hidden ) TO mt_current_fragments.
    APPEND LINES OF it_hidden TO mt_current_hidden.
    mv_no_gap = is_placement-no_gap.
  ENDMETHOD.

  METHOD cut_wide.
* A field is as long as its text has characters, and an East Asian character
* takes two columns: what does not fit is cut off.
    DATA lv_offset TYPE i.
    DATA lv_columns TYPE i.
    DATA lv_char TYPE c LENGTH 1.

    DATA(lv_length) = strlen( iv_text ).
    WHILE lv_offset < lv_length.
      lv_char = substring( val = iv_text
                           off = lv_offset
                           len = 1 ).
      DATA(lv_code) = cl_abap_conv_out_ce=>uccpi( lv_char ).
      lv_columns = lv_columns + COND i( WHEN is_wide( lv_code ) = abap_true THEN 2 ELSE 1 ).
      IF lv_columns > lv_length.
        EXIT.
      ENDIF.
      lv_offset = lv_offset + 1.
    ENDWHILE.
    rv_text = substring( val = iv_text
                         len = lv_offset ).
  ENDMETHOD.

  METHOD is_wide.
* Hangul Jamo, the CJK blocks, Hangul syllables, compatibility ideographs and
* the full-width forms.
    rv_wide = xsdbool( iv_code BETWEEN 4352 AND 4447
      OR iv_code BETWEEN 11904 AND 42191
      OR iv_code BETWEEN 44032 AND 55203
      OR iv_code BETWEEN 63744 AND 64255
      OR iv_code BETWEEN 65281 AND 65376 ).
  ENDMETHOD.

  METHOD fit.
    DATA lv_pad TYPE i.

    rv_text = iv_text.
    IF iv_length <= 0.
      RETURN.
    ENDIF.
    IF strlen( rv_text ) > iv_length.
      rv_text = substring( val = rv_text
                           off = 0
                           len = iv_length ).
      RETURN.
    ENDIF.

    lv_pad = iv_length - strlen( rv_text ).
    CASE iv_justification.
      WHEN zif_gg_list_proc_types_v1=>justify_right.
        rv_text = spaces( lv_pad ) && rv_text.
      WHEN zif_gg_list_proc_types_v1=>justify_center.
        rv_text = spaces( lv_pad DIV 2 ) && rv_text && spaces( lv_pad - lv_pad DIV 2 ).
      WHEN OTHERS.
        rv_text = rv_text && spaces( lv_pad ).
    ENDCASE.
  ENDMETHOD.

  METHOD format_write.
    DATA lv_integer TYPE string.
    DATA lv_fraction TYPE string.
    DATA lv_offset TYPE i.
    DATA lv_decimals TYPE i.

    rv_text = iv_text.
    lv_decimals = is_format-decimals.
    IF is_format-decimals_set = abap_false AND lv_decimals = 0 AND is_format-currency IS NOT INITIAL.
      lv_decimals = 2.
    ENDIF.
    IF is_format-edit_mask IS NOT INITIAL.
      rv_text = is_format-edit_mask.
      REPLACE FIRST OCCURRENCE OF '*' IN rv_text WITH iv_text.
    ENDIF.

    IF ( lv_decimals > 0 OR is_format-decimals_set = abap_true ) AND rv_text CO '0123456789.-+'.
      rv_text = |{ round( val = CONV decfloat34( rv_text )
                          dec = lv_decimals ) }|.
      FIND FIRST OCCURRENCE OF '.' IN rv_text MATCH OFFSET lv_offset.
      IF sy-subrc = 0.
        lv_integer = substring( val = rv_text
                                off = 0
                                len = lv_offset ).
        lv_fraction = substring( val = rv_text
                                 off = lv_offset + 1 ).
      ELSE.
        lv_integer = rv_text.
      ENDIF.
      WHILE strlen( lv_fraction ) < lv_decimals.
        lv_fraction = lv_fraction && `0`.
      ENDWHILE.
      IF strlen( lv_fraction ) > lv_decimals.
        lv_fraction = substring( val = lv_fraction
                                 off = 0
                                 len = lv_decimals ).
      ENDIF.
      rv_text = COND #( WHEN lv_decimals = 0 THEN lv_integer ELSE lv_integer && `.` && lv_fraction ).
* Without DECIMALS a number keeps the decimals of its type, as the text
* already shows them.
    ENDIF.

    IF is_format-no_zero = abap_true AND rv_text CO '0.-+'.
      rv_text = ``.
    ENDIF.
  ENDMETHOD.

  METHOD spaces.
    IF iv_count <= 0.
      RETURN.
    ENDIF.
    rv_text = repeat( val = ` `
                      occ = iv_count ).
  ENDMETHOD.

  METHOD line_size.
    rv_size = ms_settings-line_size.
    IF rv_size <= 0.
      rv_size = default_line_size.
    ENDIF.
  ENDMETHOD.

  METHOD body_lines.
    rv_lines = ms_settings-line_count - ms_settings-footer_lines.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~write_field.
    DATA ls_format TYPE zif_gg_list_proc_types_v1=>ty_format.
    DATA lv_text TYPE string.
    DATA lv_justification TYPE zif_gg_list_proc_types_v1=>ty_justification.

    ls_format = ms_format.
    IF is_field-format-color <> zif_gg_list_proc_types_v1=>color_background.
      ls_format-color = is_field-format-color.
    ENDIF.
    IF is_field-format-intensified = abap_true.
      ls_format-intensified = abap_true.
    ENDIF.
    IF is_field-format-inverse = abap_true.
      ls_format-inverse = abap_true.
    ENDIF.
    IF is_field-format-hotspot = abap_true.
      ls_format-hotspot = abap_true.
    ENDIF.
    IF is_field-format-input = abap_true.
      ls_format-input = abap_true.
    ENDIF.
    IF is_field-format-quickinfo IS NOT INITIAL.
      ls_format-quickinfo = is_field-format-quickinfo.
    ENDIF.
    lv_text = format_write(
                iv_text   = is_field-text
                is_format = is_field-write_format ).
    DATA(lv_length) = is_field-placement-length.
    IF lv_length <= 0 AND xstrlen( cl_abap_codepage=>convert_to( lv_text ) ) > strlen( lv_text ).
      lv_length = strlen( lv_text ).
      lv_text = cut_wide( lv_text ).
    ENDIF.
    lv_justification = is_field-write_format-justification.
    IF lv_justification IS INITIAL AND lv_text CO '0123456789.-+'.
      lv_justification = zif_gg_list_proc_types_v1=>justify_right.
    ENDIF.
    write_at(
      is_placement = is_field-placement
      iv_name      = is_field-name
      iv_kind      = 'TEXT'
      iv_text      = fit( iv_text          = lv_text
                          iv_length        = is_field-placement-length
                          iv_justification = lv_justification )
      iv_length    = lv_length
      it_hidden    = is_field-hide ).
    mt_current_fragments[ lines( mt_current_fragments ) ]-format = ls_format.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~write_checkbox.
    DATA lv_text TYPE string.

    lv_text = COND #( WHEN is_checkbox-value = abap_true THEN `X` ELSE ` ` ).
    write_at(
      is_placement = is_checkbox-placement
      iv_name      = is_checkbox-name
      iv_text      = lv_text
      iv_kind      = 'CHECKBOX'
      it_hidden    = is_checkbox-hide ).
    mt_current_fragments[ lines( mt_current_fragments ) ]-format-input = xsdbool( is_checkbox-read_only = abap_false ).
    set_quickinfo( is_checkbox-quickinfo ).
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~write_icon.
    write_at(
      is_placement = is_icon-placement
      iv_name      = is_icon-name
      iv_text      = |@{ is_icon-name }@|
      iv_kind      = 'ICON'
      it_hidden    = is_icon-hide ).
    set_quickinfo( is_icon-quickinfo ).
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~write_symbol.
    DATA(lv_symbol) = zcl_gg_host_symbols=>name_of( is_symbol-code ).
    write_at(
      is_placement = is_symbol-placement
      iv_name      = is_symbol-name
      iv_text      = COND #( WHEN lv_symbol IS NOT INITIAL THEN |@{ lv_symbol }@| ELSE |@{ is_symbol-name }@| )
      iv_kind      = 'SYMBOL'
      it_hidden    = is_symbol-hide ).
    set_quickinfo( is_symbol-quickinfo ).
  ENDMETHOD.

  METHOD set_quickinfo.
* WRITE ... QUICKINFO belongs to the fragment just written.
    IF iv_quickinfo IS NOT INITIAL.
      mt_current_fragments[ lines( mt_current_fragments ) ]-format-quickinfo = iv_quickinfo.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~hide.
    ensure_page( ).
    APPEND LINES OF it_fields TO mt_current_hidden.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~new_line.
    end_line( ).
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~skip.
    ensure_page( ).
    end_line( ).
    DO iv_lines TIMES.
* Blank lines end with the page.
      IF mv_page_full = abap_true AND mv_in_event = abap_false.
        EXIT.
      ENDIF.
      APPEND VALUE #( kind       = 'SKIP'
                      level      = mv_list_level
                      page       = mv_page
                      line_count = 1 ) TO mt_model_events.
      flush( ).
    ENDDO.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~uline.
    DATA lv_length TYPE i.

    ensure_page( ).
    APPEND VALUE #( kind       = 'ULINE'
                    level      = mv_list_level
                    page       = mv_page
                    position   = is_uline-position
                    line_count = is_uline-length ) TO mt_model_events.
    end_line( ).
    ensure_page( ).
    lv_length = is_uline-length.
    IF lv_length <= 0.
      lv_length = line_size( ).
    ENDIF.
    IF is_uline-position > 0.
      mv_column = is_uline-position.
    ENDIF.
    place( repeat( val = '-'
                   occ = lv_length ) ).
    end_line( ).
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~set_position.
    mv_column = iv_position.
    mv_no_gap = abap_true.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~reserve.
    ensure_page( ).
    end_line( ).
    IF ms_settings-line_count > 0 AND mv_line + iv_lines > body_lines( ).
      trigger_page_break( ).
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~set_blank_lines.
    mv_blank = iv_enabled.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~new_page.
    IF mv_page = 0.
      begin_page( ).
    ENDIF.
    end_line( ).
    IF is_new_page-line_size > 0.
      ms_settings-line_size = is_new_page-line_size.
    ENDIF.
    IF is_new_page-line_count > 0.
      ms_settings-line_count = is_new_page-line_count.
    ENDIF.
    IF is_new_page-no_title = abap_true.
      mv_no_title = abap_true.
    ELSEIF is_new_page-with_title = abap_true.
      mv_no_title = abap_false.
    ENDIF.
    begin_page( is_new_page-no_heading ).
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~scroll_to_first_page.
    ensure_page( ).
    mv_visible_page = 1.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~scroll_to_last_page.
    DATA lv_last_page TYPE i.

    ensure_page( ).
    LOOP AT mt_render_lines INTO DATA(ls_line).
      IF ls_line-page > lv_last_page.
        lv_last_page = ls_line-page.
      ENDIF.
    ENDLOOP.
    IF lv_last_page > 0.
      mv_visible_page = lv_last_page.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~set_format.
    ms_format = is_format.
  ENDMETHOD.

  METHOD suspend_event.
    mv_suspended = abap_true.
  ENDMETHOD.

  METHOD is_suspended.
    rv_suspended = mv_suspended.
  ENDMETHOD.

  METHOD activate_level.
    IF mv_suspended = abap_true.
      RETURN.
    ENDIF.
    IF iv_level = mv_list_level.
      RETURN.
    ENDIF.
    load_buffer( buffer_of( iv_level ) ).
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~format_value.
    DATA lv_type TYPE c LENGTH 1.
    DESCRIBE FIELD iv_value TYPE lv_type.
    CASE lv_type.
      WHEN 'C'.
        CONCATENATE iv_value `` INTO rv_text RESPECTING BLANKS.
      WHEN 'D'.
        DATA(lv_date) = CONV string( iv_value ).
        DATA(lv_year) = substring( val = lv_date
                                   len = 4 ).
        DATA(lv_month) = substring( val = lv_date
                                    off = 4
                                    len = 2 ).
        DATA(lv_day) = substring( val = lv_date
                                  off = 6
                                  len = 2 ).
        CASE iv_date_mask.
          WHEN 'USER'.
            rv_text = |{ CONV d( iv_value ) DATE = USER }|.
          WHEN 'DD/MM/YYYY'.
            rv_text = lv_day && '/' && lv_month && '/' && lv_year.
          WHEN 'MM/DD/YYYY'.
            rv_text = lv_month && '/' && lv_day && '/' && lv_year.
          WHEN 'DD/MM/YY'.
            rv_text = lv_day && '/' && lv_month && '/' && substring( val = lv_year
                                                                     off = 2 ).
          WHEN 'MM/DD/YY'.
            rv_text = lv_month && '/' && lv_day && '/' && substring( val = lv_year
                                                                     off = 2 ).
          WHEN 'DDMMYY'.
            rv_text = lv_day && lv_month && substring( val = lv_year
                                                       off = 2 ).
          WHEN 'MMDDYY'.
            rv_text = lv_month && lv_day && substring( val = lv_year
                                                       off = 2 ).
          WHEN 'YYMMDD'.
            rv_text = substring( val = lv_year
                                 off = 2 ) && lv_month && lv_day.
          WHEN OTHERS.
            rv_text = lv_year && '-' && lv_month && '-' && lv_day.
        ENDCASE.
      WHEN 'T'.
        DATA(lv_time) = CONV string( iv_value ).
        rv_text = substring( val = lv_time
                             len = 2 ) && ':'
          && substring( val = lv_time
                        off = 2
                        len = 2 ) && ':'
          && substring( val = lv_time
                        off = 4
                        len = 2 ).
      WHEN OTHERS.
        rv_text = |{ iv_value }|.
    ENDCASE.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~get_format.
    rs_format = ms_format.
  ENDMETHOD.

  METHOD zif_gg_list_writer_v1~reset_format.
* FORMAT RESET switches everything off, INTENSIFIED too.
    CLEAR ms_format.
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~get_writer.
    ro_writer = me.
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~enter_list_processing.
* The list is the basic list of the program, sy-lsind is 0.
    mv_entered = abap_true.
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~leave_list_processing.
* The statement ends list processing at once: what the step has written so far is
* not shown, and nothing after the statement runs.
    CLEAR mv_entered.
    RAISE EXCEPTION TYPE zcx_gg_control_flow
      EXPORTING
        iv_kind      = zcx_gg_control_flow=>kind_leave_list
        iv_operation = 'LEAVE LIST-PROCESSING'.
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~get_cursor.
* In an interactive event, GET CURSOR reads the list it was triggered on.
    DATA(ls_buffer) = buffer_of( COND #( WHEN mv_event_active = abap_true THEN mv_list_index ELSE mv_list_level ) ).
    rs_cursor-page   = ls_buffer-page.
    rs_cursor-line   = ls_buffer-line.
    rs_cursor-column = ls_buffer-column.
    IF ls_buffer-selected_line > 0.
      rs_cursor-line   = VALUE #( ls_buffer-render_lines[ index = ls_buffer-selected_line ]-number DEFAULT ls_buffer-selected_line ).
      rs_cursor-field  = ls_buffer-cursor_field.
      rs_cursor-value  = ls_buffer-cursor_value.
      rs_cursor-offset = ls_buffer-cursor_offset.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~get_context.
    rs_context = get_context( ).
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~set_level.
    DATA(lv_maximum) = COND i( WHEN mv_event_active = abap_true THEN mv_event_level
                               ELSE mv_list_level + 1 ).
    IF iv_level > 20 OR iv_level > lv_maximum.
      RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING iv_kind = zcx_gg_control_flow=>kind_unsupported
        iv_operation                                             = 'Invalid list level'.
    ENDIF.
    mv_list_level = iv_level.
    IF mv_list_level < 0.
      CLEAR mv_list_level.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~read_line.
* Without INDEX, READ LINE reads the list the event was triggered on.
    DATA(lv_level) = COND i( WHEN iv_level IS SUPPLIED THEN iv_level
                             WHEN mv_event_active = abap_true THEN mv_list_index
                             ELSE mv_list_level ).
    DATA(ls_buffer) = buffer_of( lv_level ).
    LOOP AT ls_buffer-render_lines INTO DATA(ls_render_line) WHERE number >= iv_index.
      EXIT.
    ENDLOOP.
    IF iv_index < 1 OR sy-subrc <> 0.
      RETURN.
    ENDIF.
    rs_line-level = lv_level.
    rs_line-index = iv_index.
    rs_line-page  = ls_render_line-page.
    DATA(lt_fragments) = ls_render_line-fragments.
    IF ls_render_line-number > iv_index.
      DATA(lt_heading) = heading_of( ls_render_line ).
      DATA(ls_heading) = lt_heading[ c_heading_lines - ls_render_line-number + iv_index + 1 ].
      rs_line-text   = ls_heading-text.
      rs_line-format = ls_heading-format.
      CLEAR lt_fragments.
    ELSE.
      DATA(lv_index) = ls_render_line-index.
      rs_line-text   = ls_buffer-lines[ lv_index ].
      rs_line-fields = VALUE #( ls_buffer-hidden_lines[ lv_index ] OPTIONAL ).
      rs_line-format = VALUE #( ls_buffer-line_formats[ lv_index ] OPTIONAL ).
    ENDIF.
    IF iv_select = abap_true.
      mv_event_line = iv_index.
      mv_line_text = rs_line-text.
      mv_has_line_text = abap_true.
    ENDIF.
* MODIFY LINE starts from sy-lisel, not from what the line shows.
    IF iv_text IS SUPPLIED.
      rs_line-text = iv_text.
    ELSEIF iv_change = abap_true AND mv_has_line_text = abap_true.
      rs_line-text = mv_line_text.
    ENDIF.
    IF iv_change = abap_true.
      lt_fragments = with_text( it_fragments = lt_fragments
                                iv_text      = rs_line-text ).
    ENDIF.
    LOOP AT lt_fragments INTO DATA(ls_fragment)
        WHERE name IS NOT INITIAL.
      APPEND VALUE #( name   = ls_fragment-name
                      value  = ls_fragment-text
                      format = ls_fragment-format ) TO rs_line-values.
    ENDLOOP.
  ENDMETHOD.

  METHOD heading_of.
    rt_lines = is_line-heading_lines.
    IF rt_lines IS INITIAL.
      rt_lines = VALUE #( ( text = is_line-title )
                          ( text = repeat( val = `-`
                                           occ = line_size( ) ) ) ).
    ENDIF.
  ENDMETHOD.

  METHOD with_text.
* The text fills the fields of the line by column. A field keeps its length and
* its format, an icon or symbol its picture; what stands between or after the
* fields is text of its own.
    DATA lv_column TYPE i VALUE 1.

    LOOP AT it_fragments INTO DATA(ls_fragment).
      IF ls_fragment-position > lv_column.
        APPEND LINES OF loose_text( iv_text     = iv_text
                                    iv_position = lv_column
                                    iv_length   = ls_fragment-position - lv_column
                                    is_format   = ls_fragment-gap ) TO rt_fragments.
      ENDIF.
      IF ls_fragment-kind <> 'ICON' AND ls_fragment-kind <> 'SYMBOL'.
        ls_fragment-text = fit( iv_text   = cut( iv_text     = iv_text
                                                 iv_position = ls_fragment-position
                                                 iv_length   = ls_fragment-length )
                                iv_length = ls_fragment-length ).
      ENDIF.
      APPEND ls_fragment TO rt_fragments.
      lv_column = ls_fragment-position + ls_fragment-length.
    ENDLOOP.
    APPEND LINES OF loose_text( iv_text     = iv_text
                                iv_position = lv_column
                                iv_length   = strlen( iv_text ) - lv_column + 1 ) TO rt_fragments.
  ENDMETHOD.

  METHOD loose_text.
    DATA(lv_text) = cut( iv_text     = iv_text
                         iv_position = iv_position
                         iv_length   = iv_length ).
    IF trimmed( lv_text ) IS INITIAL.
      RETURN.
    ENDIF.
    rt_fragments = VALUE #( ( kind     = 'TEXT'
                              text     = lv_text
                              position = iv_position
                              length   = strlen( lv_text )
                              format   = is_format
                              gap      = is_format ) ).
  ENDMETHOD.

  METHOD cut.
    DATA(lv_length) = nmin( val1 = iv_length
                            val2 = strlen( iv_text ) - iv_position + 1 ).
    IF lv_length > 0.
      rv_text = substring( val = iv_text
                           off = iv_position - 1
                           len = lv_length ).
    ENDIF.
  ENDMETHOD.

  METHOD first_input_line.
    LOOP AT mt_render_lines INTO DATA(ls_line).
      IF line_exists( ls_line-fragments[ format-input = abap_true ] ).
        rv_line = ls_line-index.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD accept_input.
* Only a line with input fields changes; the text of any other line, such as
* one of ULINE, is not made of fragments.
    LOOP AT mt_render_lines ASSIGNING FIELD-SYMBOL(<ls_line>).
      IF NOT line_exists( <ls_line>-fragments[ format-input = abap_true ] ).
        CONTINUE.
      ENDIF.
      LOOP AT <ls_line>-fragments ASSIGNING FIELD-SYMBOL(<ls_fragment>)
          WHERE format-input = abap_true.
        READ TABLE it_values INTO DATA(ls_value)
          WITH KEY name = |GGL_{ <ls_line>-index }_{ <ls_fragment>-position }|.
        IF sy-subrc = 0.
          <ls_fragment>-text = fit( iv_text   = ls_value-value
                                    iv_length = <ls_fragment>-length ).
        ENDIF.
      ENDLOOP.
      <ls_line>-text = text_of( <ls_line>-fragments ).
      mt_lines[ <ls_line>-index ] = <ls_line>-text.
    ENDLOOP.
  ENDMETHOD.

  METHOD text_of.
    DATA lv_length TYPE i.

    LOOP AT it_fragments INTO DATA(ls_fragment).
      lv_length = ls_fragment-position - 1 - strlen( rv_text ).
      IF lv_length > 0.
        rv_text = rv_text && spaces( lv_length ).
      ENDIF.
      rv_text = rv_text && COND string( WHEN strlen( ls_fragment-text ) > ls_fragment-length
                                        THEN spaces( ls_fragment-length )
                                        ELSE ls_fragment-text ).
    ENDLOOP.
    rv_text = trimmed( rv_text ).
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~modify_line.
* A line of a lower level is changed in that level's buffer.
    IF is_line-level <> mv_list_level AND line_exists( mt_buffers[ level = is_line-level ] ).
      DATA(ls_current) = save_buffer( ).
      DATA(lv_index) = line_index( mt_buffers[ level = is_line-level ] ).
      load_buffer( mt_buffers[ lv_index ] ).
      zif_gg_list_session_v1~modify_line( is_line ).
      mt_buffers[ lv_index ] = save_buffer( ).
      load_buffer( ls_current ).
      RETURN.
    ENDIF.
    ASSIGN mt_render_lines[ number = is_line-index ] TO FIELD-SYMBOL(<ls_line>).
    IF sy-subrc <> 0.
      modify_heading( is_line ).
      RETURN.
    ENDIF.
    DATA(ls_old) = zif_gg_list_session_v1~read_line( iv_level = is_line-level
                                                     iv_index = is_line-index ).
    IF <ls_line>-fragments IS INITIAL.
      <ls_line>-fragments = loose_text( iv_text     = is_line-text
                                        iv_position = 1
                                        iv_length   = strlen( is_line-text )
                                        is_format   = ls_old-format ).
    ELSEIF is_line-text <> ls_old-text.
      <ls_line>-fragments = with_text( it_fragments = <ls_line>-fragments
                                       iv_text      = is_line-text ).
    ENDIF.
    LOOP AT <ls_line>-fragments ASSIGNING FIELD-SYMBOL(<ls_fragment>).
      <ls_fragment>-format = changed_format( is_format = <ls_fragment>-format
                                             is_old    = ls_old-format
                                             is_new    = is_line-format ).
      READ TABLE is_line-values INTO DATA(ls_value) WITH KEY name = <ls_fragment>-name.
      IF sy-subrc <> 0 OR <ls_fragment>-name IS INITIAL.
        CONTINUE.
      ENDIF.
      <ls_fragment>-text = fit( iv_text   = ls_value-value
                                iv_length = <ls_fragment>-length ).
      <ls_fragment>-format = changed_format( is_format = <ls_fragment>-format
                                             is_old    = ls_old-values[ name = <ls_fragment>-name ]-format
                                             is_new    = ls_value-format ).
    ENDLOOP.
    <ls_line>-text = text_of( <ls_line>-fragments ).
    <ls_line>-changed = abap_true.
    mt_lines[ <ls_line>-index ] = <ls_line>-text.
    mt_line_formats[ <ls_line>-index ] = is_line-format.
  ENDMETHOD.

  METHOD modify_heading.
    LOOP AT mt_render_lines INTO DATA(ls_first) WHERE number > is_line-index.
      EXIT.
    ENDLOOP.
    IF sy-subrc <> 0 OR is_line-index < 1 OR ls_first-heading = abap_false.
      RETURN.
    ENDIF.
    DATA(lt_heading) = heading_of( ls_first ).
    lt_heading[ c_heading_lines - ls_first-number + is_line-index + 1 ] = VALUE #( text   = is_line-text
                                                                                   format = is_line-format ).
    LOOP AT mt_render_lines ASSIGNING FIELD-SYMBOL(<ls_line>) WHERE page = ls_first-page.
      <ls_line>-heading_lines = lt_heading.
    ENDLOOP.
  ENDMETHOD.

  METHOD changed_format.
    rs_format = is_format.
    IF is_new-color <> is_old-color.
      rs_format-color = is_new-color.
    ENDIF.
    IF is_new-intensified <> is_old-intensified.
      rs_format-intensified = is_new-intensified.
    ENDIF.
    IF is_new-inverse <> is_old-inverse.
      rs_format-inverse = is_new-inverse.
    ENDIF.
    IF is_new-hotspot <> is_old-hotspot.
      rs_format-hotspot = is_new-hotspot.
    ENDIF.
    IF is_new-input <> is_old-input.
      rs_format-input = is_new-input.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~set_title.
* A program starts with its own title; SET TITLEBAR comes later.
    IF mv_program_title IS INITIAL.
      mv_program_title = iv_title.
    ENDIF.
    mv_title = iv_title.
  ENDMETHOD.

  METHOD zif_gg_list_session_v1~set_status.
    DATA(lv_error) = zcl_gg_host_status=>validate( is_status ).
    IF lv_error IS NOT INITIAL.
      RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
        iv_kind      = zcx_gg_control_flow=>kind_unsupported
        iv_operation = lv_error.
    ENDIF.
    ms_status = is_status.
  ENDMETHOD.

ENDCLASS.

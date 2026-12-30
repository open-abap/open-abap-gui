CLASS cl_gui_textedit DEFINITION INHERITING FROM cl_gui_control PUBLIC GLOBAL FRIENDS cl_gui_control.
  PUBLIC SECTION.
    CONSTANTS false TYPE i VALUE 0.
    CONSTANTS true TYPE i VALUE 1.
    CONSTANTS bool_initial TYPE i VALUE -1.
    CONSTANTS abap_commentline_identifier TYPE string VALUE `*`.

    CONSTANTS wordwrap_off TYPE i VALUE 0.
    CONSTANTS wordwrap_at_windowborder TYPE i VALUE 1.
    CONSTANTS wordwrap_at_fixed_position TYPE i VALUE 2.

    CONSTANTS event_singlefiledropped TYPE i VALUE 1.
    CONSTANTS event_multiplefilesdropped TYPE i VALUE 2.
    CONSTANTS event_f1 TYPE i VALUE 3.
    CONSTANTS event_f4 TYPE i VALUE 4.
    CONSTANTS event_context_menu TYPE i VALUE 5.
    CONSTANTS event_context_menu_selected TYPE i VALUE 6.
    CONSTANTS event_double_click TYPE i VALUE -601.

    CONSTANTS dropfile_event_off TYPE i VALUE 0.
    CONSTANTS dropfile_event_single TYPE i VALUE 1.
    CONSTANTS dropfile_event_multiple TYPE i VALUE 2.

    DATA m_auto_indent TYPE i VALUE false READ-ONLY.
    DATA m_comments_string TYPE string READ-ONLY.
    DATA m_filedrop_mode TYPE i VALUE dropfile_event_off READ-ONLY.
    DATA m_font_fixed TYPE i VALUE false READ-ONLY.
    DATA m_highlight_breakpoints_mode TYPE i VALUE false READ-ONLY.
    DATA m_highlight_comments_mode TYPE i VALUE false READ-ONLY.
    DATA m_navigate_on_dblclick TYPE i VALUE false READ-ONLY.
    DATA m_readonly_mode TYPE i VALUE false READ-ONLY.
    DATA m_spaces_on_indent TYPE i VALUE 2 READ-ONLY.
    DATA m_status_text TYPE string READ-ONLY.
    DATA m_statusbar_mode TYPE i VALUE true READ-ONLY.
    DATA m_toolbar_mode TYPE i VALUE true READ-ONLY.
    DATA m_wordwrap_mode TYPE i VALUE wordwrap_at_windowborder READ-ONLY.
    DATA m_wordwrap_position TYPE i READ-ONLY.
    DATA m_wordwrap_to_linebreak_mode TYPE i VALUE false READ-ONLY.

    EVENTS dblclick.
    EVENTS f1.
    EVENTS f4.
    EVENTS filedrop.
    EVENTS context_menu
      EXPORTING
        VALUE(menu) TYPE REF TO cl_ctmenu.
    EVENTS context_menu_selected
      EXPORTING
        VALUE(fcode) TYPE ui_func.

    METHODS constructor
      IMPORTING
        max_number_chars           TYPE i OPTIONAL
        style                      TYPE i DEFAULT 0
        wordwrap_mode              TYPE i DEFAULT wordwrap_at_windowborder
        wordwrap_position          TYPE i DEFAULT -1
        wordwrap_to_linebreak_mode TYPE i DEFAULT false
        filedrop_mode              TYPE i DEFAULT dropfile_event_off
        parent                     TYPE REF TO cl_gui_container
        lifetime                   TYPE i OPTIONAL
        name                       TYPE string OPTIONAL
      EXCEPTIONS
        error_cntl_create
        error_cntl_init
        error_cntl_link
        error_dp_create
        gui_type_not_supported.

    METHODS set_text_as_r3table
      IMPORTING
        table TYPE STANDARD TABLE OPTIONAL
      EXCEPTIONS
        error_dp
        error_dp_create.

    METHODS get_text_as_r3table
      IMPORTING
        only_when_modified TYPE i DEFAULT false
      EXPORTING
        table              TYPE STANDARD TABLE
        is_modified        TYPE i
      EXCEPTIONS
        error_dp
        error_cntl_call_method
        error_dp_create
        potential_data_loss.

* A stream is one text spread over the rows of a table: its lines end with a
* line break, not with the row.
    METHODS set_text_as_stream
      IMPORTING
        text TYPE STANDARD TABLE OPTIONAL
      EXCEPTIONS
        error_dp
        error_dp_create.

    METHODS get_text_as_stream
      IMPORTING
        only_when_modified TYPE i DEFAULT false
      EXPORTING
        text               TYPE STANDARD TABLE
        is_modified        TYPE i
      EXCEPTIONS
        error_dp
        error_cntl_call_method.

    METHODS set_textstream
      IMPORTING
        text TYPE string OPTIONAL
      EXCEPTIONS
        error_cntl_call_method
        not_supported_by_gui.

    METHODS get_textstream
      IMPORTING
        only_when_modified TYPE i DEFAULT false
      EXPORTING
        text               TYPE string
        is_modified        TYPE i
      EXCEPTIONS
        error_cntl_call_method
        not_supported_by_gui.

    METHODS delete_text
      EXCEPTIONS
        error_cntl_call_method.

    METHODS get_textmodified_status
      EXPORTING
        status TYPE i
      EXCEPTIONS
        error_cntl_call_method.

    METHODS set_textmodified_status
      IMPORTING
        status TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS empty_undo_buffer
      EXCEPTIONS
        error_cntl_call_method.

    METHODS get_line_count
      EXPORTING
        lines TYPE i
      EXCEPTIONS
        error_cntl_call_method.

    METHODS get_line_text
      IMPORTING
        line_number TYPE i
      EXPORTING
        text        TYPE c
      EXCEPTIONS
        error_cntl_call_method.

    METHODS go_to_line
      IMPORTING
        line TYPE i DEFAULT 1
      EXCEPTIONS
        error_cntl_call_method.

    METHODS get_first_visible_line
      EXPORTING
        line TYPE i
      EXCEPTIONS
        error_cntl_call_method.

    METHODS set_first_visible_line
      IMPORTING
        line TYPE i DEFAULT 1
      EXCEPTIONS
        error_cntl_call_method.

    METHODS get_last_visible_line
      EXPORTING
        line TYPE i
      EXCEPTIONS
        error_cntl_call_method.

* Lines and positions count from 1. The end of a selection is the position
* behind its last character.
    METHODS get_selection_pos
      EXPORTING
        from_line TYPE i
        from_pos  TYPE i
        to_line   TYPE i
        to_pos    TYPE i
      EXCEPTIONS
        error_cntl_call_method.

    METHODS set_selection_pos
      IMPORTING
        from_line TYPE i
        from_pos  TYPE i DEFAULT 0
        to_line   TYPE i OPTIONAL
        to_pos    TYPE i DEFAULT 0
      EXCEPTIONS
        error_cntl_call_method.

    METHODS set_selection_pos_in_line
      IMPORTING
        line TYPE i
        pos  TYPE i DEFAULT 0
      EXCEPTIONS
        error_cntl_call_method.

    METHODS select_lines
      IMPORTING
        from_line TYPE i DEFAULT 1
        to_line   TYPE i
      EXCEPTIONS
        error_cntl_call_method.

    METHODS make_selection_visible
      EXCEPTIONS
        error_cntl_call_method.

    METHODS get_selected_text_as_r3table
      EXPORTING
        table TYPE STANDARD TABLE
      EXCEPTIONS
        error_dp
        potential_data_loss.

    METHODS get_selected_text_as_stream
      EXPORTING
        selected_text TYPE STANDARD TABLE
      EXCEPTIONS
        error_dp.

    METHODS get_selected_textstream
      EXPORTING
        selected_text TYPE string
      EXCEPTIONS
        error_cntl_call_method
        not_supported_by_gui.

    METHODS set_selected_text_as_r3table
      IMPORTING
        table                         TYPE STANDARD TABLE OPTIONAL
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_dp
        error_dp_create.

    METHODS set_selected_text_as_stream
      IMPORTING
        selected_text                 TYPE STANDARD TABLE OPTIONAL
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_dp
        error_dp_create.

    METHODS set_selected_textstream
      IMPORTING
        selected_text                 TYPE string OPTIONAL
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method
        not_supported_by_gui.

    METHODS find_and_select_text
      IMPORTING
        case_sensitive_mode TYPE i DEFAULT false
        search_string       TYPE clike
        whole_word_mode     TYPE i DEFAULT false
      CHANGING
        string_found        TYPE i OPTIONAL
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS find_and_replace
      IMPORTING
        case_sensitive_mode TYPE i DEFAULT false
        search_string       TYPE clike
        whole_word_mode     TYPE i DEFAULT false
        replace_string      TYPE clike
      CHANGING
        string_found        TYPE i OPTIONAL
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS replace_all
      IMPORTING
        case_sensitive_mode TYPE i DEFAULT false
        search_string       TYPE clike
        whole_word_mode     TYPE i DEFAULT false
        replace_string      TYPE clike
      CHANGING
        counter             TYPE i OPTIONAL
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS comment_lines
      IMPORTING
        from_line                     TYPE i
        to_line                       TYPE i OPTIONAL
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS uncomment_lines
      IMPORTING
        from_line                     TYPE i
        to_line                       TYPE i OPTIONAL
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS comment_selection
      IMPORTING
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS uncomment_selection
      IMPORTING
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS indent_lines
      IMPORTING
        from_line                     TYPE i
        to_line                       TYPE i OPTIONAL
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS unindent_lines
      IMPORTING
        from_line                     TYPE i
        to_line                       TYPE i OPTIONAL
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS indent_selection
      IMPORTING
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS unindent_selection
      IMPORTING
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method.

    METHODS protect_lines
      IMPORTING
        from_line                     TYPE i
        protect_mode                  TYPE i DEFAULT true
        to_line                       TYPE i OPTIONAL
        enable_editing_protected_text TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS highlight_lines
      IMPORTING
        from_line      TYPE i
        highlight_mode TYPE i DEFAULT true
        to_line        TYPE i OPTIONAL
      EXCEPTIONS
        has_no_effect
        error_cntl_call_method
        invalid_parameter.

    METHODS highlight_breakpoint_line
      IMPORTING
        line           TYPE i
        highlight_mode TYPE i DEFAULT true
      EXCEPTIONS
        has_no_effect
        error_cntl_call_method
        invalid_parameter.

    METHODS set_highlight_comments_mode
      IMPORTING
        highlight_comments_mode TYPE i DEFAULT true
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS set_highlight_breakpoints_mode
      IMPORTING
        highlight_breakpoints_mode TYPE i DEFAULT true
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS set_comments_string
      IMPORTING
        comments_string TYPE clike DEFAULT abap_commentline_identifier
      EXCEPTIONS
        error_cntl_call_method.

    METHODS set_spaces_on_indent
      IMPORTING
        number_of_spaces TYPE i DEFAULT 2
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS set_autoindent_mode
      IMPORTING
        auto_indent TYPE i
      EXCEPTIONS
        error_cntl_call_method.

    METHODS set_toolbar_mode
      IMPORTING
        toolbar_mode TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS set_statusbar_mode
      IMPORTING
        statusbar_mode TYPE i DEFAULT false
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS set_status_text
      IMPORTING
        status_text TYPE clike
      EXCEPTIONS
        error_cntl_call_method.

    METHODS set_readonly_mode
      IMPORTING
        readonly_mode TYPE i DEFAULT true
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS set_font_fixed
      IMPORTING
        mode TYPE i DEFAULT true
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

    METHODS set_wordwrap_behavior
      IMPORTING
        wordwrap_mode              TYPE i DEFAULT -1
        wordwrap_position          TYPE i DEFAULT -1
        wordwrap_to_linebreak_mode TYPE i DEFAULT bool_initial
      EXCEPTIONS
        error_cntl_call_method.

* The browser reads a file only when the user chooses it, with the toolbar's
* Load local file.
    METHODS open_local_file
      IMPORTING
        file_name TYPE clike OPTIONAL
      EXCEPTIONS
        error_cntl_call_method.

    METHODS save_as_local_file
      IMPORTING
        file_name TYPE clike OPTIONAL
      EXCEPTIONS
        error_cntl_call_method.

    METHODS set_filedrop_mode
      IMPORTING
        filedrop_mode TYPE i DEFAULT dropfile_event_off
      EXCEPTIONS
        error_cntl_call_method
        invalid_parameter.

* Files cannot be dropped onto the editor in the browser, so there are never
* any dropped files.
    METHODS get_path_of_dropped_files
      EXPORTING
        table TYPE STANDARD TABLE
      EXCEPTIONS
        error_dp.

    METHODS register_event_dblclick
      IMPORTING
        register             TYPE i DEFAULT true
        appl_event           TYPE cntl_simple_event-appl_event DEFAULT space
        navigate_on_dblclick TYPE i DEFAULT false
      EXCEPTIONS
        error_regist_event
        error_unregist_event
        cntl_error
        event_already_registered
        event_not_registered.

    METHODS register_event_f1
      IMPORTING
        register   TYPE i DEFAULT true
        appl_event TYPE cntl_simple_event-appl_event DEFAULT space
      EXCEPTIONS
        error_regist_event
        error_unregist_event
        cntl_error
        event_already_registered
        event_not_registered.

    METHODS register_event_f4
      IMPORTING
        register   TYPE i DEFAULT true
        appl_event TYPE cntl_simple_event-appl_event DEFAULT space
      EXCEPTIONS
        error_regist_event
        error_unregist_event
        cntl_error
        event_already_registered
        event_not_registered.

    METHODS register_event_context_menu
      IMPORTING
        register      TYPE i DEFAULT true
        appl_event    TYPE cntl_simple_event-appl_event DEFAULT space
        local_entries TYPE i DEFAULT true
      EXCEPTIONS
        error_regist_event
        error_unregist_event
        cntl_error
        event_already_registered
        event_not_registered.

  PROTECTED SECTION.
    METHODS receive_frontend_values REDEFINITION.
    METHODS dispatch_frontend_event REDEFINITION.
    METHODS is_application_event REDEFINITION.
    METHODS leave_page REDEFINITION.

  PRIVATE SECTION.
* The text, line by line, with the marks each line carries along when lines
* are inserted or deleted above it.
    TYPES: BEGIN OF ty_line,
             text        TYPE string,
             protected   TYPE abap_bool,
             highlighted TYPE abap_bool,
             breakpoint  TYPE abap_bool,
           END OF ty_line.
    TYPES: BEGIN OF ty_selection,
             from_line TYPE i,
             from_pos  TYPE i,
             to_line   TYPE i,
             to_pos    TYPE i,
           END OF ty_selection.
    DATA mt_lines TYPE STANDARD TABLE OF ty_line WITH DEFAULT KEY.
    DATA ms_selection TYPE ty_selection.
    DATA mv_modified TYPE i.
    DATA mv_max_chars TYPE i.
    DATA mv_first_visible TYPE i.
    DATA mv_last_visible TYPE i.

* What the next page does once: scroll to the selection, save the text.
    DATA mv_reveal TYPE abap_bool.
    DATA mv_save_as TYPE string.
    DATA mt_menu TYPE zcl_gg_context_menu_state=>ty_items.

    CLASS-METHODS split_lines
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS join_lines
      IMPORTING
        lines         TYPE string_table
        separator     TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rows_to_text
      IMPORTING
        rows          TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS stream_to_text
      IMPORTING
        rows          TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS text_to_stream
      IMPORTING
        text TYPE string
      EXPORTING
        rows TYPE STANDARD TABLE.

    METHODS text
      RETURNING
        VALUE(result) TYPE string.

* The lines as the program gets them: with line breaks where the text wraps,
* if the program asked for that.
    METHODS output_lines
      RETURNING
        VALUE(result) TYPE string_table.

    METHODS set_content
      IMPORTING
        text TYPE string.

    METHODS selected_lines
      RETURNING
        VALUE(result) TYPE string_table.

* The selection takes on this text and ends behind it.
    METHODS replace_selection
      IMPORTING
        text   TYPE string
        forced TYPE i.

    METHODS select_range
      IMPORTING
        selection TYPE ty_selection.

    METHODS valid_position
      IMPORTING
        line       TYPE i
        pos        TYPE i
      EXPORTING
        valid_line TYPE i
        valid_pos  TYPE i.

    METHODS valid_range
      IMPORTING
        from_line TYPE i
        to_line   TYPE i
      EXPORTING
        first     TYPE i
        last      TYPE i.

* The lines the selection touches; one that ends at the start of a line does
* not touch that line.
    METHODS selection_range
      EXPORTING
        first TYPE i
        last  TYPE i.

    METHODS is_range_protected
      IMPORTING
        first         TYPE i
        last          TYPE i
      RETURNING
        VALUE(result) TYPE abap_bool.

* Puts PREFIX in front of the lines, or takes it away.
    METHODS change_prefix
      IMPORTING
        first  TYPE i
        last   TYPE i
        prefix TYPE string
        remove TYPE abap_bool DEFAULT abap_false
        forced TYPE i.

    METHODS find_next
      IMPORTING
        search        TYPE string
        match_case    TYPE i
        whole_word    TYPE i
        line          TYPE i
        pos           TYPE i
      RETURNING
        VALUE(result) TYPE ty_selection.

    METHODS read_marks
      IMPORTING
        marks TYPE string.

    METHODS marks
      RETURNING
        VALUE(result) TYPE string.

    METHODS register_event
      IMPORTING
        eventid    TYPE i
        register   TYPE i
        appl_event TYPE cntl_simple_event-appl_event
      RETURNING
        VALUE(rc)  TYPE i.

    METHODS is_registered
      IMPORTING
        eventid       TYPE i
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS sync_text.

    METHODS render
      IMPORTING
        iv_style       TYPE string
        iv_state_class TYPE string
        iv_hidden      TYPE string
        iv_disabled    TYPE string
      RETURNING
        VALUE(result)  TYPE string.

    METHODS render_toolbar
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_find_dialog
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_statusbar
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_text
      IMPORTING
        iv_disabled   TYPE string
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS cl_gui_textedit IMPLEMENTATION.
  METHOD constructor.
    super->constructor( ).
    mv_max_chars = max_number_chars.
    m_wordwrap_mode = wordwrap_mode.
    m_wordwrap_position = wordwrap_position.
    m_wordwrap_to_linebreak_mode = wordwrap_to_linebreak_mode.
    m_filedrop_mode = filedrop_mode.
    m_comments_string = abap_commentline_identifier.
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = 'TEXTEDIT' ).
    set_content( `` ).
  ENDMETHOD.

  METHOD split_lines.
* SPLIT drops an empty last part, but a text that ends with a line break has
* one more, empty line.
    SPLIT text AT cl_abap_char_utilities=>newline INTO TABLE result.
    DATA(lv_length) = strlen( text ).
    IF lv_length = 0.
      result = VALUE #( ( `` ) ).
    ELSEIF substring( val = text
                      off = lv_length - 1 ) = cl_abap_char_utilities=>newline.
      APPEND `` TO result.
    ENDIF.
  ENDMETHOD.

  METHOD join_lines.
    LOOP AT lines INTO DATA(lv_line).
      IF sy-tabix > 1.
        result = result && separator.
      ENDIF.
      result = result && lv_line.
    ENDLOOP.
  ENDMETHOD.

  METHOD rows_to_text.
    DATA lt_lines TYPE string_table.

    LOOP AT rows ASSIGNING FIELD-SYMBOL(<row>).
      APPEND CONV string( <row> ) TO lt_lines.
    ENDLOOP.
    result = join_lines( lines     = lt_lines
                         separator = CONV #( cl_abap_char_utilities=>newline ) ).
  ENDMETHOD.

  METHOD stream_to_text.
* A row that is shorter than its field goes on in the next one, blanks
* included; only the last row ends with its text.
    DATA lv_type TYPE c LENGTH 1.
    DATA lv_length TYPE i.

    LOOP AT rows ASSIGNING FIELD-SYMBOL(<row>).
      DATA(lv_part) = CONV string( <row> ).
      DESCRIBE FIELD <row> TYPE lv_type.
      IF lv_type = 'C' AND sy-tabix < lines( rows ).
        DESCRIBE FIELD <row> LENGTH lv_length IN CHARACTER MODE.
        lv_part = lv_part && repeat( val = ` `
                                     occ = lv_length - strlen( lv_part ) ).
      ENDIF.
      result = result && lv_part.
    ENDLOOP.
  ENDMETHOD.

  METHOD text_to_stream.
    DATA lr_row TYPE REF TO data.
    DATA lv_type TYPE c LENGTH 1.
    DATA lv_length TYPE i.
    FIELD-SYMBOLS <row> TYPE any.

    CLEAR rows.
    CREATE DATA lr_row LIKE LINE OF rows.
    ASSIGN lr_row->* TO <row>.
    DATA(lv_text) = replace( val  = text
                             sub  = |{ cl_abap_char_utilities=>newline }|
                             with = |{ cl_abap_char_utilities=>cr_lf }|
                             occ  = 0 ).
    DESCRIBE FIELD <row> TYPE lv_type.
    IF lv_type = 'C'.
      DESCRIBE FIELD <row> LENGTH lv_length IN CHARACTER MODE.
    ENDIF.
    WHILE lv_text IS NOT INITIAL.
      IF lv_length = 0 OR strlen( lv_text ) <= lv_length.
        <row> = lv_text.
        CLEAR lv_text.
      ELSE.
        <row> = substring( val = lv_text
                           len = lv_length ).
        lv_text = substring( val = lv_text
                             off = lv_length ).
      ENDIF.
      APPEND <row> TO rows.
    ENDWHILE.
  ENDMETHOD.

  METHOD text.
    DATA lt_lines TYPE string_table.

    LOOP AT mt_lines INTO DATA(ls_line).
      APPEND ls_line-text TO lt_lines.
    ENDLOOP.
    result = join_lines( lines     = lt_lines
                         separator = CONV #( cl_abap_char_utilities=>newline ) ).
  ENDMETHOD.

  METHOD output_lines.
    DATA(lv_wrap) = xsdbool( m_wordwrap_mode = wordwrap_at_fixed_position
      AND m_wordwrap_to_linebreak_mode = true AND m_wordwrap_position > 0 ).
    LOOP AT mt_lines INTO DATA(ls_line).
      WHILE lv_wrap = abap_true AND strlen( ls_line-text ) > m_wordwrap_position.
        DATA(lv_break) = m_wordwrap_position.
        WHILE lv_break > 0 AND substring( val = ls_line-text
                                          off = lv_break
                                          len = 1 ) <> ` `.
          lv_break = lv_break - 1.
        ENDWHILE.
* A word that is longer than the line is broken where the line ends.
        IF lv_break = 0.
          lv_break = m_wordwrap_position.
        ENDIF.
        APPEND substring( val = ls_line-text
                          len = lv_break ) TO result.
        ls_line-text = shift_left( val = substring( val = ls_line-text
                                                    off = lv_break )
                                   sub = ` ` ).
      ENDWHILE.
      APPEND ls_line-text TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD sync_text.
    cl_gui_control=>set_payload( control = me
                                 payload = text( ) ).
  ENDMETHOD.

  METHOD set_content.
* A new text starts over: nothing is selected, marked or changed.
    CLEAR mt_lines.
    LOOP AT split_lines( replace( val  = text
                                  sub  = |{ cl_abap_char_utilities=>cr_lf }|
                                  with = |{ cl_abap_char_utilities=>newline }|
                                  occ  = 0 ) ) INTO DATA(lv_line).
      APPEND VALUE #( text = lv_line ) TO mt_lines.
    ENDLOOP.
    mv_modified = false.
    mv_first_visible = 1.
    mv_last_visible = lines( mt_lines ).
    select_range( VALUE #( ) ).
    sync_text( ).
  ENDMETHOD.

  METHOD set_text_as_r3table.
    set_content( rows_to_text( table ) ).
  ENDMETHOD.

  METHOD set_text_as_stream.
    set_content( stream_to_text( text ) ).
  ENDMETHOD.

  METHOD set_textstream.
    set_content( text ).
  ENDMETHOD.

  METHOD delete_text.
    set_content( `` ).
  ENDMETHOD.

  METHOD get_text_as_r3table.
    CLEAR table.
    is_modified = mv_modified.
    IF only_when_modified <> false AND mv_modified = false.
      RETURN.
    ENDIF.
    IF lines( mt_lines ) = 1 AND mt_lines[ 1 ]-text IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT output_lines( ) INTO DATA(lv_line).
      APPEND lv_line TO table.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_text_as_stream.
    CLEAR text.
    is_modified = mv_modified.
    IF only_when_modified <> false AND mv_modified = false.
      RETURN.
    ENDIF.
    text_to_stream(
      EXPORTING
        text = join_lines( lines     = output_lines( )
                           separator = CONV #( cl_abap_char_utilities=>newline ) )
      IMPORTING
        rows = text ).
  ENDMETHOD.

  METHOD get_textstream.
    CLEAR text.
    is_modified = mv_modified.
    IF only_when_modified <> false AND mv_modified = false.
      RETURN.
    ENDIF.
    text = join_lines( lines     = output_lines( )
                       separator = CONV #( cl_abap_char_utilities=>newline ) ).
  ENDMETHOD.

  METHOD get_textmodified_status.
    status = mv_modified.
  ENDMETHOD.

  METHOD set_textmodified_status.
    mv_modified = status.
  ENDMETHOD.

  METHOD empty_undo_buffer.
* The browser starts every page with an empty undo buffer.
    RETURN.
  ENDMETHOD.

  METHOD get_line_count.
    lines = lines( mt_lines ).
  ENDMETHOD.

  METHOD get_line_text.
    CLEAR text.
    READ TABLE mt_lines INDEX line_number INTO DATA(ls_line).
    IF sy-subrc = 0.
      text = ls_line-text.
    ENDIF.
  ENDMETHOD.

  METHOD go_to_line.
    set_selection_pos( line ).
    mv_reveal = abap_true.
  ENDMETHOD.

  METHOD get_first_visible_line.
    line = mv_first_visible.
  ENDMETHOD.

  METHOD set_first_visible_line.
    valid_position(
      EXPORTING
        line       = line
        pos        = 1
      IMPORTING
        valid_line = mv_first_visible ).
  ENDMETHOD.

  METHOD get_last_visible_line.
    line = nmin( val1 = mv_last_visible
                 val2 = lines( mt_lines ) ).
  ENDMETHOD.

  METHOD valid_position.
* The control takes a line before the first as the first and one behind the
* last as the last; the same goes for the positions of a line.
    valid_line = nmax( val1 = 1
                       val2 = nmin( val1 = line
                                    val2 = lines( mt_lines ) ) ).
    READ TABLE mt_lines INDEX valid_line INTO DATA(ls_line).
    valid_pos = nmax( val1 = 1
                      val2 = nmin( val1 = pos
                                   val2 = strlen( ls_line-text ) + 1 ) ).
  ENDMETHOD.

  METHOD valid_range.
    valid_position(
      EXPORTING
        line       = from_line
        pos        = 1
      IMPORTING
        valid_line = first ).
    valid_position(
      EXPORTING
        line       = nmax( val1 = to_line
                           val2 = first )
        pos        = 1
      IMPORTING
        valid_line = last ).
  ENDMETHOD.

  METHOD select_range.
    valid_position(
      EXPORTING
        line       = selection-from_line
        pos        = selection-from_pos
      IMPORTING
        valid_line = ms_selection-from_line
        valid_pos  = ms_selection-from_pos ).
    valid_position(
      EXPORTING
        line       = selection-to_line
        pos        = selection-to_pos
      IMPORTING
        valid_line = ms_selection-to_line
        valid_pos  = ms_selection-to_pos ).
    IF ms_selection-to_line < ms_selection-from_line
        OR ( ms_selection-to_line = ms_selection-from_line AND ms_selection-to_pos < ms_selection-from_pos ).
      ms_selection-to_line = ms_selection-from_line.
      ms_selection-to_pos = ms_selection-from_pos.
    ENDIF.
  ENDMETHOD.

  METHOD selection_range.
    first = ms_selection-from_line.
    last = ms_selection-to_line.
    IF last > first AND ms_selection-to_pos = 1.
      last = last - 1.
    ENDIF.
  ENDMETHOD.

  METHOD get_selection_pos.
    from_line = ms_selection-from_line.
    from_pos = ms_selection-from_pos.
    to_line = ms_selection-to_line.
    to_pos = ms_selection-to_pos.
  ENDMETHOD.

  METHOD set_selection_pos.
    select_range( VALUE #( from_line = from_line
                           from_pos  = from_pos
                           to_line   = COND #( WHEN to_line = 0 THEN from_line ELSE to_line )
                           to_pos    = to_pos ) ).
  ENDMETHOD.

  METHOD set_selection_pos_in_line.
    set_selection_pos( from_line = line
                       from_pos  = pos
                       to_line   = line
                       to_pos    = pos ).
  ENDMETHOD.

  METHOD select_lines.
* The line break of the last line belongs to the selection.
    DATA ls_selection TYPE ty_selection.

    valid_range(
      EXPORTING
        from_line = from_line
        to_line   = to_line
      IMPORTING
        first     = ls_selection-from_line
        last      = ls_selection-to_line ).
    ls_selection-from_pos = 1.
    IF ls_selection-to_line < lines( mt_lines ).
      ls_selection-to_line = ls_selection-to_line + 1.
      ls_selection-to_pos = 1.
    ELSE.
      ls_selection-to_pos = strlen( mt_lines[ ls_selection-to_line ]-text ) + 1.
    ENDIF.
    select_range( ls_selection ).
  ENDMETHOD.

  METHOD make_selection_visible.
    mv_reveal = abap_true.
  ENDMETHOD.

  METHOD selected_lines.
    LOOP AT mt_lines INTO DATA(ls_line) FROM ms_selection-from_line TO ms_selection-to_line.
      DATA(lv_line) = sy-tabix.
      IF lv_line = ms_selection-to_line.
        ls_line-text = substring( val = ls_line-text
                                  len = ms_selection-to_pos - 1 ).
      ENDIF.
      IF lv_line = ms_selection-from_line.
        ls_line-text = substring( val = ls_line-text
                                  off = ms_selection-from_pos - 1 ).
      ENDIF.
      APPEND ls_line-text TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_selected_text_as_r3table.
    DATA(lt_lines) = selected_lines( ).
    CLEAR table.
* A whole line is selected with its line break, which is not a line of its own.
    IF lines( lt_lines ) > 0 AND ms_selection-to_pos = 1.
      DELETE lt_lines INDEX lines( lt_lines ).
    ENDIF.
    LOOP AT lt_lines INTO DATA(lv_line).
      APPEND lv_line TO table.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_selected_textstream.
    selected_text = join_lines( lines     = selected_lines( )
                                separator = CONV #( cl_abap_char_utilities=>newline ) ).
  ENDMETHOD.

  METHOD get_selected_text_as_stream.
    text_to_stream(
      EXPORTING
        text = join_lines( lines     = selected_lines( )
                           separator = CONV #( cl_abap_char_utilities=>newline ) )
      IMPORTING
        rows = selected_text ).
  ENDMETHOD.

  METHOD set_selected_text_as_r3table.
    replace_selection( text   = rows_to_text( table )
                       forced = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD set_selected_text_as_stream.
    replace_selection( text   = stream_to_text( selected_text )
                       forced = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD set_selected_textstream.
    replace_selection( text   = selected_text
                       forced = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD replace_selection.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    selection_range( IMPORTING first = lv_first
                               last  = lv_last ).
    IF forced = false AND is_range_protected( first = lv_first
                                              last  = lv_last ) = abap_true.
      RETURN.
    ENDIF.
    DATA(lt_new) = split_lines( replace( val  = text
                                         sub  = |{ cl_abap_char_utilities=>cr_lf }|
                                         with = |{ cl_abap_char_utilities=>newline }|
                                         occ  = 0 ) ).
    DATA(lv_count) = lines( lt_new ).
    DATA(ls_from) = mt_lines[ ms_selection-from_line ].
    DATA(lv_behind) = substring( val = mt_lines[ ms_selection-to_line ]-text
                                 off = ms_selection-to_pos - 1 ).
    DATA(ls_end) = VALUE ty_selection( from_line = ms_selection-from_line + lv_count - 1 ).
    ls_end-from_pos = strlen( lt_new[ lv_count ] ) + 1.
    IF lv_count = 1.
      ls_end-from_pos = ls_end-from_pos + ms_selection-from_pos - 1.
    ENDIF.
    lt_new[ 1 ] = substring( val = ls_from-text
                             len = ms_selection-from_pos - 1 ) && lt_new[ 1 ].
    lt_new[ lv_count ] = lt_new[ lv_count ] && lv_behind.
    DELETE mt_lines FROM ms_selection-from_line TO ms_selection-to_line.
    LOOP AT lt_new INTO ls_from-text.
      DATA(lv_index) = ms_selection-from_line + sy-tabix - 1.
      INSERT ls_from INTO mt_lines INDEX lv_index.
    ENDLOOP.
    mv_modified = true.
    ls_end-to_line = ls_end-from_line.
    ls_end-to_pos = ls_end-from_pos.
    select_range( ls_end ).
    sync_text( ).
  ENDMETHOD.

  METHOD find_next.
    DATA(lv_search) = COND string( WHEN match_case = false THEN to_upper( search ) ELSE search ).
    IF lv_search IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_offset) = pos - 1.
    LOOP AT mt_lines INTO DATA(ls_line) FROM line.
      DATA(lv_line) = sy-tabix.
      IF match_case = false.
        ls_line-text = to_upper( ls_line-text ).
      ENDIF.
* Blanks around the line: a word can start and end the line, too.
      DATA(lv_padded) = | { ls_line-text } |.
      WHILE lv_offset + strlen( lv_search ) <= strlen( ls_line-text ).
        lv_offset = find( val = ls_line-text
                          sub = lv_search
                          off = lv_offset ).
        IF lv_offset < 0.
          EXIT.
        ENDIF.
        DATA(lv_before) = substring( val = lv_padded
                                     off = lv_offset
                                     len = 1 ).
        DATA(lv_after) = substring( val = lv_padded
                                    off = lv_offset + strlen( lv_search ) + 1
                                    len = 1 ).
        IF whole_word = false
            OR ( to_upper( lv_before ) NA 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_'
                 AND to_upper( lv_after ) NA 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_' ).
          result = VALUE #( from_line = lv_line
                            from_pos  = lv_offset + 1
                            to_line   = lv_line
                            to_pos    = lv_offset + 1 + strlen( lv_search ) ).
          RETURN.
        ENDIF.
        lv_offset = lv_offset + 1.
      ENDWHILE.
      lv_offset = 0.
    ENDLOOP.
  ENDMETHOD.

  METHOD find_and_select_text.
    DATA(ls_found) = find_next( search     = CONV #( search_string )
                                match_case = case_sensitive_mode
                                whole_word = whole_word_mode
                                line       = ms_selection-to_line
                                pos        = ms_selection-to_pos ).
    string_found = COND #( WHEN ls_found IS INITIAL THEN false ELSE true ).
    IF ls_found IS NOT INITIAL.
      select_range( ls_found ).
      mv_reveal = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD find_and_replace.
    DATA(ls_found) = find_next( search     = CONV #( search_string )
                                match_case = case_sensitive_mode
                                whole_word = whole_word_mode
                                line       = ms_selection-from_line
                                pos        = ms_selection-from_pos ).
    string_found = COND #( WHEN ls_found IS INITIAL THEN false ELSE true ).
    IF ls_found IS NOT INITIAL.
      select_range( ls_found ).
      replace_selection( text   = CONV #( replace_string )
                         forced = false ).
      mv_reveal = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD replace_all.
    DATA(ls_selection) = ms_selection.
    DATA(ls_position) = VALUE ty_selection( from_line = 1
                                            from_pos  = 1 ).
    counter = 0.
    DO.
      DATA(ls_found) = find_next( search     = CONV #( search_string )
                                  match_case = case_sensitive_mode
                                  whole_word = whole_word_mode
                                  line       = ls_position-from_line
                                  pos        = ls_position-from_pos ).
      IF ls_found IS INITIAL.
        EXIT.
      ENDIF.
      select_range( ls_found ).
      IF is_range_protected( first = ls_found-from_line
                             last  = ls_found-to_line ) = abap_true.
        ls_position = VALUE #( from_line = ls_found-to_line
                               from_pos  = ls_found-to_pos ).
        CONTINUE.
      ENDIF.
      replace_selection( text   = CONV #( replace_string )
                         forced = false ).
      ls_position = ms_selection.
      counter = counter + 1.
    ENDDO.
    select_range( ls_selection ).
  ENDMETHOD.

  METHOD is_range_protected.
    LOOP AT mt_lines TRANSPORTING NO FIELDS FROM first TO last WHERE protected = abap_true.
      result = abap_true.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD change_prefix.
    LOOP AT mt_lines ASSIGNING FIELD-SYMBOL(<line>) FROM first TO last.
      IF <line>-protected = abap_true AND forced = false.
        CONTINUE.
      ENDIF.
      IF remove = abap_false.
        <line>-text = prefix && <line>-text.
        mv_modified = true.
      ELSEIF strlen( <line>-text ) >= strlen( prefix )
          AND substring( val = <line>-text
                         len = strlen( prefix ) ) = prefix.
        <line>-text = substring( val = <line>-text
                                 off = strlen( prefix ) ).
        mv_modified = true.
      ENDIF.
    ENDLOOP.
    select_range( ms_selection ).
    sync_text( ).
  ENDMETHOD.

  METHOD comment_lines.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    valid_range( EXPORTING from_line = from_line
                           to_line   = to_line
                 IMPORTING first     = lv_first
                           last      = lv_last ).
    change_prefix( first  = lv_first
                   last   = lv_last
                   prefix = m_comments_string
                   forced = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD uncomment_lines.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    valid_range( EXPORTING from_line = from_line
                           to_line   = to_line
                 IMPORTING first     = lv_first
                           last      = lv_last ).
    change_prefix( first  = lv_first
                   last   = lv_last
                   prefix = m_comments_string
                   remove = abap_true
                   forced = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD comment_selection.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    selection_range( IMPORTING first = lv_first
                               last  = lv_last ).
    comment_lines( from_line                     = lv_first
                   to_line                       = lv_last
                   enable_editing_protected_text = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD uncomment_selection.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    selection_range( IMPORTING first = lv_first
                               last  = lv_last ).
    uncomment_lines( from_line                     = lv_first
                     to_line                       = lv_last
                     enable_editing_protected_text = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD indent_lines.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    valid_range( EXPORTING from_line = from_line
                           to_line   = to_line
                 IMPORTING first     = lv_first
                           last      = lv_last ).
    change_prefix( first  = lv_first
                   last   = lv_last
                   prefix = repeat( val = ` `
                                    occ = m_spaces_on_indent )
                   forced = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD unindent_lines.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    valid_range( EXPORTING from_line = from_line
                           to_line   = to_line
                 IMPORTING first     = lv_first
                           last      = lv_last ).
* A line with fewer blanks in front loses the ones it has.
    DO m_spaces_on_indent TIMES.
      change_prefix( first  = lv_first
                     last   = lv_last
                     prefix = ` `
                     remove = abap_true
                     forced = enable_editing_protected_text ).
    ENDDO.
  ENDMETHOD.

  METHOD indent_selection.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    selection_range( IMPORTING first = lv_first
                               last  = lv_last ).
    indent_lines( from_line                     = lv_first
                  to_line                       = lv_last
                  enable_editing_protected_text = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD unindent_selection.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    selection_range( IMPORTING first = lv_first
                               last  = lv_last ).
    unindent_lines( from_line                     = lv_first
                    to_line                       = lv_last
                    enable_editing_protected_text = enable_editing_protected_text ).
  ENDMETHOD.

  METHOD protect_lines.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    IF protect_mode <> true AND protect_mode <> false.
      RAISE invalid_parameter.
    ENDIF.
    valid_range( EXPORTING from_line = from_line
                           to_line   = to_line
                 IMPORTING first     = lv_first
                           last      = lv_last ).
    LOOP AT mt_lines ASSIGNING FIELD-SYMBOL(<line>) FROM lv_first TO lv_last.
      <line>-protected = xsdbool( protect_mode = true ).
    ENDLOOP.
  ENDMETHOD.

  METHOD highlight_lines.
    DATA lv_first TYPE i.
    DATA lv_last TYPE i.

    valid_range( EXPORTING from_line = from_line
                           to_line   = to_line
                 IMPORTING first     = lv_first
                           last      = lv_last ).
    LOOP AT mt_lines ASSIGNING FIELD-SYMBOL(<line>) FROM lv_first TO lv_last.
      <line>-highlighted = xsdbool( highlight_mode = true ).
    ENDLOOP.
  ENDMETHOD.

  METHOD highlight_breakpoint_line.
    IF m_highlight_breakpoints_mode = false.
      RAISE has_no_effect.
    ENDIF.
    READ TABLE mt_lines INDEX line ASSIGNING FIELD-SYMBOL(<line>).
    IF sy-subrc = 0.
      <line>-breakpoint = xsdbool( highlight_mode = true ).
    ENDIF.
  ENDMETHOD.

  METHOD set_highlight_comments_mode.
    m_highlight_comments_mode = highlight_comments_mode.
  ENDMETHOD.

  METHOD set_highlight_breakpoints_mode.
    m_highlight_breakpoints_mode = highlight_breakpoints_mode.
  ENDMETHOD.

  METHOD set_comments_string.
    m_comments_string = comments_string.
  ENDMETHOD.

  METHOD set_spaces_on_indent.
    IF number_of_spaces < 0.
      RAISE invalid_parameter.
    ENDIF.
    m_spaces_on_indent = number_of_spaces.
  ENDMETHOD.

  METHOD set_autoindent_mode.
    m_auto_indent = auto_indent.
  ENDMETHOD.

  METHOD set_toolbar_mode.
    m_toolbar_mode = toolbar_mode.
  ENDMETHOD.

  METHOD set_statusbar_mode.
    m_statusbar_mode = statusbar_mode.
  ENDMETHOD.

  METHOD set_status_text.
    m_status_text = status_text.
  ENDMETHOD.

  METHOD set_readonly_mode.
* Read-only text can still be scrolled, selected and copied; only editing
* stops. The control stays enabled.
    m_readonly_mode = readonly_mode.
    cl_gui_control=>set_text_state(
      control  = me
      readonly = xsdbool( m_readonly_mode <> false ) ).
  ENDMETHOD.

  METHOD set_font_fixed.
    m_font_fixed = mode.
  ENDMETHOD.

  METHOD set_wordwrap_behavior.
    IF wordwrap_mode >= 0.
      m_wordwrap_mode = wordwrap_mode.
    ENDIF.
    IF wordwrap_position >= 0.
      m_wordwrap_position = wordwrap_position.
    ENDIF.
    IF wordwrap_to_linebreak_mode <> bool_initial.
      m_wordwrap_to_linebreak_mode = wordwrap_to_linebreak_mode.
    ENDIF.
  ENDMETHOD.

  METHOD open_local_file.
    RAISE error_cntl_call_method.
  ENDMETHOD.

  METHOD save_as_local_file.
* The browser saves into its download folder: only the name counts.
    DATA lt_parts TYPE string_table.

    SPLIT translate( val  = CONV string( file_name )
                     from = `\`
                     to   = `/` ) AT '/' INTO TABLE lt_parts.
    mv_save_as = VALUE #( lt_parts[ lines( lt_parts ) ] DEFAULT `text.txt` ).
  ENDMETHOD.

  METHOD set_filedrop_mode.
    m_filedrop_mode = filedrop_mode.
  ENDMETHOD.

  METHOD get_path_of_dropped_files.
    CLEAR table.
  ENDMETHOD.

  METHOD register_event.
* 1: the event is registered already, 2: it is not registered.
    READ TABLE mt_frontend_events TRANSPORTING NO FIELDS WITH KEY eventid = eventid.
    DATA(lv_index) = sy-tabix.
    DATA(lv_registered) = xsdbool( sy-subrc = 0 ).
    IF register = false.
      IF lv_registered = abap_false.
        rc = 2.
        RETURN.
      ENDIF.
      DELETE mt_frontend_events INDEX lv_index.
    ELSEIF lv_registered = abap_true.
      rc = 1.
    ELSE.
      APPEND VALUE #( eventid    = eventid
                      appl_event = appl_event ) TO mt_frontend_events.
    ENDIF.
  ENDMETHOD.

  METHOD is_registered.
    result = xsdbool( line_exists( mt_frontend_events[ eventid = eventid ] ) ).
  ENDMETHOD.

  METHOD register_event_dblclick.
    m_navigate_on_dblclick = navigate_on_dblclick.
    CASE register_event( eventid    = event_double_click
                         register   = register
                         appl_event = appl_event ).
      WHEN 1.
        RAISE event_already_registered.
      WHEN 2.
        RAISE event_not_registered.
    ENDCASE.
  ENDMETHOD.

  METHOD register_event_f1.
    CASE register_event( eventid    = event_f1
                         register   = register
                         appl_event = appl_event ).
      WHEN 1.
        RAISE event_already_registered.
      WHEN 2.
        RAISE event_not_registered.
    ENDCASE.
  ENDMETHOD.

  METHOD register_event_f4.
    CASE register_event( eventid    = event_f4
                         register   = register
                         appl_event = appl_event ).
      WHEN 1.
        RAISE event_already_registered.
      WHEN 2.
        RAISE event_not_registered.
    ENDCASE.
  ENDMETHOD.

  METHOD register_event_context_menu.
    CASE register_event( eventid    = event_context_menu
                         register   = register
                         appl_event = appl_event ).
      WHEN 1.
        RAISE event_already_registered.
      WHEN 2.
        RAISE event_not_registered.
    ENDCASE.
  ENDMETHOD.

  METHOD receive_frontend_values.
    DATA lt_position TYPE string_table.
    DATA ls_selection TYPE ty_selection.

    READ TABLE values INTO DATA(ls_text) WITH KEY name = 'TEXT'.
    IF sy-subrc = 0 AND m_readonly_mode = false.
      REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_text-value WITH cl_abap_char_utilities=>newline.
      IF text( ) <> ls_text-value.
        CLEAR mt_lines.
        LOOP AT split_lines( ls_text-value ) INTO DATA(lv_line).
          APPEND VALUE #( text = lv_line ) TO mt_lines.
        ENDLOOP.
        read_marks( VALUE #( values[ name = 'MARKS' ]-value OPTIONAL ) ).
        mv_modified = true.
        sync_text( ).
      ENDIF.
    ENDIF.
    SPLIT VALUE string( values[ name = 'SELECTION' ]-value OPTIONAL ) AT ',' INTO TABLE lt_position.
    IF lines( lt_position ) = 6.
      ls_selection-from_line = lt_position[ 1 ].
      ls_selection-from_pos = lt_position[ 2 ].
      ls_selection-to_line = lt_position[ 3 ].
      ls_selection-to_pos = lt_position[ 4 ].
      mv_first_visible = lt_position[ 5 ].
      mv_last_visible = lt_position[ 6 ].
      select_range( ls_selection ).
    ENDIF.
  ENDMETHOD.

  METHOD read_marks.
    LOOP AT mt_lines ASSIGNING FIELD-SYMBOL(<line>).
      DATA(lv_offset) = sy-tabix - 1.
      IF lv_offset >= strlen( marks ).
        EXIT.
      ENDIF.
      DATA(lv_mark) = substring( val = marks
                                 off = lv_offset
                                 len = 1 ).
      <line>-protected = xsdbool( lv_mark CA '1357' ).
      <line>-highlighted = xsdbool( lv_mark CA '2367' ).
      <line>-breakpoint = xsdbool( lv_mark CA '4567' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD marks.
* One digit per line: 1 is protected, 2 is highlighted, 4 is a breakpoint.
    LOOP AT mt_lines INTO DATA(ls_line).
      DATA(lv_mark) = COND i( WHEN ls_line-protected = abap_true THEN 1 )
                      + COND i( WHEN ls_line-highlighted = abap_true THEN 2 )
                      + COND i( WHEN ls_line-breakpoint = abap_true THEN 4 ).
      result = |{ result }{ lv_mark }|.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_application_event.
    DATA(lv_eventid) = SWITCH i( event
      WHEN 'DBLCLICK' THEN event_double_click
      WHEN 'F1' THEN event_f1
      WHEN 'F4' THEN event_f4
      ELSE event_context_menu ).
    READ TABLE mt_frontend_events INTO DATA(ls_event) WITH KEY eventid = lv_eventid.
    result = xsdbool( sy-subrc = 0 AND ls_event-appl_event = abap_true ).
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    CASE event.
      WHEN 'DBLCLICK'.
        RAISE EVENT dblclick.
      WHEN 'F1'.
        RAISE EVENT f1.
      WHEN 'F4'.
        RAISE EVENT f4.
      WHEN 'CONTEXT'.
        DATA(lo_menu) = NEW cl_ctmenu( ).
        RAISE EVENT context_menu
          EXPORTING
            menu = lo_menu.
        mt_menu = zcl_gg_context_menu_state=>get_items( lo_menu ).
      WHEN 'MENU'.
        RAISE EVENT context_menu_selected
          EXPORTING
            fcode = CONV #( VALUE string( params[ 1 ] OPTIONAL ) ).
    ENDCASE.
  ENDMETHOD.

  METHOD leave_page.
    CLEAR: mt_menu, mv_reveal, mv_save_as.
  ENDMETHOD.

  METHOD render.
    result = |<section class="gg-control gg-textedit-shell { iv_state_class }" style="{ iv_style }" id="{ escape_html( control_id ) }-shell" aria-label="Text editor shell"|
             && | data-gg-control-id="{ escape_html( control_id ) }"{ iv_hidden }>|
             && COND string( WHEN m_toolbar_mode <> false THEN render_toolbar( ) )
             && render_text( iv_disabled )
             && COND string( WHEN m_statusbar_mode <> false THEN render_statusbar( ) )
             && render_find_dialog( )
             && `</section>`.
  ENDMETHOD.

  METHOD render_toolbar.
* The tools work on the text in the browser; the program does not notice them.
    TYPES: BEGIN OF ty_tool,
             name  TYPE string,
             icon  TYPE string,
             text  TYPE string,
             keys  TYPE string,
             first TYPE abap_bool,
           END OF ty_tool.
    DATA lt_tools TYPE STANDARD TABLE OF ty_tool WITH DEFAULT KEY.

    lt_tools = VALUE #(
      ( name = `cut` icon = `scissors` text = `Cut` keys = `Control+X` )
      ( name = `copy` icon = `copy` text = `Copy` keys = `Control+C` )
      ( name = `paste` icon = `clipboard` text = `Insert` keys = `Control+V` )
      ( name = `undo` icon = `arrow-back-up` text = `Undo` keys = `Control+Z` first = abap_true )
      ( name = `redo` icon = `arrow-forward-up` text = `Restore` keys = `Control+Y` )
      ( name = `find` icon = `binoculars` text = `Find/Replace` keys = `Control+F` first = abap_true )
      ( name = `next` icon = `search-plus` text = `Find next` keys = `Control+G` )
      ( name = `load` icon = `file-import` text = `Load local file` first = abap_true )
      ( name = `save` icon = `file-export` text = `Save as local file` ) ).
    LOOP AT lt_tools INTO DATA(ls_tool).
      IF ls_tool-first = abap_true.
        result = result && `<span class="gg-textedit-gap"></span>`.
      ENDIF.
      result = result
               && |<button type="button" class="gg-textedit-tool-button" data-text-tool="{ ls_tool-name }" aria-label="{ ls_tool-text }" |
               && |title="{ ls_tool-text }{ COND string( WHEN ls_tool-keys IS NOT INITIAL THEN | ({ ls_tool-keys })| ) }">|
               && |{ zcl_gg_host_icons=>icon( iv_name = ls_tool-icon ) }</button>|.
    ENDLOOP.
    result = |<div class="gg-textedit-toolbar" role="toolbar" aria-label="Text editor tools">{ result }<input type="file" data-text-part="file" aria-label="Local file" hidden></div>|.
  ENDMETHOD.

  METHOD render_find_dialog.
    DATA(lv_readonly) = xsdbool( m_readonly_mode <> false ).
    DATA(lv_title) = COND string( WHEN lv_readonly = abap_true THEN `Find` ELSE `Replace` ).
    result = |<div class="gg-textedit-find" role="dialog" aria-label="{ lv_title }" data-text-part="find" hidden><h3>{ lv_title }</h3><div class="gg-textedit-find-fields">|
             && |<label>Find what: <input type="text" data-text-find="term"></label>|
             && COND string( WHEN lv_readonly = abap_false THEN `<label>Replace with: <input type="text" data-text-find="with"></label>` )
             && |<label><input type="checkbox" data-text-find="word"> Match whole word only</label><label><input type="checkbox" data-text-find="case"> Match case</label>|
             && |<p role="alert" data-text-find="message"></p></div><div class="gg-textedit-find-buttons"><button type="button" data-text-action="next">Find Next</button>|
             && COND string( WHEN lv_readonly = abap_false
                             THEN `<button type="button" data-text-action="replace">Replace</button><button type="button" data-text-action="all">Replace All</button>` )
             && |<button type="button" data-text-action="cancel">Cancel</button></div></div>|.
  ENDMETHOD.

  METHOD render_statusbar.
    DATA(lv_position) = |Li { ms_selection-from_line }, Co { ms_selection-from_pos }|.
    IF ms_selection-to_line <> ms_selection-from_line OR ms_selection-to_pos <> ms_selection-from_pos.
      lv_position = |{ lv_position } - Li { ms_selection-to_line }, Co { ms_selection-to_pos }|.
    ENDIF.
    DATA(lv_count) = lines( mt_lines ).
    result = |<div class="gg-textedit-statusbar" role="status" aria-label="Text editor status"><span class="gg-textedit-message">{ escape_html( m_status_text ) }</span>|
             && |<span data-text-part="position">{ lv_position }</span><span data-text-part="lines">Ln 1 - Ln { lv_count } of { lv_count } lines</span></div>|.
  ENDMETHOD.

  METHOD render_text.
    DATA lv_events TYPE string.
    DATA lv_attributes TYPE string.

    IF is_registered( event_double_click ) = abap_true.
      lv_events = |{ lv_events } data-gg-dblclick-event="{ frontend_event_value( 'DBLCLICK' ) }"|.
    ENDIF.
    IF is_registered( event_f1 ) = abap_true.
      lv_events = |{ lv_events } data-gg-key-1="{ frontend_event_value( 'F1' ) }"|.
    ENDIF.
    IF is_registered( event_f4 ) = abap_true.
      lv_events = |{ lv_events } data-gg-key-4="{ frontend_event_value( 'F4' ) }"|.
    ENDIF.
* With word wrap off a long line stays one line and the editor scrolls sideways.
    CASE m_wordwrap_mode.
      WHEN wordwrap_off.
        lv_attributes = ` wrap="off"`.
      WHEN wordwrap_at_fixed_position.
        lv_attributes = | style="width:calc({ m_wordwrap_position }ch + 18px);flex:0 1 auto"|.
    ENDCASE.
    IF m_readonly_mode <> false.
      lv_attributes = lv_attributes && ` readonly aria-readonly="true"`.
    ENDIF.
    IF mv_max_chars > 0.
      lv_attributes = |{ lv_attributes } maxlength="{ mv_max_chars }"|.
    ENDIF.
    DATA(lv_colored) = xsdbool( m_highlight_comments_mode <> false
      OR line_exists( mt_lines[ highlighted = abap_true ] ) OR line_exists( mt_lines[ breakpoint = abap_true ] ) ).
    result = |<div class="gg-textedit-body{ COND string( WHEN m_font_fixed <> false THEN ` gg-textedit-fixed` ) }{ COND string( WHEN lv_colored = abap_true THEN ` gg-textedit-colored` ) }"|
             && COND string( WHEN is_registered( event_context_menu ) = abap_true
                             THEN | data-gg-context-event="{ frontend_event_value( 'CONTEXT' ) }"| )
             && |><div class="gg-textedit-layer" data-text-part="layer" aria-hidden="true"></div>|
             && |<textarea class="gg-textedit-text" id="{ escape_html( control_id ) }" name="{ frontend_field_name( 'TEXT' ) }" data-control-kind="TEXTEDIT" aria-label="Text editor"|
             && |{ lv_attributes }{ iv_disabled }{ lv_events }|
             && | data-selection="{ ms_selection-from_line },{ ms_selection-from_pos },{ ms_selection-to_line },{ ms_selection-to_pos }" data-first-line="{ mv_first_visible }"|
             && |{ COND string( WHEN mv_reveal = abap_true THEN ` data-reveal="X"` ) }{ COND string( WHEN m_auto_indent <> false THEN ` data-auto-indent="X"` ) }|
             && |{ COND string( WHEN mv_save_as IS NOT INITIAL THEN | data-save-as="{ escape_html( mv_save_as ) }"| ) }|
             && |{ COND string( WHEN m_highlight_comments_mode <> false THEN | data-comments="{ escape_html( m_comments_string ) }"| ) }>|
* The parser drops a line break right behind the tag.
             && |{ cl_abap_char_utilities=>newline }{ escape_html( text( ) ) }</textarea>|
             && |<input type="hidden" name="{ frontend_field_name( 'SELECTION' ) }" data-text-part="selection">|
             && |<input type="hidden" name="{ frontend_field_name( 'MARKS' ) }" data-text-part="marks" value="{ marks( ) }">|.
    DATA(lv_menu) = menu_html( items = mt_menu
                               event = 'MENU' ).
    IF lv_menu IS NOT INITIAL.
      result = result && |<div class="gg-context-popup">{ lv_menu }</div>|.
    ENDIF.
    result = result && `</div>`.
  ENDMETHOD.
ENDCLASS.

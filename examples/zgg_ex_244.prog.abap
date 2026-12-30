REPORT zgg_ex_244.

* What a program does with the text of an editor: read and write it as lines, a
* stream or a string, work on the selection, find, replace, comment, indent
* and protect lines.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS start_over.
    METHODS read.
    METHODS stream.
    METHODS select.
    METHODS selected.
    METHODS overwrite.
    METHODS find.
    METHODS replace.
    METHODS all.
    METHODS comment.
    METHODS uncomment.
    METHODS indent.
    METHODS unindent.
    METHODS protect.
    METHODS highlight.
    METHODS go_to.

  PRIVATE SECTION.
    DATA mo_editor TYPE REF TO cl_gui_textedit.

    METHODS range
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

DATA go_model TYPE REF TO lcl_model.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_fcode TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_model IS INITIAL.
    go_model = NEW #( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'RESET'.
      go_model->start_over( ).
    WHEN 'READ'.
      go_model->read( ).
    WHEN 'STREAM'.
      go_model->stream( ).
    WHEN 'SELECT'.
      go_model->select( ).
    WHEN 'SELTXT'.
      go_model->selected( ).
    WHEN 'SELREP'.
      go_model->overwrite( ).
    WHEN 'FIND'.
      go_model->find( ).
    WHEN 'REPL'.
      go_model->replace( ).
    WHEN 'RALL'.
      go_model->all( ).
    WHEN 'COMM'.
      go_model->comment( ).
    WHEN 'UNCO'.
      go_model->uncomment( ).
    WHEN 'INDE'.
      go_model->indent( ).
    WHEN 'UNIN'.
      go_model->unindent( ).
    WHEN 'PROT'.
      go_model->protect( ).
    WHEN 'HIGH'.
      go_model->highlight( ).
    WHEN 'GOTO'.
      go_model->go_to( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_editor = NEW #( parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    mo_editor->set_status_text( 'Stock list' ).
    start_over( ).
  ENDMETHOD.

  METHOD start_over.
    DATA lt_text TYPE STANDARD TABLE OF char80 WITH DEFAULT KEY.

    lt_text = VALUE #( ( 'Stock of plant 1000' ) ( 'Pump: 12' ) ( 'Pump station: 3' ) ( 'The PUMP is old' ) ).
    DO 46 TIMES.
      APPEND |Item { sy-index }| TO lt_text.
    ENDDO.
    mo_editor->set_text_as_r3table( lt_text ).
    gv_state = 'New text'.
  ENDMETHOD.

  METHOD range.
    mo_editor->get_selection_pos(
      IMPORTING
        from_line = DATA(lv_from_line)
        from_pos  = DATA(lv_from_pos)
        to_line   = DATA(lv_to_line)
        to_pos    = DATA(lv_to_pos) ).
    result = |{ lv_from_line }/{ lv_from_pos } to { lv_to_line }/{ lv_to_pos }|.
  ENDMETHOD.

  METHOD read.
    DATA lt_text TYPE STANDARD TABLE OF char80 WITH DEFAULT KEY.
    DATA lv_second TYPE c LENGTH 30.

    mo_editor->get_text_as_r3table(
      EXPORTING
        only_when_modified = cl_gui_textedit=>true
      IMPORTING
        table              = lt_text
        is_modified        = DATA(lv_modified) ).
    mo_editor->get_line_text(
      EXPORTING
        line_number = 2
      IMPORTING
        text        = lv_second ).
    mo_editor->get_line_count( IMPORTING lines = DATA(lv_count) ).
    gv_state = |{ lines( lt_text ) } of { lv_count } lines, modified { lv_modified }, line 2 is { lv_second }|.
    mo_editor->set_textmodified_status( ).
  ENDMETHOD.

  METHOD stream.
    DATA lt_stream TYPE STANDARD TABLE OF char10 WITH DEFAULT KEY.

    mo_editor->set_textstream( |Hose{ cl_abap_char_utilities=>newline }Valve and bolt| ).
    mo_editor->get_text_as_stream( IMPORTING text = lt_stream ).
    DATA(lv_rows) = lines( lt_stream ).
    mo_editor->delete_text( ).
    mo_editor->set_text_as_stream( lt_stream ).
    mo_editor->get_line_count( IMPORTING lines = DATA(lv_count) ).
    mo_editor->get_textmodified_status( IMPORTING status = DATA(lv_status) ).
    gv_state = |{ lv_rows } rows carry { lv_count } lines, modified { lv_status }|.
  ENDMETHOD.

  METHOD select.
    mo_editor->select_lines( from_line = 2
                             to_line   = 2 ).
    gv_state = |Selected { range( ) }|.
  ENDMETHOD.

  METHOD selected.
    DATA lt_text TYPE STANDARD TABLE OF char80 WITH DEFAULT KEY.

    mo_editor->get_selected_text_as_r3table( IMPORTING table = lt_text ).
    mo_editor->get_selected_textstream( IMPORTING selected_text = DATA(lv_text) ).
    gv_state = |{ range( ) }: { lines( lt_text ) } lines, { strlen( lv_text ) } characters, { VALUE #( lt_text[ 1 ] OPTIONAL ) }|.
  ENDMETHOD.

  METHOD overwrite.
    mo_editor->set_selection_pos( from_line = 1
                                  from_pos  = 10
                                  to_line   = 1
                                  to_pos    = 15 ).
    mo_editor->set_selected_textstream( selected_text = 'store' ).
    mo_editor->set_selection_pos_in_line( line = 1
                                          pos  = 1 ).
    mo_editor->set_selected_text_as_r3table( table = VALUE string_table( ( `Header` ) ( `* ` ) ) ).
    gv_state = |Cursor at { range( ) }|.
  ENDMETHOD.

  METHOD find.
    DATA lv_found TYPE i.

    mo_editor->find_and_select_text(
      EXPORTING
        search_string   = 'pump'
        whole_word_mode = cl_gui_textedit=>true
      CHANGING
        string_found    = lv_found ).
    gv_state = |Found { lv_found }: { range( ) }|.
  ENDMETHOD.

  METHOD replace.
    DATA lv_found TYPE i.

    mo_editor->find_and_replace(
      EXPORTING
        search_string  = 'pump'
        replace_string = 'Fan'
      CHANGING
        string_found   = lv_found ).
    gv_state = |Replaced { lv_found }, cursor { range( ) }|.
  ENDMETHOD.

  METHOD all.
    DATA lv_counter TYPE i.

    mo_editor->replace_all(
      EXPORTING
        search_string       = 'Item'
        replace_string      = 'Part'
        case_sensitive_mode = cl_gui_textedit=>true
      CHANGING
        counter             = lv_counter ).
    gv_state = |{ lv_counter } replaced|.
  ENDMETHOD.

  METHOD comment.
    mo_editor->set_comments_string( '# ' ).
    mo_editor->set_highlight_comments_mode( ).
    mo_editor->comment_lines( from_line = 2
                              to_line   = 3 ).
    mo_editor->comment_selection( ).
    gv_state = 'Lines are comments'.
  ENDMETHOD.

  METHOD uncomment.
    mo_editor->uncomment_lines( from_line = 1
                                to_line   = 50 ).
    mo_editor->uncomment_selection( ).
    mo_editor->set_highlight_comments_mode( cl_gui_textedit=>false ).
    gv_state = 'No comments'.
  ENDMETHOD.

  METHOD indent.
    mo_editor->set_spaces_on_indent( 4 ).
    mo_editor->indent_lines( from_line = 1
                             to_line   = 2 ).
    mo_editor->indent_selection( ).
    gv_state = |Indented by { mo_editor->m_spaces_on_indent }|.
  ENDMETHOD.

  METHOD unindent.
    mo_editor->unindent_lines( from_line = 1
                               to_line   = 2 ).
    mo_editor->unindent_selection( ).
    gv_state = 'Back to the margin'.
  ENDMETHOD.

  METHOD protect.
    mo_editor->protect_lines( from_line = 1 ).
    mo_editor->comment_lines( from_line = 1 ).
    gv_state = 'Line 1 stays as it is'.
  ENDMETHOD.

  METHOD highlight.
    mo_editor->highlight_lines( from_line = 3
                                to_line   = 4 ).
    mo_editor->highlight_breakpoint_line(
      EXPORTING
        line          = 2
      EXCEPTIONS
        has_no_effect = 1
        OTHERS        = 2 ).
    DATA(lv_subrc) = sy-subrc.
    mo_editor->set_highlight_breakpoints_mode( ).
    mo_editor->highlight_breakpoint_line( 2 ).
    gv_state = |Breakpoints were off: { lv_subrc }|.
  ENDMETHOD.

  METHOD go_to.
    mo_editor->get_first_visible_line( IMPORTING line = DATA(lv_first) ).
    mo_editor->go_to_line( 40 ).
    mo_editor->make_selection_visible( ).
    mo_editor->empty_undo_buffer( ).
    gv_state = |From line { lv_first } to { range( ) }|.
  ENDMETHOD.
ENDCLASS.

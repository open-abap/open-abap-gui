REPORT zgg_ex_245.

* The tools of an editor work without the program: cut, copy, undo, find. The
* program takes part with the events for a double click, F1, F4 and the context
* menu, and chooses what the user may do.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS read_only.
    METHODS bars.
    METHODS wrap.
    METHODS break_lines.
    METHODS font.
    METHODS unregister.
    METHODS save.
    METHODS open.
    METHODS scroll.

  PRIVATE SECTION.
    DATA mo_editor TYPE REF TO cl_gui_textedit.

    METHODS word
      RETURNING
        VALUE(result) TYPE string.

    METHODS on_dblclick FOR EVENT dblclick OF cl_gui_textedit.
    METHODS on_f1 FOR EVENT f1 OF cl_gui_textedit.
    METHODS on_f4 FOR EVENT f4 OF cl_gui_textedit.
    METHODS on_context_menu FOR EVENT context_menu OF cl_gui_textedit
      IMPORTING menu.
    METHODS on_selected FOR EVENT context_menu_selected OF cl_gui_textedit
      IMPORTING fcode.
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
    WHEN 'RONLY'.
      go_model->read_only( ).
    WHEN 'BARS'.
      go_model->bars( ).
    WHEN 'WRAP'.
      go_model->wrap( ).
    WHEN 'LINES'.
      go_model->break_lines( ).
    WHEN 'FONT'.
      go_model->font( ).
    WHEN 'UNREG'.
      go_model->unregister( ).
    WHEN 'SAVE'.
      go_model->save( ).
    WHEN 'OPEN'.
      go_model->open( ).
    WHEN 'TOP'.
      go_model->scroll( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_text TYPE string_table.

    mo_editor = NEW #( parent           = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
                       max_number_chars = 2000 ).
    mo_editor->set_autoindent_mode( cl_gui_textedit=>true ).
    mo_editor->set_filedrop_mode( cl_gui_textedit=>dropfile_event_single ).
    SET HANDLER on_dblclick FOR mo_editor.
    SET HANDLER on_f1 FOR mo_editor.
    SET HANDLER on_f4 FOR mo_editor.
    SET HANDLER on_context_menu FOR mo_editor.
    SET HANDLER on_selected FOR mo_editor.
    mo_editor->register_event_dblclick( ).
    mo_editor->register_event_f1( appl_event = abap_true ).
    mo_editor->register_event_f4( ).
    mo_editor->register_event_context_menu( ).
    lt_text = VALUE #( ( `REPORT zdemo.` ) ( `  WRITE 'Hello world, this is a rather long line of text'.` ) ).
    DO 38 TIMES.
      APPEND |  WRITE { sy-index }.| TO lt_text.
    ENDDO.
    mo_editor->set_text_as_r3table( lt_text ).
  ENDMETHOD.

  METHOD word.
    mo_editor->get_selected_textstream( IMPORTING selected_text = result ).
    mo_editor->get_selection_pos( IMPORTING from_line = DATA(lv_line)
                                            from_pos  = DATA(lv_pos) ).
    result = |{ condense( result ) } at { lv_line }/{ lv_pos }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD on_dblclick.
    gv_state = |Double click on { word( ) }|.
  ENDMETHOD.

  METHOD on_f1.
    gv_state = |Help for { word( ) }|.
  ENDMETHOD.

  METHOD on_f4.
    gv_state = |Values for { word( ) }|.
  ENDMETHOD.

  METHOD on_context_menu.
    menu->add_function( fcode = 'CHECK'
                        text  = 'Check' ).
    menu->add_function( fcode = 'PRETTY'
                        text  = 'Pretty Printer' ).
  ENDMETHOD.

  METHOD on_selected.
    gv_state = |Chosen { fcode }|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD read_only.
    mo_editor->set_readonly_mode( COND #( WHEN mo_editor->m_readonly_mode = cl_gui_textedit=>true
                                          THEN cl_gui_textedit=>false
                                          ELSE cl_gui_textedit=>true ) ).
    gv_state = |Read-only { mo_editor->m_readonly_mode }|.
  ENDMETHOD.

  METHOD bars.
    DATA(lv_mode) = 1 - mo_editor->m_toolbar_mode.
    mo_editor->set_toolbar_mode( lv_mode ).
    mo_editor->set_statusbar_mode( lv_mode ).
    gv_state = |Bars { lv_mode }|.
  ENDMETHOD.

  METHOD wrap.
    mo_editor->set_wordwrap_behavior( wordwrap_mode = COND #( WHEN mo_editor->m_wordwrap_mode = cl_gui_textedit=>wordwrap_off
                                                              THEN cl_gui_textedit=>wordwrap_at_windowborder
                                                              ELSE cl_gui_textedit=>wordwrap_off ) ).
    gv_state = |Word wrap { mo_editor->m_wordwrap_mode }|.
  ENDMETHOD.

  METHOD break_lines.
    DATA lt_text TYPE string_table.
    DATA lt_files TYPE string_table.

    mo_editor->set_wordwrap_behavior( wordwrap_mode              = cl_gui_textedit=>wordwrap_at_fixed_position
                                      wordwrap_position          = 30
                                      wordwrap_to_linebreak_mode = cl_gui_textedit=>true ).
    mo_editor->get_text_as_r3table( IMPORTING table = lt_text ).
    mo_editor->get_path_of_dropped_files( IMPORTING table = lt_files ).
    gv_state = |{ lines( lt_text ) } lines, the third is { condense( lt_text[ 3 ] ) }, { lines( lt_files ) } files|.
  ENDMETHOD.

  METHOD font.
    mo_editor->set_font_fixed( 1 - mo_editor->m_font_fixed ).
    gv_state = |Fixed font { mo_editor->m_font_fixed }|.
  ENDMETHOD.

  METHOD unregister.
    mo_editor->register_event_dblclick(
      EXPORTING
        register             = cl_gui_textedit=>false
      EXCEPTIONS
        event_not_registered = 1
        OTHERS               = 2 ).
    gv_state = |Result { sy-subrc }|.
  ENDMETHOD.

  METHOD save.
    mo_editor->save_as_local_file( 'C:\temp\demo.txt' ).
    gv_state = 'Saved'.
  ENDMETHOD.

  METHOD open.
    mo_editor->open_local_file(
      EXPORTING
        file_name              = 'C:\temp\demo.txt'
      EXCEPTIONS
        error_cntl_call_method = 1 ).
    gv_state = COND #( WHEN sy-subrc = 0 THEN 'Opened' ELSE 'The file cannot be read' ).
  ENDMETHOD.

  METHOD scroll.
    mo_editor->get_last_visible_line( IMPORTING line = DATA(lv_last) ).
    mo_editor->set_first_visible_line( 30 ).
    gv_state = |Lines to { COND string( WHEN lv_last < 40 THEN `the border` ELSE `the end` ) } were visible|.
  ENDMETHOD.
ENDCLASS.

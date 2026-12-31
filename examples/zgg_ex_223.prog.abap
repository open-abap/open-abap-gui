REPORT zgg_ex_223.

* A toolbar shows every type of button. Menus are fixed for a button, or
* built by the program at the moment the user opens them.
CLASS lcl_toolbar DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS execute
      IMPORTING
        fcode TYPE sy-ucomm.
    METHODS on_function FOR EVENT function_selected OF cl_gui_toolbar
      IMPORTING
        fcode.
    METHODS on_dropdown FOR EVENT dropdown_clicked OF cl_gui_toolbar
      IMPORTING
        fcode
        posx
        posy.

  PRIVATE SECTION.
    DATA mo_toolbar TYPE REF TO cl_gui_toolbar.
    DATA mo_print TYPE REF TO cl_ctmenu.
    DATA mv_opened TYPE i.

    METHODS add_buttons.
    METHODS create_menus.
    METHODS add_group.
ENDCLASS.

DATA go_toolbar TYPE REF TO lcl_toolbar.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_toolbar IS INITIAL.
    go_toolbar = NEW #( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  DATA gv_fcode TYPE sy-ucomm.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  go_toolbar->execute( gv_fcode ).
ENDMODULE.

CLASS lcl_toolbar IMPLEMENTATION.
  METHOD constructor.
    DATA lt_events TYPE cntl_simple_events.

    mo_toolbar = NEW #( parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    lt_events = VALUE #(
      ( eventid = cl_gui_toolbar=>m_id_function_selected appl_event = abap_true )
      ( eventid = cl_gui_toolbar=>m_id_dropdown_clicked ) ).
    mo_toolbar->set_registered_events( lt_events ).
    SET HANDLER on_function FOR mo_toolbar.
    SET HANDLER on_dropdown FOR mo_toolbar.
    add_buttons( ).
    add_group( ).
    create_menus( ).
  ENDMETHOD.

  METHOD add_buttons.
    mo_toolbar->add_button( fcode     = 'SAVE'
                            icon      = icon_system_save
                            butn_type = cntb_btype_button
                            text      = 'Save'
                            quickinfo = 'Save the document' ).
    mo_toolbar->add_button( fcode     = 'PRINT'
                            icon      = icon_print
                            butn_type = cntb_btype_dropdown
                            text      = 'Print'
                            quickinfo = 'Print' ).
    mo_toolbar->add_button( fcode     = 'MORE'
                            icon      = space
                            butn_type = cntb_btype_menu
                            text      = 'Extras'
                            quickinfo = 'More functions' ).
    mo_toolbar->add_button( fcode     = 'RECENT'
                            icon      = space
                            butn_type = cntb_btype_dropdown
                            text      = 'Recent'
                            quickinfo = 'Last documents' ).
    mo_toolbar->add_button( fcode     = ''
                            icon      = space
                            butn_type = cntb_btype_sep ).
    mo_toolbar->add_button( fcode      = 'GRIDLINES'
                            icon       = space
                            butn_type  = cntb_btype_check
                            text       = 'Lines'
                            quickinfo  = 'Show lines'
                            is_checked = 'X' ).
  ENDMETHOD.

  METHOD add_group.
    DATA lt_buttons TYPE ttb_button.

    cl_gui_toolbar=>fill_buttons_data_table(
      EXPORTING
        fcode      = 'DAY'
        icon       = space
        butn_type  = cntb_btype_group
        text       = 'Day'
        checked    = 'X'
      CHANGING
        data_table = lt_buttons ).
    cl_gui_toolbar=>fill_buttons_data_table(
      EXPORTING
        fcode      = 'WEEK'
        icon       = space
        butn_type  = cntb_btype_group
        text       = 'Week'
      CHANGING
        data_table = lt_buttons ).
    cl_gui_toolbar=>fill_buttons_data_table(
      EXPORTING
        fcode      = 'MONTH'
        icon       = space
        butn_type  = cntb_btype_group
        text       = 'Month'
      CHANGING
        data_table = lt_buttons ).
    mo_toolbar->add_button_group( lt_buttons ).
  ENDMETHOD.

  METHOD create_menus.
    DATA lt_menus TYPE ttb_btnmnu.
    DATA lt_functions TYPE ui_functions.

    mo_print = NEW #( ).
    mo_print->add_function( fcode = 'PREVIEW'
                            text  = 'Print preview' ).
    mo_print->add_function( fcode = 'LOCAL'
                            text  = 'Local printer' ).
    mo_print->add_function( fcode             = 'QUICK'
                            text              = 'Print immediately'
                            insert_at_the_top = abap_true ).
    mo_print->set_default_function( 'QUICK' ).

    DATA(lo_send) = NEW cl_ctmenu( ).
    lo_send->add_function( fcode = 'MAIL'
                           text  = 'By mail' ).
    lo_send->add_function( fcode = 'FAX'
                           text  = 'By fax' ).
    APPEND 'FAX' TO lt_functions.
    lo_send->disable_functions( lt_functions ).

    DATA(lo_more) = NEW cl_ctmenu( ).
    lo_more->add_submenu( menu = lo_send
                          text = 'Send' ).
    lo_more->add_separator( ).
    lo_more->add_function( fcode   = 'PINNED'
                           text    = 'Pinned'
                           checked = abap_true ).
    lo_more->add_function( fcode = 'DEBUG'
                           text  = 'Trace' ).
    CLEAR lt_functions.
    APPEND 'DEBUG' TO lt_functions.
    lo_more->hide_functions( lt_functions ).

    lt_menus = VALUE #( ( function = 'PRINT' ctmenu = mo_print )
                        ( function = 'MORE' ctmenu = lo_more ) ).
    mo_toolbar->assign_static_ctxmenu_table( lt_menus ).
  ENDMETHOD.

  METHOD on_dropdown.
    mv_opened = mv_opened + 1.
    DATA(lo_menu) = NEW cl_ctmenu( ).
    lo_menu->add_function( fcode = 'DOC1'
                           text  = |Document { mv_opened }| ).
    lo_menu->add_function( fcode = 'DOC2'
                           text  = |Document { mv_opened + 1 }| ).
    mo_toolbar->track_context_menu( context_menu = lo_menu
                                    posx         = posx
                                    posy         = posy ).
    gv_state = |Menu of { fcode } opened|.
  ENDMETHOD.

  METHOD on_function.
    READ TABLE mo_toolbar->m_table_button INTO DATA(ls_button) WITH KEY function = fcode.
    IF sy-subrc = 0 AND ls_button-butn_type = cntb_btype_check.
      gv_state = |{ fcode } is { COND string( WHEN ls_button-checked = 'X' THEN `on` ELSE `off` ) }|.
    ELSE.
      gv_state = |{ fcode } chosen|.
    ENDIF.
  ENDMETHOD.

  METHOD execute.
    DATA lt_functions TYPE ui_functions.

    CASE fcode.
      WHEN 'LOCK'.
        mo_toolbar->set_button_state( enabled = ' '
                                      fcode   = 'SAVE' ).
        gv_state = 'Save is locked'.
      WHEN 'UNLOCK'.
        mo_toolbar->set_button_state( enabled = 'X'
                                      fcode   = 'SAVE' ).
        gv_state = 'Save is released'.
      WHEN 'HIDE'.
        mo_toolbar->set_button_visible( visible = ' '
                                        fcode   = 'WEEK' ).
        gv_state = 'Week hidden'.
      WHEN 'SHOW'.
        mo_toolbar->set_button_visible( fcode = 'WEEK' ).
        gv_state = 'Week shown'.
      WHEN 'RENAME'.
        mo_toolbar->set_button_info( fcode     = 'SAVE'
                                     icon      = CONV #( icon_checked )
                                     text      = 'Post'
                                     quickinfo = 'Post the document' ).
        mo_print->modify_function_text( fcode = 'LOCAL'
                                        text  = 'Printer LP01' ).
        APPEND 'PREVIEW' TO lt_functions.
        mo_print->disable_functions( lt_functions ).
        mo_toolbar->set_static_ctxmenu( fcode   = 'PRINT'
                                        ctxmenu = mo_print ).
        gv_state = 'Texts changed'.
      WHEN 'DELETE'.
        mo_toolbar->delete_button(
          EXPORTING
            fcode            = 'PRINT'
          EXCEPTIONS
            cntb_error_fcode = 1 ).
        gv_state = COND #( WHEN sy-subrc = 0 THEN 'Print deleted' ELSE 'There is no print button' ).
    ENDCASE.
  ENDMETHOD.
ENDCLASS.

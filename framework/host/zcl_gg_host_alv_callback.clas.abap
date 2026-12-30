CLASS zcl_gg_host_alv_callback DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Calls the FORM routines of the program for the events of a list shown by
* REUSE_ALV_GRID_DISPLAY, and gives the list what they set: the GUI status and
* the text above and below it.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        is_request   TYPE zif_gg_compatibility_v1=>ty_alv_request
        it_events    TYPE slis_t_event
        it_excluding TYPE slis_t_extab
        iv_f2code    TYPE csequence
        io_callback  TYPE REF TO zif_gg_alv_callback_v1
        io_session   TYPE REF TO zif_gg_session_v1
        io_grid      TYPE REF TO cl_gui_alv_grid
        ir_outtab    TYPE REF TO data.

    "! Before the list is shown: its status and the texts of the program.
    METHODS prepare.

    "! The text REUSE_ALV_COMMENTARY_WRITE was given, as HTML.
    CLASS-METHODS commentary_html
      IMPORTING
        it_commentary TYPE slis_t_listheader
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    CONSTANTS double_click TYPE sy-ucomm VALUE '&IC1'.

    DATA ms_request TYPE zif_gg_compatibility_v1=>ty_alv_request.
    DATA mt_events TYPE slis_t_event.
    DATA mt_excluding TYPE slis_t_extab.
    DATA mv_f2code TYPE sy-ucomm.
    DATA mo_callback TYPE REF TO zif_gg_alv_callback_v1.
    DATA mo_session TYPE REF TO zif_gg_session_v1.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mr_outtab TYPE REF TO data.

    METHODS form_of
      IMPORTING
        iv_event      TYPE csequence
        iv_parameter  TYPE csequence OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS text_of
      IMPORTING
        iv_form       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS document_of
      IMPORTING
        iv_form       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS set_status.

    METHODS cell_value
      IMPORTING
        iv_row        TYPE i
        iv_field      TYPE csequence
      RETURNING
        VALUE(result) TYPE slis_entry.

    METHODS run
      IMPORTING
        iv_ucomm TYPE sy-ucomm
        iv_row   TYPE i
        iv_field TYPE csequence.

    METHODS on_double_click FOR EVENT double_click OF cl_gui_alv_grid
      IMPORTING e_row e_column.

    METHODS on_hotspot_click FOR EVENT hotspot_click OF cl_gui_alv_grid
      IMPORTING e_row_id e_column_id.

    METHODS on_user_command FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
ENDCLASS.

CLASS zcl_gg_host_alv_callback IMPLEMENTATION.
  METHOD constructor.
    ms_request = is_request.
    mt_events = it_events.
    mt_excluding = it_excluding.
    mv_f2code = iv_f2code.
    mo_callback = io_callback.
    mo_session = io_session.
    mo_grid = io_grid.
    mr_outtab = ir_outtab.
    SET HANDLER on_double_click FOR mo_grid.
    SET HANDLER on_hotspot_click FOR mo_grid.
    SET HANDLER on_user_command FOR mo_grid.
  ENDMETHOD.

  METHOD form_of.
* The parameter of the function module, or the entry of IT_EVENTS.
    result = to_upper( iv_parameter ).
    IF result IS INITIAL.
      READ TABLE mt_events INTO DATA(ls_event) WITH KEY name = iv_event.
      IF sy-subrc = 0.
        result = to_upper( ls_event-form ).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD prepare.
    set_status( ).
    DATA(lv_top) = document_of( form_of( iv_event     = 'HTML_TOP_OF_PAGE'
                                         iv_parameter = ms_request-callback_html_top ) ).
    IF lv_top IS INITIAL.
      lv_top = text_of( form_of( 'TOP_OF_LIST' ) )
            && text_of( form_of( iv_event     = 'TOP_OF_PAGE'
                                 iv_parameter = ms_request-callback_top_of_page ) ).
    ENDIF.
    DATA(lv_end) = document_of( form_of( iv_event     = 'HTML_END_OF_LIST'
                                         iv_parameter = ms_request-callback_html_end ) ).
    IF lv_end IS INITIAL.
      lv_end = text_of( form_of( 'END_OF_LIST' ) ).
    ENDIF.
    mo_grid->set_fullscreen_frame(
      iv_top_html = COND #( WHEN lv_top IS NOT INITIAL THEN |<div class="gg-salv-top-of-list">{ lv_top }</div>| )
      iv_end_html = COND #( WHEN lv_end IS NOT INITIAL THEN |<div class="gg-salv-end-of-list">{ lv_end }</div>| ) ).
  ENDMETHOD.

  METHOD text_of.
    IF iv_form IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lo_compatibility) = CAST zcl_gg_host_compatibility( mo_session->get_compatibility( ) ).
    lo_compatibility->take_commentary( ).
    mo_callback->write_text( iv_form    = iv_form
                             io_session = mo_session ).
    result = commentary_html( lo_compatibility->take_commentary( ) ).
  ENDMETHOD.

  METHOD commentary_html.
* H is a heading, S a key and its value, A a line in italics.
    LOOP AT it_commentary INTO DATA(ls_line).
      DATA(lv_info) = zcl_gg_gui_runtime=>escape_html( condense( |{ ls_line-info }| ) ).
      DATA(lv_key) = zcl_gg_gui_runtime=>escape_html( condense( |{ ls_line-key }| ) ).
      CASE ls_line-typ.
        WHEN 'H'.
          result = |{ result }<tr><td colspan="2"><span class="gg-salv-form-header">{ lv_info }</span></td></tr>|.
        WHEN 'A'.
          result = |{ result }<tr><td colspan="2"><em>{ lv_info }</em></td></tr>|.
        WHEN OTHERS.
          result = |{ result }<tr><td><b>{ lv_key }</b></td><td>{ lv_info }</td></tr>|.
      ENDCASE.
    ENDLOOP.
    IF result IS NOT INITIAL.
      result = |<table class="gg-salv-form-grid" role="presentation">{ result }</table>|.
    ENDIF.
  ENDMETHOD.

  METHOD document_of.
    IF iv_form IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lo_document) = NEW cl_dd_document( ).
    mo_callback->write_document( iv_form     = iv_form
                                 io_session  = mo_session
                                 io_document = lo_document ).
    lo_document->merge_document( ).
    LOOP AT lo_document->html_table INTO DATA(ls_html).
      result = |{ result }{ ls_html-line }|.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_status.
* The routine sets the status as for a list; the grid takes it from there.
    DATA lr_status TYPE REF TO zif_gg_session_types_v1=>ty_gui_status.

    DATA(lv_form) = form_of( iv_event     = 'PF_STATUS_SET'
                             iv_parameter = ms_request-callback_pf_status_set ).
    IF lv_form IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lo_list) = CAST zcl_gg_host_list( mo_session->get_list( ) ).
    DATA(ls_before) = lo_list->get_status( ).
    DATA(lt_extab) = mt_excluding.
    lo_list->zif_gg_list_session_v1~set_status( VALUE #( ) ).
    mo_callback->set_pf_status(
      EXPORTING
        iv_form    = lv_form
        io_session = mo_session
      CHANGING
        ct_extab   = lt_extab ).
    CREATE DATA lr_status.
    lr_status->* = lo_list->get_status( ).
    lo_list->zif_gg_list_session_v1~set_status( ls_before ).
    mo_grid->set_fullscreen_status( lr_status ).
  ENDMETHOD.

  METHOD cell_value.
    FIELD-SYMBOLS <lt_outtab> TYPE STANDARD TABLE.

    ASSIGN mr_outtab->* TO <lt_outtab>.
    READ TABLE <lt_outtab> INDEX iv_row ASSIGNING FIELD-SYMBOL(<ls_row>).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ASSIGN COMPONENT iv_field OF STRUCTURE <ls_row> TO FIELD-SYMBOL(<lv_value>).
    IF sy-subrc = 0.
      WRITE <lv_value> TO result LEFT-JUSTIFIED.
    ENDIF.
  ENDMETHOD.

  METHOD run.
    DATA ls_selfield TYPE slis_selfield.

    DATA(lv_form) = form_of( iv_event     = 'USER_COMMAND'
                             iv_parameter = ms_request-callback_user_command ).
    IF lv_form IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_ucomm) = iv_ucomm.
* A grid knows its table by the name 1.
    ls_selfield-tabname = '1'.
    ls_selfield-tabindex = iv_row.
    ls_selfield-fieldname = iv_field.
    IF iv_field IS NOT INITIAL.
      ls_selfield-sel_tab_field = |1-{ iv_field }|.
      ls_selfield-value = cell_value( iv_row   = iv_row
                                      iv_field = iv_field ).
    ENDIF.
    mo_callback->user_command(
      EXPORTING
        iv_form     = lv_form
        io_session  = mo_session
      CHANGING
        cv_ucomm    = lv_ucomm
        cs_selfield = ls_selfield ).
    IF ls_selfield-exit = abap_true.
      mo_session->get_dialog( )->leave_screen( ).
    ENDIF.
    IF ls_selfield-refresh = abap_true.
      mo_grid->refresh_table_display( is_stable = VALUE #( row = ls_selfield-row_stable
                                                           col = ls_selfield-col_stable ) ).
    ENDIF.
    set_status( ).
  ENDMETHOD.

  METHOD on_double_click.
    run( iv_ucomm = COND #( WHEN mv_f2code IS NOT INITIAL THEN mv_f2code ELSE double_click )
         iv_row   = CONV #( e_row-index )
         iv_field = e_column-fieldname ).
  ENDMETHOD.

  METHOD on_hotspot_click.
    run( iv_ucomm = double_click
         iv_row   = CONV #( e_row_id-index )
         iv_field = e_column_id-fieldname ).
  ENDMETHOD.

  METHOD on_user_command.
    mo_grid->get_current_cell(
      IMPORTING
        es_row_id = DATA(ls_row)
        es_col_id = DATA(ls_column) ).
    run( iv_ucomm = e_ucomm
         iv_row   = CONV #( ls_row-index )
         iv_field = ls_column-fieldname ).
  ENDMETHOD.
ENDCLASS.

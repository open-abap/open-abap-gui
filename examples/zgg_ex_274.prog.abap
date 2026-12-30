REPORT zgg_ex_274.

* A document takes pictures and HTML of its own. The program raises the user
* command of a grid itself, and closes the window it opened.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS picture.
    METHODS html.
    METHODS event.
    METHODS page.
    METHODS close.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_row,
             name TYPE c LENGTH 20,
           END OF ty_row.

    DATA mt_row TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    DATA mo_document TYPE REF TO cl_dd_document.
    DATA mo_left TYPE REF TO cl_gui_container.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mv_log TYPE string.

    METHODS show.

    METHODS on_before FOR EVENT before_user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
    METHODS on_command FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
    METHODS on_after FOR EVENT after_user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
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
    WHEN 'PICTURE'.
      go_model->picture( ).
    WHEN 'HTML'.
      go_model->html( ).
    WHEN 'EVENT'.
      go_model->event( ).
    WHEN 'PAGE'.
      go_model->page( ).
    WHEN 'CLOSE'.
      go_model->close( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_fields TYPE lvc_t_fcat.

    DATA(lo_split) = NEW cl_gui_splitter_container( parent  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
                                                    rows    = 1
                                                    columns = 2 ).
    mo_left = lo_split->get_container( row    = 1
                                       column = 1 ).
    mo_grid = NEW #( i_parent = lo_split->get_container( row    = 1
                                                         column = 2 ) ).
    SET HANDLER on_before FOR mo_grid.
    SET HANDLER on_command FOR mo_grid.
    SET HANDLER on_after FOR mo_grid.
    mt_row = VALUE #( ( name = 'Row' ) ).
    lt_fields = VALUE #( ( fieldname = 'NAME' coltext = 'Name' outputlen = 20 ) ).
    mo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = mt_row
        it_fieldcatalog = lt_fields ).
    mo_document = NEW #( ).
    picture( ).
  ENDMETHOD.

  METHOD show.
    mo_document->merge_document( ).
    mo_document->display_document( reuse_control = abap_true
                                   parent        = mo_left ).
  ENDMETHOD.

  METHOD picture.
    mo_document->initialize_document( ).
    mo_document->set_document_background( picture_id = 'ALV_BACKGROUND' ).
    mo_document->add_picture( picture_id       = 'ENJOYSAP_LOGO'
                              width            = '100%'
                              alternative_text = 'Company logo' ).
    mo_document->add_picture(
      picture_id       = 'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7'
      width            = '24'
      alternative_text = 'Dot' ).
    show( ).
    gv_state = 'Two pictures'.
  ENDMETHOD.

  METHOD html.
    DATA lv_position TYPE i.

    mo_document->initialize_document( ).
    mo_document->add_text( text = 'Before' ).
    mo_document->html_insert(
      EXPORTING
        contents = `<ol><li>First</li><li>Second</li></ol>`
      CHANGING
        position = lv_position ).
    show( ).
    gv_state = COND string( WHEN lv_position > 0 THEN `HTML inserted` ELSE `Nothing inserted` ).
  ENDMETHOD.

  METHOD event.
    CLEAR mv_log.
    mo_grid->raise_event( i_ucomm        = 'CHECK'
                          i_user_command = abap_true ).
    gv_state = mv_log.
  ENDMETHOD.

  METHOD on_before.
    mv_log = |{ mv_log }before { e_ucomm }|.
  ENDMETHOD.

  METHOD on_command.
    mv_log = |{ mv_log }, { e_ucomm }|.
  ENDMETHOD.

  METHOD on_after.
    mv_log = |{ mv_log }, after { e_ucomm }|.
  ENDMETHOD.

  METHOD page.
    cl_abap_browser=>show_html( html_string = `<html><body><p>Page of the program</p></body></html>`
                                title       = 'Help page'
                                modal       = abap_false
                                size        = cl_abap_browser=>small ).
    gv_state = 'The page is open'.
  ENDMETHOD.

  METHOD close.
    cl_abap_browser=>close_browser( ).
    gv_state = 'The page is closed'.
  ENDMETHOD.
ENDCLASS.

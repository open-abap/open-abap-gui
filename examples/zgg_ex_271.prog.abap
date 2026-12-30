REPORT zgg_ex_271.

* A program works with the marked part of a text, exchanges text with the
* clipboard and asks the frontend about itself.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS copy_text.
    METHODS paste.
    METHODS upper.
    METHODS front.
    METHODS progress.

  PRIVATE SECTION.
    TYPES ty_line TYPE c LENGTH 80.
    TYPES ty_lines TYPE STANDARD TABLE OF ty_line WITH EMPTY KEY.
    DATA mo_editor TYPE REF TO cl_gui_textedit.

    METHODS marked
      RETURNING
        VALUE(result) TYPE ty_lines.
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
    WHEN 'COPY'.
      go_model->copy_text( ).
    WHEN 'PASTE'.
      go_model->paste( ).
    WHEN 'UPPER'.
      go_model->upper( ).
    WHEN 'FRONT'.
      go_model->front( ).
    WHEN 'PROGRESS'.
      go_model->progress( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_editor = NEW #( parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    mo_editor->set_textstream( |first line\nsecond line\nthird line| ).
    mo_editor->select_lines( from_line = 2
                             to_line   = 2 ).
    gv_state = 'The second line is marked'.
  ENDMETHOD.

  METHOD marked.
    mo_editor->get_selected_text_as_stream( IMPORTING selected_text = result ).
    cl_gui_cfw=>flush( ).
  ENDMETHOD.

  METHOD copy_text.
    DATA lt_lines TYPE ty_lines.
    DATA lv_rc TYPE i.

    lt_lines = marked( ).
    cl_gui_frontend_services=>clipboard_export(
      IMPORTING
        data = lt_lines
      CHANGING
        rc   = lv_rc ).
    gv_state = |{ lines( lt_lines ) } marked, copy returned { lv_rc }|.
  ENDMETHOD.

  METHOD paste.
    DATA lt_lines TYPE ty_lines.
    DATA lv_length TYPE i.

    cl_gui_frontend_services=>clipboard_import(
      IMPORTING
        data   = lt_lines
        length = lv_length ).
    IF lt_lines IS INITIAL.
      gv_state = 'Nothing was pasted'.
      RETURN.
    ENDIF.
    mo_editor->set_selected_text_as_stream( selected_text = lt_lines ).
    gv_state = |{ lines( lt_lines ) } line pasted|.
  ENDMETHOD.

  METHOD upper.
    DATA lt_lines TYPE ty_lines.

    lt_lines = marked( ).
    LOOP AT lt_lines ASSIGNING FIELD-SYMBOL(<line>).
      <line> = to_upper( <line> ).
    ENDLOOP.
    mo_editor->set_selected_text_as_stream( selected_text = lt_lines ).
    gv_state = 'The marked text is in capitals'.
  ENDMETHOD.

  METHOD front.
* A browser does not tell the program about the computer it runs on.
    DATA lv_type TYPE string.
    DATA lv_directory TYPE string.
    DATA lv_value TYPE string.
    DATA lv_properties TYPE string.
    DATA lv_encoding TYPE abap_encoding.
    DATA lv_rc TYPE i.

    DATA(lv_platform) = cl_gui_frontend_services=>get_platform( ).
    cl_gui_frontend_services=>get_drive_type(
      EXPORTING
        drive      = 'C:'
      CHANGING
        drive_type = lv_type ).
    cl_gui_frontend_services=>get_sapgui_directory( CHANGING sapgui_directory = lv_directory ).
    cl_gui_frontend_services=>registry_get_value(
      EXPORTING
        root      = cl_gui_frontend_services=>hkey_current_user
        key       = 'Software'
        value     = 'Version'
      IMPORTING
        reg_value = lv_value ).
    cl_gui_frontend_services=>get_gui_properties( CHANGING stream = lv_properties ).
    cl_gui_frontend_services=>get_saplogon_encoding(
      CHANGING
        file_encoding = lv_encoding
        rc            = lv_rc ).
    DATA(lv_known) = |{ lv_type }{ lv_directory }{ lv_value }{ lv_properties }{ lv_encoding }|.
    gv_state = |Platform { lv_platform }, { COND string( WHEN lv_known IS INITIAL THEN `nothing else is known` ELSE lv_known ) }|.
  ENDMETHOD.

  METHOD progress.
    DO 3 TIMES.
      cl_progress_indicator=>progress_indicate(
        i_text               = |Step { sy-index } of 3|
        i_processed          = sy-index
        i_total              = 3
        i_output_immediately = abap_true ).
    ENDDO.
    gv_state = 'Three steps done'.
  ENDMETHOD.
ENDCLASS.

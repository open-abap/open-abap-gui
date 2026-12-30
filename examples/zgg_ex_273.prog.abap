REPORT zgg_ex_273.

* A method asks the user and goes on with the answer, also a method that handles
* the event of a control, and also several times in a row.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS order.
    METHODS rename.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_item,
             name  TYPE c LENGTH 20,
             state TYPE c LENGTH 20,
           END OF ty_item.

    DATA mt_item TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.

    METHODS confirm
      IMPORTING
        question      TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS on_double_click FOR EVENT double_click OF cl_gui_alv_grid
      IMPORTING e_row.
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
    WHEN 'ORDER'.
      go_model->order( ).
    WHEN 'RENAME'.
      go_model->rename( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_fields TYPE lvc_t_fcat.

    mt_item = VALUE #( ( name = 'Paper' ) ( name = 'Pencils' ) ( name = 'Ink' ) ).
    lt_fields = VALUE #( ( fieldname = 'NAME' coltext = 'Item' outputlen = 20 )
                         ( fieldname = 'STATE' coltext = 'State' outputlen = 20 ) ).
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    SET HANDLER on_double_click FOR mo_grid.
    mo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = mt_item
        it_fieldcatalog = lt_fields ).
  ENDMETHOD.

  METHOD confirm.
    DATA lv_answer TYPE c LENGTH 1.

    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        titlebar              = 'Order'
        text_question         = question
        text_button_1         = 'Yes'
        text_button_2         = 'No'
        display_cancel_button = abap_false
      IMPORTING
        answer                = lv_answer.
    result = xsdbool( lv_answer = '1' ).
  ENDMETHOD.

  METHOD order.
* One question for each item.
    DATA lv_count TYPE i.

    LOOP AT mt_item ASSIGNING FIELD-SYMBOL(<item>).
      IF confirm( |Order { <item>-name }?| ) = abap_true.
        <item>-state = 'Ordered'.
        lv_count = lv_count + 1.
      ELSE.
        <item>-state = 'Left out'.
      ENDIF.
    ENDLOOP.
    mo_grid->refresh_table_display( ).
    gv_state = |{ lv_count } of { lines( mt_item ) } ordered|.
  ENDMETHOD.

  METHOD rename.
    DATA lt_fields TYPE STANDARD TABLE OF sval WITH EMPTY KEY.
    DATA lv_code TYPE c LENGTH 1.

    lt_fields = VALUE #( ( tabname = 'ZITEM' fieldname = 'NAME' fieldtext = 'Name' value = mt_item[ 1 ]-name ) ).
    CALL FUNCTION 'POPUP_GET_VALUES'
      EXPORTING
        popup_title = 'First item'
      IMPORTING
        returncode  = lv_code
      TABLES
        fields      = lt_fields.
    IF lv_code = 'A'.
      gv_state = 'Name kept'.
      RETURN.
    ENDIF.
    mt_item[ 1 ]-name = lt_fields[ 1 ]-value.
    mo_grid->refresh_table_display( ).
    gv_state = |The first item is { mt_item[ 1 ]-name }|.
  ENDMETHOD.

  METHOD on_double_click.
    READ TABLE mt_item ASSIGNING FIELD-SYMBOL(<item>) INDEX e_row-index.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF confirm( |Cancel { <item>-name }?| ) = abap_true.
      <item>-state = 'Cancelled'.
      mo_grid->refresh_table_display( ).
    ENDIF.
    gv_state = |{ <item>-name }: { <item>-state }|.
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.
ENDCLASS.

REPORT zgg_ex_241.

* How a SALV column shows its numbers: the decimals of a currency, of the
* column or of a field in the row, rounded values, and blanks in front of a text.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS currency.
    METHODS currency_column.
    METHODS total.
    METHODS decimals.
    METHODS decimals_column.
    METHODS thousands.
    METHODS round_column.
    METHODS quantity.
    METHODS leading.
    METHODS dictionary.
    METHODS other.
    METHODS plain.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_item,
             text     TYPE c LENGTH 12,
             amount   TYPE p LENGTH 8 DECIMALS 2,
             currency TYPE c LENGTH 5,
             weight   TYPE p LENGTH 8 DECIMALS 3,
             unit     TYPE c LENGTH 3,
             places   TYPE i,
             power    TYPE i,
           END OF ty_item.
    DATA mt_item TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.
    DATA mo_amount TYPE REF TO cl_salv_column.
    DATA mo_weight TYPE REF TO cl_salv_column.
    DATA mo_text TYPE REF TO cl_salv_column.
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
    WHEN 'CURR'.
      go_model->currency( ).
    WHEN 'CUCO'.
      go_model->currency_column( ).
    WHEN 'TOTAL'.
      go_model->total( ).
    WHEN 'DECI'.
      go_model->decimals( ).
    WHEN 'DECO'.
      go_model->decimals_column( ).
    WHEN 'ROUND'.
      go_model->thousands( ).
    WHEN 'ROCO'.
      go_model->round_column( ).
    WHEN 'QUAN'.
      go_model->quantity( ).
    WHEN 'LEAD'.
      go_model->leading( ).
    WHEN 'DDIC'.
      go_model->dictionary( ).
    WHEN 'MISC'.
      go_model->other( ).
    WHEN 'BACK'.
      go_model->plain( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_item = VALUE #(
      ( text = 'Machine' amount = '12345.67' currency = 'EUR' weight = '1500.250' unit = 'KG' places = 2 power = 3 )
      ( text = '  Motor' amount = '9876.54' currency = 'JPY' weight = '80.500' unit = 'KG' places = 0 power = 0 )
      ( text = '    Bolt' amount = '-1234.56' currency = 'KWD' weight = '0.125' unit = 'KG' places = 3 power = 1 ) ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
          IMPORTING
            r_salv_table = mo_alv
          CHANGING
            t_table      = mt_item ).
        mo_text = mo_alv->get_columns( )->get_column( 'TEXT' ).
        mo_amount = mo_alv->get_columns( )->get_column( 'AMOUNT' ).
        mo_weight = mo_alv->get_columns( )->get_column( 'WEIGHT' ).
      CATCH cx_salv_msg cx_salv_not_found.
        RETURN.
    ENDTRY.
    LOOP AT mo_alv->get_columns( )->get( ) INTO DATA(ls_column).
      ls_column-r_column->set_medium_text( to_mixed( ls_column-columnname ) ).
    ENDLOOP.
    mo_alv->display( ).
  ENDMETHOD.

  METHOD currency.
    mo_amount->set_currency( 'JPY' ).
    gv_state = |All amounts in { mo_amount->get_currency( ) }|.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD currency_column.
    TRY.
        mo_amount->set_currency_column( 'CURRENCY' ).
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'No such column'.
        RETURN.
    ENDTRY.
    gv_state = |Currency from { mo_amount->get_currency_column( ) }|.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD total.
    TRY.
        mo_alv->get_aggregations( )->add_aggregation( 'AMOUNT' ).
      CATCH cx_salv_data_error cx_salv_not_found cx_salv_existing.
        gv_state = 'No total'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD decimals.
    mo_amount->set_decimals( '1' ).
    gv_state = |Decimals { mo_amount->get_decimals( ) }|.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD decimals_column.
    TRY.
        mo_weight->set_decimals_column( 'PLACES' ).
        gv_state = |Decimals from { mo_weight->get_decimals_column( ) }|.
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'No such column'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD thousands.
    mo_amount->set_round( 3 ).
    gv_state = |Divided by 10 to the power of { mo_amount->get_round( ) }|.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD round_column.
    TRY.
        mo_weight->set_round_column( 'POWER' ).
        gv_state = |Rounded by { mo_weight->get_round_column( ) }|.
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'No such column'.
    ENDTRY.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD quantity.
    TRY.
        mo_weight->set_quantity_column( 'UNIT' ).
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'No such column'.
        RETURN.
    ENDTRY.
    mo_amount->set_quantity( 'KG' ).
    gv_state = |Unit from { mo_weight->get_quantity_column( ) }, amount in { mo_amount->get_quantity( ) }|.
    mo_amount->set_quantity( space ).
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD leading.
    mo_text->set_leading_spaces( xsdbool( mo_text->has_leading_spaces( ) = abap_false ) ).
    gv_state = |Leading blanks: { COND string( WHEN mo_text->has_leading_spaces( ) = abap_true THEN `yes` ELSE `no` ) }|.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD dictionary.
    mo_text->set_ddic_reference( VALUE #( table = 'DISVARIANT' field = 'REPORT' ) ).
    mo_alv->refresh( ).
    DATA(ls_reference) = mo_text->get_ddic_reference( ).
    gv_state = |{ ls_reference-table }-{ ls_reference-field }: { mo_text->get_ddic_datatype( ) } { mo_text->get_ddic_intlen( ) }, { mo_text->get_ddic_rollname( ) }{ mo_text->get_ddic_domain( ) }|.
  ENDMETHOD.

  METHOD other.
    mo_text->set_lowercase( abap_true ).
    mo_text->set_row( 1 ).
    mo_text->set_f1_rollname( 'SYUCOMM' ).
    mo_text->set_optimized( abap_true ).
    mo_amount->set_decfloat_style( 1 ).
    DATA(lv_text) = |{ mo_text->get_columnname( ) }: row { mo_text->get_row( ) }, help { mo_text->get_f1_rollname( ) }|.
    gv_state = |{ lv_text }, lower case { mo_text->is_lowercase( ) }, style { mo_amount->get_decfloat_style( ) }|.
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD plain.
    TRY.
        mo_amount->set_currency_column( space ).
        mo_weight->set_decimals_column( space ).
        mo_weight->set_round_column( space ).
      CATCH cx_salv_not_found cx_salv_data_error.
        gv_state = 'Not cleared'.
        RETURN.
    ENDTRY.
    mo_amount->set_currency( space ).
    mo_amount->set_round( 0 ).
    gv_state = 'As in the table'.
    mo_alv->refresh( ).
  ENDMETHOD.
ENDCLASS.

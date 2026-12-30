REPORT zgg_ex_221.

* What the field catalog does to the output of a column: numbers with
* separators and a trailing minus, NUMC with and without leading zeros,
* blank zeros, decimals, rounding, alignment and an edit mask. A click on a
* column header marks the column for the functions of the toolbar.
TYPES: BEGIN OF ty_posting,
         company  TYPE c LENGTH 4,
         document TYPE n LENGTH 10,
         item     TYPE n LENGTH 3,
         posted   TYPE d,
         time     TYPE t,
         amount   TYPE p LENGTH 8 DECIMALS 2,
         tax      TYPE p LENGTH 8 DECIMALS 2,
         rate     TYPE p LENGTH 5 DECIMALS 3,
         budget   TYPE i,
         cost     TYPE c LENGTH 6,
         text     TYPE c LENGTH 12,
       END OF ty_posting.

CLASS lcl_grid DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS create.
    CLASS-METHODS execute
      IMPORTING
        fcode TYPE sy-ucomm.
  PRIVATE SECTION.
    CLASS-METHODS cursor_text
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS column_text
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

DATA gt_postings TYPE STANDARD TABLE OF ty_posting WITH DEFAULT KEY.
DATA go_container TYPE REF TO cl_gui_custom_container.
DATA go_grid TYPE REF TO cl_gui_alv_grid.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  gt_postings = VALUE #(
    ( company = '1000' document = '1800000012' item = '001' posted = '20260830' time = '081500'
      amount = '1250000.50' tax = '0.00' rate = '1.085' budget = 4500000 cost = 'AB1234' text = 'Invoice' )
    ( company = '1000' document = '0000004711' item = '002' posted = '20260115' time = '170000'
      amount = '-980.00' tax = '-186.20' rate = '0.921' budget = 12000 cost = 'AB9876' text = 'Credit memo' )
    ( company = '2000' document = '0000000090' item = '010' posted = '00000000' time = '000000'
      amount = '75.25' tax = '14.30' rate = '1.000' budget = 0 cost = 'XY0001' text = 'Parked' ) ).
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_container IS INITIAL.
    lcl_grid=>create( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  DATA gv_fcode TYPE sy-ucomm.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  lcl_grid=>execute( gv_fcode ).
ENDMODULE.

CLASS lcl_grid IMPLEMENTATION.
  METHOD create.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA ls_layout TYPE lvc_s_layo.

    go_container = NEW #( container_name = 'CC_MAIN' ).
    go_grid = NEW #( i_parent = go_container ).
    lt_fieldcat = VALUE #(
      ( fieldname = 'COMPANY' coltext = 'Company' key = abap_true )
      ( fieldname = 'DOCUMENT' coltext = 'Document' key = abap_true )
      ( fieldname = 'ITEM' coltext = 'Item' lzero = abap_true )
      ( fieldname = 'POSTED' coltext = 'Posted on' )
      ( fieldname = 'TIME' coltext = 'Time' )
      ( fieldname = 'AMOUNT' coltext = 'Amount' )
      ( fieldname = 'TAX' coltext = 'Tax' no_zero = abap_true )
      ( fieldname = 'RATE' coltext = 'Rate' decimals_o = '1' )
      ( fieldname = 'BUDGET' coltext = 'Budget (T)' round = 3 )
      ( fieldname = 'COST' coltext = 'Cost center' edit_mask = '__-____' )
      ( fieldname = 'TEXT' coltext = 'Text' just = 'C' ) ).
    ls_layout-cwidth_opt = abap_true.
    ls_layout-sel_mode = 'A'.
    ls_layout-grid_title = 'Postings'.
    go_grid->set_table_for_first_display(
      EXPORTING
        is_layout       = ls_layout
      CHANGING
        it_outtab       = gt_postings
        it_fieldcatalog = lt_fieldcat ).
    gv_state = |{ lines( gt_postings ) } postings|.
  ENDMETHOD.

  METHOD execute.
    CASE fcode.
      WHEN 'CURSOR'.
        gv_state = cursor_text( ).
      WHEN 'COLUMNS'.
        gv_state = column_text( ).
      WHEN 'MARK'.
        go_grid->set_selected_columns( VALUE #( ( fieldname = 'AMOUNT' ) ) ).
        gv_state = column_text( ).
      WHEN 'GOTO'.
        go_grid->set_current_cell_via_id( is_row_id    = VALUE #( index = 2 )
                                          is_column_id = VALUE #( fieldname = 'TAX' ) ).
        go_grid->refresh_table_display( ).
        gv_state = cursor_text( ).
    ENDCASE.
  ENDMETHOD.

  METHOD cursor_text.
    DATA lv_row TYPE i.
    DATA lv_col TYPE i.
    DATA lv_value TYPE c LENGTH 40.
    DATA ls_column TYPE lvc_s_col.

    go_grid->get_current_cell(
      IMPORTING
        e_row     = lv_row
        e_value   = lv_value
        e_col     = lv_col
        es_col_id = ls_column ).
    result = |Row { lv_row }, column { lv_col } { ls_column-fieldname }: { lv_value }|.
  ENDMETHOD.

  METHOD column_text.
    DATA lt_columns TYPE lvc_t_col.

    go_grid->get_selected_columns( IMPORTING et_index_columns = lt_columns ).
    result = |{ lines( lt_columns ) } column(s) marked|.
    LOOP AT lt_columns INTO DATA(ls_column).
      result = |{ result } { ls_column-fieldname }|.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

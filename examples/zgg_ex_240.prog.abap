REPORT zgg_ex_240.

* What a program can do with a grid apart from showing it: subtotals on several
* levels, functions called by their code, single cells, layouts and the scroll
* position.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS nested.
    METHODS compressed.
    METHODS read_totals.
    METHODS own_text.
    METHODS list_codes.
    METHODS save.
    METHODS ask.
    METHODS delta.
    METHODS check.
    METHODS cells.
    METHODS scroll.
    METHODS where.
    METHODS pick.
    METHODS frame.
    METHODS show.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_sale,
             region   TYPE c LENGTH 6,
             city     TYPE c LENGTH 8,
             order    TYPE n LENGTH 5,
             quantity TYPE i,
             amount   TYPE p LENGTH 8 DECIMALS 2,
             currency TYPE c LENGTH 5,
           END OF ty_sale.
    DATA mt_sale TYPE STANDARD TABLE OF ty_sale WITH DEFAULT KEY.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mv_own_text TYPE abap_bool.

    METHODS on_subtotal_text FOR EVENT subtotal_text OF cl_gui_alv_grid
      IMPORTING
        es_subtottxt_info
        ep_subtot_line
        e_event_data.

    METHODS on_data_changed FOR EVENT data_changed OF cl_gui_alv_grid
      IMPORTING
        er_data_changed.

    METHODS on_before_command FOR EVENT before_user_command OF cl_gui_alv_grid
      IMPORTING
        e_ucomm.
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
    WHEN 'NEST'.
      go_model->nested( ).
    WHEN 'COMP'.
      go_model->compressed( ).
    WHEN 'READ'.
      go_model->read_totals( ).
    WHEN 'TEXT'.
      go_model->own_text( ).
    WHEN 'CODE'.
      go_model->list_codes( ).
    WHEN 'SAVE'.
      go_model->save( ).
    WHEN 'ASK'.
      go_model->ask( ).
    WHEN 'DELTA'.
      go_model->delta( ).
    WHEN 'CHECK'.
      go_model->check( ).
    WHEN 'CELLS'.
      go_model->cells( ).
    WHEN 'SCROLL'.
      go_model->scroll( ).
    WHEN 'WHERE'.
      go_model->where( ).
    WHEN 'PICK'.
      go_model->pick( ).
    WHEN 'FRAME'.
      go_model->frame( ).
    WHEN 'SHOW'.
      go_model->show( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_cities TYPE STANDARD TABLE OF ty_sale WITH DEFAULT KEY.

    lt_cities = VALUE #(
      ( region = 'North' city = 'Oslo' currency = 'NOK' )
      ( region = 'South' city = 'Rome' currency = 'EUR' )
      ( region = 'North' city = 'Aarhus' currency = 'DKK' )
      ( region = 'South' city = 'Nice' currency = 'EUR' ) ).
    DO 32 TIMES.
      DATA(ls_sale) = lt_cities[ sy-index MOD 4 + 1 ].
      ls_sale-order = sy-index.
      ls_sale-quantity = sy-index.
      ls_sale-amount = sy-index * 100.
      APPEND ls_sale TO mt_sale.
    ENDDO.
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    SET HANDLER on_subtotal_text FOR mo_grid.
    SET HANDLER on_data_changed FOR mo_grid.
    SET HANDLER on_before_command FOR mo_grid.
    DATA(lt_fieldcat) = VALUE lvc_t_fcat(
      ( fieldname = 'REGION' coltext = 'Region' )
      ( fieldname = 'CITY' coltext = 'City' )
      ( fieldname = 'ORDER' coltext = 'Order' key = 'X' )
      ( fieldname = 'QUANTITY' coltext = 'Quantity' do_sum = 'X' )
      ( fieldname = 'AMOUNT' coltext = 'Amount' do_sum = 'X' cfieldname = 'CURRENCY' )
      ( fieldname = 'CURRENCY' coltext = 'Currency' ) ).
    mo_grid->set_table_for_first_display(
      EXPORTING
        is_variant      = VALUE #( report = 'ZGG_EX_240' variant = '/START' text = 'Start' )
        i_save          = 'A'
      CHANGING
        it_outtab       = mt_sale
        it_fieldcatalog = lt_fieldcat ).
  ENDMETHOD.

  METHOD on_subtotal_text.
    FIELD-SYMBOLS <text> TYPE any.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <quantity> TYPE any.

    IF mv_own_text = abap_false OR es_subtottxt_info-criteria <> 'REGION'.
      RETURN.
    ENDIF.
    ASSIGN ep_subtot_line->* TO <line>.
    ASSIGN COMPONENT 'QUANTITY' OF STRUCTURE <line> TO <quantity>.
    ASSIGN e_event_data->m_data->* TO <text>.
    <text> = |{ es_subtottxt_info-keyword } { es_subtottxt_info-crit_text }: { <quantity> }|.
  ENDMETHOD.

  METHOD on_data_changed.
    READ TABLE er_data_changed->mt_mod_cells INTO DATA(ls_cell) INDEX 1.
    gv_state = |Changed: row { ls_cell-row_id } { ls_cell-fieldname } { ls_cell-value }|.
  ENDMETHOD.

  METHOD on_before_command.
    gv_state = |Not a grid function: { e_ucomm }|.
  ENDMETHOD.

  METHOD nested.
    mo_grid->set_sort_criteria( VALUE #(
      ( spos = 1 fieldname = 'REGION' up = 'X' subtot = 'X' )
      ( spos = 2 fieldname = 'CITY' up = 'X' subtot = 'X' ) ) ).
    mo_grid->get_sort_criteria( IMPORTING et_sort = DATA(lt_sort) ).
    gv_state = |Sort levels: { lines( lt_sort ) }|.
  ENDMETHOD.

  METHOD compressed.
    mo_grid->set_sort_criteria( VALUE #(
      ( spos = 1 fieldname = 'REGION' down = 'X' subtot = 'X' )
      ( spos = 2 fieldname = 'CITY' up = 'X' subtot = 'X' comp = 'X' ) ) ).
    gv_state = 'Cities are closed'.
  ENDMETHOD.

  METHOD read_totals.
    DATA lr_total TYPE REF TO data.
    DATA lr_regions TYPE REF TO data.
    DATA lr_cities TYPE REF TO data.
    DATA lt_levels TYPE lvc_t_grpl.
    DATA lv_text TYPE string.
    FIELD-SYMBOLS <lt_total> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_total> TYPE ty_sale.

    mo_grid->get_subtotals(
      IMPORTING
        ep_collect00   = lr_total
        ep_collect01   = lr_regions
        ep_collect02   = lr_cities
        et_grouplevels = lt_levels ).
    ASSIGN lr_total->* TO <lt_total>.
    LOOP AT <lt_total> ASSIGNING <ls_total>.
      lv_text = |All { <ls_total>-quantity }|.
    ENDLOOP.
    IF lr_regions IS BOUND.
      ASSIGN lr_regions->* TO <lt_total>.
      LOOP AT <lt_total> ASSIGNING <ls_total>.
        lv_text = |{ lv_text }, { <ls_total>-region } { <ls_total>-quantity }|.
      ENDLOOP.
    ENDIF.
    IF lr_cities IS BOUND.
      ASSIGN lr_cities->* TO <lt_total>.
      lv_text = |{ lv_text }, cities { lines( <lt_total> ) }|.
    ENDIF.
    gv_state = |{ lv_text }, groups { lines( lt_levels ) }|.
  ENDMETHOD.

  METHOD own_text.
    mv_own_text = xsdbool( mv_own_text = abap_false ).
    mo_grid->refresh_table_display( ).
    gv_state = |Own text: { mv_own_text }|.
  ENDMETHOD.

  METHOD list_codes.
    DATA lv_known TYPE sy-ucomm VALUE '&ODN'.
    DATA lv_unknown TYPE sy-ucomm VALUE 'ZORDER'.

    mo_grid->set_current_cell_via_id( is_row_id    = VALUE #( index = 1 )
                                      is_column_id = VALUE #( fieldname = 'ORDER' ) ).
    mo_grid->set_function_code( CHANGING c_ucomm = lv_known ).
    mo_grid->set_function_code( CHANGING c_ucomm = lv_unknown ).
    IF lv_known IS INITIAL.
      gv_state = |{ gv_state }, sorted|.
    ENDIF.
  ENDMETHOD.

  METHOD save.
    mo_grid->save_variant( EXPORTING i_dialog = abap_false
                           IMPORTING e_exit   = DATA(lv_exit) ).
    mo_grid->get_variant( IMPORTING es_variant = DATA(ls_variant)
                                    e_save     = DATA(lv_save) ).
    NEW cl_alv_variant( )->get_variant_info_from_db(
      EXPORTING
        is_variant = ls_variant
      IMPORTING
        et_sort    = DATA(lt_sort) ).
    gv_state = |{ ls_variant-variant } saved with { lines( lt_sort ) } sorts, mode { lv_save }, cancelled: '{ lv_exit }'|.
  ENDMETHOD.

  METHOD ask.
    mo_grid->set_variant( is_variant = VALUE #( report = 'ZGG_EX_240' )
                          i_save     = 'A' ).
    mo_grid->save_variant( ).
  ENDMETHOD.

  METHOD delta.
    mo_grid->set_delta_cells( VALUE #( ( row_id = 1 fieldname = 'QUANTITY' value = '1000' ) ) ).
    mo_grid->set_delta_cells( it_delta_cells  = VALUE #( ( row_id = 2 fieldname = 'QUANTITY' value = '2000' ) )
                              i_frontend_only = abap_true ).
    mo_grid->set_delta_cells( it_delta_cells = VALUE #( ( row_id = 3 fieldname = 'QUANTITY' value = '3000' ) )
                              i_modified     = abap_true ).
    gv_state = |Table: { mt_sale[ 1 ]-quantity }, { mt_sale[ 2 ]-quantity }, { mt_sale[ 3 ]-quantity }|.
  ENDMETHOD.

  METHOD check.
    mo_grid->check_changed_data( IMPORTING e_valid = DATA(lv_valid) ).
    mo_grid->refresh_table_display( ).
    gv_state = |{ gv_state }, valid: { lv_valid }, table: { mt_sale[ 2 ]-quantity }, { mt_sale[ 3 ]-quantity }|.
  ENDMETHOD.

  METHOD cells.
    mo_grid->set_selected_cells_id( VALUE #( ( row_id = 1 col_id = 2 ) ( row_id = 2 col_id = 5 ) ) ).
    mo_grid->get_selected_cells( IMPORTING et_cell = DATA(lt_cells) ).
    mo_grid->get_selected_cells_id( IMPORTING et_cells = DATA(lt_ids) ).
    gv_state = |{ lt_cells[ 1 ]-col_id-fieldname } and { lt_cells[ 2 ]-col_id-fieldname }, columns { lt_ids[ 1 ]-col_id } and { lt_ids[ 2 ]-col_id }|.
  ENDMETHOD.

  METHOD scroll.
    mo_grid->set_scroll_info_via_id( is_row_info = VALUE #( index = 20 )
                                     is_col_info = VALUE #( fieldname = 'REGION' ) ).
    gv_state = 'Row 20 on top'.
  ENDMETHOD.

  METHOD where.
    mo_grid->get_scroll_info_via_id( IMPORTING es_row_no   = DATA(ls_row_no)
                                               es_row_info = DATA(ls_row)
                                               es_col_info = DATA(ls_column) ).
    gv_state = |First row { ls_row_no-row_id }, column '{ ls_column-fieldname }'|.
  ENDMETHOD.

  METHOD pick.
    mo_grid->set_current_cell_via_id( is_row_id    = VALUE #( index = 2 )
                                      is_column_id = VALUE #( fieldname = 'CITY' ) ).
    mo_grid->select_text_in_curr_cell( ).
    gv_state = 'Text of the cell is marked'.
  ENDMETHOD.

  METHOD frame.
    mo_grid->set_3d_border( 1 ).
    gv_state = 'With a frame'.
  ENDMETHOD.

  METHOD show.
    DATA lv_text TYPE c LENGTH 20.
    DATA(ls_fieldcat) = VALUE lvc_s_fcat( fieldname = 'AMOUNT' decimals_o = '1' ).
    DATA(lv_amount) = CONV ty_sale-amount( '-1234.56' ).

    cl_gui_alv_grid=>cell_display(
      EXPORTING
        is_data     = mt_sale[ 1 ]
        i_int_value = lv_amount
      IMPORTING
        e_ext_value = lv_text
      CHANGING
        cs_fieldcat = ls_fieldcat ).
    gv_state = |{ lv_text } of type { ls_fieldcat-inttype }|.
  ENDMETHOD.
ENDCLASS.

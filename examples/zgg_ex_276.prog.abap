REPORT zgg_ex_276.

* The grid is a local class of the program that inherits from CL_GUI_ALV_GRID
* and adds what the program needs. The price rules are a class hierarchy.
TYPES: BEGIN OF ty_order,
         vbeln    TYPE c LENGTH 10,
         value    TYPE i,
         rowcolor TYPE c LENGTH 4,
       END OF ty_order.
TYPES ty_orders TYPE STANDARD TABLE OF ty_order WITH DEFAULT KEY.

CLASS lcl_order_grid DEFINITION INHERITING FROM cl_gui_alv_grid.
  PUBLIC SECTION.
    METHODS load.
    METHODS mark_largest.
    METHODS picked FOR EVENT double_click OF cl_gui_alv_grid
      IMPORTING e_row.

  PRIVATE SECTION.
    DATA mt_orders TYPE ty_orders.
ENDCLASS.

CLASS lcl_rule DEFINITION ABSTRACT.
  PUBLIC SECTION.
    CLASS-DATA gv_rules TYPE i.
    CLASS-METHODS count
      RETURNING VALUE(rv_text) TYPE string.
    METHODS constructor
      IMPORTING iv_name TYPE string.
    METHODS price ABSTRACT
      IMPORTING iv_value        TYPE i
      RETURNING VALUE(rv_price) TYPE i.
    METHODS describe
      RETURNING VALUE(rv_text) TYPE string.

  PROTECTED SECTION.
    DATA mv_name TYPE string.
ENDCLASS.

CLASS lcl_list_price DEFINITION INHERITING FROM lcl_rule.
  PUBLIC SECTION.
    METHODS price REDEFINITION.
ENDCLASS.

CLASS lcl_discount DEFINITION INHERITING FROM lcl_list_price.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING iv_percent TYPE i.
    METHODS price REDEFINITION.
    METHODS describe REDEFINITION.

  PRIVATE SECTION.
    DATA mv_percent TYPE i.
ENDCLASS.

CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS load.
    METHODS mark.
    METHODS prices.
    METHODS count.

  PRIVATE SECTION.
    DATA mo_grid TYPE REF TO lcl_order_grid.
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
    WHEN 'LOAD'.
      go_model->load( ).
    WHEN 'MARK'.
      go_model->mark( ).
    WHEN 'PRICES'.
      go_model->prices( ).
    WHEN 'COUNT'.
      go_model->count( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_order_grid IMPLEMENTATION.
  METHOD load.
    mt_orders = VALUE #( ( vbeln = '4711' value = 100 ) ( vbeln = '4712' value = 300 ) ( vbeln = '4713' value = 200 ) ).
    DATA(lt_fields) = VALUE lvc_t_fcat( ( fieldname = 'VBELN' coltext = 'Order' outputlen = 12 )
                                        ( fieldname = 'VALUE' coltext = 'Value' outputlen = 10 ) ).
    set_table_for_first_display(
      EXPORTING
        is_layout       = VALUE lvc_s_layo( info_fname = 'ROWCOLOR' )
      CHANGING
        it_outtab       = mt_orders
        it_fieldcatalog = lt_fields ).
    SET HANDLER picked FOR me.
    gv_state = |{ lines( mt_orders ) } orders|.
  ENDMETHOD.

  METHOD mark_largest.
    DATA lv_largest TYPE i.

    LOOP AT mt_orders INTO DATA(ls_order).
      IF ls_order-value > lv_largest.
        lv_largest = ls_order-value.
      ENDIF.
    ENDLOOP.
    LOOP AT mt_orders ASSIGNING FIELD-SYMBOL(<ls_order>).
      <ls_order>-rowcolor = COND #( WHEN <ls_order>-value = lv_largest THEN 'C510' ).
    ENDLOOP.
    refresh_table_display( ).
    gv_state = |The largest is { lv_largest }|.
  ENDMETHOD.

  METHOD picked.
    READ TABLE mt_orders INDEX e_row-index INTO DATA(ls_order).
    gv_state = |Order { ls_order-vbeln }|.
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_rule IMPLEMENTATION.
  METHOD constructor.
    mv_name = iv_name.
    gv_rules = gv_rules + 1.
  ENDMETHOD.

  METHOD count.
    rv_text = |{ gv_rules } rules|.
  ENDMETHOD.

  METHOD describe.
    rv_text = |{ mv_name }: { price( 200 ) }|.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_list_price IMPLEMENTATION.
  METHOD price.
    rv_price = iv_value.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_discount IMPLEMENTATION.
  METHOD constructor.
    super->constructor( `Discount` ).
    mv_percent = iv_percent.
  ENDMETHOD.

  METHOD price.
    rv_price = super->price( iv_value ) * ( 100 - mv_percent ) / 100.
  ENDMETHOD.

  METHOD describe.
    rv_text = |{ super->describe( ) } ({ mv_percent } off)|.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    gv_state = 'Ready'.
  ENDMETHOD.

  METHOD load.
    mo_grid->load( ).
  ENDMETHOD.

  METHOD mark.
    mo_grid->mark_largest( ).
  ENDMETHOD.

  METHOD prices.
    DATA lt_rules TYPE STANDARD TABLE OF REF TO lcl_rule WITH DEFAULT KEY.

    lcl_rule=>gv_rules = 0.
    APPEND NEW lcl_list_price( `List` ) TO lt_rules.
    APPEND NEW lcl_discount( 10 ) TO lt_rules.
    DATA(lv_text) = ``.
    LOOP AT lt_rules INTO DATA(lo_rule).
      lv_text = |{ lv_text }{ lo_rule->describe( ) }; |.
    ENDLOOP.
    gv_state = lv_text.
  ENDMETHOD.

  METHOD count.
    gv_state = lcl_discount=>count( ).
  ENDMETHOD.
ENDCLASS.

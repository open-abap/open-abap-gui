REPORT zgg_ex_225.

* The standard functions of the tree's toolbar: totals of the marked columns,
* layouts and printing. The second tree leaves some of them out.
TYPES: BEGIN OF ty_flight,
         carrier  TYPE c LENGTH 2,
         price    TYPE p LENGTH 8 DECIMALS 2,
         seats    TYPE i,
         occupied TYPE i,
       END OF ty_flight.

CLASS lcl_tree DEFINITION.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        excluding TYPE ui_functions OPTIONAL.
    METHODS fill.
    METHODS free.
    METHODS columns
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    DATA mo_container TYPE REF TO cl_gui_custom_container.
    DATA mo_tree TYPE REF TO cl_gui_alv_tree.
    DATA mt_outtab TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.

    METHODS add
      IMPORTING
        parent        TYPE lvc_nkey OPTIONAL
        text          TYPE lvc_value
        flight        TYPE ty_flight OPTIONAL
      RETURNING
        VALUE(result) TYPE lvc_nkey.
ENDCLASS.

DATA go_tree TYPE REF TO lcl_tree.
DATA gv_ok_code TYPE sy-ucomm.
DATA gv_state TYPE c LENGTH 70.

START-OF-SELECTION.
  CALL SCREEN 100.

MODULE status_0100 OUTPUT.
  IF go_tree IS INITIAL.
    go_tree = NEW #( ).
    go_tree->fill( ).
  ENDIF.
ENDMODULE.

MODULE user_command_0100 INPUT.
  DATA gv_fcode TYPE sy-ucomm.
  gv_fcode = gv_ok_code.
  CLEAR gv_ok_code.
  CASE gv_fcode.
    WHEN 'COLUMNS'.
      gv_state = |Marked: { go_tree->columns( ) }|.
    WHEN 'LESS'.
      go_tree->free( ).
      go_tree = NEW #( excluding = VALUE #(
        ( cl_gui_alv_tree=>mc_fc_calculate )
        ( cl_gui_alv_tree=>mc_fc_print_back_all )
        ( cl_gui_alv_tree=>mc_fc_print_prev_all ) ) ).
      go_tree->fill( ).
      gv_state = 'Without totals'.
  ENDCASE.
ENDMODULE.

CLASS lcl_tree IMPLEMENTATION.
  METHOD constructor.
    DATA ls_header TYPE treev_hhdr.
    DATA ls_variant TYPE disvariant.
    DATA lt_fieldcat TYPE lvc_t_fcat.

    mo_container = NEW #( container_name = 'CC_MAIN' ).
    mo_tree = NEW #( parent         = mo_container
                     no_html_header = abap_true ).
    ls_header-heading = 'Month / flight'.
    ls_header-width = 30.
    ls_variant-report = sy-repid.
    lt_fieldcat = VALUE #(
      ( fieldname = 'CARRIER' coltext = 'Airline' )
      ( fieldname = 'PRICE' coltext = 'Price' )
      ( fieldname = 'SEATS' coltext = 'Capacity' do_sum = 'X' )
      ( fieldname = 'OCCUPIED' coltext = 'Occupied' ) ).
    mo_tree->set_table_for_first_display(
      EXPORTING
        is_hierarchy_header  = ls_header
        is_variant           = ls_variant
        i_save               = 'A'
        it_toolbar_excluding = excluding
      CHANGING
        it_outtab            = mt_outtab
        it_fieldcatalog      = lt_fieldcat ).
  ENDMETHOD.

  METHOD fill.
    DATA(lv_june) = add( text = 'June' ).
    add( parent = lv_june
         text   = 'LH 400'
         flight = VALUE #( carrier = 'LH' price = '899.00' seats = 380 occupied = 350 ) ).
    add( parent = lv_june
         text   = 'UA 941'
         flight = VALUE #( carrier = 'UA' price = '1101.50' seats = 300 occupied = 210 ) ).
    DATA(lv_july) = add( text = 'July' ).
    add( parent = lv_july
         text   = 'AF 10'
         flight = VALUE #( carrier = 'AF' price = '720.25' seats = 1220 occupied = 1160 ) ).
    mo_tree->update_calculations( ).
    mo_tree->frontend_update( ).
  ENDMETHOD.

  METHOD add.
    mo_tree->add_node(
      EXPORTING
        i_relat_node_key     = parent
        i_relationship       = cl_gui_column_tree=>relat_last_child
        i_node_text          = text
        is_outtab_line       = flight
      IMPORTING
        e_new_node_key       = result
      EXCEPTIONS
        relat_node_not_found = 1
        node_not_found       = 2 ).
    IF sy-subrc <> 0.
      gv_state = |{ text }: the related node does not exist|.
    ENDIF.
  ENDMETHOD.

  METHOD columns.
    DATA lt_columns TYPE STANDARD TABLE OF lvc_fname WITH DEFAULT KEY.

    mo_tree->get_selected_columns( IMPORTING et_sel_columns = lt_columns ).
    LOOP AT lt_columns INTO DATA(lv_column).
      result = |{ result } { lv_column }|.
    ENDLOOP.
    result = COND #( WHEN result IS INITIAL THEN 'none' ELSE condense( result ) ).
  ENDMETHOD.

  METHOD free.
    mo_tree->free( ).
    mo_container->free( ).
  ENDMETHOD.
ENDCLASS.

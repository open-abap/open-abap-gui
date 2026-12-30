REPORT zgg_ex_264.

* What a program sets on the parts of a SALV list can be read back, and changed
* while the list is shown: a link, a tooltip, the way of the lights.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS change_link.
    METHODS remove_tip.
    METHODS switch_led.
    METHODS read_columns.
    METHODS read_columns_list.
    METHODS read_functions.
    METHODS read_form.
    METHODS read_frames.
    METHODS read_mode.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_partner,
             light TYPE c LENGTH 1,
             name  TYPE c LENGTH 12,
             links TYPE salv_t_int4_column,
           END OF ty_partner.
    TYPES: BEGIN OF ty_item,
             name TYPE c LENGTH 12,
             item TYPE c LENGTH 10,
           END OF ty_item.
    DATA mt_partner TYPE STANDARD TABLE OF ty_partner WITH DEFAULT KEY.
    DATA mt_item TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY.
    DATA mt_tree TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.

    METHODS set_up
      RAISING
        cx_salv_error.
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
    WHEN 'LINK'.
      go_model->change_link( ).
    WHEN 'TIP'.
      go_model->remove_tip( ).
    WHEN 'LED'.
      go_model->switch_led( ).
    WHEN 'COLS'.
      go_model->read_columns( ).
    WHEN 'HELPS'.
      go_model->read_columns_list( ).
    WHEN 'FUNC'.
      go_model->read_functions( ).
    WHEN 'FORM'.
      go_model->read_form( ).
    WHEN 'FRAME'.
      go_model->read_frames( ).
    WHEN 'MODE'.
      go_model->read_mode( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_partner = VALUE #( ( light = '1' name = 'Northwind' links = VALUE #( ( columnname = 'NAME' value = 1 ) ) )
                          ( light = '3' name = 'Contoso' links = VALUE #( ( columnname = 'NAME' value = 2 ) ) ) ).
    TRY.
        set_up( ).
      CATCH cx_salv_error.
        gv_state = 'No list'.
    ENDTRY.
  ENDMETHOD.

  METHOD set_up.
    cl_salv_table=>factory(
      EXPORTING
        r_container  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
      IMPORTING
        r_salv_table = mo_alv
      CHANGING
        t_table      = mt_partner ).
    mo_alv->get_columns( )->set_exception_column( 'LIGHT' ).
    mo_alv->get_columns( )->set_hyperlink_entry_column( 'LINKS' ).
    mo_alv->get_functional_settings( )->get_hyperlinks( )->add_hyperlink( handle    = 1
                                                                          hyperlink = 'https://example.com/northwind' ).
    mo_alv->get_functional_settings( )->get_hyperlinks( )->add_hyperlink( handle    = 2
                                                                          hyperlink = 'https://example.com/contoso' ).
    mo_alv->get_functional_settings( )->get_tooltips( )->add_tooltip( type    = cl_salv_tooltip=>c_type_exception
                                                                      value   = '1'
                                                                      tooltip = 'Blocked partner' ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD change_link.
    TRY.
        DATA(lo_link) = mo_alv->get_functional_settings( )->get_hyperlinks( )->get_hyperlink( 2 ).
        DATA(lv_old) = lo_link->get_hyperlink( ).
        lo_link->set_hyperlink( 'https://example.com/moved' ).
        mo_alv->refresh( ).
        gv_state = |{ lv_old } moved|.
      CATCH cx_salv_not_found.
        gv_state = 'No link'.
    ENDTRY.
  ENDMETHOD.

  METHOD remove_tip.
    DATA(lo_tooltips) = mo_alv->get_functional_settings( )->get_tooltips( ).
    lo_tooltips->remove_tooltip( value = '1' ).
    mo_alv->refresh( ).
    gv_state = |{ lines( lo_tooltips->get( ) ) } tooltips|.
  ENDMETHOD.

  METHOD switch_led.
    DATA(lo_columns) = mo_alv->get_columns( ).
    TRY.
        lo_columns->set_exception_column( value     = 'LIGHT'
                                          condensed = xsdbool( lo_columns->is_exception_condensed( ) = abap_false ) ).
        mo_alv->refresh( ).
        gv_state = COND string( WHEN lo_columns->is_exception_condensed( ) = abap_true THEN `LEDs` ELSE `Lights` ).
      CATCH cx_salv_data_error.
        gv_state = 'No light column'.
    ENDTRY.
  ENDMETHOD.

  METHOD read_columns.
    DATA lo_column TYPE REF TO cl_salv_column_list.

    TRY.
        lo_column ?= mo_alv->get_columns( )->get_column( 'NAME' ).
        lo_column->set_f4( ).
        lo_column->set_f4_checktable( 'LFA1' ).
        lo_column->set_active_for_rep_interface( abap_true ).
        lo_column->set_dropdown_entry( 1 ).
        gv_state = |F4 { lo_column->has_f4( ) }, check table { lo_column->get_f4_checktable( ) }, interface { lo_column->is_active_for_rep_interface( ) }|.
      CATCH cx_salv_not_found.
        gv_state = 'No column'.
    ENDTRY.
  ENDMETHOD.

  METHOD read_columns_list.
    DATA(lo_columns) = mo_alv->get_columns( ).
    TRY.
        lo_columns->set_enabled_column( 'LIGHT' ).
        lo_columns->set_dropdown_entry_column( 'LINKS' ).
        gv_state = |Enabled by { lo_columns->get_enabled_column( ) }, lists by { lo_columns->get_dropdown_entry_column( ) }|.
      CATCH cx_salv_data_error.
        gv_state = 'No column'.
    ENDTRY.
  ENDMETHOD.

  METHOD read_functions.
    DATA(lo_function) = NEW cl_salv_function( ).
    lo_function->set_name( 'SHOW' ).
    lo_function->set_flavour( if_salv_c_function_position=>right_of_salv_functions ).
    lo_function->set_salv_function( abap_true ).
    gv_state = |{ lo_function->get_name( ) }, flavour { lo_function->get_flavour( ) }, standard { lo_function->get_salv_function( ) }|.
  ENDMETHOD.

  METHOD read_form.
    DATA(lo_grid) = NEW cl_salv_form_layout_grid( ).
    DATA(lo_label) = lo_grid->create_label( row    = 1
                                            column = 1
                                            text   = 'Partner' ).
    DATA(lo_text) = NEW cl_salv_form_text( text = 'Northwind' ).
    lo_grid->set_element( row       = 1
                          column    = 2
                          r_element = lo_text ).
    lo_label->set_label_for( lo_text ).
    DATA(lo_align) = NEW cl_salv_form_layout_data_grid( ).
    lo_align->set_h_align( if_salv_form_c_h_align=>right ).
    lo_text->set_layout_data( lo_align ).
    DATA(lv_same) = xsdbool( lo_text->get_layout_data( ) = lo_align ).
    gv_state = |{ lo_label->get_text( ) } names { lo_label->get_label_for( )->get_text( ) }, align { lo_align->get_h_align( ) }, { lv_same }|.
  ENDMETHOD.

  METHOD read_frames.
    DATA lo_hierarchy TYPE REF TO cl_salv_hierseq_table.
    DATA lo_tree TYPE REF TO cl_salv_tree.
    DATA lv_count TYPE i.

    DATA(lo_form) = NEW cl_salv_form_text( text = 'Partners' ).
    TRY.
        cl_salv_hierseq_table=>factory(
          EXPORTING
            t_binding_level1_level2 = VALUE #( ( master = 'NAME' slave = 'NAME' ) )
            r_container             = NEW cl_gui_custom_container( container_name = 'CC_NONE' )
          IMPORTING
            r_hierseq               = lo_hierarchy
          CHANGING
            t_table_level1          = mt_partner
            t_table_level2          = mt_item ).
        cl_salv_tree=>factory(
          EXPORTING
            r_container = NEW cl_gui_custom_container( container_name = 'CC_NONE' )
          IMPORTING
            r_salv_tree = lo_tree
          CHANGING
            t_table     = mt_tree ).
      CATCH cx_salv_error.
        gv_state = 'No lists'.
        RETURN.
    ENDTRY.
    mo_alv->set_top_of_list( lo_form ).
    mo_alv->set_top_of_list_print( lo_form ).
    mo_alv->set_end_of_list_print( lo_form ).
    lo_hierarchy->set_top_of_list( lo_form ).
    lo_hierarchy->set_top_of_list_print( lo_form ).
    lo_hierarchy->set_end_of_list_print( lo_form ).
    lo_tree->set_top_of_list( lo_form ).
    lo_tree->set_top_of_list_print( lo_form ).
    lo_tree->set_end_of_list_print( lo_form ).
    lv_count = COND i( WHEN mo_alv->get_top_of_list( ) = lo_form THEN 1 )
      + COND i( WHEN mo_alv->get_top_of_list_print( ) = lo_form THEN 1 )
      + COND i( WHEN mo_alv->get_end_of_list_print( ) = lo_form THEN 1 )
      + COND i( WHEN lo_hierarchy->get_top_of_list( ) = lo_form THEN 1 )
      + COND i( WHEN lo_hierarchy->get_top_of_list_print( ) = lo_form THEN 1 )
      + COND i( WHEN lo_hierarchy->get_end_of_list_print( ) = lo_form THEN 1 )
      + COND i( WHEN lo_tree->get_top_of_list( ) = lo_form THEN 1 )
      + COND i( WHEN lo_tree->get_top_of_list_print( ) = lo_form THEN 1 )
      + COND i( WHEN lo_tree->get_end_of_list_print( ) = lo_form THEN 1 ).
    gv_state = |{ lv_count } headers and footers|.
  ENDMETHOD.

  METHOD read_mode.
    gv_state = COND string( WHEN cl_salv_table=>is_offline( ) = abap_true THEN `In the background` ELSE `In the dialog` ).
  ENDMETHOD.
ENDCLASS.

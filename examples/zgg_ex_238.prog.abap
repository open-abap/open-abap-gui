REPORT zgg_ex_238.

* A SALV table with a layout key lets the user save layouts. The program reads
* the layouts, starts with one of them and keeps what the user changed.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS allow_layouts.
    METHODS own_only.
    METHODS list_layouts.
    METHODS current.
    METHODS sorts.
    METHODS fresh.
    METHODS restart.
    METHODS drop.
    METHODS print.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_item,
             material TYPE c LENGTH 10,
             plant    TYPE c LENGTH 4,
             stock    TYPE i,
           END OF ty_item.
    DATA mt_item TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY.
    DATA mo_container TYPE REF TO cl_gui_custom_container.
    DATA mo_alv TYPE REF TO cl_salv_table.
    DATA mo_layout TYPE REF TO cl_salv_layout.

    METHODS build.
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
    WHEN 'KEY'.
      go_model->allow_layouts( ).
    WHEN 'OWN'.
      go_model->own_only( ).
    WHEN 'LIST'.
      go_model->list_layouts( ).
    WHEN 'NOW'.
      go_model->current( ).
    WHEN 'SORT'.
      go_model->sorts( ).
    WHEN 'FRESH'.
      go_model->fresh( ).
    WHEN 'START'.
      go_model->restart( ).
    WHEN 'DROP'.
      go_model->drop( ).
    WHEN 'PRINT'.
      go_model->print( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_item = VALUE #(
      ( material = 'Pump' plant = '1000' stock = 12 )
      ( material = 'Valve' plant = '2000' stock = 3 )
      ( material = 'Hose' plant = '1000' stock = 40 ) ).
    build( ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD build.
* A new table needs a container without the old one.
    IF mo_container IS BOUND.
      mo_container->free( ).
    ENDIF.
    mo_container = NEW #( container_name = 'CC_MAIN' ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = mo_container
          IMPORTING
            r_salv_table = mo_alv
          CHANGING
            t_table      = mt_item ).
        mo_alv->get_columns( )->get_column( 'MATERIAL' )->set_medium_text( 'Material' ).
        mo_alv->get_columns( )->get_column( 'PLANT' )->set_medium_text( 'Plant' ).
        mo_alv->get_columns( )->get_column( 'STOCK' )->set_medium_text( 'Stock' ).
      CATCH cx_salv_msg cx_salv_not_found.
        gv_state = 'No table'.
    ENDTRY.
    mo_alv->get_functions( )->set_all( ).
    mo_layout = mo_alv->get_layout( ).
  ENDMETHOD.

  METHOD allow_layouts.
    mo_layout->set_key( VALUE #( report = sy-repid
                                 handle = 'MAIN' ) ).
    mo_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).
    mo_alv->refresh( ).
    gv_state = |Key { mo_layout->get_key( )-handle }, restriction { mo_layout->get_save_restriction( ) }|.
  ENDMETHOD.

  METHOD own_only.
    mo_layout->set_save_restriction( if_salv_c_layout=>restrict_user_dependant ).
    mo_alv->refresh( ).
    gv_state = |Restriction { mo_layout->get_save_restriction( ) }, { lines( mo_layout->get_layouts( ) ) } layout(s)|.
  ENDMETHOD.

  METHOD list_layouts.
    DATA lv_text TYPE string.

    LOOP AT mo_layout->get_layouts( ) INTO DATA(ls_layout).
      lv_text = |{ lv_text }{ ls_layout-layout } { ls_layout-text }; |.
    ENDLOOP.
    gv_state = |{ lv_text }default: { mo_layout->get_default_layout( )-layout }|.
  ENDMETHOD.

  METHOD current.
    gv_state = |Current layout: { mo_layout->get_current_layout( )-layout } { mo_layout->get_current_layout( )-text }|.
  ENDMETHOD.

  METHOD sorts.
    CLEAR gv_state.
    LOOP AT mo_alv->get_sorts( )->get( ) INTO DATA(ls_sort).
      gv_state = |{ gv_state }{ ls_sort-columnname } { ls_sort-r_sort->get_sequence( ) } |.
    ENDLOOP.
    gv_state = |{ lines( mo_alv->get_sorts( )->get( ) ) } sort(s) { gv_state }|.
  ENDMETHOD.

  METHOD fresh.
    mo_alv->refresh( ).
    gv_state = 'Refreshed'.
  ENDMETHOD.

  METHOD restart.
    build( ).
    mo_layout->set_key( VALUE #( report = sy-repid
                                 handle = 'MAIN' ) ).
    mo_layout->set_save_restriction( ).
    mo_layout->set_default( abap_false ).
    mo_layout->set_initial_layout( '/STOCK' ).
    mo_alv->display( ).
    gv_state = |Starts with { mo_layout->get_initial_layout( ) }, default { COND #( WHEN mo_layout->has_default( ) = abap_true THEN `on` ELSE `off` ) }|.
  ENDMETHOD.

  METHOD drop.
    LOOP AT cl_salv_layout_service=>get_layouts( mo_layout->get_key( ) ) INTO DATA(ls_layout).
      cl_salv_layout_service=>delete_layout( report_name = sy-repid
                                             handle      = 'MAIN'
                                             layout_name = ls_layout-layout ).
    ENDLOOP.
    gv_state = |{ lines( mo_layout->get_layouts( ) ) } layout(s) left|.
  ENDMETHOD.

  METHOD print.
    DATA lo_print TYPE REF TO cl_salv_print.

    lo_print = mo_alv->get_print( ).
    lo_print->set_column_optimization( abap_true ).
    lo_print->set_coverpage_on( abap_true ).
    lo_print->set_listinfo_on( abap_false ).
    lo_print->set_print_parameters_enabled( abap_true ).
    lo_print->set_selectioninfo_on( sy-repid ).
    gv_state = |Optimized: { lo_print->is_column_optimization( ) }, cover: { lo_print->is_coverpage_on( ) }, selections: {
               lo_print->is_selectioninfo_on( ) }, print only: { COND #( WHEN lo_print->is_print_only( ) = abap_true THEN `yes` ELSE `no` ) }|.
  ENDMETHOD.
ENDCLASS.

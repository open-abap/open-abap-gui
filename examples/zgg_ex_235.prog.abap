REPORT zgg_ex_235.

* Which functions the toolbar of a SALV table offers: all of them, the default
* set, groups or single ones, and the ones of the program.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS every.
    METHODS defaults.
    METHODS single.
    METHODS groups.
    METHODS views.
    METHODS nothing.
    METHODS hide.
    METHODS lock.
    METHODS own_functions.
    METHODS drop.
    METHODS list_names.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_stock,
             plant    TYPE c LENGTH 4,
             material TYPE c LENGTH 12,
             quantity TYPE i,
           END OF ty_stock.
    DATA mt_stock TYPE STANDARD TABLE OF ty_stock WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.
    DATA mo_functions TYPE REF TO cl_salv_functions_list.

    METHODS show.
    METHODS on_function
      FOR EVENT added_function OF cl_salv_events_table
      IMPORTING e_salv_function.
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
    WHEN 'ALL'.
      go_model->every( ).
    WHEN 'DEFAULT'.
      go_model->defaults( ).
    WHEN 'SINGLE'.
      go_model->single( ).
    WHEN 'GROUPS'.
      go_model->groups( ).
    WHEN 'VIEWS'.
      go_model->views( ).
    WHEN 'OFF'.
      go_model->nothing( ).
    WHEN 'HIDE'.
      go_model->hide( ).
    WHEN 'LOCK'.
      go_model->lock( ).
    WHEN 'OWN'.
      go_model->own_functions( ).
    WHEN 'DROP'.
      go_model->drop( ).
    WHEN 'LIST'.
      go_model->list_names( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_stock = VALUE #(
      ( plant = '1000' material = 'Pump' quantity = 12 )
      ( plant = '1000' material = 'Valve' quantity = 140 )
      ( plant = '2000' material = 'Pump' quantity = 7 ) ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
          IMPORTING
            r_salv_table = mo_alv
          CHANGING
            t_table      = mt_stock ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.
    mo_functions = mo_alv->get_functions( ).
    SET HANDLER on_function FOR mo_alv->get_event( ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD every.
    mo_functions->set_all( ).
    show( ).
  ENDMETHOD.

  METHOD defaults.
    mo_functions->set_all( abap_false ).
    mo_functions->set_default( ).
    show( ).
  ENDMETHOD.

  METHOD nothing.
    mo_functions->set_all( abap_false ).
    show( ).
  ENDMETHOD.

  METHOD single.
    mo_functions->set_all( abap_false ).
    mo_functions->set_detail( ).
    mo_functions->set_sort_asc( ).
    mo_functions->set_find( ).
    mo_functions->set_filter( ).
    mo_functions->set_aggregation_total( ).
    mo_functions->set_print( ).
    mo_functions->set_export_localfile( ).
    mo_functions->set_layout_change( ).
    show( ).
  ENDMETHOD.

  METHOD groups.
    mo_functions->set_all( abap_false ).
    mo_functions->set_group_sort( ).
    mo_functions->set_group_filter( ).
    mo_functions->set_group_aggregation( ).
    mo_functions->set_group_subtotal( ).
    mo_functions->set_group_export( ).
    mo_functions->set_group_layout( ).
    show( ).
  ENDMETHOD.

  METHOD views.
    mo_functions->set_all( abap_false ).
    mo_functions->set_group_view( ).
    show( ).
  ENDMETHOD.

  METHOD hide.
    TRY.
        mo_functions->set_function( name    = if_salv_c_function=>sort_desc
                                    boolean = abap_false ).
        mo_alv->refresh( ).
        gv_state = |Descending: { mo_functions->is_visible( if_salv_c_function=>sort_desc )
                   }, still an item: { mo_functions->is_item( if_salv_c_function=>sort_desc ) }|.
      CATCH cx_salv_not_found cx_salv_wrong_call.
        gv_state = 'No descending sort to hide'.
    ENDTRY.
  ENDMETHOD.

  METHOD lock.
    TRY.
        mo_functions->enable_function( name    = if_salv_c_function=>find
                                       boolean = abap_false ).
        mo_functions->enable_function( name    = 'ZORDER'
                                       boolean = abap_false ).
        mo_alv->refresh( ).
        gv_state = |Find visible: { mo_functions->is_visible( if_salv_c_function=>find )
                   }, enabled: { COND #( WHEN mo_functions->is_enabled( if_salv_c_function=>find ) = abap_true THEN 'yes' ELSE 'no' ) }|.
      CATCH cx_salv_not_found cx_salv_wrong_call.
        mo_alv->refresh( ).
        gv_state = 'A function is missing'.
    ENDTRY.
  ENDMETHOD.

  METHOD own_functions.
    TRY.
        mo_functions->add_function( name     = 'ZORDER'
                                    icon     = '@7K@'
                                    text     = 'Order'
                                    tooltip  = 'Order more'
                                    position = if_salv_c_function_position=>right_of_salv_functions ).
        mo_functions->add_function( name     = 'ZHOME'
                                    text     = 'Home'
                                    tooltip  = 'First plant'
                                    position = if_salv_c_function_position=>left_of_salv_functions ).
        show( ).
      CATCH cx_salv_existing cx_salv_wrong_call.
        gv_state = 'The functions are there already'.
    ENDTRY.
  ENDMETHOD.

  METHOD drop.
    DATA lo_function TYPE REF TO cl_salv_function.

    TRY.
        lo_function = mo_functions->get_function( 'ZORDER' ).
        gv_state = |{ lo_function->get_text( ) } ({ lo_function->get_tooltip( ) }) is gone|.
        mo_functions->remove_function( 'ZORDER' ).
        mo_alv->refresh( ).
      CATCH cx_salv_not_found cx_salv_object_not_found cx_salv_wrong_call.
        gv_state = 'Nothing to drop'.
    ENDTRY.
  ENDMETHOD.

  METHOD list_names.
    DATA lv_own TYPE i.
    DATA lv_generic TYPE i.

    LOOP AT mo_functions->get_functions( ) INTO DATA(ls_function).
      IF ls_function-r_function->get_salv_function( ) = abap_true.
        lv_generic = lv_generic + 1.
      ELSE.
        lv_own = lv_own + 1.
      ENDIF.
    ENDLOOP.
    gv_state = |{ lv_generic } generic, { lv_own } own; { if_salv_c_function=>sort_asc } generic: {
               mo_functions->is_salv_function( if_salv_c_function=>sort_asc ) }|.
  ENDMETHOD.

  METHOD show.
    mo_alv->refresh( ).
    CASE mo_functions->get_flavour( ).
      WHEN if_salv_c_flavour=>all.
        gv_state = 'All functions'.
      WHEN if_salv_c_flavour=>default.
        gv_state = 'Default functions'.
      WHEN if_salv_c_flavour=>group.
        gv_state = 'Groups of functions'.
      WHEN if_salv_c_flavour=>single.
        gv_state = 'Single functions'.
      WHEN OTHERS.
        gv_state = 'No generic functions'.
    ENDCASE.
  ENDMETHOD.

  METHOD on_function.
    gv_state = |{ e_salv_function } pressed|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.
ENDCLASS.

REPORT zgg_ex_266.

* The grid offers its standard functions in the context menu. The program adds
* its own, or fills the menu from a GUI status or from another menu.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS add.
    METHODS status.
    METHODS merge.
    METHODS missing.
    METHODS empty.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_order,
             order  TYPE n LENGTH 6,
             name   TYPE c LENGTH 20,
             amount TYPE i,
           END OF ty_order.

    DATA mt_order TYPE STANDARD TABLE OF ty_order WITH EMPTY KEY.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mv_mode TYPE string.

    METHODS load
      IMPORTING
        status TYPE cua_status
        menu   TYPE REF TO cl_ctmenu.

    METHODS fill_merged
      IMPORTING
        menu TYPE REF TO cl_ctmenu.

    METHODS on_context FOR EVENT context_menu_request OF cl_gui_alv_grid
      IMPORTING e_object.
    METHODS on_command FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.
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
    WHEN 'ADD'.
      go_model->add( ).
    WHEN 'STATUS'.
      go_model->status( ).
    WHEN 'MERGE'.
      go_model->merge( ).
    WHEN 'MISSING'.
      go_model->missing( ).
    WHEN 'EMPTY'.
      go_model->empty( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_fields TYPE lvc_t_fcat.

    mt_order = VALUE #( ( order = '000010' name = 'Northwind' amount = 300 )
                        ( order = '000020' name = 'Contoso' amount = 100 )
                        ( order = '000030' name = 'Fabrikam' amount = 200 ) ).
    lt_fields = VALUE #( ( fieldname = 'ORDER' coltext = 'Order' key = 'X' outputlen = 10 )
                         ( fieldname = 'NAME' coltext = 'Customer' outputlen = 20 )
                         ( fieldname = 'AMOUNT' coltext = 'Amount' outputlen = 12 ) ).
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    SET HANDLER on_context FOR mo_grid.
    SET HANDLER on_command FOR mo_grid.
    mo_grid->set_table_for_first_display(
      CHANGING
        it_outtab       = mt_order
        it_fieldcatalog = lt_fields ).
    add( ).
  ENDMETHOD.

  METHOD add.
    mv_mode = 'ADD'.
    gv_state = 'Standard menu with an own function'.
  ENDMETHOD.

  METHOD status.
    mv_mode = 'STATUS'.
    gv_state = 'Menu of the status CONTEXT'.
  ENDMETHOD.

  METHOD merge.
    mv_mode = 'MERGE'.
    gv_state = 'Menu merged from another one'.
  ENDMETHOD.

  METHOD missing.
    mv_mode = 'MISSING'.
    gv_state = 'Menu of an unknown status'.
  ENDMETHOD.

  METHOD empty.
    mv_mode = 'EMPTY'.
    gv_state = 'No menu'.
  ENDMETHOD.

  METHOD load.
    DATA lt_disabled TYPE ui_functions.

    APPEND 'CANCEL' TO lt_disabled.
    cl_ctmenu=>load_gui_status(
      EXPORTING
        program    = sy-repid
        status     = status
        menu       = menu
        disable    = lt_disabled
      EXCEPTIONS
        read_error = 1 ).
    IF sy-subrc <> 0.
      MESSAGE |Status { status } does not exist| TYPE 'S'.
    ENDIF.
  ENDMETHOD.

  METHOD fill_merged.
    DATA lt_functions TYPE ui_functions.

    DATA(lo_more) = NEW cl_ctmenu( ).
    lo_more->add_function( fcode  = 'NOTE'
                           text   = 'Write note'
                           hidden = abap_true ).
    lo_more->add_function( fcode    = 'LABEL'
                           text     = 'Print label'
                           disabled = abap_true ).
    lo_more->add_function( fcode = 'TRACE'
                           text  = 'Trace' ).
    lt_functions = VALUE #( ( 'NOTE' ) ).
    lo_more->show_functions( lt_functions ).
    lt_functions = VALUE #( ( 'LABEL' ) ).
    lo_more->enable_functions( lt_functions ).
    lt_functions = VALUE #( ( 'TRACE' ) ).
    lo_more->hide_functions( lt_functions ).
    menu->add_function( fcode = 'OPEN'
                        text  = 'Open order' ).
    menu->add_separator( ).
    menu->add_menu( lo_more ).
  ENDMETHOD.

  METHOD on_context.
    CASE mv_mode.
      WHEN 'ADD'.
        e_object->add_separator( ).
        e_object->add_function( fcode = 'OPEN'
                                text  = 'Open order' ).
      WHEN 'STATUS'.
        e_object->clear( ).
        load( status = 'CONTEXT'
              menu   = e_object ).
      WHEN 'MERGE'.
        e_object->clear( ).
        fill_merged( e_object ).
      WHEN 'MISSING'.
        e_object->clear( ).
        load( status = 'UNKNOWN'
              menu   = e_object ).
      WHEN 'EMPTY'.
        e_object->clear( ).
    ENDCASE.
  ENDMETHOD.

  METHOD on_command.
    mo_grid->get_current_cell( IMPORTING e_row = DATA(lv_row) ).
    READ TABLE mt_order INTO DATA(ls_order) INDEX lv_row.
    gv_state = |{ e_ucomm } for { ls_order-name }|.
    cl_gui_cfw=>set_new_ok_code( 'REFRESH' ).
  ENDMETHOD.
ENDCLASS.

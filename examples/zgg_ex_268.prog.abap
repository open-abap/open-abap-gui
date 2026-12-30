REPORT zgg_ex_268.

* The columns of the list are known at runtime only: the program makes the table
* from the field catalog and fills it through field symbols.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS short.
    METHODS long.
    METHODS lock.
    METHODS read.
    METHODS none.

  PRIVATE SECTION.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mr_table TYPE REF TO data.
    DATA mt_fields TYPE lvc_t_fcat.

    METHODS catalog
      IMPORTING
        quarters TYPE i.

    METHODS fill
      IMPORTING
        style_field TYPE lvc_fname.

    METHODS lock_first
      IMPORTING
        style_field TYPE lvc_fname
      CHANGING
        row         TYPE any.

    METHODS display
      IMPORTING
        style_field TYPE lvc_fname OPTIONAL.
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
    WHEN 'SHORT'.
      go_model->short( ).
    WHEN 'LONG'.
      go_model->long( ).
    WHEN 'LOCK'.
      go_model->lock( ).
    WHEN 'READ'.
      go_model->read( ).
    WHEN 'NONE'.
      go_model->none( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    short( ).
  ENDMETHOD.

  METHOD catalog.
    mt_fields = VALUE #( ( fieldname = 'PLANT' inttype = 'C' intlen = 4 outputlen = 8 coltext = 'Plant' key = 'X' )
                         ( fieldname = 'NUMBER' datatype = 'NUMC' intlen = 5 outputlen = 8 lzero = 'X' coltext = 'Number' )
                         ( fieldname = 'SINCE' datatype = 'DATS' outputlen = 12 coltext = 'Since' ) ).
    DO quarters TIMES.
      APPEND VALUE #( fieldname = |Q{ sy-index }|
                      datatype  = 'DEC'
                      inttype   = 'P'
                      intlen    = 8
                      decimals  = 2
                      outputlen = 14
                      do_sum    = 'X'
                      coltext   = |Quarter { sy-index }| ) TO mt_fields.
    ENDDO.
  ENDMETHOD.

  METHOD fill.
    FIELD-SYMBOLS <table> TYPE STANDARD TABLE.

    ASSIGN mr_table->* TO <table>.
    DO 3 TIMES.
      DATA(lv_row) = sy-index.
      APPEND INITIAL LINE TO <table> ASSIGNING FIELD-SYMBOL(<row>).
      LOOP AT mt_fields INTO DATA(ls_field).
        ASSIGN COMPONENT ls_field-fieldname OF STRUCTURE <row> TO FIELD-SYMBOL(<value>).
        CASE ls_field-fieldname.
          WHEN 'PLANT'.
            <value> = lv_row * 1000.
            CONDENSE <value>.
          WHEN 'NUMBER'.
            <value> = lv_row.
          WHEN 'SINCE'.
            <value> = |20240{ lv_row }01|.
          WHEN OTHERS.
            <value> = lv_row * 100 + sy-tabix.
        ENDCASE.
      ENDLOOP.
      IF style_field IS NOT INITIAL AND lv_row = 1.
        lock_first(
          EXPORTING
            style_field = style_field
          CHANGING
            row         = <row> ).
      ENDIF.
    ENDDO.
  ENDMETHOD.

  METHOD lock_first.
    FIELD-SYMBOLS <styles> TYPE lvc_t_styl.

    ASSIGN COMPONENT style_field OF STRUCTURE row TO <styles>.
    INSERT VALUE #( fieldname = 'Q1'
                    style     = cl_gui_alv_grid=>mc_style_disabled ) INTO TABLE <styles>.
  ENDMETHOD.

  METHOD display.
    FIELD-SYMBOLS <table> TYPE STANDARD TABLE.

    fill( style_field ).
    ASSIGN mr_table->* TO <table>.
    mo_grid->set_table_for_first_display(
      EXPORTING
        is_layout       = VALUE #( stylefname = style_field )
      CHANGING
        it_outtab       = <table>
        it_fieldcatalog = mt_fields ).
  ENDMETHOD.

  METHOD short.
    catalog( 2 ).
    cl_alv_table_create=>create_dynamic_table(
      EXPORTING
        it_fieldcatalog = mt_fields
      IMPORTING
        ep_table        = mr_table ).
    display( ).
    gv_state = |{ lines( mt_fields ) } columns|.
  ENDMETHOD.

  METHOD long.
    catalog( 4 ).
    cl_alv_table_create=>create_dynamic_table(
      EXPORTING
        it_fieldcatalog = mt_fields
      IMPORTING
        ep_table        = mr_table ).
    display( ).
    gv_state = |{ lines( mt_fields ) } columns|.
  ENDMETHOD.

  METHOD lock.
    DATA lv_style TYPE lvc_fname.

    catalog( 1 ).
    mt_fields[ fieldname = 'Q1' ]-edit = 'X'.
    cl_alv_table_create=>create_dynamic_table(
      EXPORTING
        i_style_table   = 'X'
        it_fieldcatalog = mt_fields
      IMPORTING
        ep_table        = mr_table
        e_style_fname   = lv_style ).
    display( lv_style ).
    gv_state = 'The first quarter of plant 1000 is locked'.
  ENDMETHOD.

  METHOD read.
    FIELD-SYMBOLS <table> TYPE STANDARD TABLE.
    DATA lv_sum TYPE p LENGTH 8 DECIMALS 2.

    mo_grid->check_changed_data( ).
    ASSIGN mr_table->* TO <table>.
    LOOP AT <table> ASSIGNING FIELD-SYMBOL(<row>).
      ASSIGN COMPONENT 'Q1' OF STRUCTURE <row> TO FIELD-SYMBOL(<value>).
      lv_sum = lv_sum + <value>.
    ENDLOOP.
    gv_state = |Quarter 1: { lv_sum }|.
  ENDMETHOD.

  METHOD none.
    DATA lr_table TYPE REF TO data.
    DATA lt_fields TYPE lvc_t_fcat.

    cl_alv_table_create=>create_dynamic_table(
      EXPORTING
        it_fieldcatalog = lt_fields
      IMPORTING
        ep_table        = lr_table ).
    gv_state = COND string( WHEN lr_table IS BOUND THEN `A table` ELSE `No table without columns` ).
  ENDMETHOD.
ENDCLASS.

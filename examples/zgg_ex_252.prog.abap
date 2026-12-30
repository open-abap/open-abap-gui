REPORT zgg_ex_252.

* Special groups sort the columns the user can add into parts of their own, and
* a list can be written as a workbook without being saved by the user.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS workbook.
    METHODS excel_xml.
    METHODS read.
    METHODS unlink.
    METHODS mark_cells.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_flight,
             carrier TYPE c LENGTH 2,
             city    TYPE c LENGTH 12,
             seats   TYPE i,
             price   TYPE p LENGTH 8 DECIMALS 2,
             plane   TYPE c LENGTH 10,
             gate    TYPE c LENGTH 4,
           END OF ty_flight.
    DATA mt_flight TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
    DATA mo_salv TYPE REF TO cl_salv_table.

    METHODS column
      IMPORTING
        name          TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE REF TO cl_salv_column_table.

    METHODS download
      IMPORTING
        name TYPE string
        type TYPE salv_bs_constant.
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
    WHEN 'XLSX'.
      go_model->workbook( ).
    WHEN 'EXML'.
      go_model->excel_xml( ).
    WHEN 'READ'.
      go_model->read( ).
    WHEN 'UNLINK'.
      go_model->unlink( ).
    WHEN 'CELLS'.
      go_model->mark_cells( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_flight = VALUE #( ( carrier = 'SK' city = 'Oslo & Moss' seats = 120 price = '99.50' plane = 'B737' gate = 'B2' )
                         ( carrier = 'LH' city = 'Berlin' seats = 180 price = '150.00' plane = 'A320' gate = 'A1' ) ).
    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = NEW cl_gui_custom_container( container_name = 'CC_MAIN' )
          IMPORTING
            r_salv_table = mo_salv
          CHANGING
            t_table      = mt_flight ).
        mo_salv->get_functions( )->set_all( ).
        mo_salv->get_layout( )->set_key( VALUE #( report = 'ZGG_EX_252' ) ).
        DATA(lo_groups) = mo_salv->get_functional_settings( )->get_specific_groups( ).
        lo_groups->add_specific_group( id   = 'PLAN'
                                       text = 'Aircraft' ).
        lo_groups->add_specific_group( id   = 'AIRP'
                                       text = 'Airport' ).
        mo_salv->get_functional_settings( )->get_hyperlinks( )->add_hyperlink(
          handle    = 1
          hyperlink = 'https://example.com/carriers' ).
        column( 'CARRIER' )->set_long_text( 'Carrier' ).
        column( 'CARRIER' )->set_cell_type( if_salv_c_cell_type=>link ).
        column( 'CARRIER' )->set_hyperlink_entry( 1 ).
        column( 'CITY' )->set_long_text( 'City' ).
        column( 'CITY' )->set_specific_group( 'AIRP' ).
        column( 'SEATS' )->set_long_text( 'Seats' ).
        column( 'SEATS' )->set_specific_group( 'PLAN' ).
        column( 'PRICE' )->set_long_text( 'Price' ).
        column( 'PLANE' )->set_long_text( 'Plane' ).
        column( 'PLANE' )->set_specific_group( 'PLAN' ).
        column( 'PLANE' )->set_visible( abap_false ).
        column( 'GATE' )->set_long_text( 'Gate' ).
        column( 'GATE' )->set_specific_group( 'AIRP' ).
        column( 'GATE' )->set_visible( abap_false ).
        mo_salv->get_selections( )->set_selection_mode( if_salv_c_selection_mode=>cell ).
      CATCH cx_root INTO DATA(lx_error).
        gv_state = lx_error->get_text( ).
    ENDTRY.
    mo_salv->display( ).
  ENDMETHOD.

  METHOD column.
    TRY.
        result ?= mo_salv->get_columns( )->get_column( name ).
      CATCH cx_salv_not_found.
        gv_state = |No column { name }|.
    ENDTRY.
  ENDMETHOD.

  METHOD workbook.
    download( name = `flights.xlsx`
              type = if_salv_bs_xml=>c_type_xlsx ).
  ENDMETHOD.

  METHOD excel_xml.
    download( name = `flights.xml`
              type = if_salv_bs_xml=>c_type_excel_xml ).
  ENDMETHOD.

  METHOD download.
    DATA lt_content TYPE STANDARD TABLE OF xstring WITH DEFAULT KEY.
    DATA lv_length TYPE i.

    DATA(lv_content) = mo_salv->to_xml( xml_type = type ).
    APPEND lv_content TO lt_content.
    cl_gui_frontend_services=>gui_download(
      EXPORTING
        filename   = name
        filetype   = 'BIN'
      IMPORTING
        filelength = lv_length
      CHANGING
        data_tab   = lt_content
      EXCEPTIONS
        OTHERS     = 1 ).
    gv_state = COND #( WHEN sy-subrc = 0 AND lv_length = xstrlen( lv_content ) THEN |{ name } written|
                       ELSE |{ name } failed| ).
  ENDMETHOD.

  METHOD read.
    gv_state = `Shown:`.
    LOOP AT mo_salv->get_columns( )->get( ) INTO DATA(ls_column).
      IF ls_column-r_column->is_visible( ) = abap_true.
        gv_state = |{ gv_state } { ls_column-columnname }/{ column( ls_column-columnname )->get_specific_group( ) }|.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD unlink.
    TRY.
        mo_salv->get_functional_settings( )->get_hyperlinks( )->remove_hyperlink( 1 ).
        gv_state = 'Link removed'.
      CATCH cx_salv_not_found.
        gv_state = 'No such link'.
    ENDTRY.
    mo_salv->refresh( ).
  ENDMETHOD.

  METHOD mark_cells.
    DATA(lo_selections) = mo_salv->get_selections( ).
    lo_selections->set_selected_cells( VALUE #( ( row = 2 columnname = 'CITY' )
                                                ( row = 1 columnname = 'SEATS' ) ) ).
    gv_state = |{ lines( lo_selections->get_selected_cells( ) ) } cells marked|.
    mo_salv->refresh( ).
  ENDMETHOD.
ENDCLASS.

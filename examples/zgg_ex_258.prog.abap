REPORT zgg_ex_258.

* The user drags column headers to another place and their edges to another
* width. The program finds the new columns in the field catalog of the frontend.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS columns.
    METHODS refresh.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_flight,
             airline TYPE c LENGTH 3,
             flight  TYPE c LENGTH 4,
             city    TYPE c LENGTH 30,
             seats   TYPE i,
             note    TYPE c LENGTH 10,
           END OF ty_flight.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mt_flights TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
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
    WHEN 'COLUMNS'.
      go_model->columns( ).
    WHEN 'REFRESH'.
      go_model->refresh( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_fieldcat TYPE lvc_t_fcat.

    mt_flights = VALUE #( ( airline = 'LH' flight = '0400' city = 'New York John F. Kennedy' seats = 280 note = 'Direct' )
                          ( airline = 'AZ' flight = '0555' city = 'Frankfurt' seats = 120 note = 'Daily' ) ).
    lt_fieldcat = VALUE #( ( fieldname = 'AIRLINE' coltext = 'Airline' key = abap_true outputlen = 8 )
                           ( fieldname = 'FLIGHT' coltext = 'Flight' key = abap_true outputlen = 8 )
                           ( fieldname = 'CITY' coltext = 'City' outputlen = 25 )
                           ( fieldname = 'NOTE' coltext = 'Note' outputlen = 10 no_out = abap_true )
                           ( fieldname = 'SEATS' coltext = 'Seats' outputlen = 10 inttype = 'I' ) ).
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    mo_grid->set_table_for_first_display(
      EXPORTING
        is_layout       = VALUE #( no_toolbar = abap_true )
      CHANGING
        it_outtab       = mt_flights
        it_fieldcatalog = lt_fieldcat ).
  ENDMETHOD.

  METHOD columns.
    DATA lt_fieldcat TYPE lvc_t_fcat.

    CLEAR gv_state.
    mo_grid->get_frontend_fieldcatalog( IMPORTING et_fieldcatalog = lt_fieldcat ).
    LOOP AT lt_fieldcat INTO DATA(ls_fieldcat).
      gv_state = condense( |{ gv_state } { ls_fieldcat-fieldname }{ COND string( WHEN ls_fieldcat-col_opt = abap_true THEN `*` ELSE |{ CONV i( ls_fieldcat-outputlen ) }| ) }| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD refresh.
    mo_grid->refresh_table_display( ).
  ENDMETHOD.
ENDCLASS.

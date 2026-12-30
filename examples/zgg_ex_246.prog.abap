REPORT zgg_ex_246.

* SET_SCREEN_POPUP turns a SALV list into a window over the screen. It shows with
* DISPLAY; its functions are at the bottom, next to the button that goes on.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS pick.
    METHODS with_functions.
    METHODS plain.
    METHODS hierarchy.
    METHODS chosen.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_airline,
             carrid  TYPE c LENGTH 3,
             name    TYPE c LENGTH 20,
             flights TYPE i,
           END OF ty_airline.
    TYPES: BEGIN OF ty_booking,
             carrid   TYPE c LENGTH 3,
             customer TYPE c LENGTH 20,
           END OF ty_booking.
    DATA mt_airline TYPE STANDARD TABLE OF ty_airline WITH DEFAULT KEY.
    DATA mt_booking TYPE STANDARD TABLE OF ty_booking WITH DEFAULT KEY.
    DATA mo_popup TYPE REF TO cl_salv_table.

    METHODS create.
    METHODS on_double_click FOR EVENT double_click OF cl_salv_events_table
      IMPORTING row.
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
    WHEN 'PICK'.
      go_model->pick( ).
    WHEN 'ALL'.
      go_model->with_functions( ).
    WHEN 'PLAIN'.
      go_model->plain( ).
    WHEN 'HIER'.
      go_model->hierarchy( ).
    WHEN 'SHOW'.
      go_model->chosen( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    mt_airline = VALUE #( ( carrid = 'AA' name = 'American Airlines' flights = 12 )
                          ( carrid = 'LH' name = 'Lufthansa' flights = 30 )
                          ( carrid = 'SQ' name = 'Singapore Airlines' flights = 7 )
                          ( carrid = 'UA' name = 'United Airlines' flights = 21 ) ).
    mt_booking = VALUE #( ( carrid = 'AA' customer = 'Smith' )
                          ( carrid = 'LH' customer = 'Meier' )
                          ( carrid = 'LH' customer = 'Hansen' ) ).
  ENDMETHOD.

  METHOD create.
    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = mo_popup
          CHANGING
            t_table      = mt_airline ).
        mo_popup->get_columns( )->get_column( 'CARRID' )->set_medium_text( 'Airline' ).
        mo_popup->get_columns( )->get_column( 'NAME' )->set_medium_text( 'Name' ).
        mo_popup->get_columns( )->get_column( 'FLIGHTS' )->set_medium_text( 'Flights' ).
      CATCH cx_salv_msg cx_salv_not_found.
        gv_state = 'The list cannot be created'.
    ENDTRY.
    mo_popup->set_screen_popup(
      start_column = 10
      end_column   = 70
      start_line   = 3
      end_line     = 15 ).
  ENDMETHOD.

  METHOD pick.
    create( ).
    SET HANDLER on_double_click FOR mo_popup->get_event( ).
    mo_popup->get_display_settings( )->set_list_header( 'Choose with a double click' ).
    mo_popup->display( ).
    gv_state = 'Choosing'.
  ENDMETHOD.

  METHOD on_double_click.
    READ TABLE mt_airline INTO DATA(ls_airline) INDEX row.
    mo_popup->close_screen( ).
    gv_state = |{ ls_airline-name } was chosen|.
    cl_gui_cfw=>set_new_ok_code( 'EVENT' ).
  ENDMETHOD.

  METHOD with_functions.
    create( ).
    mo_popup->get_functions( )->set_all( ).
    mo_popup->get_selections( )->set_selection_mode( if_salv_c_selection_mode=>row_column ).
    mo_popup->display( ).
    gv_state = 'All functions'.
  ENDMETHOD.

  METHOD plain.
    create( ).
    mo_popup->refresh( ).
    mo_popup->display( ).
    gv_state = 'No functions'.
  ENDMETHOD.

  METHOD hierarchy.
    DATA lo_hierseq TYPE REF TO cl_salv_hierseq_table.

    TRY.
        cl_salv_hierseq_table=>factory(
          EXPORTING
            t_binding_level1_level2 = VALUE #( ( master = 'CARRID' slave = 'CARRID' ) )
          IMPORTING
            r_hierseq               = lo_hierseq
          CHANGING
            t_table_level1          = mt_airline
            t_table_level2          = mt_booking ).
        lo_hierseq->set_screen_popup(
          start_column = 5
          end_column   = 60
          start_line   = 2
          end_line     = 14 ).
        lo_hierseq->display( ).
        gv_state = |Binding of { lines( lo_hierseq->get_level( 2 )->get_binding( ) ) } field|.
      CATCH cx_salv_data_error cx_salv_not_found.
        gv_state = 'The list cannot be created'.
    ENDTRY.
  ENDMETHOD.

  METHOD chosen.
    IF mo_popup IS NOT BOUND.
      gv_state = 'No list yet'.
      RETURN.
    ENDIF.
    gv_state = |{ lines( mo_popup->get_selections( )->get_selected_rows( ) ) } rows are marked|.
  ENDMETHOD.
ENDCLASS.

REPORT zgg_ex_262.

* A SALV list on the full screen that shows a GUI status of the program: the
* functions of the ALV in it run in the list, its own functions are events.
PARAMETERS p_short AS CHECKBOX.

TYPES: BEGIN OF ty_order,
         vbeln  TYPE c LENGTH 10,
         name   TYPE c LENGTH 20,
         netwr  TYPE i,
         status TYPE c LENGTH 10,
       END OF ty_order.

CLASS lcl_orders DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS show
      IMPORTING
        iv_status TYPE csequence.

  PRIVATE SECTION.
    DATA mt_orders TYPE STANDARD TABLE OF ty_order WITH DEFAULT KEY.
    DATA mo_alv TYPE REF TO cl_salv_table.

    METHODS on_function
      FOR EVENT added_function OF cl_salv_events_table
      IMPORTING e_salv_function.
    METHODS set_status
      IMPORTING
        iv_status TYPE csequence.
    METHODS describe.
ENDCLASS.

CLASS lcl_orders IMPLEMENTATION.
  METHOD constructor.
    mt_orders = VALUE #( ( vbeln = '4711' name = 'Bakery North' netwr = 300 status = 'Open' )
                         ( vbeln = '4712' name = 'Bakery South' netwr = 100 status = 'Open' )
                         ( vbeln = '4713' name = 'City Hotel' netwr = 200 status = 'Open' ) ).
  ENDMETHOD.

  METHOD show.
    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = mo_alv
          CHANGING
            t_table      = mt_orders ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.
    IF iv_status = 'SHORT'.
      mo_alv->set_screen_status(
        report        = sy-repid
        pfstatus      = iv_status
        set_functions = mo_alv->c_functions_none ).
    ELSE.
      mo_alv->set_screen_status(
        report        = sy-repid
        pfstatus      = iv_status
        set_functions = mo_alv->c_functions_all ).
    ENDIF.
    mo_alv->get_selections( )->set_selection_mode( if_salv_c_selection_mode=>row_column ).
    SET HANDLER on_function FOR mo_alv->get_event( ).
    mo_alv->display( ).
  ENDMETHOD.

  METHOD on_function.
    CASE e_salv_function.
      WHEN 'RELEASE'.
        set_status( 'Released' ).
      WHEN 'BLOCK'.
        set_status( 'Blocked' ).
      WHEN 'INFO'.
        describe( ).
    ENDCASE.
  ENDMETHOD.

  METHOD set_status.
    DATA(lt_rows) = mo_alv->get_selections( )->get_selected_rows( ).
    IF lt_rows IS INITIAL.
      MESSAGE 'Select an order first' TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    LOOP AT lt_rows INTO DATA(lv_row).
      mt_orders[ lv_row ]-status = iv_status.
    ENDLOOP.
    mo_alv->refresh( ).
    MESSAGE |{ iv_status }: { lines( lt_rows ) }| TYPE 'S'.
  ENDMETHOD.

  METHOD describe.
    DATA lv_status TYPE c LENGTH 20.

    mo_alv->get_screen_status(
      IMPORTING
        report   = DATA(lv_report)
        pfstatus = lv_status ).
    MESSAGE |Status { lv_status }, own program: { COND string( WHEN lv_report = sy-repid THEN `yes` ELSE `no` ) }| TYPE 'S'.
  ENDMETHOD.
ENDCLASS.

DATA go_orders TYPE REF TO lcl_orders.

START-OF-SELECTION.
  go_orders = NEW #( ).
  go_orders->show( COND string( WHEN p_short = 'X' THEN `SHORT` ELSE `ORDERS` ) ).

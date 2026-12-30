REPORT zgg_ex_220.

* A CL_SALV_TREE without a container fills the screen, and its functions are
* the functions of the screen.
TYPES: BEGIN OF ty_flight,
         carrid TYPE c LENGTH 3,
         connid TYPE c LENGTH 4,
         seats  TYPE i,
         price  TYPE p LENGTH 8 DECIMALS 2,
       END OF ty_flight.

DATA gt_empty TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
DATA gt_flights TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
DATA go_tree TYPE REF TO cl_salv_tree.
DATA go_carrier TYPE REF TO cl_salv_node.
DATA gv_text TYPE lvc_value.

START-OF-SELECTION.
  gt_flights = VALUE #(
    ( carrid = 'LH' connid = '0400' seats = 180 price = '899.00' )
    ( carrid = 'LH' connid = '0402' seats = 240 price = '669.50' )
    ( carrid = 'UA' connid = '0941' seats = 210 price = '879.82' ) ).

  TRY.
      cl_salv_tree=>factory(
        IMPORTING
          r_salv_tree = go_tree
        CHANGING
          t_table     = gt_empty ).
      go_tree->get_functions( )->set_all( abap_true ).
      go_tree->get_columns( )->set_optimize( abap_true ).
      go_tree->get_columns( )->get_column( 'CARRID' )->set_technical( abap_true ).
      go_tree->get_columns( )->get_column( 'CONNID' )->set_medium_text( 'Flight' ).
      go_tree->get_columns( )->get_column( 'SEATS' )->set_medium_text( 'Seats' ).
      go_tree->get_columns( )->get_column( 'PRICE' )->set_medium_text( 'Price' ).
      go_tree->get_aggregations( )->add_aggregation( 'SEATS' ).

      LOOP AT gt_flights INTO DATA(gs_flight).
        gv_text = gs_flight-carrid.
        IF go_carrier IS NOT BOUND OR go_carrier->get_text( ) <> gv_text.
          go_carrier = go_tree->get_nodes( )->add_node(
            related_node   = ''
            relationship   = cl_gui_column_tree=>relat_last_child
            collapsed_icon = '@FN@'
            expanded_icon  = '@FO@'
            text           = gv_text ).
        ENDIF.
        gv_text = |{ gs_flight-carrid } { gs_flight-connid }|.
        go_tree->get_nodes( )->add_node(
          related_node = go_carrier->get_key( )
          relationship = cl_gui_column_tree=>relat_last_child
          data_row     = gs_flight
          text         = gv_text ).
      ENDLOOP.
      go_tree->display( ).
    CATCH cx_salv_error INTO DATA(gx_error).
      WRITE / gx_error->get_text( ).
  ENDTRY.

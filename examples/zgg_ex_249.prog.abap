REPORT zgg_ex_249.

* The window Change Layout decides which columns the user sees, in which order,
* with which totals, sorted and filtered how. A saved layout holds all of it.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS read.
    METHODS widen.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_flight,
             carrier TYPE c LENGTH 2,
             city    TYPE c LENGTH 12,
             seats   TYPE i,
             booked  TYPE i,
             plane   TYPE c LENGTH 10,
           END OF ty_flight.
    DATA mt_flight TYPE STANDARD TABLE OF ty_flight WITH DEFAULT KEY.
    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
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
    WHEN 'READ'.
      go_model->read( ).
    WHEN 'WIDE'.
      go_model->widen( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_fieldcat TYPE lvc_t_fcat.

    mt_flight = VALUE #( ( carrier = 'LH' city = 'Berlin' seats = 180 booked = 90 plane = 'A320' )
                         ( carrier = 'SK' city = 'Oslo' seats = 120 booked = 100 plane = 'B737' )
                         ( carrier = 'LH' city = 'Rome' seats = 220 booked = 210 plane = 'A321' )
                         ( carrier = 'SK' city = 'Berlin' seats = 120 booked = 60 plane = 'B737' ) ).
    lt_fieldcat = VALUE #( ( fieldname = 'CARRIER' coltext = 'Carrier' outputlen = 8 )
                           ( fieldname = 'CITY' coltext = 'City' outputlen = 14 )
                           ( fieldname = 'SEATS' coltext = 'Seats' inttype = 'I' outputlen = 8 )
                           ( fieldname = 'BOOKED' coltext = 'Booked' inttype = 'I' outputlen = 8 )
                           ( fieldname = 'PLANE' coltext = 'Plane' outputlen = 10 no_out = abap_true ) ).
    mo_grid = NEW #( i_parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    mo_grid->set_table_for_first_display(
      EXPORTING
        is_variant      = VALUE #( report = 'ZGG_EX_249' )
        i_save          = 'A'
      CHANGING
        it_outtab       = mt_flight
        it_fieldcatalog = lt_fieldcat ).
  ENDMETHOD.

  METHOD widen.
    DATA ls_layout TYPE lvc_s_layo.

    mo_grid->get_frontend_layout( IMPORTING es_layout = ls_layout ).
    ls_layout-cwidth_opt = abap_false.
    mo_grid->set_frontend_layout( ls_layout ).
    mo_grid->refresh_table_display( ).
    gv_state = 'Widths of the program'.
  ENDMETHOD.

  METHOD read.
    DATA ls_variant TYPE disvariant.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA ls_layout TYPE lvc_s_layo.

    mo_grid->get_variant( IMPORTING es_variant = ls_variant ).
    mo_grid->get_frontend_fieldcatalog( IMPORTING et_fieldcatalog = lt_fieldcat ).
    mo_grid->get_frontend_layout( IMPORTING es_layout = ls_layout ).
    gv_state = |Layout { ls_variant-variant }:|.
    LOOP AT lt_fieldcat INTO DATA(ls_fieldcat) WHERE no_out = abap_false.
      gv_state = |{ gv_state } { ls_fieldcat-fieldname }{ ls_fieldcat-do_sum }|.
    ENDLOOP.
    gv_state = |{ gv_state }, stripes "{ ls_layout-zebra }"|.
  ENDMETHOD.
ENDCLASS.

REPORT zgg_ex_254.

* A viewer gets its documents by LOAD_DATA, each under a URL, and shows one of
* them. The documents name each other by these URLs.
CLASS lcl_model DEFINITION.
  PUBLIC SECTION.
    METHODS constructor.
    METHODS home.
    METHODS back.
    METHODS forward.
    METHODS change.
    METHODS refresh.
    METHODS where.
    METHODS image.
    METHODS window.
    METHODS close.

    METHODS on_sapevent FOR EVENT sapevent OF cl_gui_html_viewer
      IMPORTING action getdata query_table.

  PRIVATE SECTION.
    TYPES ty_html_line TYPE c LENGTH 80.
    TYPES ty_html TYPE STANDARD TABLE OF ty_html_line WITH DEFAULT KEY.
    DATA mo_viewer TYPE REF TO cl_gui_html_viewer.

    METHODS load
      IMPORTING
        url     TYPE clike
        subtype TYPE clike
        lines   TYPE ty_html.

    METHODS load_image.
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
    WHEN 'HOME'.
      go_model->home( ).
    WHEN 'BACK'.
      go_model->back( ).
    WHEN 'FORW'.
      go_model->forward( ).
    WHEN 'CHANGE'.
      go_model->change( ).
    WHEN 'REFR'.
      go_model->refresh( ).
    WHEN 'URL'.
      go_model->where( ).
    WHEN 'IMG'.
      go_model->image( ).
    WHEN 'WINDOW'.
      go_model->window( ).
    WHEN 'CLOSE'.
      go_model->close( ).
  ENDCASE.
ENDMODULE.

CLASS lcl_model IMPLEMENTATION.
  METHOD constructor.
    DATA lt_events TYPE cntl_simple_events.

    mo_viewer = NEW #( parent = NEW cl_gui_custom_container( container_name = 'CC_MAIN' ) ).
    mo_viewer->set_ui_flag( cl_gui_html_viewer=>uiflag_no3dborder + cl_gui_html_viewer=>uiflag_noiemenu ).
    mo_viewer->enable_sapsso( abap_true ).
    lt_events = VALUE #( ( eventid = cl_gui_html_viewer=>m_id_sapevent appl_event = abap_true ) ).
    mo_viewer->set_registered_events( lt_events ).
    SET HANDLER on_sapevent FOR mo_viewer.
    load( url     = 'style.css'
          subtype = 'css'
          lines   = VALUE #( ( 'h1 { color: rgb(0, 100, 0); }' ) ( 'p { background-image: url(dot.gif); }' ) ) ).
    load_image( ).
    load( url     = 'start.html'
          subtype = 'html'
          lines   = VALUE #( ( '<html><head><link rel="stylesheet" href="style.css"></head><body><h1>Start' ) ( 'page</h1><p>Welcome <img src="dot.gif" alt="Dot"></p>' )
                             ( '<a href="flights.html">Flights</a> <a href="sapevent:BOOK?id=17">Book</a></body>' ) ( '</html>' ) ) ).
    load( url     = 'flights.html'
          subtype = 'html'
          lines   = VALUE #( ( '<h1>Flights</h1><a href="start.html">Start</a>' ) ) ).
    mo_viewer->show_url( 'start.html' ).
  ENDMETHOD.

  METHOD load.
    DATA(lt_lines) = lines.
    mo_viewer->load_data(
      EXPORTING
        url        = url
        subtype    = subtype
      CHANGING
        data_table = lt_lines ).
  ENDMETHOD.

  METHOD load_image.
    TYPES ty_bytes TYPE x LENGTH 32.
    DATA lt_image TYPE STANDARD TABLE OF ty_bytes WITH DEFAULT KEY.

* A green dot, 35 bytes in lines of 32.
    lt_image = VALUE #( ( CONV #( '47494638376101000100800000008000FFFFFF2C00000000010001000002024401' ) )
                        ( CONV #( '003B00' ) ) ).
    mo_viewer->load_data(
      EXPORTING
        url        = 'dot.gif'
        type       = 'image'
        subtype    = 'gif'
        size       = 35
      CHANGING
        data_table = lt_image ).
  ENDMETHOD.

  METHOD home.
    mo_viewer->show_data( 'start.html' ).
  ENDMETHOD.

  METHOD back.
    mo_viewer->go_back( ).
  ENDMETHOD.

  METHOD forward.
    mo_viewer->go_forward( ).
  ENDMETHOD.

  METHOD change.
* The viewer shows the new version when the page is loaded again.
    load( url     = 'start.html'
          subtype = 'html'
          lines   = VALUE #( ( '<h1>Second version</h1>' ) ) ).
    gv_state = 'New version loaded'.
  ENDMETHOD.

  METHOD refresh.
    mo_viewer->do_refresh( ).
  ENDMETHOD.

  METHOD where.
    DATA lv_url TYPE c LENGTH 80.

    mo_viewer->get_current_url( IMPORTING url = lv_url ).
    cl_gui_cfw=>flush( ).
    gv_state = |At "{ lv_url }"|.
  ENDMETHOD.

  METHOD image.
    mo_viewer->show_url( 'dot.gif' ).
  ENDMETHOD.

  METHOD window.
    mo_viewer->detach_url_in_browser( 'https://example.com/flights' ).
  ENDMETHOD.

  METHOD close.
    mo_viewer->close_document( ).
  ENDMETHOD.

  METHOD on_sapevent.
    gv_state = |{ action } { getdata } { VALUE #( query_table[ name = 'id' ]-value OPTIONAL ) }|.
  ENDMETHOD.
ENDCLASS.

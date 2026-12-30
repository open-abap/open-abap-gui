REPORT zgg_ex_265.

* A program without a screen of its own shows a page, an address or an XML
* document in a window; a link of the page can come back to the program.
PARAMETERS p_html RADIOBUTTON GROUP kind DEFAULT 'X'.
PARAMETERS p_xml RADIOBUTTON GROUP kind.
PARAMETERS p_size TYPE c LENGTH 2 DEFAULT 'M'.

CLASS lcl_page DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS show_html.
    CLASS-METHODS show_xml.
    CLASS-METHODS on_link
      FOR EVENT sapevent OF cl_abap_browser
      IMPORTING
        action.
    CLASS-METHODS on_closed
      FOR EVENT closed OF cl_abap_browser.
ENDCLASS.

CLASS lcl_page IMPLEMENTATION.
  METHOD show_html.
    SET HANDLER on_link.
    SET HANDLER on_closed.
    cl_abap_browser=>show_html(
      html_string = `<html><body><h1>Order 4711</h1><p>Released</p><a href="SAPEVENT:BLOCK">Block it</a></body></html>`
      title       = 'Order overview'
      size        = CONV #( p_size ) ).
  ENDMETHOD.

  METHOD show_xml.
    SET HANDLER on_closed.
    cl_abap_browser=>show_xml(
      xml_string = `<order id="4711"><status>open</status></order>`
      title      = 'Order as XML'
      size       = CONV #( p_size ) ).
  ENDMETHOD.

  METHOD on_link.
    cl_abap_browser=>show_html(
      html_string = |<html><body><h1>Order 4711</h1><p>Blocked by { action }</p></body></html>|
      title       = 'Order blocked' ).
  ENDMETHOD.

  METHOD on_closed.
    MESSAGE 'The window was closed' TYPE 'S'.
  ENDMETHOD.
ENDCLASS.

START-OF-SELECTION.
  WRITE / 'Order 4711'.
  IF p_html = 'X'.
    lcl_page=>show_html( ).
  ELSE.
    lcl_page=>show_xml( ).
  ENDIF.

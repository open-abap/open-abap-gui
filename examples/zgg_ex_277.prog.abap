REPORT zgg_ex_277.

* The list calls routines of the program by name: for its GUI status, the text
* above it, and for every function and double click of the user.
PARAMETERS p_grid RADIOBUTTON GROUP kind DEFAULT 'X'.
PARAMETERS p_event RADIOBUTTON GROUP kind.
PARAMETERS p_html RADIOBUTTON GROUP kind.

TYPES: BEGIN OF ty_order,
         vbeln  TYPE c LENGTH 10,
         name   TYPE c LENGTH 20,
         netwr  TYPE i,
         status TYPE c LENGTH 10,
       END OF ty_order.

DATA gt_orders TYPE STANDARD TABLE OF ty_order WITH DEFAULT KEY.
DATA gt_fieldcat TYPE slis_t_fieldcat_alv.
DATA gt_events TYPE slis_t_event.

START-OF-SELECTION.
  gt_orders = VALUE #( ( vbeln = '4711' name = 'Bakery North' netwr = 300 status = 'Open' )
                       ( vbeln = '4712' name = 'City Hotel' netwr = 1200 status = 'Open' )
                       ( vbeln = '4713' name = 'Bakery South' netwr = 200 status = 'Open' ) ).
  gt_fieldcat = VALUE #( ( fieldname = 'VBELN' seltext_l = 'Order' hotspot = 'X' )
                         ( fieldname = 'NAME' seltext_l = 'Customer' )
                         ( fieldname = 'NETWR' seltext_l = 'Value' )
                         ( fieldname = 'STATUS' seltext_l = 'Status' ) ).
  CASE 'X'.
    WHEN p_grid.
      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
        EXPORTING
          i_callback_program       = sy-repid
          i_callback_pf_status_set = 'SET_STATUS'
          i_callback_user_command  = 'USER_COMMAND'
          i_callback_top_of_page   = 'TOP_OF_PAGE'
          it_fieldcat              = gt_fieldcat
        TABLES
          t_outtab                 = gt_orders
        EXCEPTIONS
          program_error            = 1
          OTHERS                   = 2.
    WHEN p_event.
      CALL FUNCTION 'REUSE_ALV_EVENTS_GET'
        EXPORTING
          i_list_type = 0
        IMPORTING
          et_events   = gt_events.
      LOOP AT gt_events ASSIGNING FIELD-SYMBOL(<ls_event>) WHERE name = slis_ev_top_of_page OR name = slis_ev_end_of_list.
        <ls_event>-form = <ls_event>-name.
      ENDLOOP.
      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
        EXPORTING
          i_callback_program = sy-repid
          it_fieldcat        = gt_fieldcat
          it_events          = gt_events
        TABLES
          t_outtab           = gt_orders.
    WHEN p_html.
      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
        EXPORTING
          i_callback_program          = sy-repid
          i_callback_user_command     = 'USER_COMMAND'
          i_callback_html_top_of_page = 'HTML_TOP'
          it_fieldcat                 = gt_fieldcat
        TABLES
          t_outtab                    = gt_orders.
  ENDCASE.

FORM set_status USING rt_extab TYPE slis_t_extab.
  SET PF-STATUS 'ORDERS' EXCLUDING rt_extab.
ENDFORM.

FORM user_command USING r_ucomm LIKE sy-ucomm
                        rs_selfield TYPE slis_selfield.
  CASE r_ucomm.
    WHEN '&IC1'.
      MESSAGE |{ rs_selfield-sel_tab_field } of row { rs_selfield-tabindex }: { rs_selfield-value }| TYPE 'S'.
    WHEN 'RELEASE'.
      PERFORM release USING rs_selfield.
    WHEN 'DROP'.
      PERFORM drop USING rs_selfield.
  ENDCASE.
  rs_selfield-exit = xsdbool( r_ucomm = 'DONE' ).
ENDFORM.

FORM release USING ps_selfield TYPE slis_selfield.
  READ TABLE gt_orders INDEX ps_selfield-tabindex ASSIGNING FIELD-SYMBOL(<ls_order>).
  IF sy-subrc = 0.
    <ls_order>-status = 'Released'.
    ps_selfield-refresh = 'X'.
    ps_selfield-row_stable = 'X'.
  ENDIF.
ENDFORM.

FORM drop USING ps_selfield TYPE slis_selfield.
  DATA lv_answer TYPE c LENGTH 1.

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar      = 'Orders'
      text_question = 'Delete all orders?'
    IMPORTING
      answer        = lv_answer.
  IF lv_answer = '1'.
    CLEAR gt_orders.
    ps_selfield-refresh = 'X'.
    MESSAGE 'Deleted' TYPE 'S'.
  ELSE.
    MESSAGE 'Nothing deleted' TYPE 'S'.
  ENDIF.
ENDFORM.

FORM top_of_page.
  DATA lt_header TYPE slis_t_listheader.

  lt_header = VALUE #( ( typ = 'H' info = 'Orders of the week' )
                       ( typ = 'S' key = 'Orders' info = |{ lines( gt_orders ) }| )
                       ( typ = 'A' info = 'Double-click an order for its value' ) ).
  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary = lt_header.
ENDFORM.

FORM end_of_list.
  DATA lt_footer TYPE slis_t_listheader.

  lt_footer = VALUE #( ( typ = 'S' key = 'End' info = 'of the orders' ) ).
  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary = lt_footer.
ENDFORM.

FORM html_top USING po_document TYPE REF TO cl_dd_document.
  po_document->add_text( text      = 'Orders as a document'
                         sap_style = cl_dd_document=>heading ).
ENDFORM.

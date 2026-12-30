CLASS cl_alv_changed_data_protocol DEFINITION PUBLIC
  GLOBAL FRIENDS cl_gui_alv_grid.
  PUBLIC SECTION.
* The rows the user changed, with their new values; TABIX of a modified cell
* is the line in here.
    DATA mp_mod_rows      TYPE REF TO data.
    DATA mt_deleted_rows  TYPE lvc_t_moce.
    DATA mt_fieldcatalog  TYPE lvc_t_fcat.
    DATA mt_good_cells    TYPE lvc_t_modi.
    DATA mt_inserted_rows TYPE lvc_t_moce.
    DATA mt_mod_cells     TYPE lvc_t_modi.
    DATA mt_protocol      TYPE lvc_t_msg1.
    DATA mt_roid_front    TYPE lvc_t_roid.

    METHODS constructor
      IMPORTING
        i_container   TYPE REF TO cl_gui_container OPTIONAL
        i_calling_alv TYPE REF TO cl_gui_alv_grid OPTIONAL.

    METHODS display_protocol
      IMPORTING
        i_container        TYPE REF TO cl_gui_container OPTIONAL
        i_display_toolbar  TYPE abap_bool OPTIONAL
        i_optimize_columns TYPE abap_bool OPTIONAL
      PREFERRED PARAMETER i_container.

    METHODS refresh_protocol.

    METHODS modify_style
      IMPORTING
        i_row_id    TYPE int4
        i_fieldname TYPE lvc_fname
        i_style     TYPE xsequence.

    METHODS add_protocol_entry
      IMPORTING
        i_msgid     TYPE symsgid
        i_msgty     TYPE symsgty
        i_msgno     TYPE symsgno
        i_msgv1     TYPE any OPTIONAL
        i_msgv2     TYPE any OPTIONAL
        i_msgv3     TYPE any OPTIONAL
        i_msgv4     TYPE any OPTIONAL
        i_fieldname TYPE any
        i_row_id    TYPE int4 OPTIONAL
        i_tabix     TYPE int4 OPTIONAL.

    METHODS get_cell_value
      IMPORTING
        i_row_id    TYPE int4 OPTIONAL
        i_tabix     TYPE int4 OPTIONAL
        i_fieldname TYPE lvc_fname
      EXPORTING
        e_value     TYPE any.

    METHODS modify_cell
      IMPORTING
        i_row_id    TYPE int4 OPTIONAL
        i_tabix     TYPE int4 OPTIONAL
        i_fieldname TYPE lvc_fname OPTIONAL
        i_value     TYPE any.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_line,
             type    TYPE c LENGTH 4,
             column  TYPE c LENGTH 40,
             message TYPE c LENGTH 220,
           END OF ty_line.

    DATA mo_grid TYPE REF TO cl_gui_alv_grid.
    DATA mo_window TYPE REF TO cl_gui_dialogbox_container.
    DATA mo_log TYPE REF TO cl_gui_alv_grid.
    DATA mt_lines TYPE STANDARD TABLE OF ty_line WITH DEFAULT KEY.

* A cell is named by its row, or by the line of its row in MP_MOD_ROWS.
    METHODS row_of
      IMPORTING
        i_row_id      TYPE i
        i_tabix       TYPE i
      RETURNING
        VALUE(result) TYPE i.

* A copy of the row of the output table for MP_MOD_ROWS.
    METHODS add_mod_rows
      IMPORTING
        it_outtab TYPE REF TO data.

    METHODS mod_row_value
      IMPORTING
        i_row_id TYPE i
        i_cell   TYPE lvc_s_modi.

    METHODS has_errors
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS fill_lines.

    METHODS message_text
      IMPORTING
        is_message    TYPE lvc_s_msg1
      RETURNING
        VALUE(result) TYPE string.

    METHODS close_log.

    METHODS on_close FOR EVENT close OF cl_gui_dialogbox_container.
ENDCLASS.

CLASS cl_alv_changed_data_protocol IMPLEMENTATION.
  METHOD constructor.
    mo_grid = i_calling_alv.
    IF i_calling_alv IS BOUND.
      i_calling_alv->get_frontend_fieldcatalog( IMPORTING et_fieldcatalog = mt_fieldcatalog ).
    ENDIF.
  ENDMETHOD.

  METHOD refresh_protocol.
    CLEAR mt_protocol.
    IF mo_log IS BOUND.
      fill_lines( ).
      mo_log->refresh_table_display( ).
    ENDIF.
  ENDMETHOD.

  METHOD row_of.
    result = i_row_id.
    IF result = 0.
      READ TABLE mt_mod_cells INTO DATA(ls_cell) WITH KEY tabix = i_tabix.
      result = COND #( WHEN sy-subrc = 0 THEN ls_cell-row_id ELSE i_tabix ).
    ENDIF.
  ENDMETHOD.

  METHOD add_mod_rows.
    FIELD-SYMBOLS <lt_outtab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <lt_rows> TYPE STANDARD TABLE.
    DATA lt_done TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    ASSIGN it_outtab->* TO <lt_outtab>.
    CREATE DATA mp_mod_rows LIKE <lt_outtab>.
    ASSIGN mp_mod_rows->* TO <lt_rows>.
    LOOP AT mt_mod_cells ASSIGNING FIELD-SYMBOL(<ls_cell>).
      READ TABLE lt_done TRANSPORTING NO FIELDS WITH KEY table_line = <ls_cell>-row_id.
      IF sy-subrc = 0.
        <ls_cell>-tabix = sy-tabix.
      ELSE.
        READ TABLE <lt_outtab> ASSIGNING FIELD-SYMBOL(<ls_row>) INDEX <ls_cell>-row_id.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        APPEND <ls_row> TO <lt_rows>.
        APPEND <ls_cell>-row_id TO lt_done.
        <ls_cell>-tabix = lines( lt_done ).
      ENDIF.
    ENDLOOP.
    LOOP AT mt_mod_cells INTO DATA(ls_cell).
      mod_row_value( i_row_id = ls_cell-row_id
                     i_cell   = ls_cell ).
    ENDLOOP.
    mt_good_cells = mt_mod_cells.
  ENDMETHOD.

  METHOD mod_row_value.
    FIELD-SYMBOLS <lt_rows> TYPE STANDARD TABLE.

    READ TABLE mt_mod_cells INTO DATA(ls_known) WITH KEY row_id = i_row_id.
    IF sy-subrc <> 0 OR mp_mod_rows IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mp_mod_rows->* TO <lt_rows>.
    READ TABLE <lt_rows> ASSIGNING FIELD-SYMBOL(<ls_row>) INDEX ls_known-tabix.
    IF sy-subrc = 0.
      cl_gui_alv_grid=>move_value( EXPORTING iv_value     = CONV #( i_cell-value )
                                             iv_fieldname = i_cell-fieldname
                                   CHANGING  cs_row       = <ls_row> ).
    ENDIF.
  ENDMETHOD.

  METHOD modify_style.
    DATA(lv_value) = VALUE lvc_value( ).
    READ TABLE mt_mod_cells ASSIGNING FIELD-SYMBOL(<ls_cell>)
      WITH KEY row_id = i_row_id fieldname = i_fieldname.
    IF sy-subrc = 0.
      <ls_cell>-style = i_style.
    ELSE.
* The cell keeps its value.
      get_cell_value(
        EXPORTING
          i_row_id    = i_row_id
          i_fieldname = i_fieldname
        IMPORTING
          e_value     = lv_value ).
      APPEND VALUE #( row_id    = i_row_id
                      fieldname = i_fieldname
                      value     = lv_value
                      style     = i_style ) TO mt_mod_cells.
    ENDIF.
  ENDMETHOD.

  METHOD modify_cell.
    DATA ls_cell TYPE lvc_s_modi.

    ls_cell-row_id = row_of( i_row_id = i_row_id
                             i_tabix  = i_tabix ).
    ls_cell-fieldname = i_fieldname.
    ls_cell-value = i_value.
    READ TABLE mt_mod_cells ASSIGNING FIELD-SYMBOL(<ls_cell>)
      WITH KEY row_id = ls_cell-row_id fieldname = i_fieldname.
    IF sy-subrc = 0.
      <ls_cell>-value = i_value.
    ELSE.
      ls_cell-tabix = VALUE #( mt_mod_cells[ row_id = ls_cell-row_id ]-tabix DEFAULT i_tabix ).
      APPEND ls_cell TO mt_mod_cells.
    ENDIF.
    mod_row_value( i_row_id = ls_cell-row_id
                   i_cell   = ls_cell ).
  ENDMETHOD.

  METHOD get_cell_value.
* The new value of a modified cell, and of any other cell the one it has.
    CLEAR e_value.
    DATA(lv_row_id) = row_of( i_row_id = i_row_id
                              i_tabix  = i_tabix ).
    READ TABLE mt_mod_cells INTO DATA(ls_cell) WITH KEY row_id = lv_row_id fieldname = i_fieldname.
    IF sy-subrc = 0.
      e_value = ls_cell-value.
    ELSEIF mo_grid IS BOUND.
      mo_grid->read_value(
        EXPORTING
          iv_row       = lv_row_id
          iv_fieldname = i_fieldname
        CHANGING
          cv_value     = e_value ).
    ENDIF.
  ENDMETHOD.

  METHOD add_protocol_entry.
    APPEND VALUE #( msgid     = i_msgid
                    msgno     = i_msgno
                    msgv1     = i_msgv1
                    msgv2     = i_msgv2
                    msgv3     = i_msgv3
                    msgv4     = i_msgv4
                    msgty     = i_msgty
                    fieldname = i_fieldname
                    row_id    = row_of( i_row_id = i_row_id
                                        i_tabix  = i_tabix ) ) TO mt_protocol.
  ENDMETHOD.

  METHOD has_errors.
    LOOP AT mt_protocol TRANSPORTING NO FIELDS WHERE msgty CA 'AEX'.
      result = abap_true.
    ENDLOOP.
  ENDMETHOD.

  METHOD message_text.
    result = condense( |{ is_message-msgv1 } { is_message-msgv2 } { is_message-msgv3 } { is_message-msgv4 }| ).
* Message 0K 000 only passes its variables on.
    IF is_message-msgid IS NOT INITIAL AND NOT ( is_message-msgid = '0K' AND is_message-msgno = '000' ).
      MESSAGE ID is_message-msgid TYPE 'S' NUMBER is_message-msgno
        WITH is_message-msgv1 is_message-msgv2 is_message-msgv3 is_message-msgv4 INTO result.
    ENDIF.
  ENDMETHOD.

  METHOD fill_lines.
    DATA ls_line TYPE ty_line.

    CLEAR mt_lines.
    LOOP AT mt_protocol INTO DATA(ls_message).
      DATA(ls_fieldcat) = VALUE #( mt_fieldcatalog[ fieldname = ls_message-fieldname ] OPTIONAL ).
      ls_line-type = SWITCH #( ls_message-msgty
                               WHEN 'I' OR 'S' THEN '@5B@'
                               WHEN 'W' THEN '@5D@'
                               ELSE '@5C@' ).
      LOOP AT VALUE string_table( ( CONV #( ls_fieldcat-scrtext_l ) )
                                  ( CONV #( ls_fieldcat-coltext ) )
                                  ( CONV #( ls_fieldcat-reptext ) )
                                  ( CONV #( ls_message-fieldname ) ) ) INTO DATA(lv_name) WHERE table_line IS NOT INITIAL.
        ls_line-column = lv_name.
        EXIT.
      ENDLOOP.
      ls_line-message = message_text( ls_message ).
      APPEND ls_line TO mt_lines.
    ENDLOOP.
  ENDMETHOD.

  METHOD display_protocol.
* The log is a list in a window of its own, or in the container of the program.
    DATA lt_fieldcat TYPE lvc_t_fcat.
    DATA lo_parent TYPE REF TO cl_gui_container.

    close_log( ).
    fill_lines( ).
    lo_parent = i_container.
    IF lo_parent IS NOT BOUND.
      mo_window = NEW #( width   = 640
                         height  = 180
                         top     = 40
                         left    = 200
                         caption = 'Error Log' ).
      SET HANDLER on_close FOR mo_window.
      lo_parent = mo_window.
    ENDIF.
    mo_log = NEW #( i_parent = lo_parent ).
    lt_fieldcat = VALUE #( ( fieldname = 'TYPE' coltext = 'Type' icon = abap_true outputlen = 4 )
                           ( fieldname = 'COLUMN' coltext = 'Name of the column' outputlen = 25 )
                           ( fieldname = 'MESSAGE' coltext = 'Message Text' outputlen = 60 ) ).
    mo_log->set_table_for_first_display(
      EXPORTING
        is_layout       = VALUE #( no_toolbar = xsdbool( i_display_toolbar = abap_false )
                                   no_rowmark = abap_true
                                   cwidth_opt = i_optimize_columns )
      CHANGING
        it_outtab       = mt_lines
        it_fieldcatalog = lt_fieldcat ).
  ENDMETHOD.

  METHOD close_log.
    IF mo_log IS BOUND.
      mo_log->free( ).
    ENDIF.
    IF mo_window IS BOUND.
      mo_window->free( ).
    ENDIF.
    CLEAR: mo_log, mo_window.
  ENDMETHOD.

  METHOD on_close.
    close_log( ).
  ENDMETHOD.

ENDCLASS.

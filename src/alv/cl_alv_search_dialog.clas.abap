CLASS cl_alv_search_dialog DEFINITION PUBLIC.
* Find and filter of an ALV grid. The dialogs post LAYOUT events to the control
* they belong to and keep what the user enters between two round trips.
  PUBLIC SECTION.
* Same structure as zcl_gg_gui_runtime=>ty_fields, declared here because
* consumers load src/ without the framework.
    TYPES: BEGIN OF ty_field,
             name  TYPE string,
             value TYPE string,
           END OF ty_field.
    TYPES ty_fields TYPE STANDARD TABLE OF ty_field WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_cell,
             row       TYPE i,
             fieldname TYPE lvc_fname,
             text      TYPE string,
           END OF ty_cell.
    TYPES ty_cells TYPE STANDARD TABLE OF ty_cell WITH DEFAULT KEY.

    CONSTANTS c_filter TYPE ui_func VALUE '&FILTER'.
    CONSTANTS c_find TYPE ui_func VALUE '&FIND'.

    METHODS constructor
      IMPORTING
        io_control TYPE REF TO cl_gui_control.

* With marked columns the filter asks for the values at once, otherwise for the
* columns first.
    METHODS start_filter
      IMPORTING
        it_filter TYPE lvc_t_filt
        it_marked TYPE lvc_t_col.

    METHODS start_find.

* The first step alone, for the filter tab of the layout window.
    METHODS chooser_html
      IMPORTING
        it_fieldcat   TYPE lvc_t_fcat
      RETURNING
        VALUE(result) TYPE string.

    METHODS is_asking_values
      RETURNING
        VALUE(result) TYPE abap_bool.

* Back from the values to the columns.
    METHODS leave_values.

* The complete conditions the user entered.
    METHODS conditions
      RETURNING
        VALUE(result) TYPE lvc_t_filt.

    METHODS render
      IMPORTING
        iv_function   TYPE string
        it_fieldcat   TYPE lvc_t_fcat
      RETURNING
        VALUE(result) TYPE string.

* Carries out a button of the filter dialogs.
    METHODS filter
      IMPORTING
        iv_action TYPE string
        iv_name   TYPE string
        it_input  TYPE ty_fields
      EXPORTING
        ev_closed TYPE abap_bool
      CHANGING
        ct_filter TYPE lvc_t_filt.

* The next cell with the search term, or nothing. The cells come in the order
* in which the grid shows them.
    METHODS find
      IMPORTING
        it_input      TYPE ty_fields
        it_cells      TYPE ty_cells
        iv_row        TYPE i
        iv_fieldname  TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE ty_cell.

    METHODS find_next
      IMPORTING
        it_cells      TYPE ty_cells
        iv_row        TYPE i
        iv_fieldname  TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE ty_cell.

    METHODS has_term
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS get_message
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_search,
             term      TYPE string,
             direction TYPE string,
             whole     TYPE abap_bool,
           END OF ty_search.
    DATA mo_control TYPE REF TO cl_gui_control.
    DATA ms_search TYPE ty_search.
    DATA mv_count TYPE abap_bool.
    DATA mv_shown TYPE i.
    DATA mv_message TYPE string.
    DATA mt_fields TYPE STANDARD TABLE OF lvc_fname WITH DEFAULT KEY.
    DATA mt_lines TYPE lvc_t_filt.
    DATA mv_values TYPE abap_bool.
    DATA mv_options TYPE abap_bool.

    METHODS render_find
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_columns
      IMPORTING
        it_fieldcat   TYPE lvc_t_fcat
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_column_list
      IMPORTING
        it_fieldcat   TYPE lvc_t_fcat
        iv_title      TYPE string
        iv_chosen     TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_values
      IMPORTING
        it_fieldcat   TYPE lvc_t_fcat
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_option
      IMPORTING
        iv_index      TYPE i
        is_line       TYPE lvc_s_filt
        iv_label      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS button
      IMPORTING
        iv_action     TYPE string
        iv_icon       TYPE string
        iv_label      TYPE string
        iv_name       TYPE string OPTIONAL
        iv_text       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS input
      IMPORTING
        iv_name       TYPE string
        it_input      TYPE ty_fields
      RETURNING
        VALUE(result) TYPE string.

    METHODS read_values
      IMPORTING
        it_input TYPE ty_fields.

    METHODS move_columns
      IMPORTING
        iv_add   TYPE abap_bool
        it_input TYPE ty_fields.

    METHODS condition
      IMPORTING
        is_line       TYPE lvc_s_filt
      RETURNING
        VALUE(result) TYPE lvc_s_filt.

    METHODS column_text
      IMPORTING
        it_fieldcat   TYPE lvc_t_fcat
        iv_fieldname  TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE string.

    METHODS matches
      IMPORTING
        iv_text       TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS search
      IMPORTING
        it_cells      TYPE ty_cells
        iv_row        TYPE i
        iv_fieldname  TYPE lvc_fname
        iv_new        TYPE abap_bool
        iv_direction  TYPE string
      RETURNING
        VALUE(result) TYPE ty_cell.
ENDCLASS.

CLASS cl_alv_search_dialog IMPLEMENTATION.
  METHOD constructor.
    mo_control = io_control.
  ENDMETHOD.

  METHOD start_filter.
    CLEAR: mt_fields, mv_options.
    mt_lines = it_filter.
    LOOP AT it_filter INTO DATA(ls_filter).
      IF NOT line_exists( mt_fields[ table_line = ls_filter-fieldname ] ).
        APPEND ls_filter-fieldname TO mt_fields.
      ENDIF.
* Conditions other than a value or a range show their option.
      IF ls_filter-sign = 'E' OR ( ls_filter-option <> 'EQ' AND ls_filter-option <> 'BT' AND ls_filter-option <> 'CP' ).
        mv_options = abap_true.
      ENDIF.
    ENDLOOP.
    LOOP AT it_marked INTO DATA(ls_marked).
      IF NOT line_exists( mt_fields[ table_line = ls_marked-fieldname ] ).
        APPEND ls_marked-fieldname TO mt_fields.
      ENDIF.
    ENDLOOP.
    mv_values = xsdbool( it_marked IS NOT INITIAL ).
  ENDMETHOD.

  METHOD is_asking_values.
    result = mv_values.
  ENDMETHOD.

  METHOD leave_values.
    mv_values = abap_false.
  ENDMETHOD.

  METHOD conditions.
    LOOP AT mt_lines INTO DATA(ls_line) WHERE low IS NOT INITIAL OR high IS NOT INITIAL.
      APPEND condition( ls_line ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD start_find.
    CLEAR: mv_message, mv_shown.
  ENDMETHOD.

  METHOD has_term.
    result = xsdbool( ms_search-term IS NOT INITIAL ).
  ENDMETHOD.

  METHOD get_message.
    result = mv_message.
  ENDMETHOD.

  METHOD render.
    CASE iv_function.
      WHEN c_find.
        result = render_find( ).
      WHEN c_filter.
        IF mv_values = abap_true.
          result = render_values( it_fieldcat ).
        ELSE.
          result = render_columns( it_fieldcat ).
        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD button.
    DATA lt_params TYPE string_table.

    APPEND iv_action TO lt_params.
    IF iv_name IS NOT INITIAL.
      APPEND iv_name TO lt_params.
    ENDIF.
    result = mo_control->dialog_button(
      event = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                params = lt_params )
      icon  = iv_icon
      label = iv_label
      text  = iv_text ).
  ENDMETHOD.

  METHOD render_find.
    DATA lv_options TYPE string.

    LOOP AT VALUE string_table( ( `` )
                                ( `From Start of Table Downwards` )
                                ( `From End of Table Upwards` )
                                ( `From Cursor Position Downwards` )
                                ( `From Cursor Position Upwards` ) ) INTO DATA(lv_text).
      DATA(lv_code) = condense( |{ sy-tabix - 1 }| ).
      lv_options = lv_options && |<option value="{ lv_code }"{ COND string( WHEN ms_search-direction = lv_code THEN ` selected` ) }>{ lv_text }</option>|.
    ENDLOOP.
    result = |<div class="gg-dialog-fields"><label>Search Term:|
             && |<input type="text" autofocus name="{ mo_control->frontend_field_name( `layout_term` ) }" value="{ zcl_gg_gui_runtime=>escape_html( ms_search-term ) }"></label>|
             && |<label>Search Direction<select name="{ mo_control->frontend_field_name( `layout_direction` ) }">{ lv_options }</select></label>|
             && |<label class="gg-dialog-check"><input type="checkbox" name="{ mo_control->frontend_field_name( `layout_whole` ) }" value="X"{ COND string( WHEN ms_search-whole = abap_true THEN ` checked` ) }>|
             && |Find only entire word or value</label>|
             && |<label class="gg-dialog-check"><input type="checkbox" name="{ mo_control->frontend_field_name( `layout_count` ) }" value="X"{ COND string( WHEN mv_count = abap_true THEN ` checked` ) }>|
             && |Display Number of Hits</label></div>|
             && |{ COND string( WHEN mv_message IS NOT INITIAL
                                THEN |<p class="gg-dialog-message" role="status">{ zcl_gg_host_icons=>icon( iv_name = `ICON_INFORMATION` ) }{ mv_message }</p>| ) }|.
    result = mo_control->dialog_html(
      title  = `Find`
      body   = result
      footer = button( iv_action = 'FIND'
                       iv_icon   = 'ICON_SYSTEM_OKAY'
                       iv_label  = 'Continue' )
        && button( iv_action = 'CANCEL'
                   iv_icon   = 'ICON_CANCEL'
                   iv_label  = 'Cancel' )
      cancel = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                 params = VALUE #( ( `CANCEL` ) ) ) ).
  ENDMETHOD.

  METHOD render_columns.
    result = mo_control->dialog_html(
      title  = `Filter`
      body   = chooser_html( it_fieldcat )
      footer = button( iv_action = 'FLT_OK'
                       iv_icon   = 'ICON_SYSTEM_OKAY'
                       iv_label  = 'Continue' )
        && button( iv_action = 'CANCEL'
                   iv_icon   = 'ICON_CANCEL'
                   iv_label  = 'Cancel' )
      cancel = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                 params = VALUE #( ( `CANCEL` ) ) ) ).
  ENDMETHOD.

  METHOD chooser_html.
    result = |<p>1st Step: Define the Filter Criteria</p><div class="gg-dialog-chooser">|
      && render_column_list( it_fieldcat = it_fieldcat
                             iv_title    = `Filter criteria`
                             iv_chosen   = abap_true )
      && |<div class="gg-dialog-chooser-buttons">|
      && button( iv_action = 'FLT_REMOVE'
                 iv_icon   = 'ICON_PAGE_RIGHT'
                 iv_label  = 'Remove filter criterion' )
      && button( iv_action = 'FLT_ADD'
                 iv_icon   = 'ICON_PAGE_LEFT'
                 iv_label  = 'Add filter criterion' )
      && |</div>|
      && render_column_list( it_fieldcat = it_fieldcat
                             iv_title    = `Column Set`
                             iv_chosen   = abap_false )
      && |</div><p class="gg-dialog-step">Step 2: |
      && button( iv_action = 'FLT_VALUES'
                 iv_icon   = 'ICON_FILTER'
                 iv_label  = 'Define Values'
                 iv_text   = 'Define Values' )
      && |</p>|.
  ENDMETHOD.

  METHOD render_column_list.
    DATA lt_shown LIKE mt_fields.

    IF iv_chosen = abap_true.
      lt_shown = mt_fields.
    ELSE.
      LOOP AT it_fieldcat INTO DATA(ls_fieldcat) WHERE tech IS INITIAL.
        IF NOT line_exists( mt_fields[ table_line = ls_fieldcat-fieldname ] ).
          APPEND ls_fieldcat-fieldname TO lt_shown.
        ENDIF.
      ENDLOOP.
    ENDIF.
    LOOP AT lt_shown INTO DATA(lv_fieldname).
      DATA(lv_text) = column_text( it_fieldcat  = it_fieldcat
                                   iv_fieldname = lv_fieldname ).
      result = result && |<li><label><input type="checkbox" name="{ mo_control->frontend_field_name( |layout_set:{ lv_fieldname }| ) }" value="X">{ zcl_gg_gui_runtime=>escape_html( lv_text ) }</label></li>|.
    ENDLOOP.
    result = |<div class="gg-dialog-columns" role="group" aria-label="{ iv_title }"><h4>{ iv_title }</h4><div class="gg-dialog-column-head">Column Name</div><ul>{ result }</ul></div>|.
  ENDMETHOD.

  METHOD render_values.
    DATA lv_rows TYPE string.

    LOOP AT mt_fields INTO DATA(lv_fieldname).
      DATA(lv_first) = abap_true.
      DATA(lv_label) = zcl_gg_gui_runtime=>escape_html( column_text( it_fieldcat  = it_fieldcat
                                                                     iv_fieldname = lv_fieldname ) ).
      LOOP AT mt_lines INTO DATA(ls_line) WHERE fieldname = lv_fieldname.
        DATA(lv_index) = sy-tabix.
        lv_rows = lv_rows
                  && |<tr data-fieldname="{ zcl_gg_gui_runtime=>escape_html( CONV string( lv_fieldname ) ) }"><th scope="row">{ COND string( WHEN lv_first = abap_true THEN lv_label ) }</th>|
                  && |<td>{ render_option( iv_index = lv_index
                                           is_line  = ls_line
                                           iv_label = lv_label ) }</td>|
                  && |<td><input type="text" aria-label="{ lv_label }"|
                  && | name="{ mo_control->frontend_field_name( |layout_low:{ lv_index }| ) }" value="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_line-low ) ) }"></td>|
                  && |<td>to</td>|
                  && |<td><input type="text" aria-label="{ lv_label } to"|
                  && | name="{ mo_control->frontend_field_name( |layout_high:{ lv_index }| ) }" value="{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_line-high ) ) }"></td>|
                  && |<td>{ COND string( WHEN lv_first = abap_true
                                         THEN button( iv_action = 'FLT_MORE'
                                                      iv_name   = CONV #( lv_fieldname )
                                                      iv_icon   = 'ICON_ENTER_MORE'
                                                      iv_label  = |Multiple selection { lv_label }| ) ) }</td></tr>|.
        lv_first = abap_false.
      ENDLOOP.
    ENDLOOP.
    result = mo_control->dialog_html(
      title  = `Determine Values for Filter Criteria`
      body   = |<div class="gg-dialog-group"><h4>Select.</h4><table class="gg-dialog-ranges"><tbody>{ lv_rows }</tbody></table></div>|
      footer = button( iv_action = 'FILTER'
                       iv_icon   = 'ICON_SYSTEM_OKAY'
                       iv_label  = 'Continue' )
        && button( iv_action = 'FLT_OPTIONS'
                   iv_icon   = 'ICON_SELECTION'
                   iv_label  = 'Selection Options' )
        && button( iv_action = 'FLT_CLEAR'
                   iv_icon   = 'ICON_DELETE'
                   iv_label  = 'Delete All Selections' )
        && button( iv_action = 'CANCEL'
                   iv_icon   = 'ICON_CANCEL'
                   iv_label  = 'Cancel' )
      cancel = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                 params = VALUE #( ( `CANCEL` ) ) ) ).
  ENDMETHOD.

  METHOD render_option.
    DATA(lv_name) = mo_control->frontend_field_name( |layout_option:{ iv_index }| ).
    DATA(lv_current) = |{ is_line-sign }{ is_line-option }|.
    IF mv_options = abap_false.
      result = |<input type="hidden" name="{ lv_name }" value="{ lv_current }">|.
      RETURN.
    ENDIF.
    LOOP AT VALUE string_table( ( `I` ) ( `E` ) ) INTO DATA(lv_sign).
      result = result && |<optgroup label="{ COND string( WHEN lv_sign = 'I' THEN `Select` ELSE `Exclude from selection` ) }">|.
      LOOP AT VALUE ty_fields( ( name = `EQ` value = `Single Value` )
                                                   ( name = `GE` value = `Greater than or Equal to` )
                                                   ( name = `LE` value = `Less than or Equal to` )
                                                   ( name = `GT` value = `Greater than` )
                                                   ( name = `LT` value = `Less than` )
                                                   ( name = `NE` value = `Not Equal to` )
                                                   ( name = `CP` value = `Pattern` )
                                                   ( name = `NP` value = `Exclude Pattern` )
                                                   ( name = `BT` value = `Range` )
                                                   ( name = `NB` value = `Outside Range` ) ) INTO DATA(ls_option).
        result = result && |<option value="{ lv_sign }{ ls_option-name }"{ COND string( WHEN lv_current = lv_sign && ls_option-name THEN ` selected` ) }>{ ls_option-value }</option>|.
      ENDLOOP.
      result = result && `</optgroup>`.
    ENDLOOP.
    result = |<select name="{ lv_name }" aria-label="Option { iv_label }">{ result }</select>|.
  ENDMETHOD.

  METHOD column_text.
    READ TABLE it_fieldcat INTO DATA(ls_fieldcat) WITH KEY fieldname = iv_fieldname.
    result = COND #( WHEN ls_fieldcat-scrtext_l IS NOT INITIAL THEN ls_fieldcat-scrtext_l
                     WHEN ls_fieldcat-coltext IS NOT INITIAL THEN ls_fieldcat-coltext
                     ELSE iv_fieldname ).
  ENDMETHOD.

  METHOD input.
    READ TABLE it_input INTO DATA(ls_input) WITH KEY name = iv_name.
    IF sy-subrc = 0.
      result = ls_input-value.
    ENDIF.
  ENDMETHOD.

  METHOD read_values.
    LOOP AT mt_lines ASSIGNING FIELD-SYMBOL(<ls_line>).
      DATA(lv_index) = sy-tabix.
      <ls_line>-low = input( iv_name  = |layout_low:{ lv_index }|
                             it_input = it_input ).
      <ls_line>-high = input( iv_name  = |layout_high:{ lv_index }|
                              it_input = it_input ).
      DATA(lv_option) = input( iv_name  = |layout_option:{ lv_index }|
                               it_input = it_input ).
      IF strlen( lv_option ) = 3.
        <ls_line>-sign = lv_option(1).
        <ls_line>-option = lv_option+1(2).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD move_columns.
    LOOP AT it_input INTO DATA(ls_input) WHERE value IS NOT INITIAL.
      IF ls_input-name NP 'layout_set:*'.
        CONTINUE.
      ENDIF.
      DATA(lv_fieldname) = CONV lvc_fname( substring_after( val = ls_input-name
                                                            sub = ':' ) ).
      DELETE mt_fields WHERE table_line = lv_fieldname.
      IF iv_add = abap_true.
        APPEND lv_fieldname TO mt_fields.
      ELSE.
        DELETE mt_lines WHERE fieldname = lv_fieldname.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD condition.
* As on a selection screen: a second value makes a range, an asterisk a pattern.
    result = is_line.
    IF result-high IS NOT INITIAL AND result-option = 'EQ'.
      result-option = 'BT'.
    ELSEIF result-high IS INITIAL AND result-option = 'BT'.
      result-option = 'EQ'.
    ENDIF.
    IF result-low CA '*' AND result-option = 'EQ'.
      result-option = 'CP'.
    ELSEIF result-low CA '*' AND result-option = 'NE'.
      result-option = 'NP'.
    ELSEIF result-low NA '*+' AND result-option = 'CP'.
      result-option = 'EQ'.
    ENDIF.
  ENDMETHOD.

  METHOD filter.
    ev_closed = abap_false.
    CASE iv_action.
      WHEN 'FLT_ADD' OR 'FLT_REMOVE'.
        move_columns( iv_add   = xsdbool( iv_action = 'FLT_ADD' )
                      it_input = it_input ).
      WHEN 'FLT_VALUES' OR 'FLT_OK'.
        mv_values = xsdbool( mt_fields IS NOT INITIAL ).
        IF mt_fields IS INITIAL AND iv_action = 'FLT_OK'.
          CLEAR ct_filter.
          ev_closed = abap_true.
        ENDIF.
      WHEN 'FLT_MORE'.
        read_values( it_input ).
        APPEND VALUE #( fieldname = iv_name
                        sign      = 'I'
                        option    = 'EQ' ) TO mt_lines.
      WHEN 'FLT_OPTIONS'.
        read_values( it_input ).
        mv_options = abap_true.
      WHEN 'FLT_CLEAR'.
        CLEAR: mt_lines, mv_options.
      WHEN 'FILTER'.
        read_values( it_input ).
        ct_filter = conditions( ).
        ev_closed = abap_true.
    ENDCASE.
    IF mv_values = abap_false.
      RETURN.
    ENDIF.
    LOOP AT mt_fields INTO DATA(lv_fieldname).
      IF NOT line_exists( mt_lines[ fieldname = lv_fieldname ] ).
        APPEND VALUE #( fieldname = lv_fieldname
                        sign      = 'I'
                        option    = 'EQ' ) TO mt_lines.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD find.
    DATA(ls_search) = VALUE ty_search(
      term      = input( iv_name  = `layout_term`
                         it_input = it_input )
      direction = input( iv_name  = `layout_direction`
                         it_input = it_input )
      whole     = input( iv_name  = `layout_whole`
                         it_input = it_input ) ).
    mv_count = input( iv_name  = `layout_count`
                      it_input = it_input ).
    DATA(lv_new) = xsdbool( ls_search <> ms_search OR mv_shown = 0 ).
    ms_search = ls_search.
    IF lv_new = abap_true.
      mv_shown = 0.
    ENDIF.
    result = search( it_cells     = it_cells
                     iv_row       = iv_row
                     iv_fieldname = iv_fieldname
                     iv_new       = lv_new
                     iv_direction = ls_search-direction ).
  ENDMETHOD.

  METHOD find_next.
    DATA(lv_up) = xsdbool( ms_search-direction = '2' OR ms_search-direction = '4' ).
    result = search( it_cells     = it_cells
                     iv_row       = iv_row
                     iv_fieldname = iv_fieldname
                     iv_new       = abap_false
                     iv_direction = COND #( WHEN lv_up = abap_true THEN `4` ELSE `3` ) ).
  ENDMETHOD.

  METHOD search.
    DATA(lv_up) = xsdbool( iv_direction = '2' OR iv_direction = '4' ).
    DATA(lv_whole_table) = xsdbool( iv_new = abap_true AND ( iv_direction = '1' OR iv_direction = '2' ) ).
    DATA(lv_cursor) = line_index( it_cells[ row = iv_row fieldname = iv_fieldname ] ).
    DATA(lv_total) = 0.
    LOOP AT it_cells INTO DATA(ls_cell).
      DATA(lv_index) = sy-tabix.
      IF matches( ls_cell-text ) = abap_false.
        CONTINUE.
      ENDIF.
      lv_total = lv_total + 1.
      IF lv_up = abap_true.
* Upwards the last hit before the cursor counts.
        IF lv_whole_table = abap_true OR lv_cursor = 0 OR lv_index < lv_cursor.
          result = ls_cell.
        ENDIF.
      ELSEIF result IS INITIAL AND ( lv_whole_table = abap_true OR lv_index > lv_cursor ).
        result = ls_cell.
      ENDIF.
    ENDLOOP.
    IF result IS INITIAL.
      mv_message = COND #( WHEN lv_total = 0 THEN `No hits` ELSE `No further hits found` ).
      RETURN.
    ENDIF.
    mv_shown = mv_shown + 1.
    mv_message = COND #( WHEN mv_count = abap_true
                         THEN |Hits Displayed : { mv_shown } From { lv_total }|
                         ELSE |Hit displayed : { mv_shown }| ).
  ENDMETHOD.

  METHOD matches.
    IF ms_search-term IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_text) = to_upper( iv_text ).
    DATA(lv_term) = to_upper( ms_search-term ).
    IF ms_search-whole = abap_false.
      result = xsdbool( lv_text CS lv_term ).
      RETURN.
    ENDIF.
    REPLACE ALL OCCURRENCES OF REGEX '[^A-Z0-9]' IN lv_text WITH ` `.
    REPLACE ALL OCCURRENCES OF REGEX '[^A-Z0-9]' IN lv_term WITH ` `.
    result = xsdbool( | { lv_text } | CS | { lv_term } | ).
  ENDMETHOD.
ENDCLASS.

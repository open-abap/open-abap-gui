CLASS cl_alv_layout_dialog DEFINITION PUBLIC.
* The windows of the layout functions of an ALV grid and an ALV tree. They
* post LAYOUT events to the control they belong to and keep what the user
* changes until the window is confirmed.
  PUBLIC SECTION.
    CONSTANTS c_change TYPE ui_func VALUE '&COL0'.
    CONSTANTS c_load TYPE ui_func VALUE '&LOAD'.
    CONSTANTS c_save TYPE ui_func VALUE '&SAVE'.
    CONSTANTS c_maintain TYPE ui_func VALUE '&MAINTAIN'.

* What a layout consists of.
    TYPES: BEGIN OF ty_settings,
             fieldcat TYPE lvc_t_fcat,
             sort     TYPE lvc_t_sort,
             filter   TYPE lvc_t_filt,
             layout   TYPE lvc_s_layo,
             variant  TYPE disvariant,
           END OF ty_settings.

    TYPES ty_fieldnames TYPE STANDARD TABLE OF lvc_fname WITH DEFAULT KEY.

* What the control allows: the kind of layouts the user may save (U, X or A),
* a default layout, columns only instead of all tabs, the columns that can be
* totalled, and the groups the program sorts the column set into.
    TYPES: BEGIN OF ty_options,
             save         TYPE c LENGTH 1,
             default      TYPE abap_bool,
             columns_only TYPE abap_bool,
             numeric      TYPE ty_fieldnames,
             groups       TYPE lvc_t_sgrp,
           END OF ty_options.

    METHODS constructor
      IMPORTING
        io_control TYPE REF TO cl_gui_control.

* Opens the window of the function.
    METHODS start
      IMPORTING
        iv_function TYPE clike
        is_settings TYPE ty_settings
        is_options  TYPE ty_options.

* The open window, or nothing.
    METHODS render
      RETURNING
        VALUE(result) TYPE string.

* Carries out a button of a window. The settings change when the window closes
* with success; it stays open when the input was rejected.
    METHODS execute
      IMPORTING
        iv_action   TYPE string
        iv_name     TYPE string
        it_input    TYPE cl_alv_search_dialog=>ty_fields
      EXPORTING
        ev_closed   TYPE abap_bool
      CHANGING
        cs_settings TYPE ty_settings.

  PRIVATE SECTION.
    CONSTANTS: BEGIN OF c_tab,
                 columns TYPE string VALUE 'COLUMNS',
                 sort    TYPE string VALUE 'SORT',
                 filter  TYPE string VALUE 'FILTER',
                 display TYPE string VALUE 'DISPLAY',
                 with    TYPE string VALUE 'WITH',
                 name    TYPE string VALUE 'NAME',
               END OF c_tab.

    DATA mo_control TYPE REF TO cl_gui_control.
    DATA mo_filter TYPE REF TO cl_alv_search_dialog.
    DATA ms_settings TYPE ty_settings.
    DATA ms_options TYPE ty_options.
    DATA mv_function TYPE ui_func.
    DATA mv_title TYPE string.
    DATA mv_tab TYPE string.
    DATA mv_error TYPE string.
    DATA mt_marked TYPE ty_fieldnames.
    DATA mv_scope TYPE string.
    DATA mv_group TYPE string.
    DATA mv_name TYPE string.
    DATA mv_text TYPE string.
    DATA mv_specific TYPE abap_bool.
    DATA mv_default TYPE abap_bool.
    DATA mv_with_sort TYPE abap_bool.
    DATA mv_with_filter TYPE abap_bool.

    METHODS button
      IMPORTING
        iv_action     TYPE string
        iv_name       TYPE string OPTIONAL
        iv_label      TYPE string
        iv_icon       TYPE string OPTIONAL
        iv_text       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS checkbox
      IMPORTING
        iv_name       TYPE string
        iv_label      TYPE string
        iv_checked    TYPE clike
        iv_fixed      TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS confirm_buttons
      IMPORTING
        iv_action     TYPE string
        iv_between    TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS tab_strip
      IMPORTING
        it_tabs       TYPE cl_alv_search_dialog=>ty_fields
        iv_panel      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_change
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_columns
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_sort
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_display
      RETURNING
        VALUE(result) TYPE string.

    METHODS chooser
      IMPORTING
        iv_title      TYPE string
        iv_head       TYPE string
        iv_chosen     TYPE string
        it_chosen     TYPE ty_fieldnames
      RETURNING
        VALUE(result) TYPE string.

* Which columns of the column set are offered: all, or those of a group.
    METHODS group_selection
      RETURNING
        VALUE(result) TYPE string.

    METHODS list_row
      IMPORTING
        iv_fieldname  TYPE lvc_fname
        iv_more       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS selection
      IMPORTING
        iv_name       TYPE string
        iv_label      TYPE string
        iv_value      TYPE clike
        it_values     TYPE cl_alv_search_dialog=>ty_fields
        iv_event      TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_save
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_choose
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_manage
      RETURNING
        VALUE(result) TYPE string.

    METHODS layouts_table
      IMPORTING
        iv_title      TYPE string
        iv_pick       TYPE string
        iv_link       TYPE abap_bool
        iv_owner      TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.

    METHODS column_text
      IMPORTING
        iv_fieldname  TYPE lvc_fname
      RETURNING
        VALUE(result) TYPE string.

    METHODS input
      IMPORTING
        iv_name       TYPE string
        it_input      TYPE cl_alv_search_dialog=>ty_fields
      RETURNING
        VALUE(result) TYPE string.

* Takes over what the open tab shows.
    METHODS read_tab
      IMPORTING
        it_input TYPE cl_alv_search_dialog=>ty_fields.

    METHODS read_columns
      IMPORTING
        it_input TYPE cl_alv_search_dialog=>ty_fields.

    METHODS read_sort
      IMPORTING
        it_input TYPE cl_alv_search_dialog=>ty_fields.

    METHODS read_display
      IMPORTING
        it_input TYPE cl_alv_search_dialog=>ty_fields.

    METHODS read_save
      IMPORTING
        it_input TYPE cl_alv_search_dialog=>ty_fields.

    METHODS chosen_fields
      RETURNING
        VALUE(result) TYPE ty_fieldnames.

    METHODS set_chosen_fields
      IMPORTING
        it_fields TYPE ty_fieldnames.

    METHODS move_fields
      IMPORTING
        iv_action TYPE string.

    METHODS start_save.

    METHODS filter_action
      IMPORTING
        iv_action TYPE string
        iv_name   TYPE string
        it_input  TYPE cl_alv_search_dialog=>ty_fields.

    METHODS save_layout.

    METHODS load_layout
      IMPORTING
        iv_name TYPE string.

    METHODS manage_layouts
      IMPORTING
        iv_action TYPE string
        it_input  TYPE cl_alv_search_dialog=>ty_fields.

    METHODS has_totals
      RETURNING
        VALUE(result) TYPE abap_bool.

* The save mode allows user layouts (U), standard layouts (X) or both (A).
    METHODS is_kind_allowed
      IMPORTING
        iv_specific   TYPE abap_bool
      RETURNING
        VALUE(result) TYPE abap_bool.
ENDCLASS.

CLASS cl_alv_layout_dialog IMPLEMENTATION.
  METHOD constructor.
    mo_control = io_control.
  ENDMETHOD.

  METHOD start.
    mv_function = iv_function.
    ms_settings = is_settings.
    ms_options = is_options.
    SORT ms_settings-fieldcat STABLE BY col_pos.
    CLEAR: mv_error, mt_marked, mv_scope, mv_group.
    mv_title = SWITCH #( mv_function
      WHEN c_change THEN `Change Layout`
      WHEN c_save THEN `Save as...`
      WHEN c_load THEN `Choose Layout`
      WHEN c_maintain THEN `Layout: Management` ).
    CASE mv_function.
      WHEN c_change.
        mv_tab = c_tab-columns.
        mo_filter = NEW #( io_control = mo_control ).
        mo_filter->start_filter( it_filter = ms_settings-filter
                                 it_marked = VALUE #( ) ).
      WHEN c_save.
        start_save( ).
    ENDCASE.
  ENDMETHOD.

  METHOD start_save.
    mv_function = c_save.
    mv_tab = c_tab-name.
    mv_name = ms_settings-variant-variant.
    mv_text = ms_settings-variant-text.
    mv_specific = xsdbool( ms_options-save = 'U' OR ( mv_name IS NOT INITIAL AND mv_name NP '/*' ) ).
    IF mv_name IS INITIAL AND mv_specific = abap_false.
      mv_name = '/'.
    ENDIF.
    mv_default = abap_false.
    mv_with_sort = abap_true.
    mv_with_filter = abap_true.
  ENDMETHOD.

  METHOD render.
    CASE mv_function.
      WHEN c_change.
        result = render_change( ).
      WHEN c_save.
        result = render_save( ).
      WHEN c_load.
        result = render_choose( ).
      WHEN c_maintain.
        result = render_manage( ).
    ENDCASE.
  ENDMETHOD.

  METHOD button.
    DATA lt_params TYPE string_table.

    APPEND iv_action TO lt_params.
    IF iv_name IS NOT INITIAL.
      APPEND iv_name TO lt_params.
    ENDIF.
    result = mo_control->dialog_button( event = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                                                  params = lt_params )
                                        label = iv_label
                                        icon  = iv_icon
                                        text  = iv_text ).
  ENDMETHOD.

  METHOD confirm_buttons.
    result = button( iv_action = iv_action
                     iv_label  = `Continue`
                     iv_icon   = `ICON_SYSTEM_OKAY` )
      && iv_between
      && button( iv_action = `CANCEL`
                 iv_label  = `Cancel`
                 iv_icon   = `ICON_CANCEL` ).
  ENDMETHOD.

  METHOD checkbox.
* A box the user cannot change posts nothing.
    result = |<label class="gg-dialog-option"><input type="checkbox" name="{ mo_control->frontend_field_name( iv_name ) }" value="X"|
      && |{ COND string( WHEN iv_checked = abap_true THEN ` checked` ) }{ COND string( WHEN iv_fixed = abap_true THEN ` disabled` ) }>{ iv_label }</label>|.
  ENDMETHOD.

  METHOD tab_strip.
    LOOP AT it_tabs INTO DATA(ls_tab).
      result = result && |<button type="submit" role="tab" aria-selected="{ COND string( WHEN ls_tab-name = mv_tab THEN `true` ELSE `false` ) }" formnovalidate|
        && | name="gg_control_event" value="{ mo_control->frontend_event_value( event  = 'LAYOUT'
                                                                                params = VALUE #( ( `TAB` ) ( ls_tab-name ) ) ) }">{ ls_tab-value }</button>|.
    ENDLOOP.
    result = |<div class="gg-dialog-tabs" role="tablist">{ result }</div><div class="gg-dialog-panel" role="tabpanel">{ iv_panel }</div>|.
  ENDMETHOD.

  METHOD render_change.
    DATA lt_tabs TYPE cl_alv_search_dialog=>ty_fields.
    DATA lv_save TYPE string.

    IF mv_tab = c_tab-filter AND mo_filter->is_asking_values( ) = abap_true.
      result = mo_filter->render( iv_function = CONV #( cl_alv_search_dialog=>c_filter )
                                  it_fieldcat = ms_settings-fieldcat ).
      RETURN.
    ENDIF.
    lt_tabs = VALUE #( ( name = c_tab-columns value = `Displayed Columns` ) ).
    IF ms_options-columns_only = abap_false.
      lt_tabs = VALUE #( BASE lt_tabs
        ( name = c_tab-sort value = `Sort Order` )
        ( name = c_tab-filter value = `Filter` )
        ( name = c_tab-display value = `Display` ) ).
    ENDIF.
    DATA(lv_panel) = SWITCH string( mv_tab
      WHEN c_tab-columns THEN render_columns( )
      WHEN c_tab-sort THEN render_sort( )
      WHEN c_tab-filter THEN mo_filter->chooser_html( ms_settings-fieldcat )
      WHEN c_tab-display THEN render_display( ) ).
    IF ms_options-save IS NOT INITIAL AND ms_settings-variant-report IS NOT INITIAL.
      lv_save = button( iv_action = `SAVE_AS`
                        iv_label  = `Save As...`
                        iv_icon   = `ICON_SYSTEM_SAVE`
                        iv_text   = `Save As...` ).
    ENDIF.
    result = mo_control->dialog_html(
      title  = mv_title
      body   = tab_strip( it_tabs  = lt_tabs
                          iv_panel = lv_panel )
      footer = confirm_buttons( iv_action  = `APPLY`
                                iv_between = lv_save )
      cancel = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                 params = VALUE #( ( `CANCEL` ) ) ) ).
  ENDMETHOD.

  METHOD render_columns.
    DATA lv_rows TYPE string.

    DATA(lt_chosen) = chosen_fields( ).
    DATA(lv_numeric) = abap_false.
    LOOP AT lt_chosen INTO DATA(lv_fieldname).
      DATA(ls_fieldcat) = ms_settings-fieldcat[ fieldname = lv_fieldname ].
      DATA(lv_more) = ``.
      IF line_exists( ms_options-numeric[ table_line = lv_fieldname ] ).
        lv_numeric = abap_true.
        lv_more = selection( iv_name   = |layout_sum:{ lv_fieldname }|
                             iv_label  = |Aggregation { column_text( lv_fieldname ) }|
                             iv_value  = ls_fieldcat-do_sum
                             it_values = VALUE #( ( name = `` value = `` )
                                                  ( name = `X` value = `Total` )
                                                  ( name = `C` value = `Mean Value` )
                                                  ( name = `A` value = `Minimum` )
                                                  ( name = `B` value = `Maximum` ) ) ).
      ENDIF.
      lv_rows = lv_rows && list_row( iv_fieldname = lv_fieldname
                                     iv_more      = lv_more ).
    ENDLOOP.
    result = chooser( iv_title  = `Displayed Columns`
                      iv_head   = COND #( WHEN lv_numeric = abap_true
                                          THEN |<span>{ zcl_gg_host_icons=>icon( iv_name  = `ICON_SET_SUM`
                                                                                 iv_label = `Aggregation` ) }</span>| )
                      iv_chosen = lv_rows
                      it_chosen = lt_chosen ).
  ENDMETHOD.

  METHOD render_sort.
    DATA lv_rows TYPE string.

    DATA(lv_totals) = has_totals( ).
    LOOP AT ms_settings-sort INTO DATA(ls_sort).
      DATA(lv_label) = column_text( ls_sort-fieldname ).
      DATA(lv_more) = selection( iv_name   = |layout_dir:{ ls_sort-fieldname }|
                                 iv_label  = |Sort Direction { lv_label }|
                                 iv_value  = COND string( WHEN ls_sort-down = abap_true THEN `D` ELSE `U` )
                                 it_values = VALUE #( ( name = `U` value = `Ascending (&#8593;)` )
                                                      ( name = `D` value = `Descending (&#8595;)` ) ) ).
      IF lv_totals = abap_true.
        lv_more = lv_more && |<input type="checkbox" class="gg-dialog-subtotal" aria-label="Subtotal { lv_label }" value="X"|
          && | name="{ mo_control->frontend_field_name( |layout_sub:{ ls_sort-fieldname }| ) }"{ COND string( WHEN ls_sort-subtot = abap_true THEN ` checked` ) }>|.
      ENDIF.
      lv_rows = lv_rows && list_row( iv_fieldname = ls_sort-fieldname
                                     iv_more      = lv_more ).
    ENDLOOP.
    result = chooser( iv_title  = `Sort criteria`
                      iv_head   = |<span>Sort Direction</span>{ COND string( WHEN lv_totals = abap_true THEN `<span class="gg-dialog-subtotal">Subtotal</span>` ) }|
                      iv_chosen = lv_rows
                      it_chosen = chosen_fields( ) ).
  ENDMETHOD.

  METHOD render_display.
    DATA(ls_layout) = ms_settings-layout.
    result = |<div class="gg-dialog-options">|
      && checkbox( iv_name    = `layout_no_hgridln`
                   iv_label   = `Without horizontal gridlines`
                   iv_checked = ls_layout-no_hgridln )
      && checkbox( iv_name    = `layout_no_vgridln`
                   iv_label   = `Without vertical gridlines`
                   iv_checked = ls_layout-no_vgridln )
      && checkbox( iv_name    = `layout_no_headers`
                   iv_label   = `Without column headings`
                   iv_checked = ls_layout-no_headers )
      && checkbox( iv_name    = `layout_no_merging`
                   iv_label   = `Without cell merging during sorts`
                   iv_checked = ls_layout-no_merging )
      && checkbox( iv_name    = `layout_cwidth_opt`
                   iv_label   = `With optimum column width`
                   iv_checked = xsdbool( ls_layout-cwidth_opt IS NOT INITIAL ) )
      && checkbox( iv_name    = `layout_zebra`
                   iv_label   = `With striped patt.`
                   iv_checked = ls_layout-zebra )
      && checkbox( iv_name    = `layout_totals_bef`
                   iv_label   = `Display totals lines above the entries`
                   iv_checked = ls_layout-totals_bef )
      && |</div>|.
  ENDMETHOD.

  METHOD chooser.
    DATA lv_set TYPE string.

    LOOP AT ms_settings-fieldcat INTO DATA(ls_fieldcat) WHERE tech IS INITIAL.
      IF NOT line_exists( it_chosen[ table_line = ls_fieldcat-fieldname ] )
          AND ( mv_group IS INITIAL OR ls_fieldcat-sp_group = mv_group ).
        lv_set = lv_set && list_row( iv_fieldname = ls_fieldcat-fieldname ).
      ENDIF.
    ENDLOOP.
    DATA(lv_tools) = button( iv_action = `UP`
                             iv_label  = `Move up`
                             iv_icon   = `chevron-up` )
      && button( iv_action = `DOWN`
                 iv_label  = `Move down`
                 iv_icon   = `chevron-down` )
      && button( iv_action = `TOP`
                 iv_label  = `Move to the top`
                 iv_icon   = `first-page` )
      && button( iv_action = `BOTTOM`
                 iv_label  = `Move to the bottom`
                 iv_icon   = `last-page` ).
    result = |<div class="gg-dialog-chooser"><div class="gg-dialog-columns gg-dialog-chosen" role="group" aria-label="{ iv_title }"><div class="gg-dialog-list-tools">{ lv_tools }</div><h4>{ iv_title }</h4>|
      && |<div class="gg-dialog-column-head"><span>Column Name</span>{ iv_head }</div><ul>{ iv_chosen }</ul></div><div class="gg-dialog-chooser-buttons">|
      && button( iv_action = `HIDE`
                 iv_label  = `Remove from the list`
                 iv_icon   = `ICON_PAGE_RIGHT` )
      && button( iv_action = `SHOW`
                 iv_label  = `Add to the list`
                 iv_icon   = `ICON_PAGE_LEFT` )
      && |</div><div class="gg-dialog-columns" role="group" aria-label="Column Set"><div class="gg-dialog-list-tools">{ group_selection( ) }</div><h4>Column Set</h4>|
      && |<div class="gg-dialog-column-head"><span>Column Name</span></div><ul>{ lv_set }</ul></div></div>|.
  ENDMETHOD.

  METHOD group_selection.
    IF ms_options-groups IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lt_groups) = VALUE cl_alv_search_dialog=>ty_fields( ( value = `All Columns` ) ).
    LOOP AT ms_options-groups INTO DATA(ls_group).
      APPEND VALUE #( name  = ls_group-sp_group
                      value = ls_group-text ) TO lt_groups.
    ENDLOOP.
    DATA(lv_event) = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                       params = VALUE #( ( `GROUP` ) ) ).
    result = selection( iv_name   = `layout_group`
                        iv_label  = `Column group`
                        iv_value  = mv_group
                        it_values = lt_groups
                        iv_event  = lv_event ).
  ENDMETHOD.

  METHOD list_row.
    DATA(lv_event) = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                       params = VALUE #( ( `MOVE` ) ( CONV string( iv_fieldname ) ) ) ).
    result = |<li><label data-gg-dblclick-event="{ lv_event }"><input type="checkbox" name="{ mo_control->frontend_field_name( |layout_mark:{ iv_fieldname }| ) }" value="X"|
      && |{ COND string( WHEN line_exists( mt_marked[ table_line = iv_fieldname ] ) THEN ` checked` ) }>{ column_text( iv_fieldname ) }</label>{ iv_more }</li>|.
  ENDMETHOD.

  METHOD selection.
    LOOP AT it_values INTO DATA(ls_value).
      result = result && |<option value="{ ls_value-name }"{ COND string( WHEN ls_value-name = iv_value THEN ` selected` ) }>|
        && |{ zcl_gg_gui_runtime=>escape_html( ls_value-value ) }</option>|.
    ENDLOOP.
    DATA(lv_change) = COND string( WHEN iv_event IS NOT INITIAL THEN | data-gg-change-event="{ iv_event }"| ).
    result = |<select name="{ mo_control->frontend_field_name( iv_name ) }" aria-label="{ iv_label }"{ lv_change }>{ result }</select>|.
  ENDMETHOD.

  METHOD render_save.
    DATA lv_panel TYPE string.

    IF mv_tab = c_tab-with.
      IF ms_settings-sort IS NOT INITIAL.
        lv_panel = checkbox( iv_name    = `layout_with_sort`
                             iv_label   = `Sorting`
                             iv_checked = mv_with_sort ).
      ENDIF.
      IF ms_settings-filter IS NOT INITIAL.
        lv_panel = lv_panel && checkbox( iv_name    = `layout_with_filter`
                                         iv_label   = `Filter`
                                         iv_checked = mv_with_filter ).
      ENDIF.
      lv_panel = |<div class="gg-dialog-options">{ lv_panel }</div>|.
    ELSE.
      lv_panel = layouts_table( iv_title = `Overview of Layouts`
                                iv_pick  = ``
                                iv_link  = abap_false
                                iv_owner = abap_false )
        && |<div class="gg-dialog-fields"><label>Layout<input type="text" autofocus maxlength="12" size="12"|
        && | name="{ mo_control->frontend_field_name( `layout_name` ) }" value="{ zcl_gg_gui_runtime=>escape_html( mv_name ) }"></label>|
        && |<label>Name:<input type="text" maxlength="40" name="{ mo_control->frontend_field_name( `layout_text` ) }" value="{ zcl_gg_gui_runtime=>escape_html( mv_text ) }"></label>|
        && checkbox( iv_name    = `layout_specific`
                     iv_label   = `User-Specific`
                     iv_checked = mv_specific
                     iv_fixed   = xsdbool( ms_options-save <> 'A' ) ).
      IF ms_options-default = abap_true.
        lv_panel = lv_panel && checkbox( iv_name    = `layout_default`
                                         iv_label   = `Default setting`
                                         iv_checked = mv_default ).
      ENDIF.
      lv_panel = lv_panel && `</div>`.
    ENDIF.
    IF mv_error IS NOT INITIAL.
      lv_panel = |{ lv_panel }<p class="gg-alv-layout-error" role="alert">{ zcl_gg_gui_runtime=>escape_html( mv_error ) }</p>|.
    ENDIF.
    result = mo_control->dialog_html(
      title  = mv_title
      body   = tab_strip( it_tabs  = VALUE #( ( name = c_tab-with value = `Save with` )
                                              ( name = c_tab-name value = `Save as...` ) )
                          iv_panel = lv_panel )
      footer = confirm_buttons( iv_action = `SAVE` )
      cancel = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                 params = VALUE #( ( `CANCEL` ) ) ) ).
  ENDMETHOD.

  METHOD render_choose.
    DATA lv_scopes TYPE string.

    LOOP AT VALUE cl_alv_search_dialog=>ty_fields( ( name = `` value = `All` )
                                                 ( name = `U` value = `User-Specific` )
                                                 ( name = `X` value = `Standard` ) ) INTO DATA(ls_scope).
      lv_scopes = lv_scopes && |<option value="{ ls_scope-name }"{ COND string( WHEN ls_scope-name = mv_scope THEN ` selected` ) }>{ ls_scope-value }</option>|.
    ENDLOOP.
    DATA(lv_event) = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                       params = VALUE #( ( `SCOPE` ) ) ).
    result = mo_control->dialog_html(
      title  = mv_title
      body   = |<div class="gg-dialog-fields"><label>Layout Setting<select name="{ mo_control->frontend_field_name( `layout_scope` ) }" data-gg-change-event="{ lv_event }">{ lv_scopes }</select></label></div>|
            && layouts_table( iv_title = `Overview of Layouts`
                              iv_pick  = `radio`
                              iv_link  = abap_true
                              iv_owner = abap_false )
      footer = confirm_buttons( iv_action = `PICK` )
      cancel = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                 params = VALUE #( ( `CANCEL` ) ) ) ).
  ENDMETHOD.

  METHOD render_manage.
    DATA(lv_tools) = button( iv_action = `DELETE`
                             iv_label  = `Delete layout`
                             iv_icon   = `ICON_DELETE` ).
    IF ms_options-default = abap_true.
      lv_tools = lv_tools && button( iv_action = `DEFAULT`
                                     iv_label  = `Define default setting`
                                     iv_icon   = `ICON_CHECKED` ).
    ENDIF.
    IF mv_error IS NOT INITIAL.
      DATA(lv_error) = |<p class="gg-alv-layout-error" role="alert">{ zcl_gg_gui_runtime=>escape_html( mv_error ) }</p>|.
    ENDIF.
    result = mo_control->dialog_html(
      title  = mv_title
      body   = |<div class="gg-dialog-list-tools">{ lv_tools }</div>|
            && layouts_table( iv_title = `User layout`
                              iv_pick  = `checkbox`
                              iv_link  = abap_false
                              iv_owner = abap_true )
            && lv_error
      footer = confirm_buttons( iv_action = `CANCEL` )
      cancel = mo_control->frontend_event_value( event  = 'LAYOUT'
                                                 params = VALUE #( ( `CANCEL` ) ) ) ).
  ENDMETHOD.

  METHOD layouts_table.
    DATA lv_cells TYPE string.

    LOOP AT zcl_gg_alv_layouts=>get_layouts( ms_settings-variant ) INTO DATA(ls_layout).
      IF ( mv_scope = 'U' AND ls_layout-username IS INITIAL ) OR ( mv_scope = 'X' AND ls_layout-username IS NOT INITIAL ).
        CONTINUE.
      ENDIF.
      DATA(lv_name) = zcl_gg_gui_runtime=>escape_html( CONV string( ls_layout-variant ) ).
      DATA(lv_checked) = COND string( WHEN iv_pick = `radio` AND ls_layout-variant = ms_settings-variant-variant THEN ` checked` ).
      lv_cells = COND #( WHEN iv_pick = `radio`
        THEN |<td><input type="radio" name="{ mo_control->frontend_field_name( `layout_pick` ) }" value="{ lv_name }" aria-label="Mark { lv_name }"{ lv_checked }></td>|
        WHEN iv_pick = `checkbox`
        THEN |<td><input type="checkbox" name="{ mo_control->frontend_field_name( |layout_pick:{ lv_name }| ) }" value="X" aria-label="Mark { lv_name }"></td>| ).
      lv_cells = lv_cells && |<td>{ COND string( WHEN iv_link = abap_true
                                                 THEN button( iv_action = `LOAD`
                                                              iv_name   = CONV #( ls_layout-variant )
                                                              iv_label  = CONV #( ls_layout-variant )
                                                              iv_text   = CONV #( ls_layout-variant ) )
                                                 ELSE lv_name ) }</td><td>{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_layout-text ) ) }</td>|.
      IF ms_options-default = abap_true.
        lv_cells = lv_cells && |<td>{ COND string( WHEN ls_layout-default = abap_true
                                                   THEN zcl_gg_host_icons=>icon( iv_name  = `ICON_CHECKED`
                                                                                 iv_label = `Default` ) ) }</td>|.
      ENDIF.
      IF iv_owner = abap_true.
        lv_cells = |{ lv_cells }<td>{ zcl_gg_gui_runtime=>escape_html( CONV string( ls_layout-username ) ) }</td>|.
      ENDIF.
      result = |{ result }<tr>{ lv_cells }</tr>|.
    ENDLOOP.
    result = |<div class="gg-dialog-layouts" role="group" aria-label="{ iv_title }"><h4>{ iv_title }</h4><table><thead><tr>|
      && |{ COND string( WHEN iv_pick IS NOT INITIAL THEN `<td></td>` ) }<th scope="col">Layout</th><th scope="col">Layout Description</th>|
      && |{ COND string( WHEN ms_options-default = abap_true THEN `<th scope="col">Default Setting</th>` ) }|
      && |{ COND string( WHEN iv_owner = abap_true THEN `<th scope="col">User-Specific</th>` ) }</tr></thead><tbody>{ result }</tbody></table></div>|.
  ENDMETHOD.

  METHOD column_text.
    READ TABLE ms_settings-fieldcat INTO DATA(ls_fieldcat) WITH KEY fieldname = iv_fieldname.
    result = zcl_gg_gui_runtime=>escape_html( COND string( WHEN ls_fieldcat-scrtext_l IS NOT INITIAL THEN ls_fieldcat-scrtext_l
                                                           WHEN ls_fieldcat-coltext IS NOT INITIAL THEN ls_fieldcat-coltext
                                                           ELSE iv_fieldname ) ).
  ENDMETHOD.

  METHOD input.
    READ TABLE it_input INTO DATA(ls_input) WITH KEY name = iv_name.
    IF sy-subrc = 0.
      result = ls_input-value.
    ENDIF.
  ENDMETHOD.

  METHOD has_totals.
    LOOP AT ms_settings-fieldcat TRANSPORTING NO FIELDS WHERE do_sum IS NOT INITIAL.
      result = abap_true.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_kind_allowed.
    result = SWITCH #( ms_options-save
      WHEN 'A' THEN abap_true
      WHEN 'U' THEN iv_specific
      WHEN 'X' THEN xsdbool( iv_specific = abap_false )
      ELSE abap_false ).
  ENDMETHOD.

  METHOD execute.
    CLEAR: ev_closed, mv_error.
    IF mv_function = c_change AND mv_tab = c_tab-filter
        AND ( iv_action CP 'FLT_*' OR iv_action = 'FILTER' OR mo_filter->is_asking_values( ) = abap_true ).
      filter_action( iv_action = iv_action
                     iv_name   = iv_name
                     it_input  = it_input ).
      RETURN.
    ENDIF.
    IF iv_action <> 'CANCEL'.
      read_tab( it_input ).
    ENDIF.
    CASE iv_action.
      WHEN 'CANCEL'.
        ev_closed = abap_true.
        RETURN.
      WHEN 'TAB'.
        CLEAR mt_marked.
        mv_tab = iv_name.
        RETURN.
      WHEN 'UP' OR 'DOWN' OR 'TOP' OR 'BOTTOM' OR 'SHOW' OR 'HIDE'.
        move_fields( iv_action ).
        RETURN.
      WHEN 'MOVE'.
        mt_marked = VALUE #( ( CONV #( iv_name ) ) ).
        DATA(lt_chosen) = chosen_fields( ).
        move_fields( COND #( WHEN line_exists( lt_chosen[ table_line = mt_marked[ 1 ] ] ) THEN `HIDE` ELSE `SHOW` ) ).
        RETURN.
      WHEN 'SAVE_AS'.
        start_save( ).
        RETURN.
      WHEN 'SCOPE'.
        mv_scope = input( iv_name  = `layout_scope`
                          it_input = it_input ).
        RETURN.
      WHEN 'GROUP'.
        mv_group = input( iv_name  = `layout_group`
                          it_input = it_input ).
        RETURN.
      WHEN 'DELETE' OR 'DEFAULT'.
        manage_layouts( iv_action = iv_action
                        it_input  = it_input ).
        RETURN.
      WHEN 'SAVE'.
        save_layout( ).
      WHEN 'LOAD'.
        load_layout( iv_name ).
      WHEN 'PICK'.
        load_layout( input( iv_name  = `layout_pick`
                            it_input = it_input ) ).
    ENDCASE.
    IF mv_error IS INITIAL.
      cs_settings = ms_settings.
      ev_closed = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD read_tab.
    CASE mv_tab.
      WHEN c_tab-columns.
        read_columns( it_input ).
      WHEN c_tab-sort.
        read_sort( it_input ).
      WHEN c_tab-display.
        read_display( it_input ).
      WHEN c_tab-with OR c_tab-name.
        read_save( it_input ).
    ENDCASE.
    IF mv_function <> c_change.
      RETURN.
    ENDIF.
    CLEAR mt_marked.
    LOOP AT it_input INTO DATA(ls_input) WHERE value IS NOT INITIAL.
      IF ls_input-name CP 'layout_mark:*'.
        APPEND CONV lvc_fname( substring_after( val = ls_input-name
                                                sub = ':' ) ) TO mt_marked.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_columns.
    LOOP AT it_input INTO DATA(ls_input).
      IF ls_input-name NP 'layout_sum:*'.
        CONTINUE.
      ENDIF.
      DATA(lv_fieldname) = CONV lvc_fname( substring_after( val = ls_input-name
                                                            sub = ':' ) ).
      READ TABLE ms_settings-fieldcat ASSIGNING FIELD-SYMBOL(<ls_fieldcat>) WITH KEY fieldname = lv_fieldname.
      IF sy-subrc = 0 AND line_exists( ms_options-numeric[ table_line = lv_fieldname ] ).
        <ls_fieldcat>-do_sum = ls_input-value.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_sort.
    DATA(lv_totals) = has_totals( ).
    LOOP AT ms_settings-sort ASSIGNING FIELD-SYMBOL(<ls_sort>).
      DATA(lv_direction) = input( iv_name  = |layout_dir:{ <ls_sort>-fieldname }|
                                  it_input = it_input ).
      IF lv_direction IS NOT INITIAL.
        <ls_sort>-down = xsdbool( lv_direction = 'D' ).
        <ls_sort>-up = xsdbool( lv_direction <> 'D' ).
      ENDIF.
      IF lv_totals = abap_true.
        <ls_sort>-subtot = xsdbool( input( iv_name  = |layout_sub:{ <ls_sort>-fieldname }|
                                           it_input = it_input ) IS NOT INITIAL ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_display.
    ms_settings-layout-no_hgridln = input( iv_name  = `layout_no_hgridln`
                                           it_input = it_input ).
    ms_settings-layout-no_vgridln = input( iv_name  = `layout_no_vgridln`
                                           it_input = it_input ).
    ms_settings-layout-no_headers = input( iv_name  = `layout_no_headers`
                                           it_input = it_input ).
    ms_settings-layout-no_merging = input( iv_name  = `layout_no_merging`
                                           it_input = it_input ).
    ms_settings-layout-cwidth_opt = input( iv_name  = `layout_cwidth_opt`
                                           it_input = it_input ).
    ms_settings-layout-zebra = input( iv_name  = `layout_zebra`
                                      it_input = it_input ).
    ms_settings-layout-totals_bef = input( iv_name  = `layout_totals_bef`
                                           it_input = it_input ).
  ENDMETHOD.

  METHOD read_save.
    IF mv_tab = c_tab-with.
      mv_with_sort = xsdbool( input( iv_name  = `layout_with_sort`
                                     it_input = it_input ) IS NOT INITIAL ).
      mv_with_filter = xsdbool( input( iv_name  = `layout_with_filter`
                                       it_input = it_input ) IS NOT INITIAL ).
      RETURN.
    ENDIF.
    mv_name = to_upper( condense( input( iv_name  = `layout_name`
                                         it_input = it_input ) ) ).
    mv_text = input( iv_name  = `layout_text`
                     it_input = it_input ).
    mv_default = input( iv_name  = `layout_default`
                        it_input = it_input ).
    IF ms_options-save = 'A'.
      mv_specific = input( iv_name  = `layout_specific`
                           it_input = it_input ).
    ENDIF.
  ENDMETHOD.

  METHOD chosen_fields.
    IF mv_tab = c_tab-sort.
      result = VALUE #( FOR ls_sort IN ms_settings-sort ( ls_sort-fieldname ) ).
    ELSE.
      result = zcl_gg_alv_layouts=>shown_fields( ms_settings-fieldcat ).
    ENDIF.
  ENDMETHOD.

  METHOD set_chosen_fields.
    DATA lt_sort TYPE lvc_t_sort.

    IF mv_tab = c_tab-columns.
      zcl_gg_alv_layouts=>show_fields(
        EXPORTING
          it_fields   = CONV #( it_fields )
        CHANGING
          ct_fieldcat = ms_settings-fieldcat ).
      RETURN.
    ENDIF.
    LOOP AT it_fields INTO DATA(lv_fieldname).
      DATA(ls_sort) = VALUE lvc_s_sort( ms_settings-sort[ fieldname = lv_fieldname ] DEFAULT VALUE #( fieldname = lv_fieldname
                                                                                                      up        = abap_true ) ).
      ls_sort-spos = sy-tabix.
      APPEND ls_sort TO lt_sort.
    ENDLOOP.
    ms_settings-sort = lt_sort.
  ENDMETHOD.

  METHOD move_fields.
    DATA lt_fields TYPE ty_fieldnames.
    DATA lt_moved TYPE ty_fieldnames.
    DATA lt_rest TYPE ty_fieldnames.
    DATA lv_index TYPE i.

    lt_fields = chosen_fields( ).
    IF iv_action = 'SHOW'.
      LOOP AT mt_marked INTO DATA(lv_new).
        IF NOT line_exists( lt_fields[ table_line = lv_new ] ).
          APPEND lv_new TO lt_fields.
        ENDIF.
      ENDLOOP.
      CLEAR mt_marked.
      set_chosen_fields( lt_fields ).
      RETURN.
    ENDIF.
    LOOP AT lt_fields INTO DATA(lv_field).
      IF line_exists( mt_marked[ table_line = lv_field ] ).
        APPEND lv_field TO lt_moved.
      ELSE.
        APPEND lv_field TO lt_rest.
      ENDIF.
    ENDLOOP.
    CASE iv_action.
      WHEN 'HIDE'.
        lt_fields = lt_rest.
        CLEAR mt_marked.
      WHEN 'TOP'.
        lt_fields = lt_moved.
        APPEND LINES OF lt_rest TO lt_fields.
      WHEN 'BOTTOM'.
        lt_fields = lt_rest.
        APPEND LINES OF lt_moved TO lt_fields.
      WHEN 'UP'.
        LOOP AT lt_fields INTO lv_field.
          lv_index = sy-tabix.
          IF lv_index > 1 AND line_exists( lt_moved[ table_line = lv_field ] ) AND NOT line_exists( lt_moved[ table_line = lt_fields[ lv_index - 1 ] ] ).
            DELETE lt_fields INDEX lv_index.
            INSERT lv_field INTO lt_fields INDEX lv_index - 1.
          ENDIF.
        ENDLOOP.
      WHEN 'DOWN'.
        lv_index = lines( lt_fields ) - 1.
        WHILE lv_index > 0.
          lv_field = lt_fields[ lv_index ].
          IF line_exists( lt_moved[ table_line = lv_field ] ) AND NOT line_exists( lt_moved[ table_line = lt_fields[ lv_index + 1 ] ] ).
            DELETE lt_fields INDEX lv_index.
            INSERT lv_field INTO lt_fields INDEX lv_index + 1.
          ENDIF.
          lv_index = lv_index - 1.
        ENDWHILE.
    ENDCASE.
    set_chosen_fields( lt_fields ).
  ENDMETHOD.

  METHOD filter_action.
* The window for the values lies over this one and returns to it.
    IF iv_action = 'CANCEL'.
      mo_filter->leave_values( ).
      RETURN.
    ENDIF.
    mo_filter->filter(
      EXPORTING
        iv_action = iv_action
        iv_name   = iv_name
        it_input  = it_input
      IMPORTING
        ev_closed = DATA(lv_closed)
      CHANGING
        ct_filter = ms_settings-filter ).
    IF lv_closed = abap_true.
      mo_filter->leave_values( ).
    ENDIF.
    IF mo_filter->is_asking_values( ) = abap_false.
      ms_settings-filter = mo_filter->conditions( ).
    ENDIF.
  ENDMETHOD.

  METHOD save_layout.
    IF mv_name IS INITIAL OR mv_name = '/'.
      mv_error = 'Enter a name for the layout'.
    ELSEIF is_kind_allowed( mv_specific ) = abap_false.
      mv_error = 'This kind of layout cannot be saved here'.
    ELSEIF mv_specific = abap_false AND mv_name NP '/*'.
      mv_error = 'The name of a standard layout must begin with "/"'.
    ELSEIF mv_specific = abap_true AND mv_name CP '/*'.
      mv_error = 'The name of a user-specific layout must begin with a letter'.
    ENDIF.
    IF mv_error IS NOT INITIAL.
      mv_tab = c_tab-name.
      RETURN.
    ENDIF.
    DATA(ls_layout) = zcl_gg_alv_layouts=>layout_of( it_fieldcat = ms_settings-fieldcat
                                                     it_sort     = COND #( WHEN mv_with_sort = abap_true THEN ms_settings-sort )
                                                     it_filter   = COND #( WHEN mv_with_filter = abap_true THEN ms_settings-filter )
                                                     is_layout   = ms_settings-layout ).
    ls_layout-variant = mv_name.
    IF mv_specific = abap_true.
      ls_layout-username = sy-uname.
    ENDIF.
    ls_layout-report = ms_settings-variant-report.
    ls_layout-handle = ms_settings-variant-handle.
    ls_layout-text = mv_text.
    ls_layout-default = mv_default.
    zcl_gg_alv_layouts=>save_layout( ls_layout ).
    ms_settings-variant-variant = ls_layout-variant.
    ms_settings-variant-text = ls_layout-text.
  ENDMETHOD.

  METHOD load_layout.
    DATA(ls_layout) = zcl_gg_alv_layouts=>read_layout( VALUE #( BASE ms_settings-variant variant = iv_name ) ).
    IF ls_layout-variant IS INITIAL.
      RETURN.
    ENDIF.
    zcl_gg_alv_layouts=>apply_layout(
      EXPORTING
        is_layout   = ls_layout
      CHANGING
        ct_fieldcat = ms_settings-fieldcat
        ct_sort     = ms_settings-sort
        ct_filter   = ms_settings-filter
        cs_layout   = ms_settings-layout ).
    ms_settings-variant-variant = ls_layout-variant.
    ms_settings-variant-text = ls_layout-text.
  ENDMETHOD.

  METHOD manage_layouts.
    LOOP AT it_input INTO DATA(ls_input) WHERE value IS NOT INITIAL.
      IF ls_input-name NP 'layout_pick:*'.
        CONTINUE.
      ENDIF.
      DATA(ls_layout) = zcl_gg_alv_layouts=>read_layout( VALUE #( BASE ms_settings-variant variant = substring_after( val = ls_input-name
                                                                                                                      sub = ':' ) ) ).
      IF ls_layout-variant IS INITIAL.
        CONTINUE.
      ENDIF.
      IF is_kind_allowed( xsdbool( ls_layout-username IS NOT INITIAL ) ) = abap_false.
        mv_error = 'This layout cannot be changed in the save mode'.
        CONTINUE.
      ENDIF.
      IF iv_action = 'DELETE'.
        zcl_gg_alv_layouts=>delete_layout( VALUE #( BASE ms_settings-variant variant = ls_layout-variant ) ).
      ELSE.
        ls_layout-default = xsdbool( ls_layout-default = abap_false ).
        zcl_gg_alv_layouts=>save_layout( ls_layout ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

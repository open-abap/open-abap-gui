CLASS cl_gui_toolbar DEFINITION PUBLIC INHERITING FROM cl_gui_control GLOBAL FRIENDS cl_gui_control.
  PUBLIC SECTION.

    CONSTANTS m_id_function_selected TYPE i VALUE 1.
    CONSTANTS m_id_dropdown_clicked TYPE i VALUE 2.

    CONSTANTS m_mode_vertical TYPE i VALUE 1.
    CONSTANTS m_mode_horizontal TYPE i VALUE 0.

    DATA m_table_button TYPE ttb_button READ-ONLY.

    METHODS constructor
      IMPORTING
        parent       TYPE REF TO cl_gui_container
        display_mode TYPE i OPTIONAL.

    METHODS add_button
      IMPORTING
        fcode       TYPE ui_func
        icon        TYPE c
        is_disabled TYPE abap_bool OPTIONAL
        butn_type   TYPE i
        text        TYPE char40 OPTIONAL
        quickinfo   TYPE text30 OPTIONAL
        is_checked  TYPE c OPTIONAL
      EXCEPTIONS
        cntl_error
        cntb_btype_error
        cntb_error_fcode.

    EVENTS dropdown_clicked
      EXPORTING
        VALUE(fcode) TYPE ui_func
        VALUE(posx)  TYPE i
        VALUE(posy)  TYPE i.

    METHODS assign_static_ctxmenu_table
      IMPORTING
        table_ctxmenu TYPE any.

    METHODS track_context_menu
      IMPORTING
        context_menu TYPE REF TO cl_ctmenu
        posx         TYPE i
        posy         TYPE i
      EXCEPTIONS
        ctmenu_error.

    METHODS set_button_info
      IMPORTING
        fcode     TYPE ui_func
        icon      TYPE iconname OPTIONAL
        text      TYPE char40 OPTIONAL
        quickinfo TYPE char30 OPTIONAL.

    METHODS set_static_ctxmenu
      IMPORTING
        fcode   TYPE clike
        icon    TYPE clike OPTIONAL
        ctxmenu TYPE any OPTIONAL
        btntype TYPE i OPTIONAL.

    EVENTS function_selected
      EXPORTING
        VALUE(fcode) TYPE any.

    METHODS add_button_group
      IMPORTING
        data_table                TYPE ttb_button
        g_target_editor_maximized TYPE abap_bool OPTIONAL.

    CLASS-METHODS fill_buttons_data_table
      IMPORTING
        fcode      TYPE ui_func
        icon       TYPE c
        disabled   TYPE c OPTIONAL
        butn_type  TYPE i
        text       TYPE clike OPTIONAL
        quickinfo  TYPE clike OPTIONAL
        checked    TYPE c OPTIONAL
      CHANGING
        data_table TYPE ttb_button
      EXCEPTIONS
        cntb_btype_error.

    METHODS set_button_state
      IMPORTING
        enabled TYPE c DEFAULT 'X'
        checked TYPE c DEFAULT ' '
        fcode   TYPE ui_func
      EXCEPTIONS
        cntl_error
        cntb_error_fcode.

    METHODS delete_button
      IMPORTING
        fcode TYPE ui_func
      EXCEPTIONS
        cntl_error
        cntb_error_fcode.

    METHODS set_button_visible
      IMPORTING
        visible TYPE c DEFAULT 'X'
        fcode   TYPE ui_func
      EXCEPTIONS
        cntl_error
        cntb_error_fcode.
    METHODS free REDEFINITION.

  PROTECTED SECTION.
    METHODS dispatch_frontend_event REDEFINITION.
    METHODS is_application_event REDEFINITION.
    METHODS leave_page REDEFINITION.

  PRIVATE SECTION.
    METHODS press_button
      IMPORTING
        fcode TYPE ui_func.

    METHODS press_dropdown
      IMPORTING
        fcode TYPE ui_func
        posx  TYPE i DEFAULT 0
        posy  TYPE i DEFAULT 0.

* A hidden button keeps its place among the others.
    DATA mt_buttons TYPE ttb_button.
    DATA mv_vertical TYPE abap_bool.
    DATA mt_hidden TYPE HASHED TABLE OF ui_func WITH UNIQUE KEY table_line.
    TYPES: BEGIN OF ty_menu,
             fcode TYPE ui_func,
             items TYPE zcl_gg_context_menu_state=>ty_items,
           END OF ty_menu.
    DATA mt_menus TYPE HASHED TABLE OF ty_menu WITH UNIQUE KEY fcode.
* The menu the program opened with track_context_menu. It belongs to the
* button whose arrow was pressed, and is open on the next page only. Its
* functions are still valid in the request that page sends.
    DATA mv_dropdown_fcode TYPE ui_func.
    DATA ms_tracked_menu TYPE ty_menu.
    DATA ms_open_menu TYPE ty_menu.

    METHODS refresh_buttons.

    METHODS render_buttons
      IMPORTING
        iv_alv         TYPE abap_bool
      RETURNING
        VALUE(rv_html) TYPE string.

    METHODS render_button
      IMPORTING
        is_button      TYPE stb_button
        iv_alv         TYPE abap_bool
      RETURNING
        VALUE(rv_html) TYPE string.

* The menu of a button, or the button that asks the program for it.
    METHODS render_menu
      IMPORTING
        is_button      TYPE stb_button
        iv_content     TYPE string
      RETURNING
        VALUE(rv_html) TYPE string.
ENDCLASS.

CLASS cl_gui_toolbar IMPLEMENTATION.
  METHOD refresh_buttons.
    CLEAR m_table_button.
    LOOP AT mt_buttons INTO DATA(ls_button).
      IF NOT line_exists( mt_hidden[ table_line = ls_button-function ] ).
        APPEND ls_button TO m_table_button.
      ENDIF.
    ENDLOOP.
    cl_gui_control=>set_buttons( control = me
                                 buttons = m_table_button ).
  ENDMETHOD.

  METHOD set_button_visible.
    IF NOT line_exists( mt_buttons[ function = fcode ] ).
      RAISE cntb_error_fcode.
    ENDIF.
    IF visible IS INITIAL.
      INSERT fcode INTO TABLE mt_hidden.
    ELSE.
      DELETE TABLE mt_hidden FROM fcode.
    ENDIF.
    refresh_buttons( ).
  ENDMETHOD.

  METHOD delete_button.
    IF NOT line_exists( mt_buttons[ function = fcode ] ).
      RAISE cntb_error_fcode.
    ENDIF.
    DELETE mt_buttons WHERE function = fcode.
    DELETE TABLE mt_hidden FROM fcode.
    DELETE mt_menus WHERE fcode = fcode.
    refresh_buttons( ).
  ENDMETHOD.

  METHOD set_button_state.
    READ TABLE mt_buttons ASSIGNING FIELD-SYMBOL(<button>)
      WITH KEY function = fcode.
    IF sy-subrc <> 0.
      RAISE cntb_error_fcode.
    ENDIF.
    <button>-disabled = COND #( WHEN enabled IS INITIAL THEN 'X' ELSE ' ' ).
    <button>-checked = checked.
    refresh_buttons( ).
  ENDMETHOD.

  METHOD track_context_menu.
    IF context_menu IS NOT BOUND.
      RAISE ctmenu_error.
    ENDIF.
    ms_tracked_menu = VALUE #( fcode = mv_dropdown_fcode
                               items = zcl_gg_context_menu_state=>get_items( context_menu ) ).
  ENDMETHOD.

  METHOD leave_page.
    ms_open_menu = ms_tracked_menu.
    CLEAR ms_tracked_menu.
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    DATA(lv_fcode) = CONV ui_func( VALUE string( params[ 1 ] OPTIONAL ) ).
* An event reaches the program only when the program registered it.
    CASE event.
      WHEN 'FUNCTION'.
        IF line_exists( mt_frontend_events[ eventid = m_id_function_selected ] ).
          press_button( lv_fcode ).
        ENDIF.
      WHEN 'DROPDOWN'.
        IF line_exists( mt_frontend_events[ eventid = m_id_dropdown_clicked ] ).
          press_dropdown( lv_fcode ).
        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD is_application_event.
    DATA(lv_eventid) = COND i( WHEN event = 'DROPDOWN'
                               THEN m_id_dropdown_clicked
                               ELSE m_id_function_selected ).
    READ TABLE mt_frontend_events INTO DATA(ls_event) WITH KEY eventid = lv_eventid.
    result = xsdbool( sy-subrc = 0 AND ls_event-appl_event = abap_true ).
  ENDMETHOD.

  METHOD press_button.
    DATA lt_functions TYPE string_table.

* A function of a menu is selected like a button.
    LOOP AT mt_menus INTO DATA(ls_menu).
      APPEND LINES OF menu_functions( ls_menu-items ) TO lt_functions.
    ENDLOOP.
    APPEND LINES OF menu_functions( ms_open_menu-items ) TO lt_functions.
    APPEND LINES OF menu_functions( ms_tracked_menu-items ) TO lt_functions.
    IF NOT line_exists( lt_functions[ table_line = fcode ] ).
      READ TABLE m_table_button INTO DATA(ls_button)
        WITH KEY function = fcode.
      IF sy-subrc <> 0 OR ls_button-disabled IS NOT INITIAL.
        RETURN.
      ENDIF.
      DATA(lv_index) = sy-tabix.
      CASE ls_button-butn_type.
        WHEN cntb_btype_check.
          mt_buttons[ function = fcode ]-checked = COND #( WHEN ls_button-checked IS INITIAL THEN 'X' ELSE ' ' ).
          refresh_buttons( ).
        WHEN cntb_btype_group.
* The adjacent buttons of the type are one group: only the last one pressed
* is checked.
          WHILE lv_index > 1 AND m_table_button[ lv_index - 1 ]-butn_type = cntb_btype_group.
            lv_index = lv_index - 1.
          ENDWHILE.
          LOOP AT m_table_button INTO DATA(ls_member) FROM lv_index.
            IF ls_member-butn_type <> cntb_btype_group.
              EXIT.
            ENDIF.
            mt_buttons[ function = ls_member-function ]-checked = COND #( WHEN ls_member-function = fcode THEN 'X' ELSE ' ' ).
          ENDLOOP.
          refresh_buttons( ).
      ENDCASE.
    ENDIF.
    RAISE EVENT function_selected EXPORTING fcode = fcode.
  ENDMETHOD.

  METHOD press_dropdown.
    READ TABLE m_table_button INTO DATA(ls_button)
      WITH KEY function = fcode.
    IF sy-subrc = 0 AND ls_button-disabled IS INITIAL
        AND ( ls_button-butn_type = cntb_btype_dropdown OR ls_button-butn_type = cntb_btype_menu ).
      mv_dropdown_fcode = fcode.
      RAISE EVENT dropdown_clicked
        EXPORTING
          fcode = fcode
          posx  = posx
          posy  = posy.
    ENDIF.
  ENDMETHOD.

  METHOD render_buttons.
    LOOP AT m_table_button INTO DATA(ls_button).
      rv_html = rv_html && render_button( is_button = ls_button
                                          iv_alv    = iv_alv ).
    ENDLOOP.
  ENDMETHOD.

  METHOD render_button.
    IF is_button-butn_type = cntb_btype_sep OR is_button-function IS INITIAL.
      rv_html = |<span class="gg-toolbar-separator" role="separator" aria-orientation="vertical"></span>|.
      RETURN.
    ENDIF.
    DATA(lv_icon) = COND string(
      WHEN is_button-icon IS NOT INITIAL
        THEN zcl_gg_host_icons=>icon( iv_name = CONV string( is_button-icon ) ) ).
    DATA(lv_content) = lv_icon && escape_html( CONV string( is_button-text ) ).
    IF is_button-butn_type = cntb_btype_menu.
      rv_html = render_menu( is_button  = is_button
                             iv_content = lv_content ).
      RETURN.
    ENDIF.
    DATA(lv_label) = escape_html( CONV string( COND #( WHEN is_button-text IS INITIAL
                                                       THEN is_button-quickinfo
                                                       ELSE is_button-text ) ) ).
    DATA(lv_class) = state_class( iv_disabled = xsdbool( is_button-disabled IS NOT INITIAL ) ).
    IF iv_alv = abap_true AND is_button-text IS INITIAL.
      lv_class = lv_class && ` gg-alv-tool-button`.
    ENDIF.
    DATA(lv_attributes) = COND string(
      WHEN is_button-checked IS NOT INITIAL THEN ` aria-pressed="true"`
      WHEN is_button-butn_type = cntb_btype_check OR is_button-butn_type = cntb_btype_group THEN ` aria-pressed="false"` ).
    IF is_button-disabled IS NOT INITIAL.
      lv_attributes = lv_attributes && ` disabled aria-disabled="true"`.
    ENDIF.
    rv_html = |<button class="{ lv_class }" type="submit" name="gg_control_event" value="{ frontend_event_value(
                event  = 'FUNCTION'
                params = VALUE #( ( CONV string( is_button-function ) ) ) ) }" formnovalidate |
              && |title="{ escape_html( CONV string( is_button-quickinfo ) ) }" aria-label="{ lv_label }" aria-keyshortcuts="Enter" |
              && |data-toolbar-button-type="{ is_button-butn_type }"{ lv_attributes }>{ lv_content }</button>|.
    IF is_button-butn_type = cntb_btype_dropdown.
      rv_html = |<span class="gg-toolbar-split">{ rv_html }{ render_menu( is_button  = is_button
                                                                          iv_content = `` ) }</span>|.
    ENDIF.
  ENDMETHOD.

  METHOD render_menu.
    DATA ls_menu TYPE ty_menu.
    DATA lv_open TYPE string.

    DATA(lv_label) = escape_html( COND string( WHEN is_button-text IS INITIAL
                                               THEN is_button-quickinfo
                                               ELSE is_button-text ) ).
    IF iv_content IS INITIAL.
      lv_label = |{ lv_label } menu|.
    ENDIF.
    DATA(lv_attributes) = |title="{ escape_html( CONV string( is_button-quickinfo ) ) }" aria-label="{ lv_label }" aria-haspopup="menu"|.
    IF ms_tracked_menu-fcode = is_button-function AND ms_tracked_menu-items IS NOT INITIAL.
      ls_menu = ms_tracked_menu.
      lv_open = ` open`.
    ELSE.
      READ TABLE mt_menus INTO ls_menu WITH TABLE KEY fcode = is_button-function.
    ENDIF.
    DATA(lv_content) = |{ iv_content }<span class="gg-toolbar-arrow" aria-hidden="true">&#9662;</span>|.
    IF ls_menu-items IS INITIAL OR is_button-disabled IS NOT INITIAL.
      rv_html = |<button class="gg-toolbar-menu-button" type="submit" name="gg_control_event" value="{ frontend_event_value(
                  event  = 'DROPDOWN'
                  params = VALUE #( ( CONV string( is_button-function ) ) ) ) }" formnovalidate { lv_attributes }|
                && |{ COND string( WHEN is_button-disabled IS NOT INITIAL THEN ` disabled aria-disabled="true"` ) }>{ lv_content }</button>|.
      RETURN.
    ENDIF.
    rv_html = |<details class="gg-toolbar-dropdown"{ lv_open }><summary { lv_attributes }>{ lv_content }</summary>|
              && menu_html( items = ls_menu-items
                            event = 'FUNCTION'
                            label = CONV string( is_button-text ) )
              && `</details>`.
  ENDMETHOD.

  METHOD fill_buttons_data_table.
    APPEND VALUE #(
      function  = fcode
      icon      = icon
      disabled  = disabled
      butn_type = butn_type
      text      = text
      quickinfo = quickinfo
      checked   = checked ) TO data_table.
  ENDMETHOD.

  METHOD assign_static_ctxmenu_table.
* Each line names a button and its context menu.
    FIELD-SYMBOLS <table> TYPE ANY TABLE.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <fcode> TYPE any.
    FIELD-SYMBOLS <menu> TYPE any.

    ASSIGN table_ctxmenu TO <table>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT <table> ASSIGNING <line>.
      ASSIGN COMPONENT 'FUNCTION' OF STRUCTURE <line> TO <fcode>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      ASSIGN COMPONENT 'CTMENU' OF STRUCTURE <line> TO <menu>.
      IF sy-subrc = 0.
        set_static_ctxmenu( fcode   = <fcode>
                            ctxmenu = <menu> ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD add_button_group.
    APPEND LINES OF data_table TO mt_buttons.
    refresh_buttons( ).
  ENDMETHOD.

  METHOD set_button_info.
    READ TABLE mt_buttons ASSIGNING FIELD-SYMBOL(<button>)
      WITH KEY function = fcode.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF icon IS SUPPLIED.
      <button>-icon = icon.
    ENDIF.
    IF text IS SUPPLIED.
      <button>-text = text.
    ENDIF.
    IF quickinfo IS SUPPLIED.
      <button>-quickinfo = quickinfo.
    ENDIF.
    refresh_buttons( ).
  ENDMETHOD.

  METHOD constructor.
    super->constructor( ).
    mv_vertical = xsdbool( display_mode = m_mode_vertical ).
    zcl_gg_gui_runtime=>initialize(
      control = me
      parent  = parent
      kind    = 'TOOLBAR' ).
  ENDMETHOD.

  METHOD set_static_ctxmenu.
    DATA lo_menu TYPE REF TO cl_ctmenu.

    TRY.
        lo_menu ?= ctxmenu.
      CATCH cx_root.
        CLEAR lo_menu.
    ENDTRY.
    DELETE mt_menus WHERE fcode = fcode.
    IF lo_menu IS BOUND.
      INSERT VALUE #( fcode = fcode
                      items = zcl_gg_context_menu_state=>get_items( lo_menu ) ) INTO TABLE mt_menus.
    ENDIF.
  ENDMETHOD.

  METHOD free.
    super->free( ).
  ENDMETHOD.

  METHOD add_button.
    fill_buttons_data_table(
      EXPORTING
        fcode      = fcode
        icon       = icon
        disabled   = COND #( WHEN is_disabled = abap_true THEN 'X' ELSE ' ' )
        butn_type  = butn_type
        text       = text
        quickinfo  = quickinfo
        checked    = is_checked
      CHANGING
        data_table = mt_buttons ).
    refresh_buttons( ).
  ENDMETHOD.

ENDCLASS.

CLASS cl_gui_control DEFINITION PUBLIC INHERITING FROM cl_gui_object GLOBAL FRIENDS cl_gui_cfw zcl_gg_gui_runtime cl_salv_hierseq_table cl_alv_layout_dialog cl_alv_search_dialog.
  PUBLIC SECTION.
    INTERFACES if_cached_prop.

    DATA parent TYPE REF TO cl_gui_container.

    CONSTANTS align_at_bottom TYPE i VALUE 8.
    CONSTANTS align_at_left TYPE i VALUE 1.
    CONSTANTS align_at_right TYPE i VALUE 2.
    CONSTANTS align_at_top TYPE i VALUE 4.
    CONSTANTS ws_clipsiblings TYPE i VALUE 67108864.
    CONSTANTS lifetime_default TYPE i VALUE 0.
    CONSTANTS lifetime_dynpro TYPE i VALUE 1.
    CONSTANTS lifetime_imode TYPE i VALUE 2.
    CONSTANTS mode_run TYPE i VALUE 0.
    CONSTANTS mode_design TYPE i VALUE 1.
    CONSTANTS metric_default TYPE i VALUE 0.
    CONSTANTS metric_pixel TYPE i VALUE 1.
    CONSTANTS metric_mm TYPE i VALUE 2.
    CONSTANTS state_alive TYPE i VALUE 0.
    CONSTANTS state_alive_on_other_screen TYPE i VALUE 1.
    CONSTANTS state_dead TYPE i VALUE -1.

    CLASS-METHODS set_focus
      IMPORTING
        control TYPE REF TO cl_gui_control
      EXCEPTIONS
        cntl_error
        cntl_system_error.

    METHODS get_width
      EXPORTING
        width TYPE i
      EXCEPTIONS
        cntl_error.

    METHODS set_width
      IMPORTING
        width TYPE i
      EXCEPTIONS
        cntl_error.

    METHODS set_height
      IMPORTING
        height TYPE i
      EXCEPTIONS
        cntl_error.

    METHODS set_enable
      IMPORTING
        enable TYPE c.

    METHODS set_visible
      IMPORTING
        visible TYPE c.

    METHODS set_registered_events
      IMPORTING
        events TYPE any
      EXCEPTIONS
        cntl_error
        cntl_system_error
        illegal_event_combination.

    METHODS set_mode
      IMPORTING
        mode TYPE i
      EXCEPTIONS
        cntl_error
        cntl_system_error.

    METHODS get_registered_events
      EXPORTING
        events TYPE cntl_simple_events
      EXCEPTIONS
        cntl_error.

    CLASS-METHODS get_focus
      EXPORTING
        control TYPE REF TO cl_gui_control.

    METHODS is_valid REDEFINITION.

    METHODS is_alive
      RETURNING
        VALUE(state) TYPE i.

    METHODS free.

    METHODS set_alignment
      IMPORTING
        alignment TYPE i.

    METHODS get_height
      EXPORTING
        height TYPE i
      EXCEPTIONS
        cntl_error.

    METHODS set_position
      IMPORTING
        height TYPE i OPTIONAL
        left   TYPE i OPTIONAL
        top    TYPE i OPTIONAL
        width  TYPE i OPTIONAL
      EXCEPTIONS
        cntl_error
        cntl_system_error.

  PROTECTED SECTION.
* The types here have the same structure as their counterparts in
* zcl_gg_gui_runtime and zcl_gg_context_menu_state. They are declared again
* because src/ loads without framework/.
    TYPES: BEGIN OF ty_frontend_value,
             name  TYPE string,
             value TYPE string,
           END OF ty_frontend_value.
    TYPES ty_frontend_values TYPE STANDARD TABLE OF ty_frontend_value WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_screen_function,
             menu     TYPE string,
             submenu  TYPE string,
             text     TYPE string,
             ucomm    TYPE string,
             event    TYPE string,
             command  TYPE string,
             key      TYPE string,
             disabled TYPE abap_bool,
           END OF ty_screen_function.
    TYPES ty_screen_functions TYPE STANDARD TABLE OF ty_screen_function WITH DEFAULT KEY.

* The items of a context menu.
    TYPES: BEGIN OF ty_menu_item,
             fcode      TYPE string,
             text       TYPE string,
             icon       TYPE string,
             checked    TYPE abap_bool,
             disabled   TYPE abap_bool,
             hidden     TYPE abap_bool,
             is_default TYPE abap_bool,
             separator  TYPE abap_bool,
             submenu    TYPE REF TO object,
           END OF ty_menu_item.
    TYPES ty_menu_items TYPE STANDARD TABLE OF ty_menu_item WITH DEFAULT KEY.

* The functions of a list on the full screen, for the GUI status.
    METHODS screen_functions
      RETURNING
        VALUE(result) TYPE ty_screen_functions.

* The GUI status the program gave a list on the full screen: a reference to a
* ty_gui_status of zif_gg_session_types_v1, or initial without one.
    METHODS screen_status
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS escape_html
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    DATA control_id TYPE string.
    DATA mv_width TYPE i.
    DATA mv_height TYPE i.
    DATA mv_left TYPE i.
    DATA mv_top TYPE i.
    DATA mv_enabled TYPE abap_bool.
    DATA mv_visible TYPE abap_bool.
    DATA mv_modal TYPE abap_bool.
    DATA mv_alive TYPE abap_bool.
    DATA mv_kind TYPE string.

* The events set with set_registered_events, and whether each one is an
* application event (PAI runs) or a system event (PAI does not run).
    DATA mt_frontend_events TYPE cntl_simple_events.

* The frontend half of a control is HTML in the browser. On each round trip
* cl_gui_cfw hands the control the fields its HTML posted (named
* gg-ctl:<control_id>:<key>, the key without the prefix) and the event the
* user triggered.
* Runs when every control has its values from the page: only then may an event
* handler change other controls.
    METHODS frontend_values_received.

    METHODS receive_frontend_values
      IMPORTING
        values TYPE ty_frontend_values.

    METHODS dispatch_frontend_event
      IMPORTING
        event  TYPE string
        params TYPE string_table.

    METHODS is_application_event
      IMPORTING
        event         TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

* Called before the page is rendered: a control whose HTML is expensive builds
* it here once, instead of with every change the program makes.
    METHODS prepare_render.

* Called when the user acted on the page: what the page showed only once, such
* as an open menu, is not part of the next one.
    METHODS leave_page.

    CLASS-METHODS prepare_controls.

* A message of the control itself, for the status bar.
    CLASS-METHODS send_message
      IMPORTING
        text TYPE string.

* The value of the submit button that sends EVENT with PARAMS to this control.
* A dialog of a control: a window with its buttons at the bottom right. CANCEL
* is the event of the button in the title bar.
    METHODS dialog_html
      IMPORTING
        title         TYPE string
        body          TYPE string
        footer        TYPE string
        cancel        TYPE string
      RETURNING
        VALUE(result) TYPE string.
    METHODS dialog_button
      IMPORTING
        event         TYPE string
        label         TYPE string
        icon          TYPE string OPTIONAL
        text          TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.
    METHODS frontend_event_value
      IMPORTING
        event         TYPE string
        params        TYPE string_table OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

* The items of a context menu as an HTML menu. Choosing a function sends EVENT
* with PARAMS and the function code to this control.
    METHODS menu_html
      IMPORTING
        items         TYPE ty_menu_items
        event         TYPE string
        params        TYPE string_table OPTIONAL
        label         TYPE string DEFAULT `Context menu`
      RETURNING
        VALUE(result) TYPE string.

* The function codes that can be chosen in a menu and its submenus.
    CLASS-METHODS menu_functions
      IMPORTING
        items         TYPE ty_menu_items
      RETURNING
        VALUE(result) TYPE string_table.

* The name of a field this control's HTML posts on every round trip.
    METHODS frontend_field_name
      IMPORTING
        key           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS format_total_value
      IMPORTING
        iv_value      TYPE decfloat34
        iv_decimals   TYPE i DEFAULT -1
        iv_sample     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

* Compares a value against one row of a select-option style range, the way an
* ALV grid filter and a SALV filter both do. The SALV implementation keeps its
* own fallback behavior in a private helper because SALV classes do not inherit
* from the control framework.
    CLASS-METHODS compare_option
      IMPORTING
        iv_value         TYPE string
        iv_option        TYPE string
        iv_low           TYPE string
        iv_high          TYPE string OPTIONAL
        iv_sign          TYPE string OPTIONAL
        iv_unknown_as_eq TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)    TYPE abap_bool.

    METHODS show_capability_boundary
      IMPORTING
        heading     TYPE string
        explanation TYPE string.

    CLASS-METHODS state_class
      IMPORTING
        iv_focused    TYPE abap_bool DEFAULT abap_false
        iv_selected   TYPE abap_bool DEFAULT abap_false
        iv_changed    TYPE abap_bool DEFAULT abap_false
        iv_disabled   TYPE abap_bool DEFAULT abap_false
        iv_required   TYPE abap_bool DEFAULT abap_false
        iv_error      TYPE abap_bool DEFAULT abap_false
        iv_warning    TYPE abap_bool DEFAULT abap_false
        iv_total      TYPE abap_bool DEFAULT abap_false
        iv_subtotal   TYPE abap_bool DEFAULT abap_false
        iv_hotspot    TYPE abap_bool DEFAULT abap_false
        iv_readonly   TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS format_external_value
      IMPORTING
        iv_value      TYPE string
        iv_type       TYPE string
      RETURNING
        VALUE(result) TYPE string.

* The output of a field as an ALV shows it: numbers with thousands separators
* and a trailing minus, NUMC without leading zeros, initial dates blank.
    CLASS-METHODS format_field_value
      IMPORTING
        iv_value      TYPE string
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE string.

* The reverse for input: the value as the program's field takes it.
    CLASS-METHODS parse_field_value
      IMPORTING
        iv_value      TYPE string
        is_fieldcat   TYPE lvc_s_fcat
      RETURNING
        VALUE(result) TYPE string.

* The decimals of a currency; most have two, the exceptions are the ones SAP
* delivers.
    CLASS-METHODS currency_decimals
      IMPORTING
        iv_currency   TYPE clike
      RETURNING
        VALUE(result) TYPE i.

* An amount is stored with the decimals of its field, whatever the currency:
* 123.45 in a currency without decimals means 12345.
    CLASS-METHODS shift_amount
      IMPORTING
        iv_value      TYPE string
        iv_from       TYPE i
        iv_to         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS decimals_of
      IMPORTING
        iv_value      TYPE string
      RETURNING
        VALUE(result) TYPE i.

    CLASS-METHODS is_numeric_type
      IMPORTING
        iv_type       TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS is_number
      IMPORTING
        iv_value      TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS group_number
      IMPORTING
        iv_value      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS apply_edit_mask
      IMPORTING
        iv_value      TYPE string
        iv_mask       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS set_payload
      IMPORTING
        control TYPE REF TO cl_gui_control
        payload TYPE string.
    CLASS-METHODS move_to_parent
      IMPORTING
        control   TYPE REF TO cl_gui_control
        parent_id TYPE string.

    CLASS-METHODS detach_children
      IMPORTING
        parent_id TYPE string.

    CLASS-METHODS set_html
      IMPORTING
        control TYPE REF TO cl_gui_control
        html    TYPE string.
    CLASS-METHODS set_buttons
      IMPORTING
        control TYPE REF TO cl_gui_control
        buttons TYPE ttb_button.
    CLASS-METHODS set_sapevent
      IMPORTING
        control    TYPE REF TO cl_gui_control
        registered TYPE abap_bool.

    CLASS-METHODS set_text_state
      IMPORTING
        control  TYPE REF TO cl_gui_control
        readonly TYPE abap_bool.

    CLASS-METHODS set_picture_state
      IMPORTING
        control      TYPE REF TO cl_gui_control
        display_mode TYPE i OPTIONAL
        border       TYPE i OPTIONAL
        state        TYPE string OPTIONAL
        alt_text     TYPE string OPTIONAL.

* Drag and drop between controls. A drag source carries data-gg-drag, a drop
* target data-gg-drop, each with the flavors of its handle; a drop posts the
* DROP event of the target. The source raises its drag event first,
* the target its drop event with the same object, then the source completes.
    CLASS-METHODS drag_attributes
      IMPORTING
        handle        TYPE i
        control_id    TYPE string
        key           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS drop_attributes
      IMPORTING
        handle        TYPE i
        control_id    TYPE string
        row           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS start_drag
      IMPORTING
        source_id     TYPE string
        key           TYPE string
        flavor        TYPE string
      RETURNING
        VALUE(result) TYPE REF TO cl_dragdropobject.

    CLASS-METHODS end_drag
      IMPORTING
        source_id TYPE string
        key       TYPE string
        object    TYPE REF TO cl_dragdropobject.

    METHODS drag
      IMPORTING
        key    TYPE string
        object TYPE REF TO cl_dragdropobject.

    METHODS drop_complete
      IMPORTING
        key    TYPE string
        object TYPE REF TO cl_dragdropobject.

  PRIVATE SECTION.
    CLASS-METHODS initialize
      IMPORTING
        control TYPE REF TO cl_gui_control
        parent  TYPE REF TO cl_gui_container OPTIONAL
        kind    TYPE string DEFAULT 'CONTROL'.
    CLASS-METHODS render_html
      IMPORTING
        iv_document        TYPE abap_bool DEFAULT abap_true
        iv_container_name  TYPE string OPTIONAL
        is_sapevent        TYPE zcl_gg_gui_runtime=>ty_sapevent OPTIONAL
        iv_without_dialogs TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)      TYPE string.
    CLASS-METHODS render_dialogs_html
      IMPORTING
        is_sapevent   TYPE zcl_gg_gui_runtime=>ty_sapevent OPTIONAL
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS has_content
      RETURNING
        VALUE(result) TYPE abap_bool.
    CLASS-METHODS clear.
    CLASS-METHODS render_docks
      IMPORTING
        iv_screen     TYPE string OPTIONAL
        is_sapevent   TYPE zcl_gg_gui_runtime=>ty_sapevent OPTIONAL
      RETURNING
        VALUE(result) TYPE zcl_gg_gui_runtime=>ty_docks.
    CLASS-METHODS save_state
      RETURNING
        VALUE(result) TYPE REF TO data.
    CLASS-METHODS restore_state
      IMPORTING
        state TYPE REF TO data.
    CLASS-METHODS set_external_html
      IMPORTING
        html TYPE string.
    CLASS-METHODS clear_external_html.

    CLASS-METHODS get_screen_functions
      RETURNING
        VALUE(result) TYPE ty_screen_functions.

    CLASS-METHODS get_screen_status
      RETURNING
        VALUE(result) TYPE zif_gg_session_types_v1=>ty_gui_status.

    CLASS-METHODS fullscreen_control
      RETURNING
        VALUE(result) TYPE REF TO cl_gui_control.

* The title of the page; a popup without a caption of its own shows it.
    CLASS-METHODS set_window_title
      IMPORTING
        title TYPE string.

* The control registry row is internal: it is only read by this class, the
* render path, and nothing else. Keep the type private so no invented
* structure appears in a public section.
    TYPES: BEGIN OF ty_snapshot,
             control_id           TYPE string,
             parent_id            TYPE string,
             kind                 TYPE string,
             left                 TYPE i,
             top                  TYPE i,
             width                TYPE i,
             height               TYPE i,
             enabled              TYPE abap_bool,
             visible              TYPE abap_bool,
             focused              TYPE abap_bool,
             payload              TYPE string,
             html                 TYPE string,
             buttons              TYPE ttb_button,
             sapevent             TYPE abap_bool,
             text_readonly        TYPE abap_bool,
             picture_display_mode TYPE i,
             picture_border       TYPE i,
             picture_state        TYPE string,
             picture_alt_text     TYPE string,
             fill_screen          TYPE abap_bool,
            END OF ty_snapshot.
    TYPES ty_snapshots TYPE STANDARD TABLE OF ty_snapshot WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_object,
             control_id TYPE string,
             control    TYPE REF TO cl_gui_control,
           END OF ty_object.
    TYPES ty_objects TYPE STANDARD TABLE OF ty_object WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_state,
             objects       TYPE ty_objects,
             next_id       TYPE i,
             focus         TYPE REF TO cl_gui_control,
             snapshots     TYPE ty_snapshots,
             external_html TYPE string,
           END OF ty_state.

    CLASS-DATA mv_next_id TYPE i.
    CLASS-DATA mt_objects TYPE ty_objects.
    CLASS-METHODS find_control
      IMPORTING
        control_id    TYPE string
      RETURNING
        VALUE(result) TYPE REF TO cl_gui_control.
    CLASS-DATA mo_focus TYPE REF TO cl_gui_control.
* The program set the focus in this step; afterwards the user moves it.
    CLASS-DATA mv_focus_moved TYPE abap_bool.
    CLASS-DATA mt_snapshots TYPE ty_snapshots.
    CLASS-DATA mv_external_html TYPE string.
    CLASS-DATA mv_window_title TYPE string.
    CLASS-METHODS render_dialogbox
      IMPORTING
        is_snapshot    TYPE ty_snapshot
        iv_style       TYPE string
        iv_hidden      TYPE string
        iv_state_class TYPE string
        is_sapevent    TYPE zcl_gg_gui_runtime=>ty_sapevent OPTIONAL
      RETURNING
        VALUE(result)  TYPE string.
    CLASS-METHODS sync
      IMPORTING
        control TYPE REF TO cl_gui_control.
    CLASS-METHODS escape
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS rewrite_sapevent
      IMPORTING
        document      TYPE string
        sapevent      TYPE zcl_gg_gui_runtime=>ty_sapevent
        control_id    TYPE string
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS rewrite_sapevent_forms
      IMPORTING
        document      TYPE string
        sapevent      TYPE zcl_gg_gui_runtime=>ty_sapevent
        control_id    TYPE string
      RETURNING
        VALUE(result) TYPE string.
* The attributes that post the SAPEVENT event of the viewer with ACTION, taken
* from an attribute of the document, to the transport: ATTRIBUTE (action or
* formaction) with the url, and the data-gg-sapevent marker the host checks a
* posted event against.
    CLASS-METHODS sapevent_attributes
      IMPORTING
        sapevent      TYPE zcl_gg_gui_runtime=>ty_sapevent
        control_id    TYPE string
        attribute     TYPE string
        action        TYPE string
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS url_encode
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS safe_url
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.
    CLASS-METHODS belongs_to_container
      IMPORTING
        iv_control_id TYPE string
        iv_host_id    TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.
    CLASS-METHODS is_standalone_control
      IMPORTING
        iv_control_id TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS is_dialog_child
      IMPORTING
        iv_control_id TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS standalone_height
      RETURNING
        VALUE(result) TYPE i.
    CLASS-METHODS has_splitter_ancestor
      IMPORTING
        iv_control_id TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.
    CLASS-METHODS render_nested_html
      IMPORTING
        iv_parent_id  TYPE string
        is_sapevent   TYPE zcl_gg_gui_runtime=>ty_sapevent OPTIONAL
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS standalone_external_script
      IMPORTING
        iv_container_name TYPE string
      RETURNING
        VALUE(result)     TYPE string.
    CLASS-METHODS render_control_html
      IMPORTING
        is_snapshot    TYPE ty_snapshot
        iv_style       TYPE string
        iv_hidden      TYPE string
        iv_disabled    TYPE string
        iv_state_class TYPE string
        is_sapevent    TYPE zcl_gg_gui_runtime=>ty_sapevent OPTIONAL
      RETURNING
        VALUE(result)  TYPE string.
    CLASS-METHODS render_splitter_html
      IMPORTING
        is_snapshot    TYPE ty_snapshot
        iv_style       TYPE string
        iv_hidden      TYPE string
        iv_state_class TYPE string
        is_sapevent    TYPE zcl_gg_gui_runtime=>ty_sapevent OPTIONAL
      RETURNING
        VALUE(result)  TYPE string.
* The bars between the rows or the columns, and the field in which the
* browser reports the sizes the user dragged them to.
    CLASS-METHODS splitter_sashes_html
      IMPORTING
        iv_control_id TYPE string
        iv_payload    TYPE string
        iv_axis       TYPE string
        iv_count      TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS splitter_payload_value
      IMPORTING
        iv_payload    TYPE string
        iv_key        TYPE string
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS splitter_payload_integer
      IMPORTING
        iv_payload       TYPE string
        iv_key           TYPE string
        iv_default_value TYPE i
      RETURNING
        VALUE(result)    TYPE i.
    CLASS-METHODS splitter_track_template
      IMPORTING
        iv_payload     TYPE string
        iv_mode_key    TYPE string
        iv_sizes_key   TYPE string
        iv_sash_key    TYPE string
        iv_track_count TYPE i
      RETURNING
        VALUE(result)  TYPE string.
    CLASS-METHODS top_level_style
      IMPORTING
        is_snapshot       TYPE ty_snapshot
        iv_container_name TYPE string
      RETURNING
        VALUE(result)     TYPE string.
    CLASS-METHODS add_dock
      IMPORTING
        is_snapshot TYPE ty_snapshot
        iv_index    TYPE i
        is_sapevent TYPE zcl_gg_gui_runtime=>ty_sapevent OPTIONAL
      CHANGING
        cs_docks    TYPE zcl_gg_gui_runtime=>ty_docks.
    CLASS-METHODS window_fields_html
      IMPORTING
        iv_control_id TYPE string
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS render_toolbar_html
      IMPORTING
        is_snapshot    TYPE ty_snapshot
        iv_style       TYPE string
        iv_hidden      TYPE string
        iv_state_class TYPE string
      RETURNING
        VALUE(result)  TYPE string.
    CLASS-METHODS render_textedit_html
      IMPORTING
        is_snapshot    TYPE ty_snapshot
        iv_style       TYPE string
        iv_hidden      TYPE string
        iv_disabled    TYPE string
        iv_state_class TYPE string
      RETURNING
        VALUE(result)  TYPE string.
ENDCLASS.

CLASS cl_gui_control IMPLEMENTATION.

  METHOD initialize.
    DATA ls_snapshot TYPE ty_snapshot.

    IF control->control_id IS INITIAL.
      mv_next_id = mv_next_id + 1.
      control->control_id = |GUI-{ mv_next_id }|.
      control->mv_enabled = abap_true.
      control->mv_visible = abap_true.
      control->mv_alive = abap_true.
    ENDIF.
    control->parent = parent.
    control->mv_kind = kind.
    ls_snapshot-control_id = control->control_id.
    IF parent IS BOUND.
      ls_snapshot-parent_id = parent->control_id.
* A control on DEFAULT_SCREEN or SCREEN0 is laid out by the screen: it covers
* the whole dynpro area and follows it when the window is resized.
      ls_snapshot-fill_screen = xsdbool( parent = cl_gui_container=>default_screen
                                         OR parent = cl_gui_container=>screen0 ).
    ENDIF.
    ls_snapshot-kind = kind.
    ls_snapshot-width = control->mv_width.
    ls_snapshot-height = control->mv_height.
    ls_snapshot-left = control->mv_left.
    ls_snapshot-top = control->mv_top.
    ls_snapshot-enabled = control->mv_enabled.
    ls_snapshot-visible = control->mv_visible.
    DELETE mt_snapshots WHERE control_id = control->control_id.
    APPEND ls_snapshot TO mt_snapshots.
    DELETE mt_objects WHERE control_id = control->control_id.
    APPEND VALUE #( control_id = control->control_id
                    control    = control ) TO mt_objects.
  ENDMETHOD.

  METHOD sync.
    READ TABLE mt_snapshots INTO DATA(ls_snapshot)
      WITH KEY control_id = control->control_id.
    IF sy-subrc = 0.
      ls_snapshot-width = control->mv_width.
      ls_snapshot-height = control->mv_height.
      ls_snapshot-left = control->mv_left.
      ls_snapshot-top = control->mv_top.
      ls_snapshot-enabled = control->mv_enabled.
      ls_snapshot-visible = control->mv_visible.
      ls_snapshot-focused = xsdbool( mo_focus = control ).
      MODIFY mt_snapshots FROM ls_snapshot INDEX sy-tabix.
    ENDIF.
  ENDMETHOD.

  METHOD set_payload.
    READ TABLE mt_snapshots INTO DATA(ls_snapshot)
      WITH KEY control_id = control->control_id.
    IF sy-subrc = 0.
      ls_snapshot-payload = payload.
      MODIFY mt_snapshots FROM ls_snapshot INDEX sy-tabix.
    ENDIF.
  ENDMETHOD.

  METHOD move_to_parent.
    READ TABLE mt_snapshots ASSIGNING FIELD-SYMBOL(<snapshot>)
      WITH KEY control_id = control->control_id.
    IF sy-subrc = 0.
      <snapshot>-parent_id = parent_id.
    ENDIF.
  ENDMETHOD.

  METHOD detach_children.
* A control without a place on the screen is alive but not shown.
    LOOP AT mt_snapshots ASSIGNING FIELD-SYMBOL(<snapshot>) WHERE parent_id = parent_id.
      <snapshot>-parent_id = 'DETACHED'.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_html.
    READ TABLE mt_snapshots INTO DATA(ls_snapshot)
      WITH KEY control_id = control->control_id.
    IF sy-subrc = 0.
      ls_snapshot-html = html.
      MODIFY mt_snapshots FROM ls_snapshot INDEX sy-tabix.
      IF ls_snapshot-kind = 'SALV_FULLSCREEN'.
        mv_external_html = html.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD show_capability_boundary.
    DATA(lv_heading) = escape_html( text = heading ).
    DATA(lv_explanation) = escape_html( text = explanation ).
    set_html(
      control = me
      html    = |<section class="gg-capability-boundary" role="note"><h3>{ lv_heading }</h3><p>{ lv_explanation }</p></section>| ).
  ENDMETHOD.

  METHOD escape_html.
    result = escape( text ).
  ENDMETHOD.

  METHOD compare_option.
    DATA lv_value TYPE decfloat34.
    DATA lv_low TYPE decfloat34.
    DATA lv_high TYPE decfloat34.

* A numeric column compares with the select-option as numbers: 90 is less
* than 100.
    DATA(lv_numeric) = xsdbool( matches( val   = condense( iv_value )
                                         regex = '^-?[0-9]+([.][0-9]+)?$' )
                            AND matches( val   = condense( iv_low )
                                         regex = '^-?[0-9]+([.][0-9]+)?$' )
                            AND ( iv_high IS INITIAL OR matches( val   = condense( iv_high )
                                                                 regex = '^-?[0-9]+([.][0-9]+)?$' ) ) ).
    IF lv_numeric = abap_true.
      lv_value = condense( iv_value ).
      lv_low = condense( iv_low ).
      IF iv_high IS NOT INITIAL.
        lv_high = condense( iv_high ).
      ENDIF.
      CASE to_upper( iv_option ).
        WHEN 'EQ'.
          result = xsdbool( lv_value = lv_low ).
        WHEN 'NE'.
          result = xsdbool( lv_value <> lv_low ).
        WHEN 'BT'.
          result = xsdbool( lv_value >= lv_low AND lv_value <= lv_high ).
        WHEN 'NB'.
          result = xsdbool( lv_value < lv_low OR lv_value > lv_high ).
        WHEN 'GE'.
          result = xsdbool( lv_value >= lv_low ).
        WHEN 'GT'.
          result = xsdbool( lv_value > lv_low ).
        WHEN 'LE'.
          result = xsdbool( lv_value <= lv_low ).
        WHEN 'LT'.
          result = xsdbool( lv_value < lv_low ).
        WHEN OTHERS.
          lv_numeric = abap_false.
      ENDCASE.
    ENDIF.
    IF lv_numeric = abap_false.
      CASE to_upper( iv_option ).
        WHEN 'EQ'.
          result = xsdbool( iv_value = iv_low ).
        WHEN 'NE'.
          result = xsdbool( iv_value <> iv_low ).
        WHEN 'BT'.
          result = xsdbool( iv_value >= iv_low AND iv_value <= iv_high ).
        WHEN 'NB'.
          result = xsdbool( iv_value < iv_low OR iv_value > iv_high ).
        WHEN 'GE'.
          result = xsdbool( iv_value >= iv_low ).
        WHEN 'GT'.
          result = xsdbool( iv_value > iv_low ).
        WHEN 'LE'.
          result = xsdbool( iv_value <= iv_low ).
        WHEN 'LT'.
          result = xsdbool( iv_value < iv_low ).
        WHEN 'CP'.
          result = xsdbool( iv_value CP iv_low ).
        WHEN 'NP'.
          result = xsdbool( iv_value NP iv_low ).
        WHEN OTHERS.
* The two filter sources read an unrecognised option differently: an ALV grid
* falls back to equality, a SALV filter rejects the row. Each keeps its own
* reading instead of one being quietly changed to the other.
          result = xsdbool( iv_unknown_as_eq = abap_true AND iv_value = iv_low ).
      ENDCASE.
    ENDIF.
    IF iv_sign = 'E'.
      result = xsdbool( result = abap_false ).
    ENDIF.
  ENDMETHOD.

  METHOD state_class.
    result = `gg-state`.
    IF iv_focused = abap_true.
      result = result && ` gg-state-focused` && COND string( WHEN mv_focus_moved = abap_true THEN ` gg-focus-now` ).
    ENDIF.
    IF iv_selected = abap_true.
      result = result && ` gg-state-selected`.
    ENDIF.
    IF iv_changed = abap_true.
      result = result && ` gg-state-changed`.
    ENDIF.
    IF iv_disabled = abap_true.
      result = result && ` gg-state-disabled`.
    ENDIF.
    IF iv_required = abap_true.
      result = result && ` gg-state-required`.
    ENDIF.
    IF iv_error = abap_true.
      result = result && ` gg-state-error`.
    ENDIF.
    IF iv_warning = abap_true.
      result = result && ` gg-state-warning`.
    ENDIF.
    IF iv_total = abap_true.
      result = result && ` gg-state-total`.
    ENDIF.
    IF iv_subtotal = abap_true.
      result = result && ` gg-state-subtotal`.
    ENDIF.
    IF iv_hotspot = abap_true.
      result = result && ` gg-state-hotspot`.
    ENDIF.
    IF iv_readonly = abap_true.
      result = result && ` gg-state-readonly`.
    ENDIF.
  ENDMETHOD.

  METHOD is_numeric_type.
    result = xsdbool( iv_type IS NOT INITIAL AND iv_type CA 'IPFbs8ae' ).
  ENDMETHOD.

  METHOD is_number.
    result = xsdbool( matches( val   = iv_value
                               regex = '^-?[0-9]+([.][0-9]+)?$' ) ).
  ENDMETHOD.

  METHOD group_number.
    DATA lv_integer TYPE string.
    DATA lv_fraction TYPE string.
    DATA lv_length TYPE i.

    SPLIT iv_value AT '.' INTO lv_integer lv_fraction.
    DATA(lv_negative) = xsdbool( lv_integer CP '-*' ).
    REPLACE FIRST OCCURRENCE OF '-' IN lv_integer WITH ''.
    WHILE strlen( lv_integer ) > 3.
      lv_length = strlen( lv_integer ) - 3.
      result = |,{ substring( val = lv_integer
                              off = lv_length ) }{ result }|.
      lv_integer = substring( val = lv_integer
                              off = 0
                              len = lv_length ).
    ENDWHILE.
    result = lv_integer && result.
    IF lv_fraction IS NOT INITIAL.
      result = |{ result }.{ lv_fraction }|.
    ENDIF.
    IF lv_negative = abap_true.
      result = |{ result }-|.
    ENDIF.
  ENDMETHOD.

  METHOD apply_edit_mask.
    DATA lv_position TYPE i.
    DATA lv_used TYPE i.

    DO strlen( iv_mask ) TIMES.
      lv_position = sy-index - 1.
      DATA(lv_char) = substring( val = iv_mask
                                 off = lv_position
                                 len = 1 ).
      IF lv_char <> '_'.
        result = result && lv_char.
      ELSEIF lv_used < strlen( iv_value ).
        result = result && substring( val = iv_value
                                      off = lv_used
                                      len = 1 ).
        lv_used = lv_used + 1.
      ENDIF.
    ENDDO.
  ENDMETHOD.

  METHOD format_field_value.
    DATA lv_scaled TYPE decfloat34.
    DATA lv_sample TYPE string.

    result = iv_value.
    IF is_fieldcat-edit_mask CA '_' AND is_fieldcat-edit_mask NP '==*'.
      result = apply_edit_mask( iv_value = iv_value
                                iv_mask  = CONV string( is_fieldcat-edit_mask ) ).
      RETURN.
    ENDIF.
    IF is_fieldcat-inttype = 'D'.
      result = COND #( WHEN iv_value CO ' 0' THEN ``
                       ELSE format_external_value( iv_value = iv_value
                                                   iv_type  = `D` ) ).
    ELSEIF is_fieldcat-inttype = 'T'.
      result = format_external_value( iv_value = iv_value
                                      iv_type  = `T` ).
    ELSEIF is_fieldcat-inttype = 'N'.
      IF is_fieldcat-lzero IS INITIAL.
        SHIFT result LEFT DELETING LEADING '0'.
      ENDIF.
    ELSEIF is_numeric_type( is_fieldcat-inttype ) = abap_true.
      DATA(lv_number) = condense( iv_value ).
      IF is_number( lv_number ) = abap_false.
        RETURN.
      ENDIF.
      IF is_fieldcat-currency IS NOT INITIAL AND is_fieldcat-inttype = 'P'
          AND currency_decimals( is_fieldcat-currency ) <> decimals_of( lv_number ).
        lv_number = shift_amount( iv_value = lv_number
                                  iv_from  = decimals_of( lv_number )
                                  iv_to    = currency_decimals( is_fieldcat-currency ) ).
      ENDIF.
      IF is_fieldcat-no_zero IS NOT INITIAL AND lv_number CO '-0.'.
        CLEAR result.
        RETURN.
      ENDIF.
      DATA(lv_decimals) = COND i( WHEN is_fieldcat-decimals_o CO ' 0123456789' AND is_fieldcat-decimals_o IS NOT INITIAL
                                  THEN is_fieldcat-decimals_o
                                  ELSE -1 ).
      IF lv_decimals >= 0 OR is_fieldcat-round <> 0.
* A rounded column shows the value divided by a power of ten.
        lv_scaled = lv_number.
        lv_sample = lv_number.
        DO abs( is_fieldcat-round ) TIMES.
          lv_scaled = COND #( WHEN is_fieldcat-round > 0 THEN lv_scaled / 10 ELSE lv_scaled * 10 ).
        ENDDO.
        lv_number = format_total_value( iv_value    = lv_scaled
                                        iv_decimals = lv_decimals
                                        iv_sample   = lv_sample ).
      ENDIF.
      result = group_number( lv_number ).
      IF is_fieldcat-no_sign IS NOT INITIAL.
        REPLACE FIRST OCCURRENCE OF '-' IN result WITH ''.
      ENDIF.
    ELSEIF is_fieldcat-edit IS INITIAL AND is_fieldcat-no_convext IS INITIAL AND iv_value CO ' 0123456789'
        AND ( is_fieldcat-convexit = 'ALPHA' OR is_fieldcat-edit_mask = '==ALPHA' ).
      SHIFT result LEFT DELETING LEADING '0'.
    ENDIF.
  ENDMETHOD.

  METHOD currency_decimals.
    result = SWITCH #( to_upper( iv_currency )
      WHEN 'ADP' OR 'AFA' OR 'BEF' OR 'BIF' OR 'BYB' OR 'BYR' OR 'CLP' OR 'COP' OR 'DJF' OR 'ECS' OR 'ESP' OR 'GNF' OR 'GRD' OR 'HUF' THEN 0
      WHEN 'IDR' OR 'ISK' OR 'ITL' OR 'JPY' OR 'KMF' OR 'KRW' OR 'LAK' OR 'LUF' OR 'MGF' OR 'MZM' OR 'PTE' OR 'PYG' OR 'ROL' OR 'RWF' THEN 0
      WHEN 'TJR' OR 'TMM' OR 'TPE' OR 'TRL' OR 'TWD' OR 'UGX' OR 'VND' OR 'VUV' OR 'XAF' OR 'XOF' OR 'XPF' THEN 0
      WHEN 'BHD' OR 'DEM3' OR 'IQD' OR 'JOD' OR 'KWD' OR 'LYD' OR 'OMR' OR 'TND' THEN 3
      WHEN 'AU5' OR 'USDN' THEN 5
      ELSE 2 ).
* The keys 0 to 14 stand for that many decimals.
    IF iv_currency IS NOT INITIAL AND iv_currency CO ' 0123456789' AND strlen( iv_currency ) <= 2.
      result = iv_currency.
    ENDIF.
  ENDMETHOD.

  METHOD decimals_of.
    SPLIT condense( iv_value ) AT '.' INTO DATA(lv_integer) DATA(lv_fraction).
    result = strlen( lv_fraction ).
  ENDMETHOD.

  METHOD shift_amount.
    DATA lv_amount TYPE decfloat34.

    lv_amount = condense( iv_value ).
    DO abs( iv_from - iv_to ) TIMES.
      lv_amount = COND #( WHEN iv_from > iv_to THEN lv_amount * 10 ELSE lv_amount / 10 ).
    ENDDO.
    result = format_total_value( iv_value    = lv_amount
                                 iv_decimals = iv_to ).
  ENDMETHOD.

  METHOD parse_field_value.
    DATA(lv_value) = condense( iv_value ).
    result = iv_value.
    IF is_fieldcat-inttype = 'D'.
      IF lv_value IS INITIAL.
        result = `00000000`.
      ELSEIF matches( val   = lv_value
                      regex = '^[0-9]{2}[.][0-9]{2}[.][0-9]{4}$' ).
        SPLIT lv_value AT '.' INTO DATA(lv_day) DATA(lv_month) DATA(lv_year).
        result = lv_year && lv_month && lv_day.
      ENDIF.
    ELSEIF is_fieldcat-inttype = 'T'.
      result = replace( val  = lv_value
                        sub  = ':'
                        with = ''
                        occ  = 0 ).
      IF result IS INITIAL.
        result = `000000`.
      ENDIF.
    ELSEIF is_numeric_type( is_fieldcat-inttype ) = abap_true.
      result = replace( val  = lv_value
                        sub  = ','
                        with = ''
                        occ  = 0 ).
      IF result CP '*-'.
        result = |-{ substring( val = result
                                off = 0
                                len = strlen( result ) - 1 ) }|.
      ELSEIF result IS INITIAL.
        result = `0`.
      ENDIF.
      IF is_fieldcat-currency IS NOT INITIAL AND is_number( result ) = abap_true
          AND currency_decimals( is_fieldcat-currency ) <> is_fieldcat-decimals.
        result = shift_amount( iv_value = result
                               iv_from  = currency_decimals( is_fieldcat-currency )
                               iv_to    = CONV #( is_fieldcat-decimals ) ).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD format_external_value.
    DATA lv_first TYPE string.
    DATA lv_second TYPE string.
    DATA lv_third TYPE string.

    result = iv_value.
    CASE to_upper( iv_type ).
      WHEN 'D'.
        IF strlen( iv_value ) = 8 AND iv_value CO '0123456789'.
          lv_first = substring(
            val = iv_value
            off = 6
            len = 2 ).
          lv_second = substring(
            val = iv_value
            off = 4
            len = 2 ).
          lv_third = substring(
            val = iv_value
            off = 0
            len = 4 ).
          result = |{ lv_first }.{ lv_second }.{ lv_third }|.
        ENDIF.
      WHEN 'T'.
        IF strlen( iv_value ) = 6 AND iv_value CO '0123456789'.
          lv_first = substring(
            val = iv_value
            off = 0
            len = 2 ).
          lv_second = substring(
            val = iv_value
            off = 2
            len = 2 ).
          lv_third = substring(
            val = iv_value
            off = 4
            len = 2 ).
          result = |{ lv_first }:{ lv_second }:{ lv_third }|.
        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD set_buttons.
    READ TABLE mt_snapshots INTO DATA(ls_snapshot)
      WITH KEY control_id = control->control_id.
    IF sy-subrc = 0.
      ls_snapshot-buttons = buttons.
      MODIFY mt_snapshots FROM ls_snapshot INDEX sy-tabix.
    ENDIF.
  ENDMETHOD.

  METHOD set_sapevent.
    READ TABLE mt_snapshots INTO DATA(ls_snapshot)
      WITH KEY control_id = control->control_id.
    IF sy-subrc = 0.
      ls_snapshot-sapevent = registered.
      MODIFY mt_snapshots FROM ls_snapshot INDEX sy-tabix.
    ENDIF.
  ENDMETHOD.

  METHOD is_alive.
    state = state_dead.
    READ TABLE mt_snapshots TRANSPORTING NO FIELDS
      WITH KEY control_id = control_id.
    IF sy-subrc = 0.
      state = state_alive.
    ENDIF.
  ENDMETHOD.

  METHOD has_content.
    result = xsdbool( mt_snapshots IS NOT INITIAL
      OR mv_external_html IS NOT INITIAL ).
  ENDMETHOD.

  METHOD clear.
    CLEAR: mv_next_id, mo_focus, mv_focus_moved, mt_snapshots, mv_external_html, mt_objects.
  ENDMETHOD.

  METHOD save_state.
    DATA lr_state TYPE REF TO ty_state.

    CREATE DATA lr_state.
    lr_state->objects = mt_objects.
    lr_state->next_id = mv_next_id.
    lr_state->focus = mo_focus.
    lr_state->snapshots = mt_snapshots.
    lr_state->external_html = mv_external_html.
    result = lr_state.
  ENDMETHOD.

  METHOD restore_state.
    FIELD-SYMBOLS <ls_state> TYPE ty_state.

    clear( ).
    IF state IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN state->* TO <ls_state>.
    mt_objects = <ls_state>-objects.
    mv_next_id = <ls_state>-next_id.
    mo_focus = <ls_state>-focus.
    mt_snapshots = <ls_state>-snapshots.
    mv_external_html = <ls_state>-external_html.
  ENDMETHOD.

  METHOD set_external_html.
    mv_external_html = html.
  ENDMETHOD.

  METHOD set_window_title.
    mv_window_title = title.
  ENDMETHOD.

  METHOD screen_functions.
* Only a list on the full screen has some.
    CLEAR result.
  ENDMETHOD.

  METHOD screen_status.
* Only a list on the full screen can have one.
    CLEAR result.
  ENDMETHOD.

  METHOD fullscreen_control.
    IF mv_external_html IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT mt_snapshots INTO DATA(ls_snapshot) WHERE kind = 'SALV_FULLSCREEN'.
      DATA(lo_control) = find_control( ls_snapshot-control_id ).
      IF lo_control IS BOUND AND ls_snapshot-html = mv_external_html.
        result = lo_control.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_screen_functions.
    DATA(lo_control) = fullscreen_control( ).
    IF lo_control IS BOUND.
      result = lo_control->screen_functions( ).
    ENDIF.
  ENDMETHOD.

  METHOD get_screen_status.
    FIELD-SYMBOLS <ls_status> TYPE any.

    DATA(lo_control) = fullscreen_control( ).
    IF lo_control IS NOT BOUND.
      RETURN.
    ENDIF.
    DATA(lr_status) = lo_control->screen_status( ).
    IF lr_status IS BOUND.
      ASSIGN lr_status->* TO <ls_status>.
      result = <ls_status>.
    ENDIF.
  ENDMETHOD.

  METHOD clear_external_html.
    CLEAR mv_external_html.
  ENDMETHOD.

  METHOD render_html.
    DATA lv_state_class TYPE string.

    DATA lv_host_id TYPE string.
    DATA lv_standalone_height TYPE i VALUE 240.
    prepare_controls( ).
    IF iv_container_name IS NOT INITIAL.
      LOOP AT mt_snapshots INTO DATA(ls_host_candidate)
          WHERE kind = 'CUSTOM_CONTAINER'.
        IF ls_host_candidate-payload CP |*name={ iv_container_name };*|.
          lv_host_id = ls_host_candidate-control_id.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.
    IF iv_document = abap_false AND iv_container_name IS INITIAL.
      lv_standalone_height = standalone_height( ).
    ENDIF.
    IF iv_document = abap_true.
      result = |<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>GUI controls</title><style>.gg-control\{position:absolute;|
               && |box-sizing:border-box\}.gg-controls\{position:relative;min-height:240px\}.gg-control[hidden]\{display:none\}.gg-textedit-shell\{display:flex;flex-direction:column;gap:4px;padding:4px;border:1px solid |
               && |#6b8298;background:#edf5fb\}.gg-textedit-shell textarea\{position:relative!important;left:auto!important;top:auto!important;width:100%!important;height:auto!important;flex:1;min-height:0\}|
               && |.gg-textedit-toolbar\{display:flex;align-items:center;min-height:22px;padding:0 6px;background:#d9e8f5;border:1px solid #a6bdd0;font:12px system-ui,sans-serif\}.gg-textedit-statusbar\{padding:2px 6px;|
               && |border-top:1px solid #a6bdd0;color:#40566b;font:11px system-ui,sans-serif\}textarea[data-fixed-font="1"]\{font-family:ui-monospace,SFMono-Regular,Consolas,monospace\}.gg-toolbar-menu\{margin:4px 0 0;|
               && |padding:4px;min-width:160px;list-style:none;border:1px solid #6b8298;background:#fff;box-shadow:0 2px 5px #0003\}.gg-toolbar-menu li\{margin:0;padding:0\}.gg-toolbar-menu button\{width:100%;|
               && |padding:3px 8px;border:0;background:transparent;text-align:left\}.gg-toolbar-menu button:hover,.gg-toolbar-menu button:focus-visible\{background:#d9e8f5\}.gg-toolbar-menu-separator\{height:1px;|
               && |margin:4px 0;background:#a6bdd0\}button:focus-visible,input:focus-visible,select:focus-visible,textarea:focus-visible,a:focus-visible,[tabindex="0"]:focus-visible\{outline:2px solid #2668a3;|
               && |outline-offset:2px\}</style></head><body><main class="gg-controls" aria-label="GUI controls">|.
    ELSEIF iv_container_name IS NOT INITIAL.
      result = |<section class="gg-controls gg-control-host" aria-label="GUI controls" data-control-host="{ escape( iv_container_name ) }" style="position:relative;width:100%;height:100%;min-height:0;|
               && |box-sizing:border-box;overflow:auto">|.
    ELSEIF line_exists( mt_snapshots[ fill_screen = abap_true visible = abap_true ] ).
* The screen sizes this section, see .gg-controls-screen in ZCL_GG_HOST_HTML.
      result = |<section class="gg-controls gg-controls-standalone gg-controls-screen" aria-label="GUI controls">|.
    ELSE.
      result = |<section class="gg-controls gg-controls-standalone" aria-label="GUI controls" style="display:flow-root;position:relative;min-height:{ lv_standalone_height }px">|.
    ENDIF.
    LOOP AT mt_snapshots INTO DATA(ls_snapshot)
        WHERE kind <> 'SALV_FULLSCREEN'.
* Docked containers frame the whole screen, see RENDER_DOCKS.
      IF iv_document = abap_false AND ls_snapshot-kind = 'DOCKING_CONTAINER'.
        CONTINUE.
      ENDIF.
      IF iv_container_name IS NOT INITIAL
          AND ls_snapshot-control_id <> lv_host_id
          AND belongs_to_container(
                iv_control_id = ls_snapshot-control_id
                iv_host_id    = lv_host_id ) = abap_false
          AND is_standalone_control(
                iv_control_id = ls_snapshot-control_id ) = abap_false.
        CONTINUE.
      ENDIF.
      IF has_splitter_ancestor( iv_control_id = ls_snapshot-control_id ) = abap_true
          OR ( iv_without_dialogs = abap_true AND ls_snapshot-kind = 'DIALOGBOX_CONTAINER' ).
        CONTINUE.
      ENDIF.
      IF ls_snapshot-kind = 'CUSTOM_CONTAINER'.
        READ TABLE mt_snapshots INTO DATA(ls_parent_snapshot)
          WITH KEY control_id = ls_snapshot-parent_id.
        IF sy-subrc = 0 AND ( ls_parent_snapshot-kind = 'SPLITTER_CONTAINER'
            OR ls_parent_snapshot-kind = 'EASY_SPLITTER' ).
          CONTINUE.
        ENDIF.
      ENDIF.
      DATA(lv_style) = top_level_style(
        is_snapshot       = ls_snapshot
        iv_container_name = iv_container_name ).
      DATA(lv_hidden) = COND string( WHEN ls_snapshot-visible = abap_false THEN ' hidden' ELSE '' ).
      DATA(lv_disabled) = COND string( WHEN ls_snapshot-enabled = abap_false THEN ' disabled' ELSE '' ).
      lv_state_class = state_class(
        iv_focused  = ls_snapshot-focused
        iv_disabled = xsdbool( ls_snapshot-enabled = abap_false )
        iv_readonly = xsdbool( ls_snapshot-enabled = abap_false OR ls_snapshot-text_readonly = abap_true ) ).
      result = result && render_control_html(
        is_snapshot    = ls_snapshot
        iv_style       = lv_style
        iv_hidden      = lv_hidden
        iv_disabled    = lv_disabled
        iv_state_class = lv_state_class
        is_sapevent    = is_sapevent ).
    ENDLOOP.
    IF mv_external_html IS NOT INITIAL.
      result = result && |<section class="gg-external" aria-label="External GUI content">{ mv_external_html }</section>|.
      result = result && standalone_external_script( iv_container_name = iv_container_name ).
    ENDIF.
    IF iv_document = abap_true.
      result = result && |</main></body></html>|.
    ELSE.
      result = result && |</section>|.
    ENDIF.
  ENDMETHOD.

  METHOD top_level_style.
* A control on the screen containers covers the area the screen gives it, so
* its own position and size do not apply.
    IF is_snapshot-fill_screen = abap_true.
      result = `position:absolute;box-sizing:border-box;left:0;top:0;width:100%;height:100%;`.
      RETURN.
    ENDIF.
    result = |position:absolute;box-sizing:border-box;left:{ is_snapshot-left }px;top:{ is_snapshot-top }px;|.
    IF is_snapshot-width > 0.
      result = result && |width:{ is_snapshot-width }px;|.
    ELSEIF iv_container_name IS NOT INITIAL.
      result = result && `width:100%;`.
    ELSEIF is_snapshot-kind = 'TEXTEDIT'.
      result = result && `width:160px;`.
    ENDIF.
    IF is_snapshot-height > 0.
      result = result && |height:{ is_snapshot-height }px;|.
    ELSEIF iv_container_name IS NOT INITIAL.
      result = result && `height:100%;`.
    ELSEIF is_snapshot-kind = 'TEXTEDIT'.
      result = result && `height:42px;`.
    ENDIF.
  ENDMETHOD.

  METHOD render_dialogs_html.
    prepare_controls( ).
    LOOP AT mt_snapshots INTO DATA(ls_snapshot)
        WHERE kind = 'DIALOGBOX_CONTAINER'.
      IF find_control( ls_snapshot-control_id ) IS NOT BOUND.
        CONTINUE.
      ENDIF.
      DATA(lv_style) = |position:absolute;box-sizing:border-box;left:{ ls_snapshot-left }px;top:{ ls_snapshot-top }px;|.
      IF ls_snapshot-width > 0.
        lv_style = lv_style && |width:{ ls_snapshot-width }px;|.
      ENDIF.
      IF ls_snapshot-height > 0.
        lv_style = lv_style && |height:{ ls_snapshot-height }px;|.
      ENDIF.
      result = result && render_control_html(
        is_snapshot    = ls_snapshot
        iv_style       = lv_style
        iv_hidden      = COND string( WHEN ls_snapshot-visible = abap_false THEN ' hidden' ELSE '' )
        iv_disabled    = COND string( WHEN ls_snapshot-enabled = abap_false THEN ' disabled' ELSE '' )
        iv_state_class = state_class( iv_focused = ls_snapshot-focused )
        is_sapevent    = is_sapevent ).
    ENDLOOP.
  ENDMETHOD.

  METHOD render_dialogbox.
* The title bar shows the caption, and its close button raises the CLOSE
* event of the dialog box.
    DATA(lv_body) = is_snapshot-html && render_nested_html(
      iv_parent_id = is_snapshot-control_id
      is_sapevent  = is_sapevent ).
    DATA(lo_dialog) = find_control( is_snapshot-control_id ).
    DATA(lv_modal) = xsdbool( lo_dialog IS BOUND AND lo_dialog->mv_modal = abap_true ).
    DATA(lv_caption) = escape( COND string( WHEN lv_modal = abap_true AND is_snapshot-payload IS INITIAL
                                            THEN mv_window_title
                                            ELSE is_snapshot-payload ) ).
    result = |{ COND string( WHEN lv_modal = abap_true THEN `<div class="gg-dialog-shield"></div>` ) }|
             && |<section class="gg-control gg-container gg-dialog-modeless{ COND string( WHEN lv_modal = abap_true THEN ` gg-dialog-modal` ) } { iv_state_class }" style="{ iv_style }" |
             && |id="{ escape( is_snapshot-control_id ) }" data-control-kind="{ is_snapshot-kind }" data-modeless="{ COND string( WHEN lv_modal = abap_true THEN `false` ELSE `true` ) }" |
             && |data-dialog-left="{ is_snapshot-left }" data-dialog-top="{ is_snapshot-top }" data-dialog-width="{ is_snapshot-width }" data-dialog-height="{ is_snapshot-height }" |
             && |role="dialog" aria-modal="{ COND string( WHEN lv_modal = abap_true THEN `true` ELSE `false` ) }" |
             && |aria-label="{ lv_caption }"{ iv_hidden }>|
             && |<header class="gg-dialog-title"><span>{ lv_caption }</span>|
             && COND string( WHEN is_snapshot-kind = 'DIALOGBOX_CONTAINER'
                             THEN |<button class="gg-dialog-close" type="submit" name="gg_control_event" value="{ escape( |{ is_snapshot-control_id }\|CLOSE| ) }" formnovalidate |
                                  && `aria-label="Close" title="Close">&#x2715;</button>` )
             && window_fields_html( is_snapshot-control_id )
             && `</header>`
             && |<div class="gg-dialog-body">{ lv_body }</div>|.
* A list without functions of its own still has the button that goes on.
    IF lv_modal = abap_true AND is_snapshot-html IS NOT INITIAL.
      result = result
               && |<footer class="gg-dialog-footer"><button type="submit" name="gg_control_event" value="{ escape( |{ is_snapshot-control_id }\|CLOSE| ) }" formnovalidate |
               && |aria-label="Continue" title="Continue">{ zcl_gg_host_icons=>icon( iv_name = `ICON_SYSTEM_OKAY` ) }</button></footer>|.
    ENDIF.
    result = result && `</section>`.
  ENDMETHOD.

  METHOD render_control_html.
    CASE is_snapshot-kind.
      WHEN 'DIALOGBOX_CONTAINER'.
        result = render_dialogbox(
          is_snapshot    = is_snapshot
          iv_style       = iv_style
          iv_hidden      = iv_hidden
          iv_state_class = iv_state_class
          is_sapevent    = is_sapevent ).
      WHEN 'CUSTOM_CONTAINER' OR 'DOCKING_CONTAINER'.
        DATA(lv_container_html) = ``.
        IF is_snapshot-kind = 'DOCKING_CONTAINER'.
          lv_container_html = render_nested_html(
            iv_parent_id = is_snapshot-control_id
            is_sapevent  = is_sapevent ).
        ENDIF.
        result = |<section class="gg-control gg-container { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="{ escape( is_snapshot-kind ) }" |
                 && |data-payload="{ escape( is_snapshot-payload ) }" role="region" aria-label="{ escape( is_snapshot-kind ) }"{ iv_hidden }>{ is_snapshot-html }{ lv_container_html }</section>|.
      WHEN 'SPLITTER_CONTAINER' OR 'EASY_SPLITTER'.
        result = render_splitter_html(
          is_snapshot    = is_snapshot
          iv_style       = iv_style
          iv_hidden      = iv_hidden
          iv_state_class = iv_state_class
          is_sapevent    = is_sapevent ).
      WHEN 'ALV_GRID' OR 'ALV_TREE' OR 'SIMPLE_TREE' OR 'LIST_TREE' OR 'COLUMN_TREE'.
        result = |<div class="gg-control { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="{ escape( is_snapshot-kind ) }" |
                 && |data-payload="{ escape( is_snapshot-payload ) }"{ iv_hidden }{ iv_disabled }>{ is_snapshot-html }</div>|.
      WHEN 'TOOLBAR'.
        result = render_toolbar_html(
          is_snapshot    = is_snapshot
          iv_style       = iv_style
          iv_hidden      = iv_hidden
          iv_state_class = iv_state_class ).
      WHEN 'TEXTEDIT'.
        result = render_textedit_html(
          is_snapshot    = is_snapshot
          iv_style       = iv_style
          iv_hidden      = iv_hidden
          iv_disabled    = iv_disabled
          iv_state_class = iv_state_class ).
      WHEN 'PICTURE'.
        DATA(lv_picture_payload) = is_snapshot-payload.
        DATA(lv_url) = COND string( WHEN is_snapshot-picture_state = 'loaded'
                                    AND safe_url( lv_picture_payload ) = abap_true
                                    THEN escape( lv_picture_payload ) ELSE '' ).
        DATA(lv_picture_fit) = COND string(
          WHEN is_snapshot-picture_display_mode = 1 THEN 'fill'
          WHEN is_snapshot-picture_display_mode = 2 THEN 'contain'
          WHEN is_snapshot-picture_display_mode = 4 THEN 'contain'
          ELSE 'none' ).
        DATA(lv_picture_position) = COND string(
          WHEN is_snapshot-picture_display_mode = 3
            OR is_snapshot-picture_display_mode = 4 THEN 'center'
          ELSE 'initial' ).
        DATA(lv_picture_border) = COND string(
          WHEN is_snapshot-picture_border <> 0 THEN ' border:1px solid #6b8298;'
          ELSE '' ).
        result = |<div class="gg-control { iv_state_class }" style="{ iv_style }{ lv_picture_border }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="PICTURE" |
                 && |data-picture-state="{ escape( is_snapshot-picture_state ) }" data-display-mode="{ is_snapshot-picture_display_mode }" role="img" |
                 && |aria-label="{ escape( COND string( WHEN is_snapshot-picture_alt_text IS INITIAL THEN 'Picture' ELSE is_snapshot-picture_alt_text ) ) }"{ iv_hidden }><img src="{ lv_url }" |
                 && |alt="{ escape( COND string( WHEN is_snapshot-picture_alt_text IS INITIAL THEN 'Picture' ELSE is_snapshot-picture_alt_text ) ) }" style="width:100%;height:100%;object-fit:{ lv_picture_fit };|
                 && |object-position:{ lv_picture_position }"></div>|.
      WHEN 'HTML_VIEWER'.
        DATA(lv_srcdoc) = is_snapshot-html.
        DATA(lv_iframe_style) = iv_style && `border:0;`.
        DATA(lv_sandbox) = ``.
        DATA(lv_iframe_source) = ``.
        IF lv_srcdoc IS NOT INITIAL.
          IF is_sapevent-url IS NOT INITIAL AND ( is_snapshot-sapevent = abap_true OR lv_srcdoc CS 'sapevent:gg-navigate:' ).
* The document registered sapevent and the caller supplied a transport, so its
* sapevent anchors and forms become forms that submit to it. Submitting a form and, on a real
* click, replacing the top page are the only two things this needs; scripts
* stay blocked. The frame has the page's origin, so a page shown inside
* another one, as a session of the shell, can send these submits itself
* instead of letting them replace the top page. The forms of the
* document go first, so that the forms made of anchors are not looked at again.
            lv_srcdoc = rewrite_sapevent_forms( document   = lv_srcdoc
                                                sapevent   = is_sapevent
                                                control_id = is_snapshot-control_id ).
            lv_srcdoc = rewrite_sapevent( document   = lv_srcdoc
                                          sapevent   = is_sapevent
                                          control_id = is_snapshot-control_id ).
* A link to another document of the viewer is no event of the program.
            REPLACE ALL OCCURRENCES OF '|SAPEVENT|gg-navigate:' IN lv_srcdoc WITH '|NAVIGATE|'.
            lv_sandbox = `allow-forms allow-same-origin allow-top-navigation-by-user-activation`.
          ENDIF.
          lv_iframe_source = |srcdoc="{ escape( lv_srcdoc ) }"|.
        ELSEIF safe_url( is_snapshot-payload ) = abap_true.
          lv_iframe_source = |src="{ escape( is_snapshot-payload ) }"|.
        ENDIF.
        result = |<iframe class="gg-control { iv_state_class }" style="{ lv_iframe_style }" id="{ escape( is_snapshot-control_id ) }" title="HTML viewer" sandbox="{ lv_sandbox }"{ iv_hidden } { lv_iframe_source }>|
                 && |</iframe>|.
      WHEN 'DRAGDROP'.
        result = |<section class="gg-control gg-dragdrop-fallback { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="DRAGDROP" data-native-capability="unavailable" |
                 && |data-payload="{ escape( is_snapshot-payload ) }" role="region" aria-label="Legacy ActiveX drag and drop unavailable"{ iv_hidden }><textarea readonly aria-label="Legacy drag and drop fallback">|
                 && |Legacy ActiveX drag/drop is unavailable in the browser.</textarea></section>|.
      WHEN 'CALENDAR'.
        result = |<section class="gg-control { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="CALENDAR" data-date-range="{ escape( is_snapshot-payload ) }" |
                 && |role="group" aria-label="Calendar"{ iv_hidden }>{ is_snapshot-html }</section>|.
      WHEN 'SELECTOR'.
        result = |<select class="gg-control { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" name="{ escape( is_snapshot-control_id ) }" data-control-kind="SELECTOR" |
                 && |aria-label="Selector"{ iv_hidden }{ iv_disabled }>{ COND string( WHEN is_snapshot-html IS INITIAL THEN |<option>{ escape( is_snapshot-payload ) }</option>| ELSE is_snapshot-html ) }</select>|.
      WHEN 'CHART_ENGINE'.
        result = |<div class="gg-control gg-graphic { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="CHART_ENGINE" data-payload="{ escape( is_snapshot-payload ) }|
                 && |"{ iv_hidden }>{ is_snapshot-html }</div>|.
      WHEN 'BARCHART' OR 'GP_PRES'.
        result = |<figure class="gg-control gg-graphic" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="{ escape( is_snapshot-kind ) }" role="img" |
                 && |aria-label="{ escape( is_snapshot-kind ) }"{ iv_hidden }>{ is_snapshot-html }<figcaption>{ escape( is_snapshot-payload ) }</figcaption></figure>|.
      WHEN 'TIMER'.
* A running timer counts its interval down in the browser and then posts its
* FINISHED event with the form it sits in.
* Once the page submits, by the timer or by the user, it is being replaced, so
* a second submit, which would come from a stale page, is dropped.
        IF is_snapshot-payload IS INITIAL.
          result = |<div class="gg-control" id="{ escape( is_snapshot-control_id ) }" data-control-kind="TIMER" data-running="false" aria-hidden="true" hidden></div>|.
        ELSE.
          SPLIT is_snapshot-payload AT '|' INTO DATA(lv_interval) DATA(lv_timer_event).
          result = |<div class="gg-control" id="{ escape( is_snapshot-control_id ) }" data-control-kind="TIMER" data-running="true" data-interval="{ escape( lv_interval ) }" aria-hidden="true" hidden><button |
                   && |type="submit" name="gg_control_event" value="{ lv_timer_event }" formnovalidate tabindex="-1"></button></div>|
            && |<script>(function()\{var t=document.getElementById("{ escape( is_snapshot-control_id ) }"),sent=false;document.addEventListener("submit",function(e)\{if(sent)\{e.preventDefault();\}sent=true;\},true);|
            && |setTimeout(function()\{if(!sent)\{t.querySelector("button").click();\}\},1000*Number(t.getAttribute("data-interval")));\})();</script>|.
        ENDIF.
      WHEN OTHERS.
        result = |<div class="gg-control" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="{ escape( is_snapshot-kind ) }"{ iv_hidden }{ iv_disabled }>{ escape( is_snapshot-payload ) }|
                 && |</div>|.
    ENDCASE.
  ENDMETHOD.

  METHOD standalone_external_script.
    IF iv_container_name IS INITIAL.
      result = `<script>(function(){var place=function(){var roots=document.querySelectorAll(".gg-controls-standalone");for(var i=0;i<roots.length;i++){var root=roots[i],external=null,children=root.children;for(var j=0;`
               && `j<children.length;j++){if(children[j].classList.contains("gg-external")){external=children[j];break;}}if(!external){continue;}var rootBounds=root.getBoundingClientRect(),bottom=0;for(var k=0;`
               && `k<children.length;k++){var child=children[k];if(child===external||child.hidden||window.getComputedStyle(child).position!=="absolute"){continue;}var bounds=child.getBoundingClientRect();`
               && `bottom=Math.max(bottom,bounds.bottom-rootBounds.top);}external.style.marginTop=Math.ceil(bottom+8)+"px";}};place();window.addEventListener("resize",place);})();</script>`.
    ENDIF.
  ENDMETHOD.

  METHOD format_total_value.
    DATA lv_integer TYPE string.
    DATA lv_fraction TYPE string.
    DATA lv_decimals TYPE i.
    DATA lv_factor TYPE decfloat34.
    DATA lv_scaled TYPE decfloat34.
    DATA lv_scaled_text TYPE string.
    DATA lv_sign TYPE string.
    DATA lv_integer_length TYPE i.
    DATA lv_integer_part TYPE string.
    DATA lv_fraction_part TYPE string.

    lv_decimals = iv_decimals.
    IF lv_decimals < 0.
      SPLIT iv_sample AT '.' INTO lv_integer lv_fraction.
      lv_decimals = strlen( lv_fraction ).
    ENDIF.
    IF lv_decimals > 14.
      lv_decimals = 14.
    ENDIF.
    lv_factor = 1.
    DO lv_decimals TIMES.
      lv_factor = lv_factor * 10.
    ENDDO.
    lv_scaled = round(
      val = iv_value * lv_factor
      dec = 0 ).
    lv_scaled_text = |{ lv_scaled }|.
    IF lv_scaled_text+0(1) = '-'.
      lv_sign = '-'.
      lv_scaled_text = substring(
        val = lv_scaled_text
        off = 1 ).
    ENDIF.
    WHILE strlen( lv_scaled_text ) <= lv_decimals.
      lv_scaled_text = |0{ lv_scaled_text }|.
    ENDWHILE.
    IF lv_decimals = 0.
      result = lv_sign && lv_scaled_text.
    ELSE.
      lv_integer_length = strlen( lv_scaled_text ) - lv_decimals.
      lv_integer_part = substring(
        val = lv_scaled_text
        off = 0
        len = lv_integer_length ).
      lv_fraction_part = substring(
        val = lv_scaled_text
        off = lv_integer_length ).
      result = |{ lv_sign }{ lv_integer_part }.{ lv_fraction_part }|.
    ENDIF.
  ENDMETHOD.

  METHOD splitter_payload_value.
    DATA lv_offset TYPE i.
    DATA lv_tail TYPE string.
    DATA lv_value_end TYPE i.

    lv_offset = find(
      val = iv_payload
      sub = iv_key ).
    IF lv_offset < 0.
      RETURN.
    ENDIF.
    lv_tail = substring(
      val = iv_payload
      off = lv_offset + strlen( iv_key ) ).
    lv_value_end = find(
      val = lv_tail
      sub = ';' ).
    IF lv_value_end >= 0.
      result = substring(
        val = lv_tail
        len = lv_value_end ).
    ELSE.
      result = lv_tail.
    ENDIF.
  ENDMETHOD.

  METHOD splitter_payload_integer.
    DATA(lv_value) = splitter_payload_value(
      iv_payload = iv_payload
      iv_key     = iv_key ).
    IF lv_value IS INITIAL.
      result = iv_default_value.
      RETURN.
    ENDIF.
    result = lv_value.
  ENDMETHOD.

  METHOD splitter_track_template.
    DATA lv_mode TYPE i.
    DATA lv_sizes TYPE string.
    DATA lv_size TYPE i.
    DATA lt_sizes TYPE string_table.

    lv_mode = splitter_payload_integer(
      iv_payload       = iv_payload
      iv_key           = iv_mode_key
      iv_default_value = 1 ).
    lv_sizes = splitter_payload_value(
      iv_payload = iv_payload
      iv_key     = iv_sizes_key ).
    IF lv_sizes IS NOT INITIAL.
      SPLIT lv_sizes AT ',' INTO TABLE lt_sizes.
    ENDIF.
    SPLIT splitter_payload_value( iv_payload = iv_payload
                                  iv_key     = iv_sash_key ) AT ',' INTO TABLE DATA(lt_sashes).
* Each pane but the last is followed by the track of its sash. The last pane
* takes the space the others leave.
    DATA(lv_rest) = 100.
    DO iv_track_count TIMES.
      DATA(lv_index) = sy-index.
      lv_size = COND i( WHEN line_exists( lt_sizes[ lv_index ] ) THEN CONV i( lt_sizes[ lv_index ] )
                        ELSE 100 DIV iv_track_count ).
      IF lv_index = iv_track_count.
        result = result && |minmax(0,{ COND i( WHEN lv_mode <> 1 THEN 1
                                               WHEN lv_rest > 0 THEN lv_rest ) }fr)|.
        EXIT.
      ENDIF.
      lv_rest = lv_rest - lv_size.
      result = result
               && COND string( WHEN lv_mode = 1 THEN |minmax(0,{ lv_size }fr)| ELSE |{ lv_size }px| )
               && COND string( WHEN VALUE string( lt_sashes[ lv_index ] OPTIONAL ) CP '0*' THEN ` 0px ` ELSE ` 6px ` ).
    ENDDO.
  ENDMETHOD.

  METHOD render_docks.
* The docked containers of a screen, in the order they were created: the first
* one takes its whole side of the window, the next one a side of what is left,
* and the screen gets the rest. The size of each is a custom property of the
* page, which its movable bar changes.
    prepare_controls( ).
    result-left = `0px`.
    result-top = `0px`.
    result-right = `0px`.
    result-bottom = `0px`.
    LOOP AT mt_snapshots INTO DATA(ls_snapshot)
        WHERE kind = 'DOCKING_CONTAINER' AND visible = abap_true.
      DATA(lv_screen) = splitter_payload_value( iv_payload = ls_snapshot-payload
                                                iv_key     = `dynnr=` ).
      IF lv_screen CO ` 0`
          OR iv_screen IS INITIAL
          OR lv_screen = iv_screen.
        add_dock(
          EXPORTING
            is_snapshot = ls_snapshot
            iv_index    = sy-tabix
            is_sapevent = is_sapevent
          CHANGING
            cs_docks    = result ).
      ENDIF.
    ENDLOOP.
    IF result-docked = abap_true.
      result-style = result-style && |--gg-dl:calc({ result-left });--gg-dt:calc({ result-top });--gg-dr:calc({ result-right });--gg-db:calc({ result-bottom });|.
    ENDIF.
  ENDMETHOD.

  METHOD add_dock.
    CONSTANTS lc_sash TYPE string VALUE `8px`.
    DATA lv_side TYPE string.
    DATA lv_place TYPE string.
    DATA lv_sash TYPE string.

    DATA(lv_state_class) = state_class( iv_focused = is_snapshot-focused ).
    IF splitter_payload_value( iv_payload = is_snapshot-payload
                               iv_key     = `floating=` ) = `X`.
      DATA(ls_window) = is_snapshot.
      DATA(lv_caption_at) = find( val = is_snapshot-payload
                                  sub = `caption=` ).
      ls_window-payload = COND #( WHEN lv_caption_at >= 0 THEN substring( val = is_snapshot-payload
                                                                          off = lv_caption_at + 8 ) ).
      cs_docks-html = cs_docks-html && render_dialogbox(
        is_snapshot    = ls_window
        iv_style       = |position:absolute;box-sizing:border-box;left:{ ls_window-left }px;top:{ ls_window-top }px;width:{ ls_window-width }px;height:{ ls_window-height }px;|
        iv_hidden      = ``
        iv_state_class = lv_state_class
        is_sapevent    = is_sapevent ).
      RETURN.
    ENDIF.

    DATA(lv_size) = |var(--gg-d{ iv_index })|.
    DATA(lv_ratio) = splitter_payload_integer( iv_payload       = is_snapshot-payload
                                               iv_key           = `ratio=`
                                               iv_default_value = 0 ).
    DATA(lv_extension) = splitter_payload_value( iv_payload = is_snapshot-payload
                                                 iv_key     = `extension=` ).
    CASE splitter_payload_value( iv_payload = is_snapshot-payload
                                 iv_key     = `side=` ).
      WHEN `2`.
        lv_side = `top`.
        lv_place = |left:calc({ cs_docks-left });right:calc({ cs_docks-right });height:{ lv_size };top:calc({ cs_docks-top })|.
        lv_sash = |left:calc({ cs_docks-left });right:calc({ cs_docks-right });height:{ lc_sash };top:calc({ cs_docks-top } + { lv_size })|.
        cs_docks-top = |{ cs_docks-top } + { lv_size } + { lc_sash }|.
      WHEN `4`.
        lv_side = `bottom`.
        lv_place = |left:calc({ cs_docks-left });right:calc({ cs_docks-right });height:{ lv_size };bottom:calc({ cs_docks-bottom })|.
        lv_sash = |left:calc({ cs_docks-left });right:calc({ cs_docks-right });height:{ lc_sash };bottom:calc({ cs_docks-bottom } + { lv_size })|.
        cs_docks-bottom = |{ cs_docks-bottom } + { lv_size } + { lc_sash }|.
      WHEN `8`.
        lv_side = `right`.
        lv_place = |top:calc({ cs_docks-top });bottom:calc({ cs_docks-bottom });width:{ lv_size };right:calc({ cs_docks-right })|.
        lv_sash = |top:calc({ cs_docks-top });bottom:calc({ cs_docks-bottom });width:{ lc_sash };right:calc({ cs_docks-right } + { lv_size })|.
        cs_docks-right = |{ cs_docks-right } + { lv_size } + { lc_sash }|.
      WHEN OTHERS.
        lv_side = `left`.
        lv_place = |top:calc({ cs_docks-top });bottom:calc({ cs_docks-bottom });width:{ lv_size };left:calc({ cs_docks-left })|.
        lv_sash = |top:calc({ cs_docks-top });bottom:calc({ cs_docks-bottom });width:{ lc_sash };left:calc({ cs_docks-left } + { lv_size })|.
        cs_docks-left = |{ cs_docks-left } + { lv_size } + { lc_sash }|.
    ENDCASE.
    DATA(lv_column) = xsdbool( lv_side = `left` OR lv_side = `right` ).
    cs_docks-docked = abap_true.
    cs_docks-style = cs_docks-style && |--gg-d{ iv_index }:|
                     && COND string( WHEN lv_ratio <= 0 THEN |{ lv_extension }px;|
                                     WHEN lv_column = abap_true THEN |{ lv_ratio }cqw;|
                                     ELSE |{ lv_ratio }cqh;| ).
    cs_docks-html = cs_docks-html
      && |<section class="gg-control gg-container gg-dock { lv_state_class }" style="{ lv_place }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="DOCKING_CONTAINER" |
      && |data-dock-side="{ lv_side }" data-payload="{ escape( is_snapshot-payload ) }" role="region" aria-label="Docking container { lv_side }">|
      && is_snapshot-html
      && render_nested_html( iv_parent_id = is_snapshot-control_id
                             is_sapevent  = is_sapevent )
      && |<input type="hidden" name="{ escape( |gg-ctl:{ is_snapshot-control_id }:extension| ) }"></section>|
      && |<div class="gg-splitter-sash gg-dock-sash" style="{ lv_sash }" role="separator" tabindex="0" aria-orientation="{ COND string( WHEN lv_column = abap_true THEN `vertical` ELSE `horizontal` ) }" |
      && |aria-label="Docking bar { lv_side }" data-gg-dock-sash="{ lv_side }" data-gg-dock-size="--gg-d{ iv_index }"></div>|.
  ENDMETHOD.

  METHOD window_fields_html.
    result = |<input type="hidden" name="{ escape( |gg-ctl:{ iv_control_id }:window| ) }" data-gg-window>|.
  ENDMETHOD.

  METHOD render_splitter_html.
    DATA lv_rows TYPE i VALUE 1.
    DATA lv_columns TYPE i VALUE 1.
    DATA lv_row_tracks TYPE string.
    DATA lv_column_tracks TYPE string.

    lv_rows = splitter_payload_integer(
      iv_payload       = is_snapshot-payload
      iv_key           = 'rows='
      iv_default_value = 1 ).
    lv_columns = splitter_payload_integer(
      iv_payload       = is_snapshot-payload
      iv_key           = 'columns='
      iv_default_value = 1 ).
    IF lv_rows < 1.
      lv_rows = 1.
    ENDIF.
    IF lv_columns < 1.
      lv_columns = 1.
    ENDIF.
    lv_row_tracks = splitter_track_template(
      iv_payload     = is_snapshot-payload
      iv_mode_key    = 'row_mode='
      iv_sizes_key   = 'row_heights='
      iv_sash_key    = 'row_sashes='
      iv_track_count = lv_rows ).
    lv_column_tracks = splitter_track_template(
      iv_payload     = is_snapshot-payload
      iv_mode_key    = 'column_mode='
      iv_sizes_key   = 'column_widths='
      iv_sash_key    = 'column_sashes='
      iv_track_count = lv_columns ).
    DATA(lv_splitter_html) = render_nested_html(
      iv_parent_id = is_snapshot-control_id
      is_sapevent  = is_sapevent ).
    result = |<section class="gg-control gg-container { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="{ escape( is_snapshot-kind ) }" |
             && |data-layout-state="{ escape( is_snapshot-payload ) }" role="region" aria-label="{ escape( is_snapshot-kind ) }"{ iv_hidden }><div class="gg-splitter-layout" style="display:grid;width:100%;height:100%;|
             && |min-height:0;overflow:hidden;grid-template-columns:{ lv_column_tracks };grid-template-rows:{ lv_row_tracks };">{ lv_splitter_html }|
             && splitter_sashes_html( iv_control_id = is_snapshot-control_id
                                      iv_payload    = is_snapshot-payload
                                      iv_axis       = 'column'
                                      iv_count      = lv_columns )
             && splitter_sashes_html( iv_control_id = is_snapshot-control_id
                                      iv_payload    = is_snapshot-payload
                                      iv_axis       = 'row'
                                      iv_count      = lv_rows )
             && `</div></section>`.
  ENDMETHOD.

  METHOD splitter_sashes_html.
    SPLIT splitter_payload_value( iv_payload = iv_payload
                                  iv_key     = |{ iv_axis }_sashes=| ) AT ',' INTO TABLE DATA(lt_sashes).
    DATA(lv_mode) = splitter_payload_integer( iv_payload       = iv_payload
                                              iv_key           = |{ iv_axis }_mode=|
                                              iv_default_value = 1 ).
    DO iv_count - 1 TIMES.
      DATA(lv_index) = sy-index.
      DATA(lv_sash) = VALUE string( lt_sashes[ lv_index ] DEFAULT `11` ).
      IF lv_sash CP '0*'.
        CONTINUE.
      ENDIF.
      DATA(lv_place) = COND string( WHEN iv_axis = 'column' THEN |grid-column:{ lv_index * 2 };grid-row:1/-1|
                                    ELSE |grid-row:{ lv_index * 2 };grid-column:1/-1| ).
* The bar between two columns is a vertical separator. A bar that cannot be
* moved is only a gap.
      result = result && |<div class="gg-splitter-sash" style="{ lv_place }"|
               && COND string( WHEN lv_sash CP '*1'
                               THEN | role="separator" tabindex="0" aria-orientation="{ COND string( WHEN iv_axis = 'column' THEN 'vertical' ELSE 'horizontal' ) }"|
                                    && | aria-label="{ COND string( WHEN iv_axis = 'column' THEN 'Column' ELSE 'Row' ) } splitter bar { lv_index }"|
                                    && | data-gg-sash="{ iv_axis }" data-gg-sash-index="{ lv_index }"| )
               && `></div>`.
    ENDDO.
    IF iv_count > 1.
      result = result && |<input type="hidden" name="{ escape( |gg-ctl:{ iv_control_id }:{ iv_axis }s| ) }" data-gg-sash-sizes="{ iv_axis }" data-gg-sash-mode="{ lv_mode }">|.
    ENDIF.
  ENDMETHOD.

  METHOD render_toolbar_html.
    DATA lo_toolbar TYPE REF TO cl_gui_toolbar.

    DATA(lv_is_alv_toolbar) = xsdbool( is_snapshot-payload CS 'toolbar-kind=ALV' ).
    TRY.
        lo_toolbar ?= find_control( is_snapshot-control_id ).
      CATCH cx_sy_move_cast_error.
        CLEAR lo_toolbar.
    ENDTRY.
    DATA(lv_buttons) = COND string( WHEN lo_toolbar IS BOUND
                                    THEN lo_toolbar->render_buttons( lv_is_alv_toolbar ) ).
    DATA(lv_vertical) = COND abap_bool( WHEN lo_toolbar IS BOUND THEN lo_toolbar->mv_vertical ).
    DATA(lv_class) = COND string( WHEN lv_is_alv_toolbar = abap_true THEN `gg-control-toolbar gg-alv-toolbar`
                                  WHEN lv_vertical = abap_true THEN `gg-control-toolbar gg-toolbar-vertical`
                                  ELSE `gg-control-toolbar` ).
    result = |<div class="gg-control { lv_class } { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" role="toolbar" |
             && |aria-orientation="{ COND string( WHEN lv_vertical = abap_true THEN `vertical` ELSE `horizontal` ) }" |
             && |aria-label="{ COND string( WHEN lv_is_alv_toolbar = abap_true THEN 'ALV toolbar' ELSE 'Control toolbar' ) }" data-toolbar-scope="control"{ iv_hidden }>{ lv_buttons }</div>|.
  ENDMETHOD.

  METHOD render_textedit_html.
    DATA lo_textedit TYPE REF TO cl_gui_textedit.

    TRY.
        lo_textedit ?= find_control( is_snapshot-control_id ).
      CATCH cx_sy_move_cast_error.
        RETURN.
    ENDTRY.
    IF lo_textedit IS BOUND.
      result = lo_textedit->render( iv_style       = iv_style
                                    iv_state_class = iv_state_class
                                    iv_hidden      = iv_hidden
                                    iv_disabled    = iv_disabled ).
    ENDIF.
  ENDMETHOD.

  METHOD belongs_to_container.
    DATA lv_parent_id TYPE string.
    DATA lv_current_id TYPE string.

    lv_current_id = iv_control_id.
    WHILE lv_current_id IS NOT INITIAL.
      READ TABLE mt_snapshots INTO DATA(ls_snapshot)
        WITH KEY control_id = lv_current_id.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      lv_parent_id = ls_snapshot-parent_id.
      IF lv_parent_id = iv_host_id.
        result = abap_true.
        RETURN.
      ENDIF.
      lv_current_id = lv_parent_id.
    ENDWHILE.
  ENDMETHOD.

  METHOD is_standalone_control.
    DATA lv_current_id TYPE string.
    DATA lv_parent_id TYPE string.

    lv_current_id = iv_control_id.
    WHILE lv_current_id IS NOT INITIAL.
      READ TABLE mt_snapshots INTO DATA(ls_snapshot)
        WITH KEY control_id = lv_current_id.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      IF ls_snapshot-kind = 'DIALOGBOX_CONTAINER'
          OR ls_snapshot-kind = 'DOCKING_CONTAINER'
          OR ls_snapshot-kind = 'TIMER'.
        result = abap_true.
        RETURN.
      ENDIF.
      lv_parent_id = ls_snapshot-parent_id.
      IF lv_parent_id IS INITIAL.
        RETURN.
      ENDIF.
      lv_current_id = lv_parent_id.
    ENDWHILE.
  ENDMETHOD.

  METHOD is_dialog_child.
    DATA lv_current_id TYPE string.
    DATA lv_parent_id TYPE string.

    lv_current_id = iv_control_id.
    WHILE lv_current_id IS NOT INITIAL.
      READ TABLE mt_snapshots INTO DATA(ls_snapshot)
        WITH KEY control_id = lv_current_id.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      lv_parent_id = ls_snapshot-parent_id.
      IF lv_parent_id IS INITIAL.
        RETURN.
      ENDIF.
      READ TABLE mt_snapshots INTO DATA(ls_parent)
        WITH KEY control_id = lv_parent_id.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      IF ls_parent-kind = 'DIALOGBOX_CONTAINER'.
        result = abap_true.
        RETURN.
      ENDIF.
      lv_current_id = lv_parent_id.
    ENDWHILE.
  ENDMETHOD.

  METHOD standalone_height.
    result = 240.
    LOOP AT mt_snapshots INTO DATA(ls_snapshot).
      IF is_standalone_control( iv_control_id = ls_snapshot-control_id ) = abap_false
          OR ls_snapshot-visible = abap_false.
        CONTINUE.
      ENDIF.
      DATA(lv_height) = ls_snapshot-height.
      IF lv_height <= 0 AND ls_snapshot-kind = 'TEXTEDIT'.
        lv_height = 42.
      ENDIF.
      DATA(lv_bottom) = ls_snapshot-top + lv_height.
      IF lv_bottom > result.
        result = lv_bottom.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD has_splitter_ancestor.
    DATA lv_current_id TYPE string.
    DATA lv_parent_id TYPE string.

    IF is_dialog_child( iv_control_id ) = abap_true.
      result = abap_true.
      RETURN.
    ENDIF.
    lv_current_id = iv_control_id.
    WHILE lv_current_id IS NOT INITIAL.
      READ TABLE mt_snapshots INTO DATA(ls_snapshot)
        WITH KEY control_id = lv_current_id.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      lv_parent_id = ls_snapshot-parent_id.
      IF lv_parent_id IS INITIAL.
        RETURN.
      ENDIF.
      READ TABLE mt_snapshots INTO DATA(ls_parent)
        WITH KEY control_id = lv_parent_id.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      IF ls_parent-kind = 'SPLITTER_CONTAINER'
          OR ls_parent-kind = 'EASY_SPLITTER'
          OR ls_parent-kind = 'DOCKING_CONTAINER'.
        result = abap_true.
        RETURN.
      ENDIF.
      lv_current_id = lv_parent_id.
    ENDWHILE.
  ENDMETHOD.

  METHOD render_nested_html.
    READ TABLE mt_snapshots INTO DATA(ls_parent)
      WITH KEY control_id = iv_parent_id.
    DATA(lv_parent_found) = xsdbool( sy-subrc = 0 ).
    DATA(lv_cell) = 0.
    DATA(lv_cell_columns) = nmax( val1 = 1
                                  val2 = splitter_payload_integer( iv_payload       = ls_parent-payload
                                                                   iv_key           = 'columns='
                                                                   iv_default_value = 1 ) ).
    LOOP AT mt_snapshots INTO DATA(ls_snapshot)
        WHERE parent_id = iv_parent_id.
      IF ls_snapshot-kind = 'CUSTOM_CONTAINER'
          AND lv_parent_found = abap_true
          AND ( ls_parent-kind = 'SPLITTER_CONTAINER'
            OR ls_parent-kind = 'EASY_SPLITTER' ).
        DATA(lv_cell_html) = render_nested_html(
          iv_parent_id = ls_snapshot-control_id
          is_sapevent  = is_sapevent ).
        result = result
                 && |<div class="gg-splitter-cell" style="grid-row:{ lv_cell DIV lv_cell_columns * 2 + 1 };grid-column:{ lv_cell MOD lv_cell_columns * 2 + 1 };|
                 && |position:relative;min-width:0;min-height:0;box-sizing:border-box;overflow:auto" |
                 && |id="{ escape( ls_snapshot-control_id ) }" data-control-kind="SPLITTER_CELL" aria-label="Splitter cell">{ lv_cell_html }</div>|.
        lv_cell = lv_cell + 1.
        CONTINUE.
      ENDIF.
      DATA(lv_style) = `position:relative;left:0;top:0;box-sizing:border-box;`.
      IF ls_snapshot-width > 0.
        lv_style = lv_style && |width:{ ls_snapshot-width }px;|.
      ELSE.
        lv_style = lv_style && `width:100%;`.
      ENDIF.
      IF ls_snapshot-height > 0.
        lv_style = lv_style && |height:{ ls_snapshot-height }px;|.
      ELSE.
        lv_style = lv_style && `height:100%;`.
      ENDIF.
      DATA(lv_hidden) = COND string( WHEN ls_snapshot-visible = abap_false THEN ' hidden' ELSE '' ).
      DATA(lv_disabled) = COND string( WHEN ls_snapshot-enabled = abap_false THEN ' disabled' ELSE '' ).
      DATA(lv_state_class) = state_class(
        iv_focused  = ls_snapshot-focused
        iv_disabled = xsdbool( ls_snapshot-enabled = abap_false )
        iv_readonly = xsdbool( ls_snapshot-enabled = abap_false OR ls_snapshot-text_readonly = abap_true ) ).
      result = result && render_control_html(
        is_snapshot    = ls_snapshot
        iv_style       = lv_style
        iv_hidden      = lv_hidden
        iv_disabled    = lv_disabled
        iv_state_class = lv_state_class
        is_sapevent    = is_sapevent ).
    ENDLOOP.
  ENDMETHOD.

  METHOD set_focus.
    mo_focus = control.
    mv_focus_moved = abap_true.
    LOOP AT mt_snapshots INTO DATA(ls_snapshot).
      ls_snapshot-focused = xsdbool( ls_snapshot-control_id = control->control_id ).
      MODIFY mt_snapshots FROM ls_snapshot INDEX sy-tabix.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_focus.
    control = mo_focus.
  ENDMETHOD.

  METHOD get_width.
    width = mv_width.
  ENDMETHOD.

  METHOD set_width.
    mv_width = width.
    sync( me ).
  ENDMETHOD.

  METHOD set_height.
    mv_height = height.
    sync( me ).
  ENDMETHOD.

  METHOD get_height.
    height = mv_height.
  ENDMETHOD.

  METHOD set_enable.
    mv_enabled = xsdbool( enable IS NOT INITIAL ).
    sync( me ).
  ENDMETHOD.

  METHOD set_visible.
    mv_visible = xsdbool( visible IS NOT INITIAL ).
    sync( me ).
  ENDMETHOD.

  METHOD set_registered_events.
    mt_frontend_events = events.
  ENDMETHOD.

  METHOD set_mode.
* Design mode is for the screen painter; a running program is always in run mode.
    RETURN.
  ENDMETHOD.

  METHOD get_registered_events.
    events = mt_frontend_events.
  ENDMETHOD.

  METHOD find_control.
    READ TABLE mt_objects INTO DATA(ls_object) WITH KEY control_id = control_id.
    IF sy-subrc = 0 AND ls_object-control->mv_alive = abap_true.
      result = ls_object-control.
    ENDIF.
  ENDMETHOD.

  METHOD frontend_values_received.
    RETURN.
  ENDMETHOD.

  METHOD receive_frontend_values.
* A window the user moved or resized: left, top, width and height.
    LOOP AT values INTO DATA(ls_value) WHERE name = `window` AND value CO `-0123456789,`.
      SPLIT ls_value-value AT `,` INTO TABLE DATA(lt_place).
      IF lines( lt_place ) = 4.
        mv_left = lt_place[ 1 ].
        mv_top = lt_place[ 2 ].
        mv_width = lt_place[ 3 ].
        mv_height = lt_place[ 4 ].
        sync( me ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    RETURN.
  ENDMETHOD.

  METHOD is_application_event.
    RETURN.
  ENDMETHOD.

  METHOD prepare_render.
    RETURN.
  ENDMETHOD.

  METHOD send_message.
    cl_gui_cfw=>set_message( text ).
  ENDMETHOD.

  METHOD leave_page.
    RETURN.
  ENDMETHOD.

  METHOD prepare_controls.
    LOOP AT mt_objects INTO DATA(ls_object).
      IF ls_object-control->mv_alive = abap_true.
        ls_object-control->prepare_render( ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD dialog_html.
    result = |<div class="gg-dialog-shield"></div><section class="gg-alv-layout-dialog" role="dialog" aria-modal="true" aria-label="{ escape_html( title ) }">|
             && |<header class="gg-dialog-title"><h3>{ escape_html( title ) }</h3><button class="gg-dialog-close" type="submit" name="gg_control_event" value="{ cancel }" formnovalidate|
             && | aria-label="Close window" title="Close">&#x2715;</button></header><div class="gg-dialog-content">{ body }</div><footer>{ footer }</footer></section>|.
  ENDMETHOD.

  METHOD dialog_button.
    result = |<button type="submit" name="gg_control_event" value="{ event }" formnovalidate aria-label="{ escape_html( label ) }" title="{ escape_html( label ) }">|
             && |{ COND string( WHEN icon IS NOT INITIAL THEN zcl_gg_host_icons=>icon( iv_name = icon ) ) }{ escape_html( text ) }</button>|.
  ENDMETHOD.

  METHOD frontend_event_value.
    result = control_id && '|' && event.
    LOOP AT params INTO DATA(lv_param).
      result = result && '|' && lv_param.
    ENDLOOP.
    result = escape_html( result ).
  ENDMETHOD.

  METHOD menu_html.
    DATA lv_items TYPE string.
    DATA lt_params TYPE string_table.

    LOOP AT items INTO DATA(ls_item) WHERE hidden = abap_false.
      IF ls_item-separator = abap_true.
        lv_items = lv_items && `<li role="separator" class="gg-menu-separator"></li>`.
        CONTINUE.
      ENDIF.
      DATA(lv_icon) = COND string(
        WHEN ls_item-icon IS NOT INITIAL
          THEN zcl_gg_host_icons=>icon( iv_name     = ls_item-icon
                                        iv_fallback = `` ) ).
      DATA(lv_text) = lv_icon && escape_html( ls_item-text ).
      IF ls_item-submenu IS BOUND AND ls_item-disabled = abap_false.
        lv_items = lv_items
                   && |<li role="none"><details class="gg-submenu"><summary role="menuitem" aria-haspopup="menu">{ lv_text }</summary>|
                   && menu_html( items  = zcl_gg_context_menu_state=>get_items( ls_item-submenu )
                                 event  = event
                                 params = params
                                 label  = ls_item-text )
                   && `</details></li>`.
        CONTINUE.
      ENDIF.
      lt_params = params.
      APPEND ls_item-fcode TO lt_params.
      lv_items = lv_items
                 && |<li role="none"><button type="submit" role="{ COND string( WHEN ls_item-checked = abap_true THEN `menuitemcheckbox" aria-checked="true` ELSE `menuitem` ) }" name="gg_control_event"|
                 && |{ COND string( WHEN ls_item-is_default = abap_true THEN ` class="gg-menu-default"` ) }|
                 && | value="{ frontend_event_value( event  = event
                                                     params = lt_params ) }" formnovalidate|
                 && |{ COND string( WHEN ls_item-disabled = abap_true THEN ` disabled aria-disabled="true"` ) }>{ lv_text }</button></li>|.
    ENDLOOP.
    IF lv_items IS NOT INITIAL.
      result = |<ul class="gg-menu" role="menu" aria-label="{ escape_html( label ) }">{ lv_items }</ul>|.
    ENDIF.
  ENDMETHOD.

  METHOD menu_functions.
    LOOP AT items INTO DATA(ls_item) WHERE hidden = abap_false AND disabled = abap_false.
      IF ls_item-submenu IS BOUND.
        APPEND LINES OF menu_functions( zcl_gg_context_menu_state=>get_items( ls_item-submenu ) ) TO result.
      ELSEIF ls_item-fcode IS NOT INITIAL.
        APPEND ls_item-fcode TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD frontend_field_name.
    result = escape_html( |gg-ctl:{ control_id }:{ key }| ).
  ENDMETHOD.

  METHOD free.
    LOOP AT mt_objects INTO DATA(ls_child).
      IF ls_child-control->parent = me AND ls_child-control->mv_alive = abap_true.
        ls_child-control->free( ).
      ENDIF.
    ENDLOOP.
    mv_alive = abap_false.
    mv_visible = abap_false.
    DELETE mt_snapshots WHERE control_id = me->control_id.
    IF mo_focus = me.
      CLEAR mo_focus.
    ENDIF.
  ENDMETHOD.

  METHOD set_alignment.
    RETURN.
  ENDMETHOD.

  METHOD drag_attributes.
    DATA(lo_dragdrop) = cl_dragdrop=>find( handle ).
    DATA lv_flavor TYPE cndd_flavor.
    IF lo_dragdrop IS NOT BOUND.
      RETURN.
    ENDIF.
    DATA(lt_flavors) = lo_dragdrop->get_flavors( abap_true ).
    IF lt_flavors IS NOT INITIAL.
      DATA(lv_flavors) = concat_lines_of( table = lt_flavors
                                          sep   = `,` ).

      lv_flavor = lt_flavors[ 1 ].
      lo_dragdrop->get( EXPORTING flavor = lv_flavor IMPORTING effect = DATA(lv_effect) ).
      DATA(lv_effect_name) = SWITCH string( lv_effect WHEN 1 THEN 'copy' WHEN 2 THEN 'move' ELSE 'copyMove' ).
      result = | tabindex="0" aria-keyshortcuts="Control+Space" data-gg-effect="{ lv_effect_name }" draggable="true" data-gg-drag="{ escape( |{ control_id }\|{ key }| ) }" data-gg-flavors="{ escape( lv_flavors ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD drop_attributes.
    DATA(lo_dragdrop) = cl_dragdrop=>find( handle ).
    IF lo_dragdrop IS NOT BOUND.
      RETURN.
    ENDIF.
    DATA(lt_flavors) = lo_dragdrop->get_flavors( abap_false ).
    IF lt_flavors IS NOT INITIAL.
      DATA(lv_flavors) = concat_lines_of( table = lt_flavors
                                          sep   = `,` ).
      result = | tabindex="0" aria-keyshortcuts="Enter" data-gg-drop="{ escape( |{ control_id }\|DROP\|{ row }| ) }" data-gg-drop-flavors="{ escape( lv_flavors ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD start_drag.
    DATA(lo_source) = find_control( source_id ).
    IF lo_source IS NOT BOUND.
      RETURN.
    ENDIF.
    result = NEW #( ).
    result->flavor = flavor.
    lo_source->drag( key    = key
                     object = result ).
  ENDMETHOD.

  METHOD end_drag.
    DATA(lo_source) = find_control( source_id ).
    IF lo_source IS BOUND.
      lo_source->drop_complete( key    = key
                                object = object ).
    ENDIF.
  ENDMETHOD.

  METHOD drag.
    RETURN.
  ENDMETHOD.

  METHOD drop_complete.
    RETURN.
  ENDMETHOD.

  METHOD set_position.
    IF height IS SUPPLIED.
      mv_height = height.
    ENDIF.
    IF left IS SUPPLIED.
      mv_left = left.
    ENDIF.
    IF top IS SUPPLIED.
      mv_top = top.
    ENDIF.
    IF width IS SUPPLIED.
      mv_width = width.
    ENDIF.
    sync( me ).
  ENDMETHOD.

  METHOD set_text_state.
    READ TABLE mt_snapshots INTO DATA(ls_snapshot)
      WITH KEY control_id = control->control_id.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ls_snapshot-text_readonly = readonly.
    MODIFY mt_snapshots FROM ls_snapshot INDEX sy-tabix.
  ENDMETHOD.

  METHOD set_picture_state.
    READ TABLE mt_snapshots INTO DATA(ls_snapshot)
      WITH KEY control_id = control->control_id.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF display_mode IS SUPPLIED.
      ls_snapshot-picture_display_mode = display_mode.
    ENDIF.
    IF border IS SUPPLIED.
      ls_snapshot-picture_border = border.
    ENDIF.
    IF state IS SUPPLIED.
      ls_snapshot-picture_state = state.
    ENDIF.
    IF alt_text IS SUPPLIED.
      ls_snapshot-picture_alt_text = alt_text.
    ENDIF.
    MODIFY mt_snapshots FROM ls_snapshot INDEX sy-tabix.
  ENDMETHOD.

  METHOD is_valid.
    result = COND #( WHEN mv_alive = abap_true THEN 1 ELSE 0 ).
  ENDMETHOD.

  METHOD rewrite_sapevent.
* Replaces every <a href="sapevent:ACTION">label</a> of the document with a
* form that posts the caller's fields plus the SAPEVENT event of the viewer
* with ACTION, and keeps the rest of the document as it is. The scheme
* matches in any case. Only the sapevent href is taken out of the opening tag,
* so no attribute has to be parsed and everything else the program wrote stays
* on the button. A sapevent anchor must not sit inside a form of the document
* itself, because nested forms are dropped by the browser.
    CONSTANTS lc_marker TYPE string VALUE 'href="sapevent:'.
    DATA lv_rest       TYPE string.
    DATA lv_offset     TYPE i.
    DATA lv_tag_end    TYPE i.
    DATA lv_close      TYPE i.
    DATA lv_quote      TYPE i.
    DATA lv_head       TYPE string.
    DATA lv_tag        TYPE string.
    DATA lv_action     TYPE string.
    DATA lv_attributes TYPE string.
    DATA lv_form       TYPE string.
    DATA ls_field      TYPE ty_frontend_value.

    lv_rest = document.
    WHILE lv_rest IS NOT INITIAL.
      FIND FIRST OCCURRENCE OF '<a' IN lv_rest MATCH OFFSET lv_offset.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      result = result && substring( val = lv_rest
                                    len = lv_offset ).
      lv_rest = substring( val = lv_rest
                           off = lv_offset ).
      IF strlen( lv_rest ) < 3.
        EXIT.
      ENDIF.

* <abbr>, <article> and friends start with <a as well. Both operands are
* strings, so the trailing blank of the opening tag is significant here.
      lv_head = substring( val = lv_rest
                           len = 3 ).
      IF lv_head <> `<a ` AND lv_head <> `<a>`.
        result = result && substring( val = lv_rest
                                      len = 2 ).
        lv_rest = substring( val = lv_rest
                             off = 2 ).
        CONTINUE.
      ENDIF.

      FIND FIRST OCCURRENCE OF '>' IN lv_rest MATCH OFFSET lv_tag_end.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      lv_tag = substring( val = lv_rest
                          len = lv_tag_end + 1 ).
      FIND FIRST OCCURRENCE OF lc_marker IN lv_tag IGNORING CASE MATCH OFFSET lv_offset.
      IF sy-subrc <> 0.
* An ordinary link of the document, left untouched.
        result = result && lv_tag.
        lv_rest = substring( val = lv_rest
                             off = lv_tag_end + 1 ).
        CONTINUE.
      ENDIF.

      lv_action = substring( val = lv_tag
                             off = lv_offset + strlen( lc_marker ) ).
      FIND FIRST OCCURRENCE OF '"' IN lv_action MATCH OFFSET lv_quote.
      IF sy-subrc <> 0.
        result = result && lv_tag.
        lv_rest = substring( val = lv_rest
                             off = lv_tag_end + 1 ).
        CONTINUE.
      ENDIF.
      lv_action = substring( val = lv_action
                             len = lv_quote ).
      lv_attributes = substring( val = lv_tag
                                 off = 2
                                 len = lv_tag_end - 2 ).
      REPLACE FIRST OCCURRENCE OF |{ lc_marker }{ lv_action }"| IN lv_attributes WITH `` IGNORING CASE.

      lv_form = |<form class="gg-sapevent" method="post" action="{ escape( sapevent-url ) }" target="_top">|.
      LOOP AT sapevent-fields INTO ls_field.
        lv_form = lv_form && |<input type="hidden" name="{ escape( ls_field-name ) }"| &&
          | value="{ escape( ls_field-value ) }">|.
      ENDLOOP.
* The action is taken out of an attribute of the document and put back into
* one, so it is already escaped at exactly the level it is needed at.
      lv_form = lv_form && |<button type="submit" name="{ escape( sapevent-action_field ) }"| &&
        | value="{ escape( control_id ) }\|SAPEVENT\|{ lv_action }"{ lv_attributes }>|.
      result = result && lv_form.
      lv_rest = substring( val = lv_rest
                           off = lv_tag_end + 1 ).

* Whatever the anchor wrapped becomes the label of the button.
      FIND FIRST OCCURRENCE OF '</a>' IN lv_rest MATCH OFFSET lv_close.
      IF sy-subrc <> 0.
        result = result && lv_rest && |</button></form>|.
        CLEAR lv_rest.
        EXIT.
      ENDIF.
      result = result && substring( val = lv_rest
                                    len = lv_close ) && |</button></form>|.
      lv_rest = substring( val = lv_rest
                           off = lv_close + 4 ).
    ENDWHILE.
    result = result && lv_rest.
  ENDMETHOD.

  METHOD rewrite_sapevent_forms.
* A document can post a sapevent itself: <form action="sapevent:ACTION">, or a
* submit button with formaction="sapevent:ACTION" inside a form. Such a form
* posts to the transport instead, with the event in the query string of the
* url, so that the action of the button that was pressed is the one that
* arrives. The fields of the document are renamed to frontend values of the
* viewer, gg-ctl:<control_id>:<name>, which is how cl_gui_cfw hands them to it.
* The method is always post, so the fields arrive as postdata, also from a form
* the document wrote for get. Forms without a sapevent are left as they are.
    DATA lv_rest    TYPE string.
    DATA lv_offset  TYPE i.
    DATA lv_length  TYPE i.
    DATA lv_tag_end TYPE i.
    DATA lv_close   TYPE i.
    DATA lv_tag     TYPE string.
    DATA lv_body    TYPE string.
    DATA lv_action  TYPE string.
    DATA lv_hidden  TYPE string.
    DATA lv_is_form TYPE abap_bool.
    DATA ls_field   TYPE ty_frontend_value.

    LOOP AT sapevent-fields INTO ls_field.
      lv_hidden = lv_hidden && |<input type="hidden" name="{ escape( ls_field-name ) }"| &&
        | value="{ escape( ls_field-value ) }">|.
    ENDLOOP.

    lv_rest = document.
    WHILE lv_rest IS NOT INITIAL.
      FIND FIRST OCCURRENCE OF REGEX '<form[\s>]' IN lv_rest IGNORING CASE MATCH OFFSET lv_offset.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      result = result && substring( val = lv_rest
                                    len = lv_offset ).
      lv_rest = substring( val = lv_rest
                           off = lv_offset ).
      FIND FIRST OCCURRENCE OF '>' IN lv_rest MATCH OFFSET lv_tag_end.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      lv_tag = substring( val = lv_rest
                          len = lv_tag_end + 1 ).
      lv_rest = substring( val = lv_rest
                           off = lv_tag_end + 1 ).
      FIND FIRST OCCURRENCE OF '</form>' IN lv_rest IGNORING CASE MATCH OFFSET lv_close.
      IF sy-subrc <> 0.
        lv_close = strlen( lv_rest ).
      ENDIF.
      lv_body = substring( val = lv_rest
                           len = lv_close ).
      lv_rest = substring( val = lv_rest
                           off = lv_close ).

      FIND FIRST OCCURRENCE OF REGEX '\saction\s*=\s*"sapevent:([^"]*)"' IN lv_tag IGNORING CASE
        MATCH OFFSET lv_offset MATCH LENGTH lv_length SUBMATCHES lv_action.
      lv_is_form = xsdbool( sy-subrc = 0 ).
      FIND FIRST OCCURRENCE OF REGEX '\sformaction\s*=\s*"sapevent:' IN lv_body IGNORING CASE.
      IF lv_is_form = abap_false AND sy-subrc <> 0.
        result = result && lv_tag && lv_body.
        CONTINUE.
      ENDIF.

* An attribute that is written twice counts the first time, so the document's
* own method and target are taken out before the form gets its own.
      IF lv_is_form = abap_true.
        lv_tag = substring( val = lv_tag
                            len = lv_offset ) &&
          sapevent_attributes( sapevent   = sapevent
                               control_id = control_id
                               attribute  = `action`
                               action     = lv_action ) &&
          substring( val = lv_tag
                     off = lv_offset + lv_length ).
        REPLACE ALL OCCURRENCES OF REGEX '\s(method|target)\s*=\s*("[^"]*"|''[^'']*''|[^\s>]*)'
          IN lv_tag WITH `` IGNORING CASE.
        lv_tag = substring( val = lv_tag
                            len = strlen( lv_tag ) - 1 ) && ` method="post" target="_top">`.
      ENDIF.

      REPLACE ALL OCCURRENCES OF REGEX '(\sname\s*=\s*["''])' IN lv_body
        WITH |$1gg-ctl:{ control_id }:| IGNORING CASE.
      DO.
        FIND FIRST OCCURRENCE OF REGEX '\sformaction\s*=\s*"sapevent:([^"]*)"' IN lv_body IGNORING CASE
          MATCH OFFSET lv_offset MATCH LENGTH lv_length SUBMATCHES lv_action.
        IF sy-subrc <> 0.
          EXIT.
        ENDIF.
        lv_body = substring( val = lv_body
                             len = lv_offset ) &&
          sapevent_attributes( sapevent   = sapevent
                               control_id = control_id
                               attribute  = `formaction`
                               action     = lv_action ) &&
          ` formmethod="post" formtarget="_top"` &&
          substring( val = lv_body
                     off = lv_offset + lv_length ).
      ENDDO.

      result = result && lv_tag && lv_hidden && lv_body.
    ENDWHILE.
    result = result && lv_rest.
  ENDMETHOD.

  METHOD sapevent_attributes.
* The action is taken out of an attribute of the document, so its entities
* are undone before it goes into the query string of the url.
    DATA lv_action TYPE string.
    DATA lv_event  TYPE string.
    DATA lv_url    TYPE string.

    lv_action = action.
    REPLACE ALL OCCURRENCES OF '&lt;' IN lv_action WITH '<'.
    REPLACE ALL OCCURRENCES OF '&gt;' IN lv_action WITH '>'.
    REPLACE ALL OCCURRENCES OF '&quot;' IN lv_action WITH '"'.
    REPLACE ALL OCCURRENCES OF '&#39;' IN lv_action WITH ''''.
    REPLACE ALL OCCURRENCES OF '&amp;' IN lv_action WITH '&'.
    lv_event = |{ control_id }\|SAPEVENT\|{ lv_action }|.
    lv_url = sapevent-url && COND string( WHEN sapevent-url CS '?' THEN `&` ELSE `?` ) &&
      url_encode( sapevent-action_field ) && `=` && url_encode( lv_event ).
    result = | { attribute }="{ escape( lv_url ) }" data-gg-sapevent="{ escape( lv_event ) }"|.
  ENDMETHOD.

  METHOD url_encode.
* Percent-encodes everything outside the unreserved set, byte by byte in UTF-8.
    DATA lv_index TYPE i.
    DATA lv_char  TYPE string.
    DATA lv_bytes TYPE xstring.
    DATA lv_byte  TYPE x LENGTH 1.
    DATA lv_hex   TYPE string.

    DO strlen( text ) TIMES.
      lv_index = sy-index - 1.
      lv_char = text+lv_index(1).
      IF to_upper( lv_char ) CA sy-abcde OR lv_char CA '0123456789-_.~'.
        result = result && lv_char.
      ELSE.
        lv_bytes = cl_abap_codepage=>convert_to( lv_char ).
        DO xstrlen( lv_bytes ) TIMES.
          lv_index = sy-index - 1.
          lv_byte = lv_bytes+lv_index(1).
          lv_hex = lv_byte.
          result = result && `%` && lv_hex.
        ENDDO.
      ENDIF.
    ENDDO.
  ENDMETHOD.

  METHOD escape.
    result = text.
    REPLACE ALL OCCURRENCES OF '&' IN result WITH '&amp;'.
    REPLACE ALL OCCURRENCES OF '<' IN result WITH '&lt;'.
    REPLACE ALL OCCURRENCES OF '>' IN result WITH '&gt;'.
    REPLACE ALL OCCURRENCES OF '"' IN result WITH '&quot;'.
    REPLACE ALL OCCURRENCES OF '''' IN result WITH '&#39;'.
  ENDMETHOD.

  METHOD safe_url.
    DATA(lv_text) = to_lower( text ).
    IF lv_text CP '//*'.
      result = abap_false.
      RETURN.
    ENDIF.
    result = xsdbool( lv_text CP 'http://*'
      OR lv_text CP 'https://*'
      OR lv_text CP '/*' ).
  ENDMETHOD.

  METHOD if_cached_prop~get_next_prop.
* Properties are not cached here, see set_prop, so there is never a next one.
    CLEAR: propname, propvalue.
    RAISE no_more_props.
  ENDMETHOD.

  METHOD if_cached_prop~seek_first_prop.
* Properties are not cached here, see set_prop, so there is nothing to seek.
    RETURN.
  ENDMETHOD.

  METHOD if_cached_prop~set_prop.
* Cached frontend properties (e.g. "GridModified") only steer SAP GUI round trips,
* the frontend state here is always synchronized, so there is nothing to cache.
    RETURN.
  ENDMETHOD.

ENDCLASS.

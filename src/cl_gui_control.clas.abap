CLASS cl_gui_control DEFINITION PUBLIC INHERITING FROM cl_gui_object GLOBAL FRIENDS cl_gui_cfw zcl_gg_gui_runtime.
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
    DATA mv_alive TYPE abap_bool.
    DATA mv_kind TYPE string.

* The events set with set_registered_events, and whether each one is an
* application event (PAI runs) or a system event (PAI does not run).
    DATA mt_frontend_events TYPE cntl_simple_events.

* The frontend half of a control is HTML in the browser. On each round trip
* cl_gui_cfw hands the control the fields its HTML posted (named
* gg-ctl:<control_id>:<key>, the key without the prefix) and the event the
* user triggered.
    METHODS receive_frontend_values
      IMPORTING
        values TYPE zcl_gg_gui_runtime=>ty_fields.

    METHODS dispatch_frontend_event
      IMPORTING
        event  TYPE string
        params TYPE string_table.

    METHODS is_application_event
      IMPORTING
        event         TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

* The value of the submit button that sends EVENT with PARAMS to this control.
    METHODS frontend_event_value
      IMPORTING
        event         TYPE string
        params        TYPE string_table OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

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

    CLASS-METHODS set_payload
      IMPORTING
        control TYPE REF TO cl_gui_control
        payload TYPE string.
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
        control           TYPE REF TO cl_gui_control
        toolbar_mode      TYPE abap_bool OPTIONAL
        statusbar_mode    TYPE abap_bool OPTIONAL
        wordwrap_mode     TYPE i OPTIONAL
        wordwrap_position TYPE i OPTIONAL
        wrap_to_linebreak TYPE i OPTIONAL
        fixed_font        TYPE i OPTIONAL
        modified          TYPE i OPTIONAL
        cursor_line       TYPE i OPTIONAL
        cursor_pos        TYPE i OPTIONAL
        protected_from    TYPE i OPTIONAL
        protected_to      TYPE i OPTIONAL
        readonly          TYPE abap_bool OPTIONAL.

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

* The control registry row is internal: it is only read by this class, the
* render path, and nothing else. Keep the type private so no invented
* structure appears in a public section.
    TYPES: BEGIN OF ty_snapshot,
             control_id             TYPE string,
             parent_id              TYPE string,
             kind                   TYPE string,
             left                   TYPE i,
             top                    TYPE i,
             width                  TYPE i,
             height                 TYPE i,
             enabled                TYPE abap_bool,
             visible                TYPE abap_bool,
             focused                TYPE abap_bool,
             payload                TYPE string,
             html                   TYPE string,
             buttons                TYPE ttb_button,
             sapevent               TYPE abap_bool,
             text_toolbar_mode      TYPE abap_bool,
             text_statusbar_mode    TYPE abap_bool,
             text_wordwrap_mode     TYPE i,
             text_wordwrap_position TYPE i,
             text_wrap_to_linebreak TYPE i,
             text_fixed_font        TYPE i,
             text_modified          TYPE i,
             text_cursor_line       TYPE i,
             text_cursor_pos        TYPE i,
             text_protected_from    TYPE i,
             text_protected_to      TYPE i,
             text_readonly          TYPE abap_bool,
             picture_display_mode   TYPE i,
             picture_border         TYPE i,
             picture_state          TYPE string,
             picture_alt_text       TYPE string,
             fill_screen            TYPE abap_bool,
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
    CLASS-DATA mt_snapshots TYPE ty_snapshots.
    CLASS-DATA mv_external_html TYPE string.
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
        iv_track_count TYPE i
      RETURNING
        VALUE(result)  TYPE string.
    CLASS-METHODS top_level_style
      IMPORTING
        is_snapshot       TYPE ty_snapshot
        iv_container_name TYPE string
      RETURNING
        VALUE(result)     TYPE string.
    CLASS-METHODS docking_style
      IMPORTING
        is_snapshot   TYPE ty_snapshot
        iv_style      TYPE string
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
      result = result && ` gg-state-focused`.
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
    CLEAR: mv_next_id, mo_focus, mt_snapshots, mv_external_html, mt_objects.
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

  METHOD clear_external_html.
    CLEAR mv_external_html.
  ENDMETHOD.

  METHOD render_html.
    DATA lv_state_class TYPE string.

    DATA lv_host_id TYPE string.
    DATA lv_standalone_height TYPE i VALUE 240.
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
    LOOP AT mt_snapshots INTO DATA(ls_snapshot) WHERE kind <> 'EVENT_BRIDGE' AND kind <> 'SALV_FULLSCREEN'.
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
      DATA(lv_style) = docking_style(
        is_snapshot = ls_snapshot
        iv_style    = top_level_style(
          is_snapshot       = ls_snapshot
          iv_container_name = iv_container_name ) ).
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

  METHOD render_control_html.
    CASE is_snapshot-kind.
      WHEN 'DIALOGBOX_CONTAINER'.
        DATA(lv_dialog_html) = render_nested_html(
          iv_parent_id = is_snapshot-control_id
          is_sapevent  = is_sapevent ).
* The title bar shows the caption, and its close button raises the CLOSE
* event of the dialog box.
        result = |<section class="gg-control gg-container gg-dialog-modeless { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="DIALOGBOX_CONTAINER" |
                 && |data-modeless="true" data-dialog-left="{ is_snapshot-left }" data-dialog-top="{ is_snapshot-top }" data-dialog-width="{ is_snapshot-width }" data-dialog-height="{ is_snapshot-height }" |
                 && |role="dialog" aria-modal="false" aria-label="{ escape( is_snapshot-payload ) }"{ iv_hidden }><header class="gg-dialog-title"><span>{ escape( is_snapshot-payload ) }</span><button |
                 && |class="gg-dialog-close" type="submit" name="gg_control_event" value="{ escape( |{ is_snapshot-control_id }\|CLOSE| ) }" formnovalidate aria-label="Close" title="Close">&#x2715;</button></header>|
                 && |<div class="gg-dialog-body">{ lv_dialog_html }</div></section>|.
      WHEN 'CUSTOM_CONTAINER' OR 'DOCKING_CONTAINER'.
        DATA(lv_container_html) = ``.
        IF is_snapshot-kind = 'DOCKING_CONTAINER'.
          lv_container_html = render_nested_html(
            iv_parent_id = is_snapshot-control_id
            is_sapevent  = is_sapevent ).
        ENDIF.
        result = |<section class="gg-control gg-container { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="{ escape( is_snapshot-kind ) }" |
                 && |data-payload="{ escape( is_snapshot-payload ) }" role="region" aria-label="{ escape( is_snapshot-kind ) }"{ iv_hidden }>{ is_snapshot-html }{ lv_container_html }</section>|.
      WHEN 'LIST_TREE'.
        DATA(lv_list_tree_heading) = escape( is_snapshot-payload ).
        result = |<div class="gg-control { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="LIST_TREE" data-hierarchy-header="{ lv_list_tree_heading }"{ iv_hidden }|
                 && |{ iv_disabled }>{ COND string( WHEN is_snapshot-payload IS NOT INITIAL THEN |<h2>{ lv_list_tree_heading }</h2>| ELSE `` ) }{ is_snapshot-html }</div>|.
      WHEN 'SPLITTER_CONTAINER' OR 'EASY_SPLITTER'.
        result = render_splitter_html(
          is_snapshot    = is_snapshot
          iv_style       = iv_style
          iv_hidden      = iv_hidden
          iv_state_class = iv_state_class
          is_sapevent    = is_sapevent ).
      WHEN 'ALV_GRID' OR 'ALV_TREE' OR 'SIMPLE_TREE' OR 'COLUMN_TREE'.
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
          IF is_snapshot-sapevent = abap_true AND is_sapevent-url IS NOT INITIAL.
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
    IF lv_value_end > 0.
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
    DATA lv_size TYPE string.
    DATA lt_sizes TYPE string_table.

    lv_mode = splitter_payload_integer(
      iv_payload       = iv_payload
      iv_key           = iv_mode_key
      iv_default_value = 1 ).
    lv_sizes = splitter_payload_value(
      iv_payload = iv_payload
      iv_key     = iv_sizes_key ).
    IF lv_sizes IS INITIAL.
      result = |repeat({ iv_track_count },minmax(0,1fr))|.
      RETURN.
    ENDIF.
    SPLIT lv_sizes AT ',' INTO TABLE lt_sizes.
    IF lines( lt_sizes ) <> iv_track_count.
      result = |repeat({ iv_track_count },minmax(0,1fr))|.
      RETURN.
    ENDIF.
    LOOP AT lt_sizes INTO lv_size.
      IF result IS NOT INITIAL.
        result = result && ` `.
      ENDIF.
      IF lv_mode = 1.
        result = result && |{ CONV i( lv_size ) }%|.
      ELSE.
        result = result && |{ CONV i( lv_size ) }px|.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD docking_style.
    result = iv_style.
    IF is_snapshot-kind <> 'DOCKING_CONTAINER'.
      RETURN.
    ENDIF.
    DATA(lv_side) = splitter_payload_integer(
      iv_payload       = is_snapshot-payload
      iv_key           = 'side='
      iv_default_value = 1 ).
    DATA(lv_extension) = splitter_payload_integer(
      iv_payload       = is_snapshot-payload
      iv_key           = 'extension='
      iv_default_value = 260 ).
    IF lv_extension < 1.
      lv_extension = 1.
    ENDIF.
    DATA(lv_vertical) = xsdbool( lv_side = 1 OR lv_side = 8 ).
    IF is_snapshot-width <= 0.
      IF lv_vertical = abap_true.
        result = result && |width:{ lv_extension }px;|.
      ELSE.
        result = result && `width:100%;`.
      ENDIF.
    ENDIF.
    IF is_snapshot-height <= 0.
      IF lv_vertical = abap_true.
        result = result && `height:100%;`.
      ELSE.
        result = result && |height:{ lv_extension }px;|.
      ENDIF.
    ENDIF.
    result = result && `overflow:auto;`.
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
      iv_track_count = lv_rows ).
    lv_column_tracks = splitter_track_template(
      iv_payload     = is_snapshot-payload
      iv_mode_key    = 'column_mode='
      iv_sizes_key   = 'column_widths='
      iv_track_count = lv_columns ).
    DATA(lv_splitter_html) = render_nested_html(
      iv_parent_id = is_snapshot-control_id
      is_sapevent  = is_sapevent ).
    result = |<section class="gg-control gg-container { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" data-control-kind="{ escape( is_snapshot-kind ) }" |
             && |data-layout-state="{ escape( is_snapshot-payload ) }" role="region" aria-label="{ escape( is_snapshot-kind ) }"{ iv_hidden }><div class="gg-splitter-layout" style="display:grid;width:100%;height:100%;|
             && |min-height:0;overflow:hidden;grid-template-columns:{ lv_column_tracks };grid-template-rows:{ lv_row_tracks };">{ lv_splitter_html }</div></section>|.
  ENDMETHOD.

  METHOD render_toolbar_html.
    DATA lv_button_label TYPE string.
    DATA lv_button_icon TYPE string.
    DATA(lv_is_alv_toolbar) = xsdbool( is_snapshot-payload CS 'toolbar-kind=ALV' ).
    DATA(lv_toolbar_class) = COND string(
      WHEN lv_is_alv_toolbar = abap_true
        THEN 'gg-control-toolbar gg-alv-toolbar'
      ELSE 'gg-control-toolbar' ).

    result = |<div class="gg-control { lv_toolbar_class } { iv_state_class }" style="{ iv_style }" id="{ escape( is_snapshot-control_id ) }" role="toolbar" |
             && |aria-label="{ COND string( WHEN lv_is_alv_toolbar = abap_true THEN 'ALV toolbar' ELSE 'Control toolbar' ) }" data-toolbar-scope="control"{ iv_hidden }>|.
    LOOP AT is_snapshot-buttons INTO DATA(ls_button).
      IF lv_is_alv_toolbar = abap_false AND lines( is_snapshot-buttons ) > 6 AND sy-tabix = 7.
        result = result && '<details class="gg-toolbar-overflow"><summary>More toolbar actions</summary><div role="toolbar" aria-label="More control toolbar actions">'.
      ENDIF.
      IF ls_button-butn_type = 3
          OR ls_button-function IS INITIAL.
        result = result && |<span class="gg-toolbar-separator" role="separator" aria-orientation="vertical"></span>|.
        CONTINUE.
      ENDIF.
      IF lv_is_alv_toolbar = abap_false AND is_snapshot-html IS NOT INITIAL
          AND ( ls_button-butn_type = 1 OR ls_button-butn_type = 2 ).
        CONTINUE.
      ENDIF.
      lv_button_label = COND #( WHEN ls_button-text IS INITIAL
                                THEN ls_button-quickinfo
                                ELSE ls_button-text ).
      lv_button_icon = COND string(
        WHEN ls_button-icon IS INITIAL THEN ``
        ELSE zcl_gg_host_icons=>icon( iv_name = CONV string( ls_button-icon ) ) ).
      DATA(lv_toolbar_type) = COND string(
        WHEN ls_button-butn_type = 1 OR ls_button-butn_type = 2 THEN ' aria-haspopup="menu"'
        ELSE `` ).
      DATA(lv_toolbar_menu) = COND string(
        WHEN ls_button-butn_type = 1 OR ls_button-butn_type = 2
          THEN | aria-controls="{ escape( is_snapshot-control_id ) }-menu"|
        ELSE `` ).
      DATA(lv_toolbar_checked) = COND string(
        WHEN ls_button-checked IS NOT INITIAL THEN ' aria-pressed="true"'
        ELSE ' aria-pressed="false"' ).
      DATA(lv_toolbar_button_class) = state_class(
        iv_disabled = xsdbool( ls_button-disabled IS NOT INITIAL ) ).
      IF lv_is_alv_toolbar = abap_true AND ls_button-text IS INITIAL
          AND ls_button-function IS NOT INITIAL.
        lv_toolbar_button_class = lv_toolbar_button_class && ` gg-alv-tool-button`.
      ENDIF.
      DATA(lv_toolbar_event) = escape( is_snapshot-control_id && '|FUNCTION|' && ls_button-function ).
      result = result
               && |<button class="{ lv_toolbar_button_class }" type="submit" name="gg_control_event" value="{ lv_toolbar_event }" formnovalidate title="{ escape( CONV string( ls_button-quickinfo ) ) }" |
               && |aria-label="{ escape( lv_button_label ) }" aria-keyshortcuts="Enter" data-toolbar-button-type="{ ls_button-butn_type }"{ lv_toolbar_type }{ lv_toolbar_menu }{ lv_toolbar_checked }|
               && |{ COND string( WHEN ls_button-disabled IS NOT INITIAL THEN ' disabled aria-disabled="true"' ELSE '' ) }>{ lv_button_icon }{ escape( CONV string( ls_button-text ) ) }</button>|.
    ENDLOOP.
    IF lv_is_alv_toolbar = abap_false AND lines( is_snapshot-buttons ) > 6.
      result = result && '</div></details>'.
    ENDIF.
    result = result && |{ is_snapshot-html }</div>|.
  ENDMETHOD.

  METHOD render_textedit_html.
    DATA lt_textedit_lines TYPE string_table.
    DATA(lv_textedit_attrs) = | data-wordwrap-mode="{ is_snapshot-text_wordwrap_mode }" data-wordwrap-position="{ is_snapshot-text_wordwrap_position }" data-wrap-to-linebreak="{ is_snapshot-text_wrap_to_linebreak }" |
                              && |data-fixed-font="{ is_snapshot-text_fixed_font }" data-modified="{ is_snapshot-text_modified }" data-cursor-line="{ is_snapshot-text_cursor_line }" |
                              && |data-cursor-position="{ is_snapshot-text_cursor_pos }" data-protected-from="{ is_snapshot-text_protected_from }" data-protected-to="{ is_snapshot-text_protected_to }"|.
    SPLIT is_snapshot-payload AT cl_abap_char_utilities=>newline INTO TABLE lt_textedit_lines.
    DATA(lv_textedit_line_count) = lines( lt_textedit_lines ).
    IF lv_textedit_line_count = 0.
      lv_textedit_line_count = 1.
    ENDIF.
    DATA(lv_textedit_cursor_line) = COND i( WHEN is_snapshot-text_cursor_line < 1 THEN 1 ELSE is_snapshot-text_cursor_line ).
    DATA(lv_textedit_cursor_column) = is_snapshot-text_cursor_pos + 1.
    IF lv_textedit_cursor_column < 1.
      lv_textedit_cursor_column = 1.
    ENDIF.
    DATA(lv_textedit_aria_readonly) = COND string( WHEN is_snapshot-text_readonly = abap_true THEN ' readonly aria-readonly="true"' ELSE '' ).
* With word wrap off a long line stays one line and the editor scrolls sideways.
    DATA(lv_textedit_wrap) = COND string( WHEN is_snapshot-text_wordwrap_mode = cl_gui_textedit=>wordwrap_off THEN ' wrap="off"' ELSE '' ).
    DATA(lv_textedit_style) = iv_style.
    DATA(lv_shell_style) = iv_style.
    IF is_snapshot-text_toolbar_mode = abap_true OR is_snapshot-text_statusbar_mode = abap_true.
      lv_textedit_style = lv_textedit_style && `position:relative;left:auto;top:auto;width:100%;height:auto;flex:1;min-height:0;`.
      lv_shell_style = lv_shell_style && `display:flex;flex-direction:column;gap:4px;padding:4px;border:1px solid #6b8298;background:#edf5fb;`.
    ENDIF.
    IF is_snapshot-text_fixed_font <> 0.
      lv_textedit_style = lv_textedit_style && `font-family:ui-monospace,SFMono-Regular,Consolas,monospace;`.
    ENDIF.
    DATA(lv_textedit_html) = |<textarea class="gg-control { iv_state_class }" style="{ lv_textedit_style }" id="{ escape( is_snapshot-control_id ) }" name="{ escape( |gg-ctl:{ is_snapshot-control_id }:TEXT| ) }" |
                             && |data-control-kind="TEXTEDIT" aria-label="Text editor"{ lv_textedit_attrs }{ lv_textedit_aria_readonly }{ lv_textedit_wrap }{ iv_hidden }{ iv_disabled }>{ escape( is_snapshot-payload ) }|
                             && |</textarea>|.
    IF is_snapshot-text_toolbar_mode = abap_true OR is_snapshot-text_statusbar_mode = abap_true.
      result = |<section class="gg-textedit-shell gg-control { iv_state_class }" style="{ lv_shell_style }" id="{ escape( is_snapshot-control_id ) }-shell" aria-label="Text editor shell"{ iv_hidden }>|.
      IF is_snapshot-text_toolbar_mode = abap_true.
        result = result
                 && '<div class="gg-textedit-toolbar" style="display:flex;align-items:center;gap:2px;min-height:26px;padding:2px 4px;background:#d9e8f5;border:1px solid #a6bdd0;font:12px system-ui,'
                 && 'sans-serif" role="toolbar" aria-label="Text editor tools">'.
        result = result && |<button class="gg-textedit-tool-button" type="submit" name="gg_action" value="COMMAND:TEXTEDIT_CUT" title="Cut" aria-label="Cut">{ zcl_gg_host_icons=>icon( iv_name = 'edit' ) }</button>|.
        result = result
                 && |<button class="gg-textedit-tool-button" type="submit" name="gg_action" value="COMMAND:TEXTEDIT_COPY" title="Copy" aria-label="Copy">{ zcl_gg_host_icons=>icon( iv_name = 'file-code' ) }</button>|.
        result = result
                 && |<button class="gg-textedit-tool-button" type="submit" name="gg_action" value="COMMAND:TEXTEDIT_PASTE" title="Paste" aria-label="Paste">{ zcl_gg_host_icons=>icon( iv_name = 'folder-open' ) }|
                 && |</button>|.
        result = result
                 && |<button class="gg-textedit-tool-button" type="submit" name="gg_action" value="COMMAND:TEXTEDIT_UNDO" title="Undo" aria-label="Undo">{ zcl_gg_host_icons=>icon( iv_name = 'arrow-back-up' ) }</button>|.
        result = result
                 && |<button class="gg-textedit-tool-button" type="submit" name="gg_action" value="COMMAND:TEXTEDIT_REDO" title="Redo" aria-label="Redo">{ zcl_gg_host_icons=>icon( iv_name = 'arrow-forward-up' ) }|
                 && |</button>|.
        result = result && |<button class="gg-textedit-tool-button" type="submit" name="gg_action" value="COMMAND:TEXTEDIT_FIND" title="Find" aria-label="Find">{ zcl_gg_host_icons=>icon( iv_name = 'search' ) }</button>|.
        result = result
                 && |<button class="gg-textedit-tool-button" type="submit" name="gg_action" value="COMMAND:TEXTEDIT_SAVE" title="Save" aria-label="Save">{ zcl_gg_host_icons=>icon( iv_name = 'device-floppy' ) }</button>|.
        result = result
                 && |<button class="gg-textedit-tool-button" type="submit" name="gg_action" value="COMMAND:TEXTEDIT_PRINT" title="Print" aria-label="Print">{ zcl_gg_host_icons=>icon( iv_name = 'printer' ) }</button>|.
        result = result && '</div>'.
      ENDIF.
      result = result && lv_textedit_html.
      IF is_snapshot-text_statusbar_mode = abap_true.
        result = result
                 && |<div class="gg-textedit-statusbar" style="display:flex;justify-content:flex-end;flex:0 0 auto;padding:2px 6px;border-top:1px solid #a6bdd0;color:#40566b;font:11px system-ui,sans-serif" |
                 && |role="status" aria-label="Text editor status" data-modified="{ is_snapshot-text_modified }"><span style="min-width:160px;padding:2px 6px;border-left:1px solid #d0d9e0">Li { lv_textedit_cursor_line }|
                 && |, Co { lv_textedit_cursor_column }</span><span style="min-width:160px;padding:2px 6px;border-left:1px solid #d0d9e0">Ln 1 - Ln { lv_textedit_line_count } of { lv_textedit_line_count } lines</span>|
                 && |</div>|.
      ENDIF.
      result = result && '</section>'.
    ELSE.
      result = lv_textedit_html.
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
                 && |<div class="gg-splitter-cell" style="position:relative;min-width:0;min-height:0;box-sizing:border-box;overflow:auto;border:1px solid #b2c7d8;background:#f7fbff" |
                 && |id="{ escape( ls_snapshot-control_id ) }" data-control-kind="SPLITTER_CELL" aria-label="Splitter cell">{ lv_cell_html }</div>|.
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

  METHOD receive_frontend_values.
    RETURN.
  ENDMETHOD.

  METHOD dispatch_frontend_event.
    RETURN.
  ENDMETHOD.

  METHOD is_application_event.
    RETURN.
  ENDMETHOD.

  METHOD frontend_event_value.
    result = control_id && '|' && event.
    LOOP AT params INTO DATA(lv_param).
      result = result && '|' && lv_param.
    ENDLOOP.
    result = escape_html( result ).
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
    IF toolbar_mode IS SUPPLIED.
      ls_snapshot-text_toolbar_mode = toolbar_mode.
    ENDIF.
    IF statusbar_mode IS SUPPLIED.
      ls_snapshot-text_statusbar_mode = statusbar_mode.
    ENDIF.
    IF wordwrap_mode IS SUPPLIED.
      ls_snapshot-text_wordwrap_mode = wordwrap_mode.
    ENDIF.
    IF wordwrap_position IS SUPPLIED.
      ls_snapshot-text_wordwrap_position = wordwrap_position.
    ENDIF.
    IF wrap_to_linebreak IS SUPPLIED.
      ls_snapshot-text_wrap_to_linebreak = wrap_to_linebreak.
    ENDIF.
    IF fixed_font IS SUPPLIED.
      ls_snapshot-text_fixed_font = fixed_font.
    ENDIF.
    IF modified IS SUPPLIED.
      ls_snapshot-text_modified = modified.
    ENDIF.
    IF cursor_line IS SUPPLIED.
      ls_snapshot-text_cursor_line = cursor_line.
    ENDIF.
    IF cursor_pos IS SUPPLIED.
      ls_snapshot-text_cursor_pos = cursor_pos.
    ENDIF.
    IF protected_from IS SUPPLIED.
      ls_snapshot-text_protected_from = protected_from.
    ENDIF.
    IF protected_to IS SUPPLIED.
      ls_snapshot-text_protected_to = protected_to.
    ENDIF.
    IF readonly IS SUPPLIED.
      ls_snapshot-text_readonly = readonly.
    ENDIF.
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
    DATA ls_field      TYPE zcl_gg_gui_runtime=>ty_field.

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
    DATA ls_field   TYPE zcl_gg_gui_runtime=>ty_field.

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

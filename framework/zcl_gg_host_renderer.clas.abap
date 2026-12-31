CLASS zcl_gg_host_renderer DEFINITION PUBLIC FINAL CREATE PUBLIC.

* Semantic HTML renderer for the host's processor snapshots. It is deliberately
* independent from the transport: callers receive a document string and may
* return it from an HTTP endpoint, embed it, or assert it in ABAP Unit.

  PUBLIC SECTION.
    CLASS-METHODS with_navigation
      IMPORTING
        iv_html        TYPE string
        iv_title       TYPE string OPTIONAL
        is_navigation  TYPE zif_gg_host_html_v1=>ty_navigation
      RETURNING
        VALUE(rv_html) TYPE string.

* The containers docked at the screen go into the form of its page, around
* what the screen itself shows.
* A page of a report with a popup over it.
    CLASS-METHODS with_popup
      IMPORTING
        iv_html        TYPE string
        is_popup       TYPE zif_gg_compatibility_v1=>ty_popup
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS with_docks
      IMPORTING
        iv_html        TYPE string
        is_docks       TYPE zcl_gg_gui_runtime=>ty_docks
      RETURNING
        VALUE(rv_html) TYPE string.

    "! How a sapevent anchor of an HTML viewer document reaches this host. It
    "! is the same dispatch the rest of the page posts to, so a click inside
    "! the control produces one host page like every other command, and the
    "! function code is still checked against the status of the current page.
    CLASS-METHODS sapevent_transport
      IMPORTING
        iv_session_id      TYPE string
        iv_page_id         TYPE string
      RETURNING
        VALUE(rs_sapevent) TYPE zcl_gg_gui_runtime=>ty_sapevent.

    CLASS-METHODS render_list
      IMPORTING
        iv_cursor        TYPE i OPTIONAL
        iv_session_id    TYPE string
        iv_page_id       TYPE string
        iv_title         TYPE string
        it_lines         TYPE zcl_gg_host_list=>ty_render_lines
        iv_visible_page  TYPE i OPTIONAL
        is_context       TYPE zif_gg_host_html_v1=>ty_renderer_context OPTIONAL
        is_status        TYPE zif_gg_session_types_v1=>ty_gui_status OPTIONAL
        it_actions       TYPE zif_gg_host_html_v1=>ty_actions OPTIONAL
        it_messages      TYPE zcl_gg_host_session=>ty_messages OPTIONAL
        iv_controls_html TYPE string OPTIONAL
        is_list_outcome  TYPE zcl_gg_host_list_processor=>ty_outcome OPTIONAL
      RETURNING
        VALUE(rv_html)   TYPE string.

    CLASS-METHODS list_input
      IMPORTING
        is_fragment    TYPE zcl_gg_host_list=>ty_fragment
        iv_line        TYPE i
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_list_dialog
      IMPORTING
        is_outcome     TYPE zcl_gg_host_list_processor=>ty_outcome
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_selection
      IMPORTING
        iv_session_id        TYPE string
        iv_page_id           TYPE string
        iv_title             TYPE string
        it_values            TYPE zif_gg_selection_screen_types=>ty_values
        it_states            TYPE zif_gg_selection_screen_types=>ty_states
        it_blocks            TYPE zcl_gg_host_screen=>ty_blocks
        it_elements          TYPE zcl_gg_host_screen=>ty_elements
        it_tabs              TYPE zcl_gg_host_screen=>ty_tabs OPTIONAL
        is_dynamic_selection TYPE zif_gg_compatibility_v1=>ty_dynamic_selection OPTIONAL
        is_context           TYPE zif_gg_host_html_v1=>ty_renderer_context OPTIONAL
        is_status            TYPE zif_gg_session_types_v1=>ty_gui_status OPTIONAL
        it_messages          TYPE zcl_gg_host_session=>ty_messages OPTIONAL
        iv_help_text         TYPE string OPTIONAL
        iv_help_name         TYPE string OPTIONAL
        it_help_values       TYPE zif_gg_dynpro_types_v1=>ty_values OPTIONAL
      RETURNING
        VALUE(rv_html)       TYPE string.

    CLASS-METHODS render_dynpro
      IMPORTING
        iv_session_id     TYPE string
        iv_page_id        TYPE string
        is_screen         TYPE zif_gg_dynpro_types_v1=>ty_screen
        iv_title          TYPE string OPTIONAL
        is_modal_position TYPE zif_gg_session_types_v1=>ty_modal_position OPTIONAL
        is_status         TYPE zif_gg_session_types_v1=>ty_gui_status OPTIONAL
        is_cursor         TYPE zif_gg_session_types_v1=>ty_dialog_cursor OPTIONAL
        it_controls       TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_values         TYPE zif_gg_dynpro_types_v1=>ty_values
        it_states         TYPE zif_gg_dynpro_types_v1=>ty_states
        is_context        TYPE zif_gg_host_html_v1=>ty_renderer_context OPTIONAL
        it_messages       TYPE zcl_gg_host_session=>ty_messages OPTIONAL
        iv_help_text      TYPE string OPTIONAL
        iv_help_name      TYPE string OPTIONAL
        it_help_values    TYPE zif_gg_dynpro_types_v1=>ty_values OPTIONAL
        is_popup          TYPE zif_gg_compatibility_v1=>ty_popup OPTIONAL
        io_menu           TYPE REF TO cl_ctmenu OPTIONAL
        iv_menu_field     TYPE string OPTIONAL
        iv_controls_html  TYPE string OPTIONAL
        iv_dialogs_html   TYPE string OPTIONAL
        it_downloads      TYPE zcl_gg_host_compatibility=>ty_downloads OPTIONAL
      RETURNING
        VALUE(rv_html)    TYPE string.

* A report that ends with a message and no list: the message is in the status
* bar, as on every page, and the page has nothing else to show.
    CLASS-METHODS render_message
      IMPORTING
        iv_session_id  TYPE string
        iv_page_id     TYPE string
        iv_title       TYPE string
        is_context     TYPE zif_gg_host_html_v1=>ty_renderer_context OPTIONAL
        it_messages    TYPE zcl_gg_host_session=>ty_messages OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_terminal
      IMPORTING
        iv_session_id  TYPE string
        iv_page_id     TYPE string
        iv_title       TYPE string
        iv_text        TYPE string
        is_context     TYPE zif_gg_host_html_v1=>ty_renderer_context OPTIONAL
        it_messages    TYPE zcl_gg_host_session=>ty_messages OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_navigation
      IMPORTING
        iv_session_id  TYPE string
        iv_page_id     TYPE string
        iv_title       TYPE string
        is_navigation  TYPE zif_gg_host_html_v1=>ty_navigation
        is_context     TYPE zif_gg_host_html_v1=>ty_renderer_context OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

  PRIVATE SECTION.
    CLASS-METHODS popup_field_help
      IMPORTING
        is_field       TYPE zif_gg_compatibility_v1=>ty_popup_field
      RETURNING
        VALUE(rv_html) TYPE string.

* A function of a selection screen shown as a window.
    CLASS-METHODS modal_button
      IMPORTING
        iv_name        TYPE string
        iv_value       TYPE string
        iv_label       TYPE string
        iv_icon        TYPE string
        iv_text        TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

    TYPES ty_block_path TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    CLASS-METHODS spaces
      IMPORTING
        iv_count       TYPE i
      RETURNING
        VALUE(rv_text) TYPE string.

    CLASS-METHODS state_attrs
      IMPORTING
        is_state        TYPE zif_gg_selection_screen_types=>ty_state
        iv_readonly     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(rv_attrs) TYPE string.

* Sizes and aligns an input from the type the program declared, so a date, an
* integer and a long text stop rendering at one shared width. Any caller class
* is merged in, because a second class attribute would be ignored.
    CLASS-METHODS field_type_attrs
      IMPORTING
        is_data_type    TYPE zif_gg_selection_screen_types=>ty_data_type
        iv_extra_class  TYPE string OPTIONAL
      RETURNING
        VALUE(rv_attrs) TYPE string.

    CLASS-METHODS data_type_class
      IMPORTING
        iv_type         TYPE string
        iv_extra_class  TYPE string OPTIONAL
      RETURNING
        VALUE(rv_class) TYPE string.

    CLASS-METHODS dynpro_type_attrs
      IMPORTING
        is_data_type    TYPE zif_gg_dynpro_types_v1=>ty_data_type
        iv_extra_class  TYPE string OPTIONAL
      RETURNING
        VALUE(rv_attrs) TYPE string.

    CLASS-METHODS external_value_attrs
      IMPORTING
        iv_value        TYPE string
        iv_type         TYPE string
      RETURNING
        VALUE(rv_attrs) TYPE string.

    CLASS-METHODS dynpro_attrs
      IMPORTING
        is_state        TYPE zif_gg_dynpro_types_v1=>ty_state
        iv_readonly     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(rv_attrs) TYPE string.

    CLASS-METHODS field_message_attrs
      IMPORTING
        it_messages     TYPE zcl_gg_host_session=>ty_messages
        iv_name         TYPE string
      RETURNING
        VALUE(rv_attrs) TYPE string.

    CLASS-METHODS listbox_options
      IMPORTING
        it_fixed_values TYPE zif_gg_selection_screen_types=>ty_fixed_values
        iv_value        TYPE string
      RETURNING
        VALUE(rv_html)  TYPE string.

    CLASS-METHODS active_selection_screen
      IMPORTING
        iv_default       TYPE string
        it_tabs          TYPE zcl_gg_host_screen=>ty_tabs
      RETURNING
        VALUE(rv_screen) TYPE string.

    CLASS-METHODS order_selection_elements
      IMPORTING
        it_elements        TYPE zcl_gg_host_screen=>ty_elements
        iv_screen          TYPE string
        iv_tab_screen      TYPE string
        iv_tab_block       TYPE string
      RETURNING
        VALUE(rt_elements) TYPE zcl_gg_host_screen=>ty_elements.

    CLASS-METHODS close_tab_panel
      IMPORTING
        iv_screen       TYPE string
        iv_tab_screen   TYPE string
      CHANGING
        cv_body         TYPE string
        cv_in_panel     TYPE abap_bool
        cv_open_line    TYPE i
        ct_open_blocks  TYPE ty_block_path
        ct_panel_blocks TYPE ty_block_path.

    CLASS-METHODS render_selection_tabs
      IMPORTING
        it_tabs        TYPE zcl_gg_host_screen=>ty_tabs
        iv_block       TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS selection_tab_labels
      IMPORTING
        it_tabs        TYPE zcl_gg_host_screen=>ty_tabs
        it_values      TYPE zif_gg_selection_screen_types=>ty_values
      RETURNING
        VALUE(rt_tabs) TYPE zcl_gg_host_screen=>ty_tabs.

    CLASS-METHODS selection_block_path
      IMPORTING
        iv_block       TYPE i
        it_blocks      TYPE zcl_gg_host_screen=>ty_blocks
      RETURNING
        VALUE(rt_path) TYPE ty_block_path.

    CLASS-METHODS shown_selection_blocks
      IMPORTING
        it_elements    TYPE zcl_gg_host_screen=>ty_elements
        it_states      TYPE zif_gg_selection_screen_types=>ty_states
        it_blocks      TYPE zcl_gg_host_screen=>ty_blocks
      RETURNING
        VALUE(rt_path) TYPE ty_block_path.

    CLASS-METHODS selection_help_section
      IMPORTING
        iv_help_text   TYPE string
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_dynpro_table
      IMPORTING
        is_screen      TYPE zif_gg_dynpro_types_v1=>ty_screen
        is_control     TYPE zcl_gg_host_dynpro_builder=>ty_control_record
        iv_style       TYPE string
        is_cursor      TYPE zif_gg_session_types_v1=>ty_dialog_cursor OPTIONAL
        it_controls    TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_values      TYPE zif_gg_dynpro_types_v1=>ty_values
        it_states      TYPE zif_gg_dynpro_types_v1=>ty_states
      RETURNING
        VALUE(rv_html) TYPE string.

* The standard page heading, or its two lines as MODIFY LINE left them.
    CLASS-METHODS list_heading
      IMPORTING
        is_line        TYPE zcl_gg_host_list=>ty_render_line
        iv_title       TYPE string
      RETURNING
        VALUE(rv_html) TYPE string.

* Without SET CURSOR the cursor starts in the first field ready for input; in a
* table control that is the first line shown.
    CLASS-METHODS first_input
      IMPORTING
        is_control       TYPE zcl_gg_host_dynpro_builder=>ty_control_record
        is_state         TYPE zif_gg_dynpro_types_v1=>ty_state
        it_controls      TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
        it_states        TYPE zif_gg_dynpro_types_v1=>ty_states
      RETURNING
        VALUE(rs_cursor) TYPE zif_gg_session_types_v1=>ty_dialog_cursor.

* A cell without a state of its own is open in the lines the table has.
    CLASS-METHODS table_cell_state
      IMPORTING
        is_column       TYPE zcl_gg_host_dynpro_builder=>ty_control_record
        iv_row          TYPE i
        iv_lines        TYPE i
        it_states       TYPE zif_gg_dynpro_types_v1=>ty_states
      RETURNING
        VALUE(rs_state) TYPE zif_gg_dynpro_types_v1=>ty_state.

* The field of a message has the cursor already, see field_message_attrs.
    CLASS-METHODS has_field_message
      IMPORTING
        it_messages     TYPE zcl_gg_host_session=>ty_messages
      RETURNING
        VALUE(rv_found) TYPE abap_bool.

    CLASS-METHODS render_dynpro_controls
      IMPORTING
        is_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen
        iv_header_height TYPE i
        iv_active_tab    TYPE string
        is_cursor        TYPE zif_gg_session_types_v1=>ty_dialog_cursor
        iv_place_cursor  TYPE abap_bool DEFAULT abap_false
        is_context       TYPE zif_gg_host_html_v1=>ty_renderer_context
        it_controls      TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
        it_states        TYPE zif_gg_dynpro_types_v1=>ty_states
        it_messages      TYPE zcl_gg_host_session=>ty_messages
        iv_controls_html TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html)   TYPE string.

    CLASS-METHODS render_dynpro_control
      IMPORTING
        is_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen
        is_control       TYPE zcl_gg_host_dynpro_builder=>ty_control_record
        is_value         TYPE zif_gg_dynpro_types_v1=>ty_value
        is_state         TYPE zif_gg_dynpro_types_v1=>ty_state
        iv_style         TYPE string
        iv_id            TYPE string
        iv_attrs         TYPE string
        iv_state_class   TYPE string
        iv_active_tab    TYPE string
        is_cursor        TYPE zif_gg_session_types_v1=>ty_dialog_cursor OPTIONAL
        it_controls      TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
        it_states        TYPE zif_gg_dynpro_types_v1=>ty_states
        it_messages      TYPE zcl_gg_host_session=>ty_messages
        iv_controls_html TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html)   TYPE string.

    CLASS-METHODS subscreen_for_area
      IMPORTING
        is_area          TYPE zcl_gg_host_dynpro_builder=>ty_control_record
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
      RETURNING
        VALUE(rv_screen) TYPE zif_gg_dynpro_types_v1=>ty_screen_number.

* The hit list of a value help: a line per entry with its columns.
    CLASS-METHODS render_value_help
      IMPORTING
        iv_name        TYPE string
        it_values      TYPE zif_gg_dynpro_types_v1=>ty_values
        iv_filter      TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(rv_html) TYPE string.

* Renders the search help affordance for one input: a magnifier button that the
* stylesheet reveals only while the surrounding field has focus, and that the
* shell's F4 key presses for the focused field.
    CLASS-METHODS value_help_button
      IMPORTING
        iv_name        TYPE string
        iv_label       TYPE string
        iv_value_help  TYPE abap_bool
      RETURNING
        VALUE(rv_html) TYPE string.

* TOP_LINE or LINES of a table control, as the program's CONTROLS structure
* has them; LINES defaults to the rows the table has.
    CLASS-METHODS table_view_value
      IMPORTING
        it_values       TYPE zif_gg_dynpro_types_v1=>ty_values
        iv_table        TYPE clike
        iv_field        TYPE string
      RETURNING
        VALUE(rv_value) TYPE i.

* The scroll bar of a table control: each button shows other lines and runs
* PAI without a function code.
    CLASS-METHODS render_table_scroll
      IMPORTING
        is_control     TYPE zcl_gg_host_dynpro_builder=>ty_control_record
        iv_top         TYPE i
        iv_lines       TYPE i
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS ucomm_attr
      IMPORTING
        iv_ucomm       TYPE clike
      RETURNING
        VALUE(rv_attr) TYPE string.

    CLASS-METHODS render_downloads
      IMPORTING
        it_downloads   TYPE zcl_gg_host_compatibility=>ty_downloads
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_dynpro_popup
      IMPORTING
        is_popup       TYPE zif_gg_compatibility_v1=>ty_popup
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_context_menu
      IMPORTING
        io_menu        TYPE REF TO cl_ctmenu
        iv_field       TYPE string
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_context_menu_items
      IMPORTING
        it_items       TYPE zcl_gg_context_menu_state=>ty_items
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_dynamic_selection
      IMPORTING
        is_selection   TYPE zif_gg_compatibility_v1=>ty_dynamic_selection
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS range_editor_button
      IMPORTING
        iv_name        TYPE string
        iv_label       TYPE string
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS selection_value
      IMPORTING
        iv_value        TYPE string
        iv_type         TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

    CLASS-METHODS label_attrs
      IMPORTING
        is_state        TYPE zif_gg_selection_screen_types=>ty_state
      RETURNING
        VALUE(rv_attrs) TYPE string.

    CLASS-METHODS range_row_actions
      IMPORTING
        iv_name         TYPE string
        iv_label        TYPE string
        iv_first        TYPE abap_bool
        iv_no_extension TYPE abap_bool
        iv_value_help   TYPE abap_bool
      RETURNING
        VALUE(rv_html)  TYPE string.

    CLASS-METHODS render_range_editor
      IMPORTING
        iv_name         TYPE string
        iv_label        TYPE string
        it_ranges       TYPE zif_gg_selection_screen_types=>ty_ranges
        iv_enabled      TYPE abap_bool
        iv_no_intervals TYPE abap_bool
      RETURNING
        VALUE(rv_html)  TYPE string.

    CLASS-METHODS resizing_attrs
      IMPORTING
        is_resizing     TYPE zif_gg_dynpro_types_v1=>ty_resizing
        iv_design_width TYPE i OPTIONAL
      RETURNING
        VALUE(rv_attrs) TYPE string.

* The width a screen was painted with: its own, or more where a control reaches
* past it, with the 5 pixels of margin the controls keep to its right edge.
    CLASS-METHODS dynpro_design_width
      IMPORTING
        is_screen       TYPE zif_gg_dynpro_types_v1=>ty_screen
        it_controls     TYPE zcl_gg_host_dynpro_builder=>ty_controls
      RETURNING
        VALUE(rv_width) TYPE i.

* The position and size of a control on the dynpro, in the units of the builder.
    CLASS-METHODS dynpro_control_style
      IMPORTING
        is_screen       TYPE zif_gg_dynpro_types_v1=>ty_screen
        is_control      TYPE zcl_gg_host_dynpro_builder=>ty_control_record
        iv_left         TYPE i
        iv_top          TYPE i
        iv_design_width TYPE i
      RETURNING
        VALUE(rv_style) TYPE string.

* Lays the resizable controls of a dynpro out against the work area: each grows
* or shrinks with it down to its minimum size, and the controls below or to the
* right of it move by the same amount.
    CLASS-METHODS resizing_script
      IMPORTING
        iv_width       TYPE i
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS dynpro_frame
      IMPORTING
        is_screen         TYPE zif_gg_dynpro_types_v1=>ty_screen
        iv_modal          TYPE abap_bool
        is_modal_position TYPE zif_gg_session_types_v1=>ty_modal_position
        iv_render_height  TYPE i
        iv_controls_html  TYPE string
        it_controls       TYPE zcl_gg_host_dynpro_builder=>ty_controls
      EXPORTING
        ev_style          TYPE string
        ev_page_class     TYPE string.
* The width the controls of a screen take, to the right edge of the rightmost
* one. No margin is added: a screen whose controls fit shows no scroll bar.
* The frame and title of the window a screen called with STARTING AT, or a
* modal dialog box, opens in; the caller closes it after the screen.
    CLASS-METHODS dynpro_window
      IMPORTING
        iv_title          TYPE string
        is_modal_position TYPE zif_gg_session_types_v1=>ty_modal_position
      RETURNING
        VALUE(rv_html)    TYPE string.

    CLASS-METHODS dynpro_content_width
      IMPORTING
        is_screen       TYPE zif_gg_dynpro_types_v1=>ty_screen
        it_controls     TYPE zcl_gg_host_dynpro_builder=>ty_controls
      RETURNING
        VALUE(rv_width) TYPE i.
    CLASS-METHODS dynpro_geometry
      IMPORTING
        iv_height        TYPE i
        iv_header_height TYPE i
        is_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen
        it_controls      TYPE zcl_gg_host_dynpro_builder=>ty_controls
      CHANGING
        cv_render_height TYPE i.
ENDCLASS.

CLASS zcl_gg_host_renderer IMPLEMENTATION.

  METHOD with_popup.
    rv_html = iv_html.
    FIND FIRST OCCURRENCE OF REGEX `<form [^>]*id="gg-(host|list|dynpro)-form"[^>]*>` IN rv_html
      MATCH OFFSET DATA(lv_offset) MATCH LENGTH DATA(lv_length).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(lv_at) = lv_offset + lv_length.
    rv_html = substring( val = rv_html
                         len = lv_at )
              && render_dynpro_popup( is_popup )
              && substring( val = rv_html
                            off = lv_at ).
  ENDMETHOD.

  METHOD with_docks.
    rv_html = iv_html.
    IF is_docks-html IS INITIAL.
      RETURN.
    ENDIF.
    FIND FIRST OCCURRENCE OF REGEX `<form [^>]*id="gg-(host|list|dynpro)-form"[^>]*>` IN rv_html
      MATCH OFFSET DATA(lv_offset) MATCH LENGTH DATA(lv_length).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(lv_at) = lv_offset + lv_length.
    rv_html = substring( val = rv_html
                         len = lv_at )
              && |<div class="gg-docks">{ is_docks-html }</div>|
              && substring( val = rv_html
                            off = lv_at ).
    IF is_docks-docked = abap_true.
      REPLACE FIRST OCCURRENCE OF `<section class="gg-page ` IN rv_html
        WITH |<section style="{ is_docks-style }" class="gg-page gg-page--docked |.
    ENDIF.
  ENDMETHOD.

  METHOD with_navigation.
    CONSTANTS lc_main TYPE string VALUE '<main id="gg-main-content" aria-labelledby="wb-page-title">'.
    CONSTANTS lc_toolbar TYPE string VALUE '<div class="wb-toolbar wb-app-toolbar" role="toolbar" aria-label="Application GUI status" data-toolbar-scope="application-status"></div>'.

    rv_html = iv_html.
* A screen that fills the window looks like any other; a window opens over
* the page.
    IF is_navigation-kind IS INITIAL
        OR is_navigation-target IS INITIAL
        OR is_navigation-modal = abap_false.
      RETURN.
    ENDIF.
    DATA(lv_title) = zcl_gg_host_html=>escape_text( iv_title ).
    DATA(lv_modal) = |<div class="gg-modal-backdrop" data-navigation-kind="{ zcl_gg_host_html=>escape_attribute( is_navigation-kind ) }" |
                     && |data-navigation-target="{ zcl_gg_host_html=>escape_attribute( is_navigation-target ) }"><section class="gg-modal-panel" role="dialog" aria-modal="true" |
                     && |aria-label="{ zcl_gg_host_html=>escape_attribute( iv_title ) }"><header class="gg-modal-header"><span>{ lv_title }</span></header>|.
    REPLACE FIRST OCCURRENCE OF lc_main IN rv_html WITH lc_main && lv_modal.
* The backdrop covers the icon bar, so a selection screen shown as a window
* carries its functions in the window instead.
    DATA(lv_execute) = zcl_gg_workbench_utility=>render_execute_button( `gg-host-form` ).
    IF rv_html CS lv_execute.
      REPLACE FIRST OCCURRENCE OF lv_execute IN rv_html WITH ``.
      REPLACE FIRST OCCURRENCE OF lc_toolbar IN rv_html WITH ``.
      DATA(lv_check) = modal_button(
        iv_name  = `gg_ucomm`
        iv_value = `NONE`
        iv_label = `Check`
        iv_icon  = `check`
        iv_text  = `Check` ).
      DATA(lv_save) = modal_button(
        iv_name  = `gg_ucomm`
        iv_value = CONV #( zif_gg_session_types_v1=>command_save_variant )
        iv_label = `Save as Variant`
        iv_icon  = `system_save` ).
      DATA(lv_cancel) = modal_button(
        iv_name  = `gg_action`
        iv_value = zif_gg_host_html_v1=>action_exit
        iv_label = `Cancel`
        iv_icon  = `cancel` ).
      REPLACE FIRST OCCURRENCE OF '</main>' IN rv_html
        WITH |<footer class="gg-modal-footer">{ lv_execute }{ lv_check }{ lv_save }{ lv_cancel }</footer></section></div></main>|.
    ELSE.
      REPLACE FIRST OCCURRENCE OF '</main>' IN rv_html WITH '</section></div></main>'.
    ENDIF.
  ENDMETHOD.

  METHOD modal_button.
    rv_html = |<button class="wb-toolbar-button" type="submit" form="gg-host-form" formnovalidate name="{ iv_name }" value="{ iv_value }" aria-label="{ iv_label }" title="{ iv_label }">|
              && |{ zcl_gg_host_icons=>icon( iv_icon ) }{ COND string( WHEN iv_text IS NOT INITIAL THEN |<span>{ iv_text }</span>| ELSE `` ) }</button>|.
  ENDMETHOD.

  METHOD sapevent_transport.
* A sapevent anchor posts the SAPEVENT event of its viewer, as a control
* event of the page.
    rs_sapevent = VALUE #(
      url          = zcl_gg_host_html=>url( `/dispatch` )
      action_field = 'gg_control_event'
      fields       = VALUE #(
        ( name = 'session_id' value = iv_session_id )
        ( name = 'page_id'    value = iv_page_id ) ) ).
  ENDMETHOD.

  METHOD list_heading.
    IF is_line-heading_lines IS NOT INITIAL.
      LOOP AT is_line-heading_lines INTO DATA(ls_heading).
        rv_html = rv_html && |<div class="gg-list-heading-line { zcl_gg_host_html=>css_class( ls_heading-format ) }">{ zcl_gg_host_html=>escape_text( ls_heading-text ) }</div>|.
      ENDLOOP.
    ELSEIF is_line-heading = abap_true.
      rv_html = |<h2 class="gg-list-page-header" aria-label="List page { is_line-page }"><span class="gg-list-page-title">|
                && |{ zcl_gg_host_html=>escape_text( COND string( WHEN is_line-title IS INITIAL THEN iv_title ELSE is_line-title ) ) }</span>|
                && |<span class="gg-list-page-number" aria-label="Page { is_line-page }">{ is_line-page }</span></h2>|.
    ENDIF.
  ENDMETHOD.

  METHOD render_list.
    DATA lv_body TYPE string.
    DATA lv_page TYPE i.
    DATA lv_column TYPE i.
    DATA lv_line_id TYPE string.
    DATA lv_fragment_text TYPE string.
    DATA lv_fragment_html TYPE string.
    DATA lv_fragment_title TYPE string.
    DATA lv_nav TYPE string.
    DATA lv_action_value TYPE string.
    DATA lv_disabled TYPE string.
    DATA lv_action_label TYPE string.
    DATA lv_line_state_class TYPE string.

    lv_body = |<section class="gg-work-area" aria-label="List work area"><section class="gg-list" aria-label="List output">|.
    LOOP AT it_lines INTO DATA(ls_line).
      IF iv_visible_page > 0 AND ls_line-page <> iv_visible_page.
        CONTINUE.
      ENDIF.
      IF lv_page <> ls_line-page.
        IF lv_page > 0.
          lv_body = lv_body && |</div></section>|.
        ENDIF.
        lv_page = ls_line-page.
        lv_body = lv_body && |<section class="gg-list-page" data-page="{ ls_line-page }">|.
        lv_body = lv_body && list_heading( is_line  = ls_line
                                           iv_title = iv_title ).
        lv_body = lv_body && |<div>|.
      ENDIF.

      DATA(lv_line) = ``.
      lv_column = 1.
      LOOP AT ls_line-fragments INTO DATA(ls_fragment).
        IF ls_fragment-position > lv_column.
          DATA(lv_gap) = spaces( ls_fragment-position - lv_column ).
          IF ls_fragment-gap-color <> zif_gg_list_proc_types_v1=>color_background.
            lv_gap = |<span class="gg-list-gap { zcl_gg_host_html=>css_class( ls_fragment-gap ) }">{ lv_gap }</span>|.
          ENDIF.
          lv_line = lv_line && lv_gap.
        ENDIF.
        lv_fragment_text = ls_fragment-text.
        lv_fragment_title = ls_fragment-format-quickinfo.
        CLEAR lv_fragment_html.
        CASE ls_fragment-kind.
          WHEN 'CHECKBOX'.
            lv_fragment_html = list_input( is_fragment = ls_fragment
                                           iv_line     = ls_line-index ).
          WHEN 'ICON' OR 'SYMBOL'.
            IF ls_fragment-kind = 'SYMBOL'.
              lv_fragment_html = zcl_gg_host_symbols=>render(
                iv_name  = replace( val  = ls_fragment-text
                                    sub  = `@`
                                    with = ``
                                    occ  = 0 )
                iv_label = lv_fragment_title ).
            ENDIF.
            IF lv_fragment_html IS INITIAL.
              lv_fragment_html = zcl_gg_host_icons=>icon(
                iv_name  = ls_fragment-text
                iv_label = COND string( WHEN lv_fragment_title IS INITIAL THEN ls_fragment-text ELSE lv_fragment_title ) ).
            ENDIF.
            lv_fragment_html = lv_fragment_html && |<span class="gg-visually-hidden">[{ zcl_gg_host_html=>escape_text( ls_fragment-text ) }]</span>|.
          WHEN OTHERS.
            lv_fragment_html = COND #( WHEN ls_fragment-format-input = abap_true
                                       THEN list_input( is_fragment = ls_fragment
                                                        iv_line     = ls_line-index )
                                       ELSE zcl_gg_host_html=>escape_text( lv_fragment_text ) ).
        ENDCASE.
        lv_line = lv_line && |<span class="gg-list-fragment { zcl_gg_host_html=>css_class( ls_fragment-format ) }" data-column="{ ls_fragment-position }"{ zcl_gg_host_html=>attribute( iv_name     = `title`
                                                                                                                                                                                        iv_value    = lv_fragment_title
                                                                                                                                                                                        iv_optional = abap_true ) }>|
                             && |{ lv_fragment_html }</span>|.
        lv_column = ls_fragment-position + ls_fragment-length.
      ENDLOOP.
      IF ls_line-fragments IS INITIAL.
        lv_line = zcl_gg_host_html=>escape_text( ls_line-text ).
      ENDIF.

      lv_line_id = zcl_gg_host_html=>identifier(
        iv_scope   = 'list-line'
        iv_program = CONV string( is_context-program )
        iv_index   = ls_line-index ).
      lv_line_state_class = |{ COND string( WHEN ls_line-fragments IS INITIAL
        THEN zcl_gg_host_html=>css_class( ls_line-format ) ELSE `` ) } { zcl_gg_host_html=>state_class(
        iv_selected = ls_line-selected
        iv_changed  = ls_line-changed ) }|.
* The line Find stopped at is marked and scrolled to.
      DATA(lv_found) = COND string( WHEN is_list_outcome-found > 0 AND ls_line-index = is_list_outcome-found
                                    THEN ` data-found="true"` ).
* A button cannot hold input fields, so such a line does without.
      IF ls_line-fields IS INITIAL OR line_exists( ls_line-fragments[ format-input = abap_true ] ).
        lv_body = lv_body
                  && |<div id="{ zcl_gg_host_html=>escape_attribute( lv_line_id ) }" class="gg-list-line { lv_line_state_class }" tabindex="0" data-line-index="{ ls_line-index }"{ lv_found } |
                  && |data-action-token="{ zcl_gg_host_html=>escape_attribute( ls_line-token ) }" |
                  && |aria-current="{ COND string( WHEN ls_line-selected = abap_true OR lv_found IS NOT INITIAL THEN `true` ELSE `false` ) }">{ lv_line }</div>|.
      ELSE.
        lv_body = lv_body
                  && |<div id="{ zcl_gg_host_html=>escape_attribute( lv_line_id ) }" class="gg-list-line { lv_line_state_class }" tabindex="0" data-line-index="{ ls_line-index }"{ lv_found } |
                  && |data-action-token="{ zcl_gg_host_html=>escape_attribute( ls_line-token ) }"><button class="{ zcl_gg_host_html=>state_class( iv_selected = ls_line-selected ) }" type="submit" name="gg_action" |
                  && |value="|
                  && |LINE:{ ls_line-index }|
                  && `|`
                  && |{ zcl_gg_host_html=>escape_attribute( ls_line-token ) }|
                  && |" aria-label="Select line { ls_line-index }" aria-current="{ COND string( WHEN ls_line-selected = abap_true THEN `true` ELSE `false` ) }">{ lv_line }</button></div>|.
      ENDIF.
    ENDLOOP.
    LOOP AT it_actions INTO DATA(ls_action).
      lv_action_value = ls_action-kind.
      lv_action_label = ls_action-kind.
      IF ls_action-ucomm IS NOT INITIAL.
        lv_action_value = lv_action_value && `:` && ls_action-ucomm.
        lv_action_label = ls_action-ucomm.
      ENDIF.
      CLEAR lv_disabled.
      IF line_exists( is_status-excluded_ucomm[ table_line = ls_action-ucomm ] ).
        lv_disabled = ` disabled`.
      ENDIF.
      lv_nav = lv_nav && |<button type="submit" name="gg_action" value="{ zcl_gg_host_html=>escape_attribute( lv_action_value ) }"{ lv_disabled }>{ zcl_gg_host_html=>escape_text( lv_action_label ) }</button>|.
    ENDLOOP.
    IF lv_page > 0.
      lv_body = lv_body && |</div></section>|.
    ENDIF.
    IF iv_controls_html IS NOT INITIAL.
      lv_body = lv_body && iv_controls_html.
    ENDIF.
    lv_body = lv_body && |</section></section>|.
    IF lines( is_list_outcome-hits ) > 1.
      lv_body = lv_body && '<nav aria-label="Search results"><ul>'.
      LOOP AT is_list_outcome-hits INTO DATA(ls_hit).
        lv_body = lv_body && |<li><button type="button" data-list-hit="{ ls_hit-index }">{ zcl_gg_host_html=>escape_text( ls_hit-text ) }</button></li>|.
      ENDLOOP.
      lv_body = lv_body && '</ul></nav>'.
    ENDIF.
    lv_body = lv_body && render_list_dialog( is_list_outcome ).
* A double click, Enter and F2 choose the line, a click only a hotspot; else it
* places the cursor. The column tells the field.
    lv_body = lv_body
              && |<script>(function()\{var f=document.getElementById("gg-list-form");if(!f)\{return;\}|
              && |var line=function(e)\{return e.target.closest?e.target.closest(".gg-list-line[data-action-token]"):null;\};|
              && |var put=function(l,e)\{var s=e&&e.target.closest(".gg-list-fragment"),c=e?9999:0;if(s)\{var b=s.getBoundingClientRect(),n=s.textContent.length\|\|1;|
              && |c=Number(s.dataset.column)+Math.max(0,Math.min(n-1,Math.floor((e.clientX-b.left)/(b.width/n))));\}|
              && |f.querySelector("[data-list-cursor]").value=l.dataset.lineIndex;f.querySelector("[data-list-column]").value=c;\};|
              && |var pick=function(l)\{var b=document["cr"+"eateElement"]("button");b.name="gg_action";|
              && |b.value="LINE:"+l.dataset.lineIndex+"\|"+l.dataset.actionToken;b.type="submit";b.hidden=true;f.appendChild(b);b.click();\};|
              && |f.addEventListener("click",function(e)\{var l=line(e);if(!l\|\|e.detail===0\|\|e.target.closest("input"))\{return;\}e.preventDefault();put(l,e);|
              && |if(e.target.closest(".gg-hotspot"))\{pick(l);\}else\{l.focus();\}\});|
              && |f.addEventListener("dblclick",function(e)\{var l=line(e);if(l&&!e.target.closest(".gg-hotspot,input"))\{put(l,e);pick(l);\}\});|
              && |f.addEventListener("keydown",function(e)\{var l=line(e);if(l&&(e.key==="F2"\|\|e.key==="Enter"))\{e.preventDefault();pick(l);\}\});\}());</script>|.
* Paging and Print are the browser's: it holds the list window.
    lv_body = lv_body
              && |<script>(function()\{var w=document.querySelector(".gg-page--list .gg-work-area")\|\|document.scrollingElement;var run=function(c)\{switch(c)\{case"P--":w.scrollTop=0;break;|
              && |case"P-":w.scrollTop-=w.clientHeight;break;case"P+":w.scrollTop+=w.clientHeight;break;case"P++":w.scrollTop=w.scrollHeight;break;case"PRI":window.print();break;default:return false;\}return true;\};|
              && |document.addEventListener("click",function(e)\{var b=e.target&&e.target.closest?e.target.closest('button[value^="COMMAND:"]'):null;if(!b\|\|b.disabled)\{return;\}|
              && |if(run(b.value.slice(8)))\{e.preventDefault();\}\},true);|
              && |var f=document.querySelector(".gg-list-line[data-found]");if(f)\{f.scrollIntoView(\{block:"center"\});\}|
              && |var d=document.querySelector("[data-list-dialog]");if(d)\{var i=d.querySelector("input[type=text]");if(i)\{i.focus();i.select();\}d.querySelectorAll("[data-list-dialog-close]").forEach(function(c)\{c.a|
              && |ddEventListener("click",function()\{d.remove();\});\});\}|
              && |\}());</script>|
              && render_downloads( is_list_outcome-downloads ).
    lv_body = lv_body && |<input type="hidden" name="row" value="{ iv_cursor }" data-list-cursor><input type="hidden" name="cursor_column" value="0" data-list-column>|.
    rv_html = zcl_gg_host_html=>document(
      iv_session_id = iv_session_id
      iv_page_id    = iv_page_id
      iv_kind       = zif_gg_host_html_v1=>page_list
      iv_title      = iv_title
      iv_csp_nonce  = is_context-csp_nonce
      is_status     = is_status
      it_messages   = it_messages
      iv_body       = |<section class="gg-page gg-page--list" aria-label="List page"><form method="post" action="{ zcl_gg_host_html=>url( `/dispatch` ) }" id="gg-list-form"><input type="hidden" name="session_id" |
                      && |value="{ zcl_gg_host_html=>escape_attribute( iv_session_id ) }"><input type="hidden" name="page_id" value="{ zcl_gg_host_html=>escape_attribute( iv_page_id ) }"><input type="hidden" |
                      && |name="action" value="SUBMIT">{ lv_body }{ COND string( WHEN lv_nav IS NOT INITIAL THEN |<nav class="gg-action-row" aria-label="List actions">{ lv_nav }</nav>| ELSE `` ) }</form></section>| ).
  ENDMETHOD.

  METHOD list_input.
    DATA(lv_name) = |GGL_{ iv_line }_{ is_fragment-position }|.
    DATA(lv_label) = COND string( WHEN is_fragment-format-quickinfo IS NOT INITIAL THEN is_fragment-format-quickinfo
                                  WHEN is_fragment-name IS NOT INITIAL THEN |{ is_fragment-name } { iv_line }|
                                  ELSE |Line { iv_line }| ).
    lv_label = zcl_gg_host_html=>escape_attribute( lv_label ).
    IF is_fragment-kind <> 'CHECKBOX'.
      rv_html = |<input class="gg-list-input" type="text" name="{ lv_name }" aria-label="{ lv_label }" maxlength="{ is_fragment-length }" style="width:{ is_fragment-length }ch" |
        && |value="{ zcl_gg_host_html=>escape_attribute( shift_right( val = is_fragment-text
                                                                      sub = ` ` ) ) }">|.
      RETURN.
    ENDIF.
    DATA(lv_attributes) = COND string( WHEN is_fragment-text = `X` THEN ` checked` )
      && COND string( WHEN is_fragment-format-input = abap_false THEN ` disabled` ).
    rv_html = |<input type="hidden" name="gg-unchecked-{ lv_name }" value=""><input class="gg-list-check" type="checkbox" name="{ lv_name }" value="X" aria-label="{ lv_label }"{ lv_attributes }>|.
  ENDMETHOD.

  METHOD render_list_dialog.
* The dialog boxes of Find and Save to local file, as the list processor
* shows them; their answer comes back with the same function code.
    CASE is_outcome-dialog.
      WHEN zcl_gg_host_list_processor=>dialog_find.
        rv_html = |<div class="gg-popup-modal" role="dialog" aria-modal="true" aria-labelledby="gg-list-dialog-title" data-list-dialog="FIND"><div class="gg-value-help-panel gg-popup-panel">|
          && |<header class="gg-value-help-header"><h2 id="gg-list-dialog-title">Find</h2></header><div class="gg-popup-body">|
          && |<label class="gg-popup-field"><span>Find</span><input type="text" name="value" value="{ zcl_gg_host_html=>escape_attribute( is_outcome-find-term ) }"></label><label>Options <select name="target"><option |
          && |value="">Ignore case, entire list</option><option value="CASE">Match case</option><option value="CURSOR">From cursor</option><option value="CASE_CURSOR">Match case, from cursor</option></select></label>|
          && |</div>|
          && |<footer class="gg-popup-actions"><button type="submit" name="gg_action" value="COMMAND:{ zcl_gg_host_list_processor=>find }" formnovalidate>Find</button>|
          && |<button type="button" data-list-dialog-close>Cancel</button></footer></div></div>|.
      WHEN zcl_gg_host_list_processor=>dialog_save.
        rv_html = |<div class="gg-popup-modal" role="dialog" aria-modal="true" aria-labelledby="gg-list-dialog-title" data-list-dialog="SAVE"><div class="gg-value-help-panel gg-popup-panel">|
          && |<header class="gg-value-help-header"><h2 id="gg-list-dialog-title">Save list in file</h2></header><div class="gg-popup-body"><fieldset><legend>Format</legend>|
          && |<label><input type="radio" name="value" value="{ zcl_gg_host_list_processor=>format_unconverted }" checked> Unconverted</label>|
          && |<label><input type="radio" name="value" value="{ zcl_gg_host_list_processor=>format_spreadsheet }"> Spreadsheet</label>|
          && |<label><input type="radio" name="value" value="{ zcl_gg_host_list_processor=>format_html }"> HTML format</label><label><input type="radio" name="value" value="RICHTEXT"> Rich text</label><label><input |
          && |type="radio" name="value" value="CLIPBOARD"> Clipboard</label></fieldset>|
          && |<label class="gg-popup-field"><span>File name</span><input type="text" name="target" value="list.txt"></label></div>|
          && |<footer class="gg-popup-actions"><button type="submit" name="gg_action" value="COMMAND:{ zcl_gg_host_list_processor=>save_file }" formnovalidate>Save</button>|
          && |<button type="button" data-list-dialog-close>Cancel</button></footer></div></div>|.
    ENDCASE.
  ENDMETHOD.

  METHOD render_selection.
    DATA lv_body TYPE string.
    DATA lv_open_block TYPE i.
    DATA lv_open_line TYPE i.
    DATA lv_title TYPE string.
    DATA ls_value TYPE zif_gg_selection_screen_types=>ty_value.
    DATA ls_state TYPE zif_gg_selection_screen_types=>ty_state.
    DATA ls_range TYPE zif_gg_selection_screen_types=>ty_range.
    DATA lv_element_id TYPE string.
    DATA lv_message_attrs TYPE string.
    DATA lv_state_class TYPE string.
    DATA lv_type_attrs TYPE string.
    DATA lv_state_attrs TYPE string.
    DATA ls_optional_state TYPE zif_gg_selection_screen_types=>ty_state.
    DATA lv_optional_state_attrs TYPE string.
    DATA lv_external_attrs TYPE string.
    DATA lv_high_external_attrs TYPE string.
    DATA lv_focus_attrs TYPE string.
    DATA lv_initial_focus TYPE abap_bool.
    DATA lv_display_value TYPE string.
    DATA lv_low_display TYPE string.
    DATA lv_high_display TYPE string.
    DATA lv_layout_style TYPE string.
    DATA lv_button_text TYPE string.
    DATA lv_button_icon TYPE string.
    DATA lv_button_body TYPE string.
    DATA lv_confirm_attrs TYPE string.
    DATA lv_field_root_attrs TYPE string.
    DATA lv_active_tab_screen TYPE string.
    DATA lt_open_blocks TYPE ty_block_path.
    DATA lt_block_path TYPE ty_block_path.
    DATA lv_common_blocks TYPE i.
    DATA lv_block_change TYPE abap_bool.
    DATA lv_tab_panel TYPE abap_bool.
    DATA lv_screen TYPE string.
    DATA lv_in_panel TYPE abap_bool.
    DATA lt_panel_blocks TYPE ty_block_path.
    DATA lt_shown_blocks TYPE ty_block_path.
    DATA lt_ordered TYPE zcl_gg_host_screen=>ty_elements.
    DATA ls_functions TYPE zif_gg_session_types_v1=>ty_gui_status.
    DATA lt_tabs TYPE zcl_gg_host_screen=>ty_tabs.

    lt_tabs = selection_tab_labels(
      it_tabs   = it_tabs
      it_values = it_values ).

* The status name is the program's; the page shows its functions, not its name.
    lv_body = |<section class="gg-page gg-page--selection" aria-label="Selection page">|.
    lv_body = lv_body && selection_help_section( iv_help_text ).
    lv_body = lv_body
              && |<section class="gg-work-area gg-selection" aria-label="Selection work area"><form id="gg-host-form" method="post" |
              && |action="{ zcl_gg_host_html=>url( `/dispatch` ) }"><input type="hidden" name="session_id" |
              && |value="{ zcl_gg_host_html=>escape_attribute( iv_session_id ) }"><input type="hidden" name="page_id" value="{ zcl_gg_host_html=>escape_attribute( iv_page_id ) }"><input type="hidden" name="gg_action" |
              && |value="SUBMIT">|.

    lv_active_tab_screen = active_selection_screen(
      iv_default = CONV string( is_context-screen )
      it_tabs    = lt_tabs ).
* The tab strip and the active tab's subscreen sit where the tabbed block is
* declared, the subscreen framed like a block. Without a tabbed block element
* to anchor them, the strip leads the form.
    READ TABLE lt_tabs INTO DATA(ls_active_tab) WITH KEY selected = abap_true.
    IF sy-subrc <> 0.
      READ TABLE lt_tabs INTO ls_active_tab INDEX 1.
    ENDIF.
    lv_screen = active_selection_screen(
      iv_default = CONV string( is_context-screen )
      it_tabs    = VALUE #( ) ).
    lv_tab_panel = xsdbool( lt_tabs IS NOT INITIAL
      AND lv_active_tab_screen <> lv_screen
      AND line_exists( it_elements[ kind = 'TABBED_BLOCK' name = ls_active_tab-block ] ) ).
    IF lt_tabs IS NOT INITIAL AND lv_tab_panel = abap_false.
      lv_body = lv_body && render_selection_tabs( lt_tabs ).
    ENDIF.
    lt_ordered = order_selection_elements(
      it_elements   = it_elements
      iv_screen     = lv_screen
      iv_tab_screen = lv_active_tab_screen
      iv_tab_block  = COND #( WHEN lv_tab_panel = abap_true THEN ls_active_tab-block ) ).
    lt_shown_blocks = shown_selection_blocks(
      it_elements = lt_ordered
      it_states   = it_states
      it_blocks   = it_blocks ).

    LOOP AT lt_ordered INTO DATA(ls_element).
      close_tab_panel(
        EXPORTING
          iv_screen       = CONV #( ls_element-screen )
          iv_tab_screen   = lv_active_tab_screen
        CHANGING
          cv_body         = lv_body
          cv_in_panel     = lv_in_panel
          cv_open_line    = lv_open_line
          ct_open_blocks  = lt_open_blocks
          ct_panel_blocks = lt_panel_blocks ).
* Sibling blocks share a depth, so fieldsets follow the block identity path:
* keep the common prefix open, close the rest, open the new tail. A
* subscreen's blocks nest inside the blocks around its tabbed block.
      lt_block_path = lt_panel_blocks.
      APPEND LINES OF selection_block_path(
        iv_block  = ls_element-block
        it_blocks = it_blocks ) TO lt_block_path.
      lv_common_blocks = 0.
      LOOP AT lt_open_blocks INTO lv_open_block.
        READ TABLE lt_block_path WITH KEY table_line = lv_open_block TRANSPORTING NO FIELDS.
        IF sy-subrc <> 0 OR sy-tabix <> lv_common_blocks + 1.
          EXIT.
        ENDIF.
        lv_common_blocks = lv_common_blocks + 1.
      ENDLOOP.
      lv_block_change = xsdbool( lv_common_blocks < lines( lt_open_blocks )
                              OR lv_common_blocks < lines( lt_block_path ) ).
      lv_body = lv_body && COND string(
        WHEN lv_open_line > 0 AND ( ls_element-line <> lv_open_line OR lv_block_change = abap_true ) THEN `</div>`
        ELSE `` ).
      lv_open_line = COND i(
        WHEN lv_open_line > 0 AND ( ls_element-line <> lv_open_line OR lv_block_change = abap_true ) THEN 0
        ELSE lv_open_line ).
      WHILE lines( lt_open_blocks ) > lv_common_blocks.
        lv_body = lv_body && |</fieldset>|.
        DELETE lt_open_blocks INDEX lines( lt_open_blocks ).
      ENDWHILE.
      WHILE lines( lt_open_blocks ) < lines( lt_block_path ).
        lv_open_block = lt_block_path[ lines( lt_open_blocks ) + 1 ].
        lv_title = it_blocks[ lv_open_block ]-block-title.
* A frame whose fields are all inactive goes with them, as in the GUI. A
* frame without a title has no legend: an empty one would still cut its gap
* into the top border.
        lv_body = lv_body && |<fieldset{ COND string( WHEN NOT line_exists( lt_shown_blocks[ table_line = lv_open_block ] ) THEN ` hidden` ELSE `` ) }>|
                          && COND string( WHEN lv_title IS NOT INITIAL
                                          THEN |<legend>{ zcl_gg_host_html=>escape_text( lv_title ) }</legend>| ).
        APPEND lv_open_block TO lt_open_blocks.
      ENDWHILE.
      lv_body = lv_body && COND string(
        WHEN ls_element-line > 0 AND lv_open_line = 0
          THEN |<div class="gg-selection-line" data-selection-line="{ ls_element-line }">|
        ELSE `` ).
      lv_open_line = COND i(
        WHEN ls_element-line > 0 AND lv_open_line = 0 THEN ls_element-line
        ELSE lv_open_line ).

      CASE ls_element-kind.
        WHEN 'PARAMETER'.
          lv_element_id = zcl_gg_host_html=>identifier(
            iv_scope   = 'selection-field'
            iv_program = CONV string( is_context-program )
            iv_name    = CONV string( ls_element-name ) ).
          DATA(lv_value) = ``.
          CLEAR ls_value.
          READ TABLE it_values INTO ls_value WITH KEY name = ls_element-name.
          IF sy-subrc = 0.
            lv_value = ls_value-value.
          ENDIF.
          CLEAR ls_state.
          READ TABLE it_states INTO ls_state WITH KEY name = ls_element-name.
          IF sy-subrc <> 0.
            CLEAR ls_state.
          ENDIF.
          lv_state_class = zcl_gg_host_html=>state_class(
            iv_disabled = xsdbool( ls_state-enabled = abap_false )
            iv_required = ls_state-obligatory
            iv_readonly = xsdbool( ls_state-input = abap_false ) ).
          lv_field_root_attrs = COND string(
            WHEN ls_state-visible = abap_false OR ls_state-no_display = abap_true
            THEN ` hidden`
            ELSE `` ).
          lv_state_class = lv_state_class && COND string(
            WHEN ls_state-intensified = abap_true THEN ` gg-intensified`
            ELSE `` ).
          lv_message_attrs = field_message_attrs(
            it_messages = it_messages
            iv_name     = CONV string( ls_element-name ) ).
          lv_type_attrs = field_type_attrs(
            is_data_type   = ls_element-data_type
            iv_extra_class = lv_state_class ).
          lv_display_value = selection_value(
            iv_value = lv_value
            iv_type  = ls_element-data_type-typ ).
          lv_external_attrs = external_value_attrs(
            iv_value = lv_value
            iv_type  = ls_element-data_type-typ ).
          lv_state_attrs = state_attrs(
            is_state    = ls_state
            iv_readonly = xsdbool( ls_state-input = abap_false ) ).
          lv_focus_attrs = COND string( WHEN lv_initial_focus = abap_false
            AND ls_state-visible = abap_true
            AND ls_state-enabled = abap_true
            AND ls_state-input = abap_true
            AND ls_state-no_display = abap_false
            THEN ` autofocus` ELSE `` ).
          IF lv_focus_attrs IS NOT INITIAL.
            lv_focus_attrs = ` autofocus`.
            lv_initial_focus = abap_true.
          ENDIF.
          lv_body = lv_body
                    && |<div class="gg-field gg-parameter { lv_state_class }"{ lv_field_root_attrs }><label for="{ zcl_gg_host_html=>escape_attribute( lv_element_id ) }"{ label_attrs( ls_state ) }>|
                    && |{ zcl_gg_host_html=>escape_text( ls_element-text ) }</label><input type="{ COND string( WHEN ls_state-password = abap_true THEN `password` ELSE `text` ) }" |
                    && |id="{ zcl_gg_host_html=>escape_attribute( lv_element_id ) }" name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" |
                    && |data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" value="{ zcl_gg_host_html=>escape_attribute( lv_display_value ) }"{ lv_type_attrs }{ lv_external_attrs }|
                    && |{ lv_focus_attrs }{ COND string( WHEN iv_help_name = ls_element-name AND iv_help_text IS NOT INITIAL THEN ` aria-describedby="gg-help-text"` ELSE `` ) }{ lv_state_attrs }{ lv_message_attrs }>|.
          lv_body = lv_body && value_help_button( iv_name       = CONV string( ls_element-name )
                                                  iv_label      = ls_element-text
                                                  iv_value_help = xsdbool( ls_element-value_help = abap_true OR ls_state-value_help = abap_true ) ).
          lv_body = lv_body && |</div>|.
        WHEN 'CHECKBOX'.
          lv_element_id = zcl_gg_host_html=>identifier( iv_scope   = 'selection-field'
                                                        iv_program = CONV string( is_context-program )
                                                        iv_name    = CONV string( ls_element-name ) ).
          CLEAR: ls_value, ls_state.
          READ TABLE it_values INTO ls_value WITH KEY name = ls_element-name.
          READ TABLE it_states INTO ls_state WITH KEY name = ls_element-name.
          lv_state_class = zcl_gg_host_html=>state_class(
            iv_disabled = xsdbool( ls_state-enabled = abap_false )
            iv_required = ls_state-obligatory ).
          lv_message_attrs = field_message_attrs(
            it_messages = it_messages
            iv_name     = CONV string( ls_element-name ) ).
          lv_body = lv_body
                    && |<div class="gg-field gg-choice { lv_state_class }"{ COND string( WHEN ls_state-visible = abap_false OR ls_state-no_display = abap_true THEN ` hidden` ELSE `` ) }><input type="hidden" |
                    && |name="gg-unchecked-{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" value=""><input class="{ lv_state_class }" type="checkbox" |
                    && |id="{ zcl_gg_host_html=>escape_attribute( lv_element_id ) }" name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" |
                    && |data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" data-selection-ucomm="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-ucomm ) ) }" |
                    && |value="X"{ COND string( WHEN ls_value-value = 'X' OR ls_value-value = '1' THEN ` checked` ELSE `` ) }|
                    && |{ COND string( WHEN ls_state-input = abap_false THEN ` disabled aria-disabled="true"` ELSE `` ) }{ state_attrs( ls_state ) }{ lv_message_attrs }><label |
                    && |for="{ zcl_gg_host_html=>escape_attribute( lv_element_id ) }"{ label_attrs( ls_state ) }>{ zcl_gg_host_html=>escape_text( ls_element-text ) }</label></div>|.
        WHEN 'RADIOBUTTON'.
          lv_element_id = zcl_gg_host_html=>identifier( iv_scope   = 'selection-field'
                                                        iv_program = CONV string( is_context-program )
                                                        iv_name    = CONV string( ls_element-name ) ).
          CLEAR: ls_value, ls_state.
          READ TABLE it_values INTO ls_value WITH KEY name = ls_element-name.
          READ TABLE it_states INTO ls_state WITH KEY name = ls_element-name.
          lv_state_class = zcl_gg_host_html=>state_class(
            iv_disabled = xsdbool( ls_state-enabled = abap_false )
            iv_required = ls_state-obligatory ).
          lv_body = lv_body
                    && |<div class="gg-field gg-choice { lv_state_class }"{ COND string( WHEN ls_state-visible = abap_false OR ls_state-no_display = abap_true THEN ` hidden` ELSE `` ) }><input class="{ lv_state_class }|
                    && |" type="radio" id="{ zcl_gg_host_html=>escape_attribute( lv_element_id ) }" name="gg-radio-{ zcl_gg_host_html=>escape_attribute( CONV string( ls_state-group1 ) ) }" |
                    && |value="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" |
                    && |data-selection-ucomm="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-ucomm ) ) }"{ COND string( WHEN ls_value-value = 'X' OR ls_value-value = '1' THEN ` checked` ELSE `` ) }|
                    && |{ COND string( WHEN ls_state-input = abap_false THEN ` disabled aria-disabled="true"` ELSE `` ) }{ state_attrs( ls_state ) }>|
                    && |<label for="{ zcl_gg_host_html=>escape_attribute( lv_element_id ) }"{ label_attrs( ls_state ) }>{ zcl_gg_host_html=>escape_text( ls_element-text ) }</label></div>|.
        WHEN 'LISTBOX'.
          lv_element_id = zcl_gg_host_html=>identifier( iv_scope   = 'selection-field'
                                                        iv_program = CONV string( is_context-program )
                                                        iv_name    = CONV string( ls_element-name ) ).
          CLEAR: ls_value, ls_state.
          READ TABLE it_values INTO ls_value WITH KEY name = ls_element-name.
          READ TABLE it_states INTO ls_state WITH KEY name = ls_element-name.
          lv_state_class = zcl_gg_host_html=>state_class(
            iv_disabled = xsdbool( ls_state-enabled = abap_false )
            iv_required = ls_state-obligatory ).
          lv_message_attrs = field_message_attrs(
            it_messages = it_messages
            iv_name     = CONV string( ls_element-name ) ).
          lv_body = lv_body
                    && |<div class="gg-field gg-parameter gg-listbox { lv_state_class }"{ COND string( WHEN ls_state-visible = abap_false OR ls_state-no_display = abap_true THEN ` hidden` ELSE `` ) }><label |
                    && |for="{ zcl_gg_host_html=>escape_attribute( lv_element_id ) }"{ label_attrs( ls_state ) }>{ zcl_gg_host_html=>escape_text( ls_element-text ) }</label><select class="{ lv_state_class }" |
                    && |id="{ zcl_gg_host_html=>escape_attribute( lv_element_id ) }" name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" |
                    && |data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-name ) ) }" data-selection-ucomm="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-ucomm ) ) }|
                    && |"{ COND string( WHEN ls_state-input = abap_false THEN ` disabled aria-disabled="true"` ELSE `` ) }{ state_attrs( ls_state ) }{ lv_message_attrs }>|.
          DATA(lt_fixed_values) = ls_state-fixed_values.
          IF lt_fixed_values IS INITIAL.
            lt_fixed_values = ls_element-fixed_values.
          ENDIF.
          lv_body = lv_body && listbox_options( it_fixed_values = lt_fixed_values
                                                iv_value        = ls_value-value ) && |</select></div>|.
        WHEN 'SELECT_OPTION'.
          CLEAR: ls_value, ls_state, ls_range.
          READ TABLE it_values INTO ls_value WITH KEY name = ls_element-name.
          READ TABLE it_states INTO ls_state WITH KEY name = ls_element-name.
          DATA(lv_range_name) = CONV string( ls_element-name ).
          DATA(lv_range_count) = lines( ls_value-ranges ).
          IF lv_range_count = 0.
            lv_range_count = 1.
          ENDIF.
          lv_state_class = zcl_gg_host_html=>state_class(
            iv_disabled = xsdbool( ls_state-enabled = abap_false )
            iv_required = ls_state-obligatory
            iv_readonly = xsdbool( ls_state-input = abap_false ) ).
* A select-option reads as one labelled row, like the parameters around it, so
* its name lines up in the same label column instead of sitting in a framed
* box of its own. Only a multi-row range needs the row numbers.
* LOOP AT SCREEN that makes a select-option inactive hides its whole row.
          lv_body = lv_body
                    && |<div class="gg-field gg-range { lv_state_class }"{ COND string( WHEN ls_state-visible = abap_false OR ls_state-no_display = abap_true THEN ` hidden` ELSE `` ) } role="group" |
                    && |aria-label="{ zcl_gg_host_html=>escape_attribute( ls_element-text ) }"><span class="gg-range-name"{ label_attrs( ls_state ) }>{ zcl_gg_host_html=>escape_text( ls_element-text ) }</span><div |
                    && |class="gg-range-list{ COND string( WHEN lv_range_count > 1 THEN ` gg-range-list--numbered` ELSE `` ) }" data-range-list="{ zcl_gg_host_html=>escape_attribute( lv_range_name ) }">|.
          DO lv_range_count TIMES.
            CLEAR ls_range.
            READ TABLE ls_value-ranges INTO ls_range INDEX sy-index.
            DATA(lv_row_suffix) = COND string( WHEN lv_range_count = 1 THEN `` ELSE |-{ sy-index }| ).
            DATA(lv_low_name) = |{ lv_range_name }{ lv_row_suffix }-LOW|.
            DATA(lv_high_name) = |{ lv_range_name }{ lv_row_suffix }-HIGH|.
            lv_type_attrs = field_type_attrs(
              is_data_type   = ls_element-data_type
              iv_extra_class = |gg-range-input { lv_state_class }| ).
            lv_low_display = selection_value(
              iv_value = ls_range-low
              iv_type  = ls_element-data_type-typ ).
            lv_high_display = selection_value(
              iv_value = ls_range-high
              iv_type  = ls_element-data_type-typ ).
            lv_external_attrs = external_value_attrs(
              iv_value = ls_range-low
              iv_type  = ls_element-data_type-typ ).
            lv_high_external_attrs = external_value_attrs(
              iv_value = ls_range-high
              iv_type  = ls_element-data_type-typ ).
* OBLIGATORY asks for the low value of the first row only, so the high field
* and further rows are not required and carry no required marker.
            lv_state_attrs = state_attrs(
              is_state    = ls_state
              iv_readonly = xsdbool( ls_state-input = abap_false ) ).
            ls_optional_state = ls_state.
            CLEAR ls_optional_state-obligatory.
            lv_optional_state_attrs = state_attrs(
              is_state    = ls_optional_state
              iv_readonly = xsdbool( ls_state-input = abap_false ) ).
            IF sy-index > 1.
              lv_state_attrs = lv_optional_state_attrs.
            ENDIF.
            lv_focus_attrs = COND string(
              WHEN lv_initial_focus = abap_false
                AND ls_state-visible = abap_true
                AND ls_state-enabled = abap_true
                AND ls_state-input = abap_true
                AND ls_state-no_display = abap_false
              THEN ` autofocus` ELSE `` ).
            lv_initial_focus = xsdbool( lv_initial_focus = abap_true
                                        OR lv_focus_attrs IS NOT INITIAL ).
            lv_body = lv_body
                      && |<div class="gg-range-row{ COND string( WHEN ls_element-no_intervals = abap_true THEN ` gg-range-row--single` ELSE `` ) }" data-range-index="{ sy-index }">|
                      && |{ COND string( WHEN lv_range_count > 1 THEN |<span class="gg-range-index" aria-hidden="true">{ sy-index }</span>| ELSE `` ) }<input type="text" |
                      && |id="{ zcl_gg_host_html=>escape_attribute( lv_low_name ) }" name="{ zcl_gg_host_html=>escape_attribute( lv_low_name ) }" value="{ zcl_gg_host_html=>escape_attribute( lv_low_display ) }" |
                      && |aria-label="{ zcl_gg_host_html=>escape_attribute( ls_element-text ) } low"{ lv_type_attrs }{ lv_external_attrs }{ lv_state_attrs }{ lv_focus_attrs }>|.
            IF ls_element-no_intervals = abap_false.
              lv_body = lv_body
                        && |<span class="gg-range-to" aria-hidden="true">to</span><input type="text" id="{ zcl_gg_host_html=>escape_attribute( lv_high_name ) }" |
                        && |name="{ zcl_gg_host_html=>escape_attribute( lv_high_name ) }" value="{ zcl_gg_host_html=>escape_attribute( lv_high_display ) }" |
                        && |aria-label="{ zcl_gg_host_html=>escape_attribute( ls_element-text ) } high"{ lv_type_attrs }{ lv_high_external_attrs }{ lv_optional_state_attrs }>|.
            ENDIF.
            lv_body = lv_body
                      && |<input type="hidden" name="{ zcl_gg_host_html=>escape_attribute( lv_range_name ) }{ lv_row_suffix }-SIGN" value="{ COND string( WHEN ls_range-sign IS INITIAL THEN `I` ELSE ls_range-sign ) }">|
                      && |<input type="hidden" name="{ zcl_gg_host_html=>escape_attribute( lv_range_name ) }{ lv_row_suffix }-OPTION" |
                      && |value="{ COND string( WHEN ls_range-option IS INITIAL THEN `EQ` ELSE ls_range-option ) }">|.
            lv_body = lv_body && range_row_actions(
              iv_name         = lv_range_name
              iv_label        = ls_element-text
              iv_first        = xsdbool( sy-index = 1 )
              iv_no_extension = ls_element-no_extension
              iv_value_help   = ls_element-value_help ).
            lv_body = lv_body && |</div>|.
          ENDDO.
          lv_body = lv_body && `</div></div>`.
          lv_body = lv_body && render_range_editor(
            iv_name         = lv_range_name
            iv_label        = ls_element-text
            it_ranges       = ls_value-ranges
            iv_enabled      = xsdbool( ls_element-no_extension = abap_false )
            iv_no_intervals = ls_element-no_intervals ).
        WHEN 'FUNCTION_KEY'.
          IF ls_element-text IS NOT INITIAL.
            APPEND VALUE #( ucomm = ls_element-ucomm
                            label = zcl_gg_host_icons=>plain_text( ls_element-text ) ) TO ls_functions-icon_bar.
            APPEND ls_element-ucomm TO ls_functions-active_ucomm.
          ENDIF.
        WHEN 'PUSHBUTTON'.
          lv_button_text = ls_element-text.
          CLEAR lv_button_icon.
          lv_confirm_attrs = COND string(
            WHEN ls_element-ucomm = 'SAVE' OR ls_element-ucomm = 'DELETE'
            THEN zcl_gg_host_html=>attribute(
              iv_name  = 'onclick'
              iv_value = `return window.confirm('Continue with this variant action?')` )
            ELSE `` ).
          IF lv_button_text CP '@ICON:*'.
            lv_button_icon = substring(
              val = lv_button_text
              off = 6 ).
            SPLIT lv_button_icon AT space INTO lv_button_icon lv_button_text.
          ENDIF.
          lv_button_body = zcl_gg_host_html=>escape_text( lv_button_text ).
          IF lv_button_icon IS NOT INITIAL.
            lv_button_body = zcl_gg_host_icons=>icon( iv_name = lv_button_icon ) && lv_button_body.
          ENDIF.
          lv_body = lv_body
                    && |<button class="gg-selection-button" type="submit" formnovalidate name="gg_ucomm" value="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_element-ucomm ) ) }"{ lv_confirm_attrs }>|
                    && |{ lv_button_body }</button>|.
        WHEN 'COMMENT'.
          lv_body = lv_body && |<p class="gg-selection-comment">{ zcl_gg_host_html=>escape_text( ls_element-text ) }</p>|.
        WHEN 'ULINE'.
          lv_body = lv_body && |<hr class="gg-selection-uline">|.
        WHEN 'SKIP'.
          lv_body = lv_body && |<div class="gg-selection-skip" data-lines="{ ls_element-length }" aria-hidden="true"></div>|.
        WHEN 'TABBED_BLOCK'.
          IF lv_tab_panel = abap_true AND ls_element-name = ls_active_tab-block.
            lv_body = lv_body && |<div class="gg-tabstrip">| && render_selection_tabs(
              it_tabs  = lt_tabs
              iv_block = CONV #( ls_element-name ) ).
            lv_body = lv_body && |<div class="gg-tab-panel" role="tabpanel" aria-label="{ zcl_gg_host_html=>escape_attribute( zcl_gg_host_icons=>plain_text( ls_active_tab-text ) ) }">|.
            lv_in_panel = abap_true.
            lt_panel_blocks = lt_open_blocks.
          ENDIF.
        WHEN OTHERS.
          CONTINUE.
      ENDCASE.
    ENDLOOP.
    close_tab_panel(
      EXPORTING
        iv_screen       = ``
        iv_tab_screen   = lv_active_tab_screen
      CHANGING
        cv_body         = lv_body
        cv_in_panel     = lv_in_panel
        cv_open_line    = lv_open_line
        ct_open_blocks  = lt_open_blocks
        ct_panel_blocks = lt_panel_blocks ).
    lv_body = lv_body && COND string( WHEN lv_open_line > 0 THEN `</div>` ELSE `` ).
    DO lines( lt_open_blocks ) TIMES.
      lv_body = lv_body && |</fieldset>|.
    ENDDO.
* Execute (ONLI, F8) sits in the workbench icon bar and submits this form by
* its id, see zcl_gg_workbench_utility=>render_iconbar. It skips browser
* validation, as the program-declared pushbuttons above already do, so an
* empty obligatory field is rejected by the program's own selection-screen
* validation with a message rather than by a native browser bubble.
    lv_body = lv_body && render_dynamic_selection( is_selection = is_dynamic_selection ).
    lv_body = lv_body && |</form>|.
    IF it_help_values IS NOT INITIAL.
      lv_body = lv_body && render_value_help(
        iv_name   = iv_help_name
        it_values = it_help_values ).
    ENDIF.
    lv_body = lv_body && |</section></section>|.
    rv_html = zcl_gg_host_html=>document(
      iv_session_id = iv_session_id
      iv_page_id    = iv_page_id
      iv_kind       = zif_gg_host_html_v1=>page_selection
      iv_title      = iv_title
      iv_csp_nonce  = is_context-csp_nonce
      it_messages   = it_messages
      is_status     = ls_functions
* The workbench shell already carries the page title in wb-app-title.
* A second heading inside the screen would duplicate it and give the page two h1 elements.
      iv_body       = lv_body ).
  ENDMETHOD.

  METHOD render_dynamic_selection.
    DATA lv_mode TYPE string.
    DATA lv_field_name TYPE string.
    DATA lv_field_text TYPE string.
    DATA lv_checked TYPE string.
    DATA lv_sign_i TYPE string.
    DATA lv_sign_e TYPE string.
    DATA lv_option_eq TYPE string.
    DATA lv_option_bt TYPE string.

    IF is_selection-open = abap_false.
      RETURN.
    ENDIF.

    lv_mode = COND string(
      WHEN is_selection-as_window = abap_true THEN 'Dialog window'
      ELSE 'Fullscreen dialog' ).
    rv_html = |<section class="gg-free-selection-modal{ COND string( WHEN is_selection-as_window = abap_false THEN ` gg-free-selection-modal--fullscreen` ELSE `` ) }" role="dialog" aria-modal="true" |
              && |aria-labelledby="gg-free-selection-title" data-free-selection="true"><div class="gg-free-selection-panel"><header class="gg-free-selection-header"><h2 id="gg-free-selection-title">|
              && |{ zcl_gg_host_html=>escape_text( COND string( WHEN is_selection-title IS INITIAL THEN `Dynamic selections` ELSE is_selection-title ) ) }</h2><span>{ zcl_gg_host_html=>escape_text( lv_mode ) }</span>|
              && |</header><div class="gg-free-selection-body"><aside class="gg-free-selection-tree" aria-label="Available fields"><h3>Available fields</h3><div role="tree">|.
    LOOP AT is_selection-fields INTO DATA(ls_field).
      lv_field_name = zcl_gg_host_html=>escape_attribute( ls_field-name ).
      lv_field_text = COND string(
        WHEN ls_field-text IS INITIAL THEN |{ ls_field-table_name }-{ ls_field-name }|
        ELSE ls_field-text ).
      lv_checked = COND string( WHEN ls_field-active = abap_true THEN ` checked` ELSE `` ).
      rv_html = rv_html
                && |<label class="gg-free-selection-tree-item" role="treeitem"><input type="checkbox" name="gg-free-{ lv_field_name }-ACTIVE" value="X"{ lv_checked }><span>|
                && |{ zcl_gg_host_html=>escape_text( lv_field_text ) }</span></label>|.
    ENDLOOP.
    rv_html = rv_html && |</div></aside><section class="gg-free-selection-criteria" aria-label="Selection criteria"><h3>Selection criteria</h3>|.
    LOOP AT is_selection-fields INTO ls_field.
      lv_field_name = zcl_gg_host_html=>escape_attribute( ls_field-name ).
      lv_field_text = COND string(
        WHEN ls_field-text IS INITIAL THEN |{ ls_field-table_name }-{ ls_field-name }|
        ELSE ls_field-text ).
      lv_sign_i = COND string( WHEN ls_field-sign = 'I' OR ls_field-sign IS INITIAL THEN ` selected` ELSE `` ).
      lv_sign_e = COND string( WHEN ls_field-sign = 'E' THEN ` selected` ELSE `` ).
      lv_option_eq = COND string( WHEN ls_field-option = 'EQ' OR ls_field-option IS INITIAL THEN ` selected` ELSE `` ).
      lv_option_bt = COND string( WHEN ls_field-option = 'BT' THEN ` selected` ELSE `` ).
      rv_html = rv_html
                && |<div class="gg-free-selection-row"><label for="gg-free-{ lv_field_name }-low">{ zcl_gg_host_html=>escape_text( lv_field_text ) }</label><select name="gg-free-{ lv_field_name }-SIGN" |
                && |aria-label="{ zcl_gg_host_html=>escape_attribute( lv_field_text ) } sign"><option value="I"{ lv_sign_i }>Include</option><option value="E"{ lv_sign_e }>Exclude</option></select><select |
                && |name="gg-free-{ lv_field_name }-OPTION" aria-label="{ zcl_gg_host_html=>escape_attribute( lv_field_text ) } option"><option value="EQ"{ lv_option_eq }>Equals</option><option |
                && |value="BT"{ lv_option_bt }>Between</option></select><input id="gg-free-{ lv_field_name }-low" type="text" name="gg-free-{ lv_field_name }-LOW" |
                && |value="{ zcl_gg_host_html=>escape_attribute( ls_field-low ) }" placeholder="Low"><input type="text" name="gg-free-{ lv_field_name }-HIGH" |
                && |value="{ zcl_gg_host_html=>escape_attribute( ls_field-high ) }" placeholder="High" aria-label="{ zcl_gg_host_html=>escape_attribute( lv_field_text ) } high"></div>|.
    ENDLOOP.
    rv_html = rv_html
              && |</section></div><footer class="gg-free-selection-actions" aria-label="Dynamic selection actions"><button type="submit" formnovalidate name="gg_free_action" value="APPLY">Apply</button><button |
              && |type="submit" formnovalidate name="gg_free_action" value="CANCEL">Cancel</button><button type="submit" formnovalidate name="gg_free_action" value="RESET">Reset selection</button></footer></div>|
              && |</section>|.
  ENDMETHOD.

  METHOD render_dynpro_table.
    DATA lv_table_body TYPE string.
    DATA lv_table_class TYPE string.
    DATA lv_id TYPE string.
    DATA lv_row TYPE i.
    DATA lv_cell_name TYPE string.
    DATA lv_cell_value TYPE string.
    DATA lv_state_class TYPE string.
    DATA lv_cell_attrs TYPE string.
    DATA lv_cell_input_attrs TYPE string.
    DATA lv_cursor_attrs TYPE string.
    DATA lv_type_attrs TYPE string.
    DATA lv_external_attrs TYPE string.
    DATA lv_display_value TYPE string.
    DATA lv_output_class TYPE string.
    DATA ls_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA ls_state TYPE zif_gg_dynpro_types_v1=>ty_state.

    lv_id = zcl_gg_host_html=>identifier(
      iv_scope = 'dynpro-control'
      iv_name  = CONV string( is_control-name ) ).
    lv_table_class = zcl_gg_host_html=>state_class( iv_disabled = xsdbool( is_control-enabled = abap_false ) ).
    lv_table_body = |<table><caption>{ zcl_gg_host_html=>escape_text( CONV string( is_control-name ) ) }</caption><thead><tr>|.
    LOOP AT it_controls INTO DATA(ls_column)
        WHERE screen = is_screen-number AND kind = 'TABLE_COLUMN'
          AND parent = is_control-name.
      lv_table_body = lv_table_body && |<th scope="col" style="width:{ ls_column-column_width }px">{ zcl_gg_host_html=>escape_text( ls_column-column_title ) }</th>|.
    ENDLOOP.
    lv_table_body = lv_table_body && |</tr></thead><tbody>|.
    DATA(lv_top) = nmax( val1 = 1
                         val2 = table_view_value( it_values = it_values
                                                  iv_table  = is_control-name
                                                  iv_field  = 'TOP_LINE' ) ).
    DATA(lv_lines) = table_view_value( it_values = it_values
                                       iv_table  = is_control-name
                                       iv_field  = 'LINES' ).
    lv_row = lv_top.
    WHILE lv_row < lv_top + is_control-visible_rows.
      lv_table_body = lv_table_body && |<tr class="gg-grid-row" data-row="{ lv_row }">|.
      LOOP AT it_controls INTO ls_column
          WHERE screen = is_screen-number AND kind = 'TABLE_COLUMN'
            AND parent = is_control-name.
        CLEAR: lv_cell_value, ls_value, ls_state.
        READ TABLE it_values INTO ls_value
          WITH KEY container = is_control-name
                   name = ls_column-name
                   row = lv_row.
        IF sy-subrc = 0.
          lv_cell_value = ls_value-value.
        ENDIF.
        ls_state = table_cell_state( is_column = ls_column
                                     iv_row    = lv_row
                                     iv_lines  = lv_lines
                                     it_states = it_states ).
        lv_cell_name = |gg-cell-{ is_control-name }-{ ls_column-name }-{ lv_row }|.
        lv_state_class = zcl_gg_host_html=>state_class(
          iv_disabled = xsdbool( ls_state-enabled = abap_false
                                 OR ( ls_column-input = abap_true
                                      AND ls_state-input = abap_false ) )
          iv_required = xsdbool( ls_column-required = abap_true
                                 OR ls_state-required = abap_true OR ls_state-recommended = abap_true )
          iv_readonly = xsdbool( ls_column-input = abap_false
                                 OR ls_state-input = abap_false ) ).
        lv_state_class = lv_state_class && COND string(
          WHEN ls_state-intensified = abap_true THEN ` gg-intensified`
          ELSE `` ).
        lv_cell_attrs = COND string(
          WHEN ls_state-visible = abap_false OR ls_state-no_display = abap_true
            THEN ` hidden` ELSE `` ).
        lv_cell_input_attrs = ``.
        lv_cursor_attrs = ``.
        IF ls_state-enabled = abap_false
            OR ( ls_column-input = abap_true AND ls_state-input = abap_false ).
          lv_cell_input_attrs = ` disabled aria-disabled="true"`.
        ENDIF.
        IF ls_column-required = abap_true OR ls_state-required = abap_true.
          lv_cell_input_attrs = lv_cell_input_attrs && ` required aria-required="true"`.
        ENDIF.
        IF is_cursor-field IS NOT INITIAL
            AND is_cursor-field CS ls_column-name
            AND ( is_cursor-row IS INITIAL OR is_cursor-row = lv_row )
            AND ls_column-input = abap_true
            AND ls_state-visible = abap_true
            AND ls_state-enabled = abap_true
            AND ls_state-input = abap_true.
          lv_cursor_attrs = ` autofocus`.
        ENDIF.
        lv_display_value = zcl_gg_host_html=>format_external_value(
          iv_value = lv_cell_value
          iv_type  = ls_column-data_type-typ ).
        lv_external_attrs = external_value_attrs(
          iv_value = lv_cell_value
          iv_type  = ls_column-data_type-typ ).
        IF ls_column-checkbox = abap_true.
          lv_table_body = lv_table_body
                          && |<td class="gg-grid-cell { lv_state_class }"{ lv_cell_attrs }><input type="hidden" name="{ zcl_gg_host_html=>escape_attribute( lv_cell_name ) }" value=""><input type="checkbox" |
                          && |name="{ zcl_gg_host_html=>escape_attribute( lv_cell_name ) }" |
                          && |aria-label="{ zcl_gg_host_html=>escape_attribute( COND string( WHEN ls_column-column_title IS INITIAL THEN ls_column-name ELSE ls_column-column_title ) ) } row { lv_row }" |
                          && |value="X"{ COND string( WHEN lv_cell_value = 'X' OR lv_cell_value = '1' THEN ` checked` ELSE `` ) }{ lv_cell_input_attrs }></td>|.
        ELSEIF ls_column-input = abap_true.
          lv_type_attrs = dynpro_type_attrs(
            is_data_type   = ls_column-data_type
            iv_extra_class = lv_state_class ).
          lv_table_body = lv_table_body
                          && |<td class="gg-grid-cell { lv_state_class }"{ lv_cell_attrs }><input type="text" name="{ zcl_gg_host_html=>escape_attribute( lv_cell_name ) }" |
                          && |aria-label="{ zcl_gg_host_html=>escape_attribute( COND string( WHEN ls_column-column_title IS INITIAL THEN ls_column-name ELSE ls_column-column_title ) ) } row { lv_row }" |
                          && |value="{ zcl_gg_host_html=>escape_attribute( lv_display_value ) }"{ lv_type_attrs }{ lv_external_attrs }{ lv_cell_input_attrs }{ lv_cursor_attrs }></td>|.
        ELSE.
          lv_output_class = data_type_class(
            iv_type        = ls_column-data_type-typ
            iv_extra_class = lv_state_class ).
          lv_table_body = lv_table_body
                          && |<td class="gg-grid-cell { lv_state_class }"{ lv_cell_attrs }><output class="{ lv_output_class }"{ lv_external_attrs }>{ zcl_gg_host_html=>escape_text( lv_display_value ) }</output></td>|.
        ENDIF.
      ENDLOOP.
      lv_table_body = lv_table_body && |</tr>|.
      lv_row = lv_row + 1.
    ENDWHILE.
    lv_table_body = lv_table_body && |</tbody></table>| && render_table_scroll( is_control = is_control
                                                                                iv_top     = lv_top
                                                                                iv_lines   = lv_lines ).
    rv_html = |<section class="gg-dynpro-control { lv_table_class }" style="{ iv_style }" data-table-control="{ zcl_gg_host_html=>escape_attribute( lv_id ) }" |
              && |data-selection-mode="{ zcl_gg_host_html=>escape_attribute( is_control-selection_mode ) }" data-hscroll="{ COND string( WHEN is_control-with_hscroll = abap_true THEN `true` ELSE `false` ) }" |
              && |data-vscroll="{ COND string( WHEN is_control-with_vscroll = abap_true THEN `true` ELSE `false` ) }">{ lv_table_body }</section>|.
  ENDMETHOD.

  METHOD render_dynpro.
    DATA lv_body TYPE string.
    DATA lv_page_class TYPE string.
    DATA lv_height TYPE i.
    DATA lv_header_height TYPE i.
    DATA lv_render_height TYPE i.
    DATA lv_title TYPE string.
    DATA ls_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA ls_state TYPE zif_gg_dynpro_types_v1=>ty_state.
    DATA lv_row TYPE i.
    DATA lv_table_body TYPE string.
    DATA lv_cell_name TYPE string.
    DATA lv_cell_value TYPE string.
    DATA lv_top TYPE i.
    DATA lv_help_html TYPE string.
    DATA lv_tab_index TYPE i.
    DATA lv_state_class TYPE string.
    DATA lv_type_attrs TYPE string.
    DATA lv_external_attrs TYPE string.
    DATA lv_display_value TYPE string.
    DATA lv_output_class TYPE string.
    DATA lv_output_icon TYPE string.
    DATA lv_output_text TYPE string.
    DATA ls_cell_state TYPE zif_gg_dynpro_types_v1=>ty_state.
    DATA lv_cell_attrs TYPE string.
    DATA lv_cell_input_attrs TYPE string.
    DATA lv_left TYPE i.
    DATA lv_active_tab TYPE string.
    DATA lv_tab_selected TYPE abap_bool.
    DATA lv_tab_text TYPE string.
    DATA ls_subscreen_area TYPE zcl_gg_host_dynpro_builder=>ty_control_record.
    DATA ls_tab_state TYPE zif_gg_dynpro_types_v1=>ty_state.
    DATA ls_tab_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA ls_active_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA lv_modal_style TYPE string.
    DATA lv_context_menu TYPE string.

    lv_title = is_screen-title.
    IF iv_title IS NOT INITIAL.
      lv_title = iv_title.
    ENDIF.

    DATA(lv_modal) = xsdbool( is_screen-modal = abap_true OR is_modal_position IS NOT INITIAL ).
* ENDING AT sets the size of the window; without it the screen does.
    lv_height = COND #( WHEN is_modal_position-end_row > 0
                        THEN ( is_modal_position-end_row - is_modal_position-start_row + 1 ) * 26
                        ELSE is_screen-height ).
    IF lv_height <= 0.
      lv_height = 240.
    ENDIF.
    lv_header_height = 0.
    lv_render_height = lv_height + lv_header_height.
    dynpro_geometry(
      EXPORTING
        iv_height        = lv_height
        iv_header_height = lv_header_height
        is_screen        = is_screen
        it_controls      = it_controls
      CHANGING
        cv_render_height = lv_render_height ).
    dynpro_frame(
      EXPORTING
        is_screen         = is_screen
        iv_modal          = lv_modal
        is_modal_position = is_modal_position
        iv_render_height  = lv_render_height
        iv_controls_html  = iv_controls_html
        it_controls       = it_controls
      IMPORTING
        ev_style          = lv_modal_style
        ev_page_class     = lv_page_class ).
    lv_body = |<section class="gg-page gg-page--dynpro{ lv_page_class }" aria-label="Dynpro page">|.
    IF iv_help_text IS NOT INITIAL.
      lv_body = lv_body && |<section class="gg-instruction-region" aria-label="Instructions"><aside class="gg-message gg-info" role="status">{ zcl_gg_host_html=>escape_text( iv_help_text ) }</aside></section>|.
    ENDIF.
    lv_body = lv_body
              && |<section class="gg-work-area" aria-label="Dynpro work area">|
              && |{ COND string( WHEN lv_modal = abap_true THEN dynpro_window( iv_title          = lv_title
                                                                               is_modal_position = is_modal_position ) ) }|
              && |<section class="gg-dynpro" aria-label="Dynpro { zcl_gg_host_html=>escape_text( lv_title ) }" |
              && |data-screen="{ is_screen-number }" data-modal="{ COND string( WHEN lv_modal = abap_true THEN `true` ELSE `false` ) }" |
              && |data-cursor-field="{ zcl_gg_host_html=>escape_attribute( CONV string( is_cursor-field ) ) }" data-cursor-row="{ is_cursor-row }" style="{ lv_modal_style }">|.
    IF it_help_values IS NOT INITIAL.
      lv_body = lv_body && render_value_help(
        iv_name   = iv_help_name
        it_values = it_help_values
        iv_filter = xsdbool( line_exists( it_controls[ screen      = is_screen-number
                                                       name        = iv_help_name
                                                       filter_help = abap_true ] ) ) ).
    ENDIF.
    lv_body = lv_body
              && |<form method="post" action="{ zcl_gg_host_html=>url( `/dispatch` ) }" id="gg-dynpro-form">|
              && |<input type="hidden" name="session_id" value="{ zcl_gg_host_html=>escape_attribute( iv_session_id ) }"><input type="hidden" name="page_id" |
              && |value="{ zcl_gg_host_html=>escape_attribute( iv_page_id ) }"><input type="hidden" name="action" value="SUBMIT">|.
    LOOP AT it_values INTO ls_active_value
        WHERE container = `` AND row = 0.
      IF ls_active_value-name NP '*-ACTIVETAB'
          AND ls_active_value-name <> 'GV_SUBSCREEN'
          AND NOT line_exists( it_controls[ screen = is_screen-number
                                             kind = 'SUBSCREEN_AREA'
                                             subscreen_field = ls_active_value-name ] ).
        CONTINUE.
      ENDIF.
      lv_body = lv_body
                && |<input type="hidden" name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_active_value-name ) ) }" data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_active_value-name ) ) }|
                && |" value="{ zcl_gg_host_html=>escape_attribute( ls_active_value-value ) }">|.
    ENDLOOP.
    IF is_popup-kind IS NOT INITIAL.
      lv_body = lv_body && render_dynpro_popup( is_popup ).
    ENDIF.
    LOOP AT it_controls INTO DATA(ls_tabstrip)
        WHERE screen = is_screen-number AND kind = 'TABSTRIP'.
      READ TABLE it_values INTO ls_tab_value
        WITH KEY container = ``
                 name = |{ ls_tabstrip-name }-ACTIVETAB|
                 row = 0.
      IF sy-subrc = 0.
        lv_active_tab = ls_tab_value-value.
      ENDIF.
      READ TABLE it_controls INTO DATA(ls_active_tab)
        WITH KEY screen = is_screen-number
                 kind = 'TAB'
                 parent = ls_tabstrip-name
                 ucomm = lv_active_tab.
      IF sy-subrc <> 0.
        READ TABLE it_controls INTO ls_active_tab
          WITH KEY screen = is_screen-number
                   kind = 'TAB'
                   parent = ls_tabstrip-name.
      ENDIF.
      IF sy-subrc = 0.
        lv_active_tab = ls_active_tab-ucomm.
      ENDIF.
      EXIT.
    ENDLOOP.
    lv_body = lv_body && render_dynpro_controls(
      is_screen        = is_screen
      iv_header_height = lv_header_height
      iv_active_tab    = lv_active_tab
      is_cursor        = is_cursor
      iv_place_cursor  = xsdbool( is_popup-kind IS INITIAL AND iv_dialogs_html IS INITIAL
                                  AND NOT line_exists( it_messages[ dialog = abap_true ] )
                                  AND has_field_message( it_messages ) = abap_false )
      is_context       = is_context
      it_controls      = it_controls
      it_values        = it_values
      it_states        = it_states
      it_messages      = it_messages
      iv_controls_html = iv_controls_html ).
    IF iv_controls_html IS NOT INITIAL
        AND NOT line_exists( it_controls[ kind = 'CUSTOM_CONTROL' ] ).
      lv_body = lv_body && iv_controls_html.
    ENDIF.
    lv_body = lv_body && iv_dialogs_html && render_downloads( it_downloads ).
    LOOP AT it_controls TRANSPORTING NO FIELDS
        WHERE screen = is_screen-number
          AND ( resizing-vertical = abap_true OR resizing-horizontal = abap_true ).
      lv_body = lv_body && resizing_script(
        iv_width = dynpro_design_width(
                     is_screen   = is_screen
                     it_controls = it_controls ) ).
      EXIT.
    ENDLOOP.
    IF io_menu IS BOUND AND iv_menu_field IS NOT INITIAL.
      lv_context_menu = render_context_menu(
        io_menu  = io_menu
        iv_field = iv_menu_field ).
      lv_body = lv_body
                && lv_context_menu
                && '<script>(function(){var menu=document.querySelector(".gg-context-menu");if(!menu){return;}var close=function(){menu.hidden=true;};document.addEventListener("contextmenu",'
                && 'function(event){var field=event.target.closest?event.target.closest("[data-context-menu=true]"):null;if(!field){return;}event.preventDefault();menu.hidden=false;menu.style.left=event.clientX+"px";'
                && 'menu.style.top=event.clientY+"px";var first=menu.querySelector("button:not(:disabled)");if(first){first.focus();}});document.addEventListener("click",function(event){if(!menu.contains(event.target)){'
                && 'close();}});document.addEventListener("keydown",function(event){if(event.key==="Escape"&&!menu.hidden){event.preventDefault();close();}});}());</script>'.
    ENDIF.
    lv_body = lv_body && |</form></section>{ COND string( WHEN lv_modal = abap_true THEN `</div>` ) }</section></section>|.
    rv_html = zcl_gg_host_html=>document(
      iv_session_id = iv_session_id
      iv_page_id    = iv_page_id
      iv_kind       = zif_gg_host_html_v1=>page_dynpro
      iv_title      = lv_title
      iv_csp_nonce  = is_context-csp_nonce
      is_status     = is_status
      it_messages   = it_messages
      iv_body       = lv_body ).
  ENDMETHOD.

  METHOD render_context_menu.
    IF io_menu IS NOT BOUND OR iv_field IS INITIAL.
      RETURN.
    ENDIF.
    rv_html = |<div class="gg-context-menu" data-context-menu-for="{ zcl_gg_host_html=>escape_attribute( iv_field ) }" role="menu" hidden><ul class="gg-context-menu-list" role="none">|
              && |{ render_context_menu_items( zcl_gg_context_menu_state=>get_items( io_menu = io_menu ) ) }</ul></div>|.
  ENDMETHOD.

  METHOD render_context_menu_items.
    DATA lv_state TYPE string.

    LOOP AT it_items INTO DATA(ls_item).
      IF ls_item-hidden = abap_true.
        CONTINUE.
      ENDIF.
      IF ls_item-separator = abap_true.
        rv_html = rv_html && '<li class="gg-context-menu-separator" role="separator"></li>'.
        CONTINUE.
      ENDIF.
      IF ls_item-submenu IS BOUND.
        rv_html = rv_html
                  && |<li class="gg-context-menu-group" role="none"><span class="gg-context-menu-group-label">{ zcl_gg_host_html=>escape_text( ls_item-text ) }</span><ul class="gg-context-menu-list" role="none">|
                  && |{ render_context_menu_items( zcl_gg_context_menu_state=>get_items( io_menu = ls_item-submenu ) ) }</ul></li>|.
        CONTINUE.
      ENDIF.
      lv_state = COND string( WHEN ls_item-disabled = abap_true THEN ` disabled` ELSE `` ).
      rv_html = rv_html
                && |<li role="none"><button class="gg-context-menu-item" type="submit" name="gg_ucomm" value="{ zcl_gg_host_html=>escape_attribute( ls_item-fcode ) }" role="menuitem" formnovalidate{ lv_state }>|
                && |{ zcl_gg_host_html=>escape_text( ls_item-text ) }</button></li>|.
    ENDLOOP.
  ENDMETHOD.

  METHOD table_cell_state.
    READ TABLE it_states INTO rs_state
      WITH KEY container = is_column-parent
               name = COND #( WHEN is_column-state_name IS INITIAL
                              THEN is_column-name
                              ELSE is_column-state_name )
               row = iv_row.
    IF sy-subrc <> 0.
      rs_state-enabled = abap_true.
      rs_state-visible = abap_true.
      rs_state-input = xsdbool( is_column-input = abap_true AND iv_row <= iv_lines ).
    ENDIF.
  ENDMETHOD.

  METHOD first_input.
    IF is_state-visible = abap_false OR is_state-no_display = abap_true OR is_state-enabled = abap_false.
      RETURN.
    ENDIF.
    CASE is_control-kind.
      WHEN 'INPUT' OR 'CHECKBOX' OR 'RADIOBUTTON' OR 'LISTBOX'.
        IF is_control-enabled = abap_true AND ( is_control-kind <> 'INPUT'
            OR is_control-input = abap_true AND is_state-input = abap_true ).
          rs_cursor-field = is_control-name.
        ENDIF.
      WHEN 'TABLE_CONTROL'.
        DATA(lv_row) = nmax( val1 = 1
                             val2 = table_view_value( it_values = it_values
                                                      iv_table  = is_control-name
                                                      iv_field  = 'TOP_LINE' ) ).
        LOOP AT it_controls INTO DATA(ls_column)
            WHERE screen = is_control-screen AND kind = 'TABLE_COLUMN'
              AND parent = is_control-name AND input = abap_true.
          DATA(ls_cell) = table_cell_state( is_column = ls_column
                                            iv_row    = lv_row
                                            iv_lines  = table_view_value( it_values = it_values
                                                                          iv_table  = is_control-name
                                                                          iv_field  = 'LINES' )
                                            it_states = it_states ).
          IF ls_cell-visible = abap_true AND ls_cell-no_display = abap_false
              AND ls_cell-enabled = abap_true AND ls_cell-input = abap_true.
            rs_cursor = VALUE #( field = ls_column-name
                                 row   = lv_row ).
            RETURN.
          ENDIF.
        ENDLOOP.
    ENDCASE.
  ENDMETHOD.

  METHOD has_field_message.
    LOOP AT it_messages TRANSPORTING NO FIELDS WHERE field IS NOT INITIAL.
      rv_found = abap_true.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD render_dynpro_controls.
    DATA lv_top TYPE i.
    DATA lv_left TYPE i.
    DATA lv_area_screen TYPE zif_gg_dynpro_types_v1=>ty_screen_number.
    DATA lv_active_subscreen TYPE zif_gg_dynpro_types_v1=>ty_screen_number.
    DATA ls_active_tab TYPE zcl_gg_host_dynpro_builder=>ty_control_record.
    DATA ls_active_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA ls_subscreen_area TYPE zcl_gg_host_dynpro_builder=>ty_control_record.
    DATA ls_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA ls_state TYPE zif_gg_dynpro_types_v1=>ty_state.
    DATA lv_style TYPE string.
    DATA lv_id TYPE string.
    DATA lv_attrs TYPE string.
    DATA lv_state_class TYPE string.
    DATA lv_label_column TYPE i.
    DATA lv_design_width TYPE i.

    DATA(ls_cursor) = is_cursor.

    lv_design_width = dynpro_design_width(
      is_screen   = is_screen
      it_controls = it_controls ).
    IF iv_active_tab IS NOT INITIAL.
      READ TABLE it_controls INTO ls_active_tab
        WITH KEY screen = is_screen-number
                 kind = 'TAB'
                 ucomm = iv_active_tab.
      IF sy-subrc = 0.
        lv_active_subscreen = ls_active_tab-subscreen.
      ENDIF.
      IF lv_active_subscreen IS INITIAL OR lv_active_subscreen = '0000'.
        READ TABLE it_values INTO ls_active_value
          WITH KEY container = `` name = 'GV_SUBSCREEN' row = 0.
        IF sy-subrc = 0.
          lv_active_subscreen = ls_active_value-value.
        ENDIF.
      ENDIF.
    ENDIF.

    LOOP AT it_controls INTO DATA(ls_control).
      IF ls_control-screen <> is_screen-number.
        CLEAR ls_subscreen_area.
        LOOP AT it_controls INTO DATA(ls_area)
            WHERE screen = is_screen-number AND kind = 'SUBSCREEN_AREA'.
          lv_area_screen = subscreen_for_area(
            is_area   = ls_area
            it_values = it_values ).
          IF lv_area_screen = ls_control-screen.
            ls_subscreen_area = ls_area.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF ls_subscreen_area-name IS INITIAL.
          CONTINUE.
        ENDIF.
        IF lv_active_subscreen IS NOT INITIAL
            AND lv_area_screen <> lv_active_subscreen.
          CONTINUE.
        ENDIF.
        lv_top = ls_subscreen_area-position-row + ls_control-position-row + iv_header_height.
        lv_left = ls_subscreen_area-position-column + ls_control-position-column.
      ELSE.
        IF ls_control-kind = 'SUBSCREEN_AREA'
            AND lv_active_subscreen IS NOT INITIAL.
          lv_area_screen = subscreen_for_area(
            is_area   = ls_control
            it_values = it_values ).
          IF lv_area_screen <> lv_active_subscreen.
            CONTINUE.
          ENDIF.
        ENDIF.
        lv_top = ls_control-position-row + iv_header_height.
        lv_left = ls_control-position-column.
      ENDIF.
      CLEAR: ls_value, ls_state.
      READ TABLE it_values INTO ls_value
        WITH KEY container = `` name = ls_control-name row = 0.
      READ TABLE it_states INTO ls_state
        WITH KEY container = `` name = ls_control-name row = 0.
      lv_style = dynpro_control_style(
        is_screen       = is_screen
        is_control      = ls_control
        iv_left         = lv_left
        iv_top          = lv_top
        iv_design_width = lv_design_width ).
      lv_id = zcl_gg_host_html=>identifier(
        iv_scope   = 'dynpro-control'
        iv_program = CONV string( is_context-program )
        iv_name    = CONV string( ls_control-name ) ).
      lv_attrs = dynpro_attrs(
        is_state    = ls_state
        iv_readonly = xsdbool( ls_control-kind = 'INPUT'
                                AND ( ls_control-input = abap_false
                                      OR ls_state-input = abap_false ) ) ).
      IF ls_cursor IS INITIAL AND iv_place_cursor = abap_true.
        ls_cursor = first_input( is_control  = ls_control
                                 is_state    = ls_state
                                 it_controls = it_controls
                                 it_values   = it_values
                                 it_states   = it_states ).
      ENDIF.
      lv_state_class = zcl_gg_host_html=>state_class(
        iv_focused  = xsdbool( ls_cursor-field = ls_control-name )
        iv_disabled = xsdbool( ls_control-enabled = abap_false
                               OR ls_state-enabled = abap_false )
        iv_required = xsdbool( ls_control-required = abap_true
                               OR ls_state-required = abap_true OR ls_state-recommended = abap_true )
        iv_readonly = xsdbool( ( ls_control-kind = 'INPUT'
                                 OR ls_control-kind = 'TABLE_COLUMN' )
                               AND ( ls_control-input = abap_false
                                     OR ls_state-input = abap_false ) ) ).
      IF ls_cursor-field = ls_control-name.
        lv_attrs = lv_attrs && ` autofocus`.
      ENDIF.
      IF ls_control-kind = 'INPUT' AND ls_control-text IS INITIAL.

        CLEAR lv_label_column.
        LOOP AT it_controls INTO DATA(ls_label) WHERE screen = ls_control-screen AND kind = 'TEXT'.
          IF ls_label-position-row = ls_control-position-row
              AND ls_label-position-column < ls_control-position-column
              AND ls_label-position-column >= lv_label_column.
            ls_control-text = ls_label-text.
            lv_label_column = ls_label-position-column.
          ENDIF.
        ENDLOOP.
      ENDIF.
      rv_html = rv_html && render_dynpro_control(
        is_screen        = is_screen
        is_control       = ls_control
        is_value         = ls_value
        is_state         = ls_state
        iv_style         = lv_style
        iv_id            = lv_id
        iv_attrs         = lv_attrs
        iv_state_class   = lv_state_class
        iv_active_tab    = iv_active_tab
        is_cursor        = ls_cursor
        it_controls      = it_controls
        it_values        = it_values
        it_states        = it_states
        it_messages      = it_messages
        iv_controls_html = iv_controls_html ).
    ENDLOOP.
  ENDMETHOD.

  METHOD render_dynpro_control.
    DATA lv_help_html TYPE string.
    DATA lv_type_attrs TYPE string.
    DATA lv_external_attrs TYPE string.
    DATA lv_display_value TYPE string.
    DATA lv_output_class TYPE string.
    DATA lv_output_icon TYPE string.
    DATA lv_output_text TYPE string.
    DATA lv_tab_index TYPE i.
    DATA lv_tab_text TYPE string.
    DATA lv_tab_selected TYPE abap_bool.
    DATA ls_tab_state TYPE zif_gg_dynpro_types_v1=>ty_state.
    DATA ls_tab_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA ls_active_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA lv_field_attrs TYPE string.

    CASE is_control-kind.
      WHEN 'TAB'.
        RETURN.
      WHEN 'TABLE_COLUMN'.
        RETURN.
      WHEN 'INPUT'.
        lv_help_html = value_help_button( iv_name       = CONV string( is_control-name )
                                          iv_label      = CONV string( is_control-name )
                                          iv_value_help = is_control-value_help ).
        lv_type_attrs = dynpro_type_attrs(
          is_data_type   = is_control-data_type
          iv_extra_class = iv_state_class ).
        lv_display_value = zcl_gg_host_html=>format_external_value(
          iv_value = is_value-value
          iv_type  = is_control-data_type-typ ).
        lv_external_attrs = external_value_attrs(
          iv_value = is_value-value
          iv_type  = is_control-data_type-typ ).
        lv_field_attrs = field_message_attrs( it_messages = it_messages
                                              iv_name     = CONV string( is_control-name ) ).
        rv_html = |<span class="gg-dynpro-control gg-dynpro-field { iv_state_class }" style="{ iv_style }"><label for="{ zcl_gg_host_html=>escape_attribute( iv_id ) }"><span class="gg-visually-hidden">|
                  && |{ zcl_gg_host_html=>escape_text( COND string( WHEN is_control-text IS INITIAL THEN is_control-name ELSE is_control-text ) ) }</span><input id="{ zcl_gg_host_html=>escape_attribute( iv_id ) }" |
                  && |name="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }" data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }|
                  && |"{ COND string( WHEN is_control-context_menu = abap_true THEN ` data-context-menu="true"` ELSE `` ) }|
                  && |{ COND string( WHEN is_control-paired_radio IS NOT INITIAL
                                    THEN | data-paired-radio="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-paired_radio ) ) }"| ) }|
                  && | value="{ zcl_gg_host_html=>escape_attribute( lv_display_value ) }|
                  && |"{ COND string( WHEN is_control-password = abap_true THEN ` type="password"` ELSE ` type="text"` ) }{ lv_type_attrs }{ lv_external_attrs }{ iv_attrs }{ lv_field_attrs }></label>{ lv_help_html }|
                  && |</span>|.
      WHEN 'OUTPUT'.
        lv_output_class = data_type_class(
          iv_type        = is_control-data_type-typ
          iv_extra_class = iv_state_class ).
        lv_display_value = zcl_gg_host_html=>format_external_value(
          iv_value = is_value-value
          iv_type  = is_control-data_type-typ ).
        lv_external_attrs = external_value_attrs(
          iv_value = is_value-value
          iv_type  = is_control-data_type-typ ).
        IF lv_display_value CP '@ICON:*'.
          lv_output_icon = substring(
            val = lv_display_value
            off = 6 ).
          SPLIT lv_output_icon AT space INTO lv_output_icon lv_output_text.
          rv_html = |<output class="gg-dynpro-control { lv_output_class }" style="{ iv_style }" id="{ zcl_gg_host_html=>escape_attribute( iv_id ) }" aria-readonly="true"{ lv_external_attrs }>|
                    && |{ zcl_gg_host_icons=>icon( iv_name = |icon_{ lv_output_icon }| ) }{ zcl_gg_host_html=>escape_text( lv_output_text ) }</output>|.
        ELSE.
          rv_html = |<output class="gg-dynpro-control { lv_output_class }" style="{ iv_style }" id="{ zcl_gg_host_html=>escape_attribute( iv_id ) }" aria-readonly="true"{ lv_external_attrs }>|
                    && |{ zcl_gg_host_html=>escape_text( lv_display_value ) }</output>|.
        ENDIF.
      WHEN 'TEXT'.
* An invisible label takes its place with it.
        rv_html = COND string( WHEN is_state-visible = abap_false OR is_state-no_display = abap_true
                               THEN ``
                               ELSE |<span class="gg-dynpro-control { iv_state_class }" style="{ iv_style }">{ zcl_gg_host_html=>escape_text( is_control-text ) }</span>| ).
      WHEN 'PUSHBUTTON'.
        rv_html = |<button class="gg-dynpro-control { iv_state_class }" style="{ iv_style }" type="submit" name="gg_ucomm" value="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-ucomm ) ) }|
                  && |"{ COND string( WHEN is_control-ucomm = 'EXECUTE' THEN ` data-key="F8" aria-keyshortcuts="F8"` ELSE `` ) }{ iv_attrs }><span>{ zcl_gg_host_html=>escape_text( is_control-text ) }|
                  && |</span></button>|.
      WHEN 'CHECKBOX'.
        rv_html = |<label class="gg-dynpro-control { iv_state_class }" style="{ iv_style }"><input type="hidden" name="gg-unchecked-{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }" value="">|
                  && |<input class="{ iv_state_class }" type="checkbox" name="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }" |
                  && |data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }" value="X"{ COND string( WHEN is_value-value = 'X' OR is_value-value = '1' THEN ` checked` ELSE `` ) }|
                  && |{ ucomm_attr( is_control-ucomm ) }{ iv_attrs }><span>{ zcl_gg_host_html=>escape_text( is_control-text ) }</span></label>|.
      WHEN 'RADIOBUTTON'.
        rv_html = |<label class="gg-dynpro-control { iv_state_class }" style="{ iv_style }"><input class="{ iv_state_class }" type="radio" |
                  && |name="gg-radio-{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-group ) ) }" data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }" |
                  && |value="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }"{ COND string( WHEN is_value-value = 'X' OR is_value-value = '1' THEN ` checked` ELSE `` ) }|
                  && |{ ucomm_attr( is_control-ucomm ) }{ iv_attrs }><span>{ zcl_gg_host_html=>escape_text( is_control-text ) }</span></label>|.
      WHEN 'LISTBOX'.
        rv_html = |<select class="gg-dynpro-control { iv_state_class }" style="{ iv_style }" id="{ zcl_gg_host_html=>escape_attribute( iv_id ) }" |
                  && |name="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }" data-abap-name="{ zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }|
                  && |"{ ucomm_attr( is_control-ucomm ) }{ iv_attrs }>|.
        rv_html = rv_html && listbox_options( it_fixed_values = CORRESPONDING #( is_control-fixed_values )
                                              iv_value        = is_value-value ) && |</select>|.
      WHEN 'BOX'.
        rv_html = |<fieldset class="gg-dynpro-control { iv_state_class }" style="{ iv_style }"><legend>{ zcl_gg_host_html=>escape_text( is_control-text ) }</legend></fieldset>|.
      WHEN 'TABSTRIP'.
        rv_html = |<div class="gg-dynpro-control { iv_state_class }" style="{ iv_style }" role="tablist" aria-label="{ zcl_gg_host_html=>escape_text( CONV string( is_control-name ) ) }">|.
        LOOP AT it_controls INTO DATA(ls_tab)
            WHERE screen = is_screen-number AND kind = 'TAB'
              AND parent = is_control-name.
          READ TABLE it_states INTO ls_tab_state
            WITH KEY container = `` name = ls_tab-name row = 0.
          IF ( ls_tab_state-visible = abap_false OR ls_tab_state-no_display = abap_true )
              AND ( is_screen-number <> '0100'
                OR ls_tab-name <> 'GV_TAB3_TITLE' ).
            CONTINUE.
          ENDIF.
          IF is_screen-number = '0100' AND ls_tab-name = 'GV_TAB3_TITLE'.
            READ TABLE it_values INTO ls_active_value
              WITH KEY container = `` name = 'GV_SHOW_ADVANCED' row = 0.
            IF sy-subrc = 0
                AND ls_active_value-value <> 'X'
                AND ls_active_value-value <> '1'.
              CONTINUE.
            ENDIF.
          ENDIF.
          lv_tab_index = lv_tab_index + 1.
          lv_tab_selected = xsdbool( ls_tab-ucomm = iv_active_tab
            OR ( iv_active_tab IS INITIAL AND lv_tab_index = 1 ) ).
          lv_tab_text = ls_tab-text.
          READ TABLE it_values INTO ls_tab_value
            WITH KEY container = `` name = ls_tab-name row = 0.
          IF sy-subrc = 0 AND ls_tab_value-value IS NOT INITIAL.
            lv_tab_text = ls_tab_value-value.
          ENDIF.
          rv_html = rv_html
                    && |<button class="{ zcl_gg_host_html=>state_class( iv_selected = lv_tab_selected ) }" type="submit" role="tab" name="gg_action" value="|
                    && |TAB:{ zcl_gg_host_html=>escape_attribute( CONV string( ls_tab-name ) ) }|
                    && `|`
                    && |{ zcl_gg_host_html=>escape_attribute( CONV string( ls_tab-ucomm ) ) }" aria-selected="{ COND string( WHEN lv_tab_selected = abap_true THEN `true` ELSE `false` ) }" |
                    && |data-target-screen="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_tab-subscreen ) ) }">{ zcl_gg_host_html=>escape_text( lv_tab_text ) }</button>|.
        ENDLOOP.
        rv_html = rv_html && |</div>|.
      WHEN 'SUBSCREEN_AREA'.
        rv_html = |<section class="gg-dynpro-control { iv_state_class }" style="{ iv_style }" data-subscreen-area="{ zcl_gg_host_html=>escape_attribute( iv_id ) }" role="region" aria-label="Subscreen area |
                  && |{ zcl_gg_host_html=>escape_text( CONV string( is_control-name ) ) }"></section>|.
      WHEN 'TABLE_CONTROL'.
        rv_html = render_dynpro_table(
          is_screen   = is_screen
          is_control  = is_control
          iv_style    = iv_style
          is_cursor   = is_cursor
          it_controls = it_controls
          it_values   = it_values
          it_states   = it_states ).
      WHEN 'CUSTOM_CONTROL'.
        rv_html = |<div class="gg-dynpro-control { iv_state_class }" style="{ iv_style }" data-custom-control="{ zcl_gg_host_html=>escape_attribute( iv_id ) }"|
                  && resizing_attrs( is_resizing     = is_control-resizing
                                     iv_design_width = is_control-position-width )
                  && | role="region" aria-label="Custom control { zcl_gg_host_html=>escape_text( CONV string( is_control-name ) ) }">{ iv_controls_html }</div>|.
      WHEN OTHERS.
        rv_html = |<div class="gg-dynpro-control { iv_state_class }" style="{ iv_style }">{ zcl_gg_host_html=>escape_text( is_control-text ) }</div>|.
    ENDCASE.
  ENDMETHOD.

  METHOD subscreen_for_area.
    DATA ls_value TYPE zif_gg_dynpro_types_v1=>ty_value.

    rv_screen = is_area-subscreen.
    IF rv_screen IS INITIAL AND is_area-subscreen_field IS NOT INITIAL.
      READ TABLE it_values INTO ls_value
        WITH KEY container = ``
                 name = is_area-subscreen_field
                 row = 0.
      IF sy-subrc = 0.
        rv_screen = ls_value-value.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD resizing_attrs.
    IF is_resizing-vertical = abap_true.
      rv_attrs = rv_attrs && | data-resize-vertical="true"|.
      IF is_resizing-min_height > 0.
        rv_attrs = rv_attrs && | data-min-height="{ is_resizing-min_height }"|.
      ENDIF.
    ENDIF.
    IF is_resizing-horizontal = abap_true.
      rv_attrs = rv_attrs && | data-resize-horizontal="true"|.
      IF is_resizing-min_width > 0.
        rv_attrs = rv_attrs && | data-min-width="{ is_resizing-min_width }"|.
      ENDIF.
* The style gives the control the width of the window, see render_dynpro_controls,
* so the width it was painted with is kept here for resizing_script.
      IF iv_design_width > 0.
        rv_attrs = rv_attrs && | data-design-width="{ iv_design_width }"|.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD dynpro_control_style.
    DATA lv_margin TYPE i.
    DATA lv_min_width TYPE i.

    rv_style = |left:{ iv_left }px;top:{ iv_top }px;|.
    IF is_control-kind = 'CUSTOM_CONTROL'
        AND is_control-screen = is_screen-number
        AND is_control-resizing-horizontal = abap_true
        AND is_screen-modal = abap_false
        AND is_control-position-width > 0.
* A control that resizes horizontally keeps the margins it was painted with to
* both edges of the screen, not its width: on a screen painted 255 columns
* wide, wider than most windows, it takes the width the window has. The
* style does that by itself, before and without resizing_script, down to the
* minimum width, or the painted width for a control without one.
      lv_margin = iv_design_width - iv_left - is_control-position-width.
      IF lv_margin < 0.
        lv_margin = 0.
      ENDIF.
      lv_min_width = is_control-resizing-min_width.
      IF lv_min_width <= 0.
        lv_min_width = is_control-position-width.
      ENDIF.
      rv_style = rv_style && |width:calc(100% - { iv_left + lv_margin }px);min-width:{ lv_min_width }px;|.
    ELSEIF is_control-position-width > 0.
      rv_style = rv_style && |width:{ is_control-position-width }px;|.
    ENDIF.
    IF is_control-position-height > 0.
      rv_style = rv_style && |height:{ is_control-position-height }px;|.
    ENDIF.
  ENDMETHOD.

  METHOD dynpro_design_width.
    rv_width = is_screen-width.
    LOOP AT it_controls INTO DATA(ls_control)
        WHERE screen = is_screen-number.
      IF ls_control-position-column + ls_control-position-width + 5 > rv_width.
        rv_width = ls_control-position-column + ls_control-position-width + 5.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD resizing_script.
* Every layout pass starts from the page as the host rendered it, so the space
* left over in the scrolling main region is measured the same way on load and
* on each window resize. The designed geometry comes from the markup, never from
* the layout, which has no size while the page is in a hidden frame of the
* shell; a pass then leaves the page as rendered, its styles already fitting the
* window, and the pass when the frame shows does the rest. The first pass waits
* for the whole page, as the status bar after this script still takes its share
* of the window. A control without a minimum size never shrinks below its
* design size.
* Resizable controls stacked on the same axis share the extra space, and a
* control below one moves by the growth of those before it. To the right only
* the controls next to one move: a row above or below keeps its place.
* The height is that of the controls, down to the lowest one, not the lines
* the screen was painted with: the window's height below the last control
* goes to the controls that resize vertically, not to empty painted lines.
    rv_html = |<script>(function()\{var designWidth={ iv_width },designHeight=0;| &&
      `var dynpro=document.querySelector(".gg-dynpro[data-modal=false]");if(!dynpro){return;}` &&
      `var form=dynpro.querySelector("form");var main=dynpro.closest("main");if(!form||!main){return;}` &&
      `var px=function(value){return parseInt(value,10)||0;};` &&
      `var boxes=Array.prototype.filter.call(form.children,function(el){return el.classList.contains("gg-dynpro-control");}).map(function(el){` &&
      `return {el:el,css:el.style.cssText,top:px(el.style.top),left:px(el.style.left),` &&
      `width:px(el.getAttribute("data-design-width"))||px(el.style.width)||el.offsetWidth,height:px(el.style.height)||el.offsetHeight};});` &&
      `boxes.forEach(function(b){designWidth=Math.max(designWidth,b.left+b.width+5);designHeight=Math.max(designHeight,b.top+b.height+8);});` &&
      `var axis=function(flag,start,size,cross,crossSize,min,extra,beside){var shift=boxes.map(function(){return 0;}),grow=shift.slice(),below=[],resizers=[];` &&
      `boxes.forEach(function(b,i){if(b.el.hasAttribute(flag)){resizers.push(i);}});` &&
      `resizers.forEach(function(i){var r=boxes[i];var share=resizers.filter(function(j){var o=boxes[j];` &&
      `return o[cross]<r[cross]+r[crossSize]&&r[cross]<o[cross]+o[crossSize];}).length;` &&
      `var least=px(r.el.getAttribute(min))||r[size];grow[i]=Math.max(least,Math.round(r[size]+extra/share))-r[size];});` &&
      `boxes.map(function(b,i){return i;}).sort(function(a,b){return boxes[a][start]-boxes[b][start];}).forEach(function(i){` &&
      `resizers.forEach(function(j){var r=boxes[j];if(j!==i&&boxes[i][start]>=r[start]+r[size]&&` &&
      `(!beside||boxes[i][cross]<r[cross]+r[crossSize]&&r[cross]<boxes[i][cross]+boxes[i][crossSize])){var moved=shift[j]+grow[j];` &&
      `shift[i]=below[i]?Math.max(shift[i],moved):moved;below[i]=true;}});});` &&
      `return {shift:shift,grow:grow};};` &&
      `var place=function(y,x){var bottom=0;boxes.forEach(function(b,i){var s=b.el.style;s.top=b.top+y.shift[i]+"px";s.left=b.left+x.shift[i]+"px";` &&
      `if(b.el.hasAttribute("data-resize-vertical")){s.height=b.height+y.grow[i]+"px";}` &&
      `if(b.el.hasAttribute("data-resize-horizontal")){s.width=b.width+x.grow[i]+"px";}` &&
      `bottom=Math.max(bottom,b.top+y.shift[i]+b.height+y.grow[i]);});dynpro.style.minHeight=Math.max(bottom+8,designHeight+y.extra)+"px";};` &&
      `var reset=function(){boxes.forEach(function(b){b.el.style.cssText=b.css;});dynpro.style.minHeight=designHeight+"px";};` &&
      `var used=function(){var top=main.getBoundingClientRect().top-main.scrollTop,bottom=0;` &&
      `Array.prototype.forEach.call(main.children,function(child){if(!child.getClientRects().length){return;}` &&
      `bottom=Math.max(bottom,child.getBoundingClientRect().bottom+px(getComputedStyle(child).marginBottom)-top);});` &&
      `return bottom+px(getComputedStyle(main).paddingBottom);};` &&
      `var layout=function(){reset();if(!dynpro.clientWidth||!main.clientHeight){return;}var docked=dynpro.closest(".gg-page--docked");` &&
      `var extraY=docked?form.clientHeight-designHeight:main.clientHeight-used(),extraX=(docked?form:dynpro).clientWidth-designWidth;` &&
      `var y=axis("data-resize-vertical","top","height","left","width","data-min-height",extraY,false);y.extra=extraY;` &&
      `var x=axis("data-resize-horizontal","left","width","top","height","data-min-width",extraX,true);place(y,x);};` &&
      `if(window.ResizeObserver){new ResizeObserver(function(){layout();}).observe(main);}else{window.addEventListener("resize",layout);}` &&
      `if(document.readyState==="loading"){document.addEventListener("DOMContentLoaded",layout);}else{layout();}}());</script>`.
  ENDMETHOD.

  METHOD dynpro_frame.
    DATA lv_width TYPE i.

    CLEAR: ev_style, ev_page_class.
    IF iv_modal = abap_true.
      lv_width = COND #(
        WHEN is_modal_position-end_column > 0
        THEN ( is_modal_position-end_column - is_modal_position-start_column + 1 ) * 10
        WHEN is_screen-width > 0 THEN is_screen-width
        ELSE 640 ).
* ENDING AT sets the size of the window; what does not fit is scrolled to.
      IF is_modal_position-end_row > 0.
        ev_style = |height:{ ( is_modal_position-end_row - is_modal_position-start_row + 1 ) * 26 }px;min-height:0;overflow:auto;width:{ lv_width }px;|.
      ELSE.
        ev_style = |min-height:{ iv_render_height }px;width:{ lv_width }px;|.
      ENDIF.
    ELSEIF iv_controls_html CS `gg-controls-screen`.
* A control on the default screen takes the space the window leaves, not the
* size the screen was designed with; see .gg-page--screen.
      ev_page_class = ` gg-page--screen`.
    ELSE.
      ev_style = |min-height:{ iv_render_height }px;|.
* A screen keeps the layout it was painted with: in a window narrower than its
* controls, the main region scrolls sideways to them instead of cutting them
* off; see .gg-dynpro. A screen with a control that resizes horizontally
* takes the width of the window instead, see resizing_script.
      IF NOT line_exists( it_controls[ screen = is_screen-number resizing-horizontal = abap_true ] ).
        lv_width = dynpro_content_width(
          is_screen   = is_screen
          it_controls = it_controls ).
        ev_style = ev_style && |--gg-dynpro-width:{ lv_width }px;|.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD dynpro_window.
    rv_html = |<div class="gg-dynpro-window" role="dialog" aria-label="{ zcl_gg_host_html=>escape_attribute( iv_title ) }" |
              && |style="margin-left:{ is_modal_position-start_column * 10 }px;margin-top:{ is_modal_position-start_row * 26 }px;">|
              && |<header class="gg-dialog-title"><span>{ zcl_gg_host_html=>escape_text( iv_title ) }</span></header>|.
  ENDMETHOD.

  METHOD dynpro_content_width.
    LOOP AT it_controls INTO DATA(ls_control)
        WHERE screen = is_screen-number.
      IF ls_control-position-column + ls_control-position-width > rv_width.
        rv_width = ls_control-position-column + ls_control-position-width.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD dynpro_geometry.
    DATA lv_control_bottom TYPE i.

    cv_render_height = iv_height + iv_header_height.
    LOOP AT it_controls INTO DATA(ls_control)
        WHERE screen = is_screen-number.
      lv_control_bottom = ls_control-position-row + iv_header_height + COND i( WHEN ls_control-position-height > 26 THEN ls_control-position-height ELSE 26 ).
      IF lv_control_bottom + 8 > cv_render_height.
        cv_render_height = lv_control_bottom + 8.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD render_message.
    rv_html = zcl_gg_host_html=>document(
      iv_session_id = iv_session_id
      iv_page_id    = iv_page_id
      iv_kind       = zif_gg_host_html_v1=>page_message
      iv_title      = iv_title
      iv_csp_nonce  = is_context-csp_nonce
      it_messages   = it_messages
      iv_body       = |<header><h1>{ zcl_gg_host_html=>escape_text( iv_title ) }</h1></header>| ).
  ENDMETHOD.

  METHOD render_terminal.
    rv_html = zcl_gg_host_html=>document(
      iv_session_id = iv_session_id
      iv_page_id    = iv_page_id
      iv_kind       = zif_gg_host_html_v1=>page_terminal
      iv_title      = iv_title
      iv_csp_nonce  = is_context-csp_nonce
      it_messages   = it_messages
      iv_body       = |<header><h1>{ zcl_gg_host_html=>escape_text( iv_title ) }</h1></header><p class="gg-terminal">{ zcl_gg_host_html=>escape_text( iv_text ) }</p>| ).
  ENDMETHOD.

  METHOD render_navigation.
    rv_html = zcl_gg_host_html=>document(
      iv_session_id = iv_session_id
      iv_page_id    = iv_page_id
      iv_kind       = zif_gg_host_html_v1=>page_navigation
      iv_title      = iv_title
      iv_csp_nonce  = is_context-csp_nonce
      iv_body       = |<header><h1>{ zcl_gg_host_html=>escape_text( iv_title ) }</h1></header><section class="gg-navigation-page" aria-label="Navigation transition"><p |
                      && |data-navigation-kind="{ zcl_gg_host_html=>escape_attribute( is_navigation-kind ) }">Continue to <strong>{ zcl_gg_host_html=>escape_text( is_navigation-target ) }</strong>.</p><form |
                      && |method="post" action="{ zcl_gg_host_html=>url( `/dispatch` ) }">|
                      && |<input type="hidden" name="session_id" value="{ zcl_gg_host_html=>escape_attribute( iv_session_id ) }"><input type="hidden" name="page_id" |
                      && |value="{ zcl_gg_host_html=>escape_attribute( iv_page_id ) }"><input type="hidden" name="gg_action" value="SUBMIT"><button type="submit">Continue</button></form></section>| ).
  ENDMETHOD.

  METHOD listbox_options.
* The current value is always the selected entry. A value missing from the
* list, the initial one included, gets an entry of its own: otherwise the
* browser would select the first entry and the next submit would change it.
    DATA(lv_value) = condense( iv_value ).
    IF NOT line_exists( it_fixed_values[ key = lv_value ] ).
      rv_html = |<option value="{ zcl_gg_host_html=>escape_attribute( lv_value ) }" selected>{ zcl_gg_host_html=>escape_text( lv_value ) }</option>|.
    ENDIF.
    LOOP AT it_fixed_values INTO DATA(ls_fixed).
      rv_html = rv_html
                && |<option value="{ zcl_gg_host_html=>escape_attribute( ls_fixed-key ) }"{ COND string( WHEN ls_fixed-key = lv_value THEN ` selected` ELSE `` ) }>{ zcl_gg_host_html=>escape_text( ls_fixed-text ) }|
                && |</option>|.
    ENDLOOP.
  ENDMETHOD.

  METHOD field_message_attrs.
* The field refers to the message in the status bar while that message is
* the one shown there, which a later message replaces.
    READ TABLE it_messages TRANSPORTING NO FIELDS
      WITH KEY field = iv_name.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF it_messages[ lines( it_messages ) ]-field = iv_name.
      rv_attrs = | aria-describedby="{ zcl_gg_workbench_utility=>status_message_id }"|.
    ENDIF.
    rv_attrs = rv_attrs && ` aria-invalid="true" autofocus`.
  ENDMETHOD.

  METHOD order_selection_elements.
* The elements shown are those of the screen and of the active tab's
* subscreen. With iv_tab_block set, the subscreen follows that tabbed block
* instead of its own declaration.
    LOOP AT it_elements INTO DATA(ls_element) WHERE kind <> 'SCREEN'.
      CHECK ls_element-screen = iv_screen
        OR ( ls_element-screen = iv_tab_screen AND iv_tab_block IS INITIAL ).
      APPEND ls_element TO rt_elements.
      IF iv_tab_block IS NOT INITIAL
          AND ls_element-kind = 'TABBED_BLOCK'
          AND ls_element-name = iv_tab_block.
        LOOP AT it_elements INTO DATA(ls_tab_element)
            WHERE kind <> 'SCREEN' AND screen = iv_tab_screen.
          APPEND ls_tab_element TO rt_elements.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD close_tab_panel.
* The panel closes before the first element after the subscreen, together
* with the line and blocks the subscreen left open inside it.
    IF cv_in_panel = abap_false OR iv_screen = iv_tab_screen.
      RETURN.
    ENDIF.
    cv_body = cv_body && COND string( WHEN cv_open_line > 0 THEN `</div>` ELSE `` ).
    cv_open_line = 0.
    WHILE lines( ct_open_blocks ) > lines( ct_panel_blocks ).
      cv_body = cv_body && |</fieldset>|.
      DELETE ct_open_blocks INDEX lines( ct_open_blocks ).
    ENDWHILE.
    cv_body = cv_body && |</div></div>|.
    cv_in_panel = abap_false.
    CLEAR ct_panel_blocks.
  ENDMETHOD.

  METHOD render_selection_tabs.
    DATA lv_tab_action TYPE string.
    rv_html = |<nav role="tablist" aria-label="Selection tabs">|.
    LOOP AT it_tabs INTO DATA(ls_tab).
      CHECK iv_block IS INITIAL OR ls_tab-block = iv_block.
      lv_tab_action = |TAB:{ zcl_gg_host_html=>escape_attribute( CONV string( ls_tab-name ) ) }| && `|` && |{ zcl_gg_host_html=>escape_attribute( CONV string( ls_tab-ucomm ) ) }|.
      rv_html = rv_html
                && |<button class="{ zcl_gg_host_html=>state_class( iv_selected = ls_tab-selected ) }" type="submit" role="tab" name="gg_action" value="{ lv_tab_action }" |
                && |aria-selected="{ COND string( WHEN ls_tab-selected = abap_true THEN `true` ELSE `false` ) }">{ zcl_gg_host_icons=>text_html( ls_tab-text ) }</button>|.
    ENDLOOP.
    rv_html = rv_html && |</nav>|.
  ENDMETHOD.

  METHOD selection_tab_labels.
* A tab shows the label the program put in its tab field, as a dynpro
* tabstrip does, and the declared text while that field is empty.
    rt_tabs = it_tabs.
    LOOP AT rt_tabs ASSIGNING FIELD-SYMBOL(<ls_tab>).
      READ TABLE it_values INTO DATA(ls_value) WITH KEY name = <ls_tab>-name.
      IF sy-subrc = 0 AND ls_value-value IS NOT INITIAL.
        <ls_tab>-text = ls_value-value.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD active_selection_screen.
    rv_screen = COND string( WHEN iv_default IS INITIAL OR iv_default = '0000'
      THEN '1000' ELSE iv_default ).
    IF it_tabs IS INITIAL.
      RETURN.
    ENDIF.
    READ TABLE it_tabs INTO DATA(ls_tab) WITH KEY selected = abap_true.
    IF sy-subrc <> 0.
      READ TABLE it_tabs INTO ls_tab INDEX 1.
    ENDIF.
    IF sy-subrc = 0 AND ls_tab-subscreen IS NOT INITIAL.
      rv_screen = ls_tab-subscreen.
    ENDIF.
  ENDMETHOD.

  METHOD selection_block_path.
* Outermost first; element block indexes point into it_blocks, parents too.
    DATA lv_block TYPE i.

    lv_block = iv_block.
    WHILE lv_block > 0 AND lv_block <= lines( it_blocks ).
      INSERT lv_block INTO rt_path INDEX 1.
      lv_block = it_blocks[ lv_block ]-parent.
    ENDWHILE.
  ENDMETHOD.

  METHOD shown_selection_blocks.
* The blocks holding something on screen, with the blocks around them. A
* field shows while its state is visible; a pushbutton, comment, line or tab
* strip has no state of its own and always shows; a blank line alone does not
* keep a frame.
    DATA ls_state TYPE zif_gg_selection_screen_types=>ty_state.
    DATA lv_shown TYPE abap_bool.

    LOOP AT it_elements INTO DATA(ls_element) WHERE block > 0.
      CASE ls_element-kind.
        WHEN 'PARAMETER' OR 'CHECKBOX' OR 'RADIOBUTTON' OR 'LISTBOX' OR 'SELECT_OPTION'.
          READ TABLE it_states INTO ls_state WITH KEY name = ls_element-name.
          lv_shown = xsdbool( sy-subrc = 0 AND ls_state-visible = abap_true AND ls_state-no_display = abap_false ).
        WHEN 'PUSHBUTTON' OR 'FUNCTION_KEY' OR 'COMMENT' OR 'ULINE' OR 'TABBED_BLOCK'.
          lv_shown = abap_true.
        WHEN OTHERS.
          lv_shown = abap_false.
      ENDCASE.
      IF lv_shown = abap_false.
        CONTINUE.
      ENDIF.
      LOOP AT selection_block_path(
          iv_block  = ls_element-block
          it_blocks = it_blocks ) INTO DATA(lv_block).
        IF NOT line_exists( rt_path[ table_line = lv_block ] ).
          APPEND lv_block TO rt_path.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD selection_help_section.
    IF iv_help_text IS NOT INITIAL.
      rv_html = |<section class="gg-instruction-region" aria-label="Instructions"><aside id="gg-help-text" class="gg-message gg-info" role="status">{ zcl_gg_host_html=>escape_text( iv_help_text ) }</aside></section>|.
    ENDIF.
  ENDMETHOD.

  METHOD value_help_button.
    IF iv_value_help = abap_false.
      RETURN.
    ENDIF.
    rv_html = |<button class="gg-help-button" type="submit" formnovalidate name="gg_action" value="VALUE_HELP:{ zcl_gg_host_html=>escape_attribute( iv_name ) }" aria-label="Value help for |
              && |{ zcl_gg_host_html=>escape_text( iv_label ) }">{ zcl_gg_host_icons=>icon( iv_name = 'search' ) }</button>|.
  ENDMETHOD.

  METHOD range_editor_button.
    rv_html = |<button class="gg-help-button gg-range-editor-open" type="button" data-range-editor-open="{ zcl_gg_host_html=>escape_attribute( iv_name ) }" aria-label="Multiple selection for |
              && |{ zcl_gg_host_html=>escape_text( iv_label ) }">{ zcl_gg_host_icons=>icon( iv_name = 'search' ) }</button>|.
  ENDMETHOD.

  METHOD range_row_actions.
    IF iv_first = abap_false.
      RETURN.
    ENDIF.
    rv_html = value_help_button(
      iv_name       = iv_name
      iv_label      = iv_label
      iv_value_help = iv_value_help ).
    IF iv_no_extension = abap_false.
      rv_html = rv_html && range_editor_button(
        iv_name  = iv_name
        iv_label = iv_label ).
    ENDIF.
  ENDMETHOD.

  METHOD render_range_editor.
    DATA lt_ranges TYPE zif_gg_selection_screen_types=>ty_ranges.
    IF iv_enabled = abap_false.
      RETURN.
    ENDIF.
    lt_ranges = it_ranges.
    IF lt_ranges IS INITIAL.
      APPEND VALUE #( sign = 'I' option = 'EQ' ) TO lt_ranges.
    ENDIF.
    DATA(lv_title_id) = |gg-range-editor-title-{ iv_name }|.
    rv_html = |<div class="gg-range-editor-modal" hidden aria-hidden="true" role="dialog" aria-modal="true" aria-labelledby="{ zcl_gg_host_html=>escape_attribute( lv_title_id ) }" |
              && |data-range-editor-modal="{ zcl_gg_host_html=>escape_attribute( iv_name ) }"><div class="gg-value-help-panel gg-range-editor-panel"><header class="gg-value-help-header"><h2 |
              && |id="{ zcl_gg_host_html=>escape_attribute( lv_title_id ) }">Multiple selection: { zcl_gg_host_html=>escape_text( iv_label ) }</h2><button class="gg-value-help-close" type="button" |
              && |data-range-editor-close aria-label="Close multiple selection">{ zcl_gg_host_icons=>icon( iv_name = 'circle-x' ) }</button></header><div class="gg-range-editor-body"><p>Enter include or exclude values |
              && |and ranges.</p><div class="gg-range-editor-list" data-range-editor-list="{ zcl_gg_host_html=>escape_attribute( iv_name ) }">|.
    LOOP AT lt_ranges INTO DATA(ls_editor_range).
      DATA(lv_editor_index) = sy-tabix.
      DATA(lv_editor_prefix) = |gg_editor_{ iv_name }-{ lv_editor_index }|.
      rv_html = rv_html
                && |<div class="gg-range-editor-row" data-editor-index="{ lv_editor_index }"><select name="{ zcl_gg_host_html=>escape_attribute( lv_editor_prefix ) }-SIGN" aria-label="Sign"><option |
                && |value="I"{ COND string( WHEN ls_editor_range-sign <> 'E' THEN ` selected` ELSE `` ) }>Include</option><option value="E"{ COND string( WHEN ls_editor_range-sign = 'E' THEN ` selected` ELSE `` ) }>|
                && |Exclude</option></select><select name="{ zcl_gg_host_html=>escape_attribute( lv_editor_prefix ) }-OPTION" aria-label="Option"><option |
                && |value="EQ"{ COND string( WHEN ls_editor_range-option = 'EQ' OR ls_editor_range-option IS INITIAL THEN ` selected` ELSE `` ) }>=</option><option |
                && |value="BT"{ COND string( WHEN ls_editor_range-option = 'BT' THEN ` selected` ELSE `` ) }>Between</option><option |
                && |value="GE"{ COND string( WHEN ls_editor_range-option = 'GE' THEN ` selected` ELSE `` ) }>>=</option><option value="LE"{ COND string( WHEN ls_editor_range-option = 'LE' THEN ` selected` ELSE `` ) }>|
                && |<=</option><option value="CP"{ COND string( WHEN ls_editor_range-option = 'CP' THEN ` selected` ELSE `` ) }>Contains</option><option |
                && |value="NP"{ COND string( WHEN ls_editor_range-option = 'NP' THEN ` selected` ELSE `` ) }>Not contains</option></select><input type="text" |
                && |name="{ zcl_gg_host_html=>escape_attribute( lv_editor_prefix ) }-LOW" value="{ zcl_gg_host_html=>escape_attribute( ls_editor_range-low ) }" aria-label="Low value">|
                && COND string( WHEN iv_no_intervals = abap_false
                                THEN |<input type="text" name="{ zcl_gg_host_html=>escape_attribute( lv_editor_prefix ) }-HIGH" |
                                     && |value="{ zcl_gg_host_html=>escape_attribute( ls_editor_range-high ) }" aria-label="High value">|
                                ELSE `` )
                && |<button type="button" data-range-editor-remove aria-label="Remove range">x</button></div>|.
    ENDLOOP.
    rv_html = rv_html
              && |</div><div class="gg-range-editor-actions"><button type="button" data-range-editor-add>Add row</button><span class="gg-range-editor-spacer"></span><button type="button" data-range-editor-cancel>|
              && |Cancel</button><button type="button" data-range-editor-apply>Apply</button></div></div></div></div>|.
  ENDMETHOD.

  METHOD render_value_help.
    DATA lt_columns TYPE string_table.
    DATA lv_columns TYPE string.

    rv_html = |<div class="gg-value-help-modal" role="dialog" aria-modal="true" aria-labelledby="gg-value-help-title" data-help-field="{ zcl_gg_host_html=>escape_attribute( iv_name ) }"><div class="gg-value-help-panel">|
              && |<header class="gg-value-help-header"><h2 id="gg-value-help-title">Value help</h2><button class="gg-value-help-close" type="button" data-value-help-close aria-label="Close value help">|
              && |{ zcl_gg_host_icons=>icon( iv_name = 'circle-x' ) }</button></header>|
              && COND string( WHEN iv_filter = abap_true
                              THEN |<label class="gg-value-help-search">Search values<input type="search" data-value-help-filter></label>| )
              && |<div class="gg-value-help-status" role="status" aria-label="Value help results"><section class="gg-value-help" role="region" aria-label="Value help">|
              && |<p data-value-help-empty hidden>No matching values</p><ul role="listbox" aria-label="Values">|.
    LOOP AT it_values INTO DATA(ls_value).
      CLEAR lv_columns.
      SPLIT COND string( WHEN ls_value-text IS INITIAL THEN ls_value-value ELSE ls_value-text ) AT |\t| INTO TABLE lt_columns.
      LOOP AT lt_columns INTO DATA(lv_column).
        lv_columns = lv_columns && COND string( WHEN sy-tabix > 1 THEN ` ` ) && |<span>{ zcl_gg_host_html=>escape_text( lv_column ) }</span>|.
      ENDLOOP.
      rv_html = rv_html
                && |<li data-name="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_value-name ) ) }" data-value="{ zcl_gg_host_html=>escape_attribute( ls_value-value ) }" |
                && |tabindex="0" role="option" aria-selected="false">{ lv_columns }</li>|.
    ENDLOOP.
    DATA(lv_found) = COND string( WHEN lines( it_values ) = 1 THEN `1 entry found` ELSE |{ lines( it_values ) } entries found| ).
    rv_html = rv_html && |</ul></section></div><footer class="gg-range-editor-actions"><span class="gg-value-help-count">{ lv_found }</span>|
              && |<button type="button" data-value-help-select>Select</button></footer></div></div>|.
  ENDMETHOD.

  METHOD table_view_value.
    READ TABLE it_values INTO DATA(ls_value)
      WITH KEY container = `` name = |{ iv_table }-{ iv_field }| row = 0.
    IF sy-subrc = 0 AND ls_value-value CO ' 0123456789' AND ls_value-value IS NOT INITIAL.
      rv_value = ls_value-value.
    ENDIF.
    IF iv_field = 'LINES' AND rv_value <= 0.
      LOOP AT it_values INTO ls_value WHERE container = iv_table.
        rv_value = nmax( val1 = rv_value
                         val2 = ls_value-row ).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD render_table_scroll.
    DATA(lv_last) = nmax( val1 = 1
                          val2 = iv_lines - is_control-visible_rows + 1 ).
    IF is_control-with_vscroll = abap_false OR iv_lines <= is_control-visible_rows.
      RETURN.
    ENDIF.
    DATA(lv_name) = zcl_gg_host_html=>escape_attribute( |{ is_control-name }-TOP_LINE| ).
    DATA(lv_previous) = nmax( val1 = 1
                              val2 = iv_top - is_control-visible_rows ).
    DATA(lv_next) = nmin( val1 = lv_last
                          val2 = iv_top + is_control-visible_rows ).
    rv_html = |<div class="gg-table-scroll" role="group" aria-label="Scroll { zcl_gg_host_html=>escape_attribute( CONV string( is_control-name ) ) }">|
      && |<button type="submit" formnovalidate name="{ lv_name }" value="1" aria-label="First lines"{ COND string( WHEN iv_top <= 1 THEN ` disabled` ) }>{ zcl_gg_host_icons=>icon( iv_name = 'arrow-bar-to-up' ) }|
      && |</button>|
      && |<button type="submit" formnovalidate name="{ lv_name }" value="{ lv_previous }" aria-label="Previous lines"{ COND string( WHEN iv_top <= 1 THEN ` disabled` ) }>|
      && |{ zcl_gg_host_icons=>icon( iv_name = 'chevron-up' ) }</button>|
      && |<button type="submit" formnovalidate name="{ lv_name }" value="{ lv_next }" aria-label="Next lines"{ COND string( WHEN iv_top >= lv_last THEN ` disabled` ) }>|
      && |{ zcl_gg_host_icons=>icon( iv_name = 'chevron-down' ) }</button>|
      && |<button type="submit" formnovalidate name="{ lv_name }" value="{ lv_last }" aria-label="Last lines"{ COND string( WHEN iv_top >= lv_last THEN ` disabled` ) }>|
      && |{ zcl_gg_host_icons=>icon( iv_name = 'arrow-bar-to-down' ) }</button>|
      && |</div>|.
  ENDMETHOD.

  METHOD ucomm_attr.
* A checkbox, radio button or listbox with a function code triggers PAI with it
* when it changes.
    IF iv_ucomm IS NOT INITIAL.
      rv_attr = | data-selection-ucomm="{ zcl_gg_host_html=>escape_attribute( CONV string( iv_ucomm ) ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD render_downloads.
* A file the program downloaded is saved by the browser when the page loads.
* The bytes travel in an attribute and become a blob, so the page links to no
* data URL.
    LOOP AT it_downloads INTO DATA(ls_download).
      DATA(lv_index) = sy-tabix.
      IF ls_download-url IS NOT INITIAL.
* A document EXECUTE opens. The page loads after the click that ran the
* program, so most browsers block a tab the page opens by itself. The page
* tries; when no tab opens it shows the document as a link, and the user's
* click on it is one the browser lets open a tab. The URL travels only as an
* escaped attribute, and only an absolute http or https URL is followed.
        IF ls_download-url CP 'http://*' OR ls_download-url CP 'https://*'.
          rv_html = rv_html
                    && |<div class="gg-popup-modal" role="dialog" aria-modal="true" aria-labelledby="gg-execute-title-{ lv_index }" data-gg-execute hidden>|
                    && |<div class="gg-value-help-panel gg-popup-panel"><header class="gg-value-help-header"><h2 id="gg-execute-title-{ lv_index }">Open document</h2></header>|
                    && |<div class="gg-popup-body"><p>The browser did not open a new tab. Follow the link to open the document:</p>|
                    && |<p><a class="gg-execute-link" href="{ zcl_gg_host_html=>escape_attribute( ls_download-url ) }" target="_blank" rel="noopener noreferrer" data-gg-execute-link>|
                    && |{ zcl_gg_host_html=>escape_text( ls_download-url ) }</a></p></div>|
                    && |<footer class="gg-popup-actions"><button type="button" data-gg-execute-close>Close</button></footer></div></div>|
                    && |<script data-gg-once>(function()\{var d=document.currentScript.previousElementSibling,a=d.querySelector("[data-gg-execute-link]"),u,w=null;|
                    && |try\{u=new URL(a.getAttribute("href"));\}catch(e)\{d.remove();return;\}if(u.protocol!=="https:"&&u.protocol!=="http:")\{d.remove();return;\}|
                    && |try\{w=window.open("","_blank");\}catch(e)\{w=null;\}|
                    && |if(w)\{try\{w.opener=null;w.location.replace(u.href);d.remove();return;\}catch(e)\{try\{w.close();\}catch(f)\{\}\}\}|
                    && |var hide=function()\{d.hidden=true;\};a.addEventListener("click",hide);d.querySelector("[data-gg-execute-close]").addEventListener("click",hide);d.hidden=false;a.focus();\})();</script>|.
        ENDIF.
        CONTINUE.
      ENDIF.
      IF ls_download-clipboard = abap_true.
* The text goes to the clipboard as the page opens. A browser that wants a
* click of the user first gets it asked for.
        rv_html = rv_html
                  && |<div class="gg-popup-modal" role="dialog" aria-modal="true" aria-label="Copy to clipboard" hidden>|
                  && |<div class="gg-value-help-panel gg-popup-panel"><header class="gg-value-help-header"><h2>Copy to clipboard</h2></header>|
                  && |<div class="gg-popup-body"><p>The browser did not let the program copy a text. Copy it yourself:</p></div>|
                  && |<footer class="gg-popup-actions"><button type="button" data-gg-clipboard="{ cl_http_utility=>encode_x_base64( ls_download-content ) }">Copy to clipboard</button>|
                  && |<button type="button" data-gg-clipboard-close>Close</button></footer></div></div>|
                  && |<script data-gg-once>(function()\{var d=document.currentScript.previousElementSibling,b=d.querySelector("[data-gg-clipboard]"),|
                  && |t=new TextDecoder().decode(Uint8Array.from(atob(b.getAttribute("data-gg-clipboard")),function(c)\{return c.charCodeAt(0);\})),|
                  && |ask=function()\{d.hidden=false;b.focus();\};d.querySelector("[data-gg-clipboard-close]").addEventListener("click",function()\{d.remove();\});|
                  && |if(navigator.clipboard&&navigator.clipboard.writeText)\{navigator.clipboard.writeText(t).then(function()\{d.remove();\},ask);\}else\{ask();\}\})();</script>|.
        CONTINUE.
      ENDIF.
      rv_html = rv_html
                && |<a class="gg-download" hidden download="{ zcl_gg_host_html=>escape_attribute( ls_download-filename ) }" data-gg-download="{ cl_http_utility=>encode_x_base64( ls_download-content ) }">|
                && |{ zcl_gg_host_html=>escape_text( ls_download-filename ) }</a>|
                && |<script data-gg-once>(function()\{var a=document.currentScript.previousElementSibling,s=atob(a.getAttribute("data-gg-download")),b=new Uint8Array(s.length);|
                && |for(var i=0;i<s.length;i++)\{b[i]=s.charCodeAt(i);\}|
                && |a.href=URL.createObjectURL(new Blob([b],\{type:"application/octet-stream"\}));a.click();\})();</script>|.
    ENDLOOP.
  ENDMETHOD.

  METHOD popup_field_help.
* The value help opens below the field and fills it, without a round trip:
* the popup is no screen of the program.
    DATA lv_items TYPE string.

    IF is_field-help_values IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_label) = zcl_gg_host_html=>escape_attribute( COND string( WHEN is_field-text IS INITIAL THEN is_field-name ELSE is_field-text ) ).
    LOOP AT is_field-help_values INTO DATA(ls_value).
      lv_items = lv_items && |<li><button type="button" data-popup-value="{ zcl_gg_host_html=>escape_attribute( ls_value-key ) }">{ zcl_gg_host_html=>escape_text( ls_value-key ) }|
                          && |{ COND string( WHEN ls_value-text IS NOT INITIAL THEN | { zcl_gg_host_html=>escape_text( ls_value-text ) }| ELSE `` ) }</button></li>|.
    ENDLOOP.
    rv_html = |<details class="gg-popup-help"><summary aria-label="Value help for { lv_label }" title="Value help for { lv_label }">|
              && |{ zcl_gg_host_icons=>icon( iv_name = 'search' ) }</summary><ul>{ lv_items }</ul></details>|
              && |<script>(function()\{var d=document.currentScript.previousElementSibling,i=d.previousElementSibling.querySelector("input");|
              && |d.addEventListener("click",function(e)\{var b=e.target.closest("[data-popup-value]");|
              && |if(b)\{i.value=b.getAttribute("data-popup-value");d.open=false;i.focus();\}\});i.addEventListener("keydown",function(e)\{if(e.key==="F4")\{e.preventDefault();e.stopPropagation();d.open=true;|
              && |d.querySelector("li button").focus();\}\});\})();</script>|.
  ENDMETHOD.

  METHOD render_dynpro_popup.
    DATA lv_kind TYPE string.
    DATA lv_prefix TYPE string.

    lv_kind = is_popup-kind.
    lv_prefix = COND string(
      WHEN lv_kind = 'CONFIRM' THEN 'CONFIRM'
      WHEN lv_kind = 'VALUES' THEN 'VALUE'
      WHEN lv_kind = 'TABLE' THEN 'TABLE'
      WHEN lv_kind = 'MONTH' THEN 'MONTH'
        WHEN lv_kind = 'FILE_SAVE' OR lv_kind = 'FILE_OPEN' OR lv_kind = 'DIRECTORY' OR lv_kind = 'CLIPBOARD' THEN lv_kind
      ELSE 'INFORM' ).
    rv_html = |<div class="gg-popup-modal" role="dialog" aria-modal="true" aria-labelledby="gg-popup-title" data-popup-kind="{ zcl_gg_host_html=>escape_attribute( lv_kind ) }" |
              && |data-popup-start-row="{ is_popup-start_row }" data-popup-start-column="{ is_popup-start_column }"><div class="gg-value-help-panel gg-popup-panel"><header class="gg-value-help-header"><h2 |
              && |id="gg-popup-title">{ zcl_gg_host_html=>escape_text( is_popup-title ) }</h2></header><div class="gg-popup-body">|.
    LOOP AT is_popup-text_lines INTO DATA(lv_line).
      rv_html = rv_html && |<p>{ zcl_gg_host_html=>escape_text( lv_line ) }</p>|.
    ENDLOOP.
    CASE lv_kind.
      WHEN 'CLIPBOARD'.
        rv_html = rv_html && |<label class="gg-popup-field"><span>Clipboard text</span><textarea name="gg-popup-CONTENT" rows="6"></textarea></label><button type="button" data-gg-clipboard-read>Read clipboard</button>|.
      WHEN 'FILE_SAVE' OR 'DIRECTORY'.
        LOOP AT is_popup-fields INTO DATA(ls_file_field).
          rv_html = rv_html
                    && |<label class="gg-popup-field"><span>{ zcl_gg_host_html=>escape_text( ls_file_field-text ) }</span><input type="text" name="gg-popup-{ zcl_gg_host_html=>escape_attribute( ls_file_field-name ) }" |
                    && |value="{ zcl_gg_host_html=>escape_attribute( ls_file_field-value ) }"></label>|.
        ENDLOOP.
      WHEN 'FILE_OPEN'.
* The browser reads the chosen file; its name and its bytes go with the form.
        rv_html = rv_html
                  && |<label class="gg-popup-field"><span>File</span><input type="file" data-gg-file-input></label>|
                  && |<input type="hidden" name="gg-popup-FILENAME"><input type="hidden" name="gg-popup-CONTENT">|
                  && |<script>(function()\{var i=document.querySelector("[data-gg-file-input]");i.addEventListener("change",function()\{var f=i.files[0];if(!f)\{return;\}var r=new FileReader();r.onload=function()\{var |
                  && |b=new Uint8Array(r.result),s="";for(var k=0;k<b.length;k++)\{s+=String.fromCharCode(b[k]);\}i.form.querySelector('[name="gg-popup-FILENAME"]').value=f.name;i.form.querySelector('[name="gg-popup-CON|
                  && |TENT"]').value=btoa(s);\};r.readAsArrayBuffer(f);\});\})();</script>|.
      WHEN 'VALUES'.
        LOOP AT is_popup-fields INTO DATA(ls_field).
          rv_html = rv_html
                    && |<label class="gg-popup-field"><span>{ zcl_gg_host_html=>escape_text( COND string( WHEN ls_field-text IS INITIAL THEN ls_field-name ELSE ls_field-text ) ) }</span><input type="text" |
                    && |name="gg-popup-{ zcl_gg_host_html=>escape_attribute( ls_field-name ) }" value="{ zcl_gg_host_html=>escape_attribute( ls_field-value ) }"></label>|
                    && popup_field_help( ls_field ).
        ENDLOOP.
      WHEN 'TABLE'.
        rv_html = rv_html && |<table class="gg-popup-table"><tbody>|.
        LOOP AT is_popup-table_values INTO DATA(lv_table_value).
          rv_html = rv_html && |<tr><td><button type="submit" name="gg_action" value="POPUP:TABLE:{ sy-tabix }" formnovalidate>{ zcl_gg_host_html=>escape_text( lv_table_value ) }</button></td></tr>|.
        ENDLOOP.
        rv_html = rv_html && '</tbody></table>'.
    ENDCASE.
    rv_html = rv_html && |</div><footer class="gg-popup-actions">|.
    LOOP AT is_popup-buttons INTO DATA(ls_button).
      rv_html = rv_html
                && |<button type="submit" name="gg_action" value="POPUP:{ lv_prefix }:{ zcl_gg_host_html=>escape_attribute( ls_button-value ) }" formnovalidate|
                && |{ COND string( WHEN ls_button-is_default = abap_true THEN ` autofocus` ) }>{ zcl_gg_host_html=>escape_text( ls_button-text ) }|
                && |</button>|.
    ENDLOOP.
    rv_html = rv_html && |</footer></div></div>|.
  ENDMETHOD.

  METHOD selection_value.
* A selection screen shows a number text without its leading zeros.
    rv_value = COND #( WHEN iv_type = 'N'
      THEN shift_left( val = iv_value
                       sub = `0` )
      ELSE zcl_gg_host_html=>format_external_value(
        iv_value = iv_value
        iv_type  = iv_type ) ).
  ENDMETHOD.

  METHOD label_attrs.
* The hidden label keeps its column, so the field stays where it is.
    rv_attrs = COND #( WHEN is_state-label_hidden = abap_true THEN ` style="visibility:hidden"` ).
  ENDMETHOD.

  METHOD spaces.
    IF iv_count > 0.
      rv_text = repeat( val = ` `
                        occ = iv_count ).
    ENDIF.
  ENDMETHOD.

  METHOD field_type_attrs.
    DATA lv_length TYPE i.

    lv_length = is_data_type-visible_length.
    IF lv_length <= 0.
      lv_length = is_data_type-length.
    ENDIF.

* Dates and times render at the width of their formatted value, not at the
* internal length. Numerics keep the declared length and align right.
    IF is_data_type-typ = 'D'.
      lv_length = 10.
    ELSEIF is_data_type-typ = 'T'.
      lv_length = 8.
    ELSEIF ( is_data_type-typ = 'I' OR is_data_type-typ = 'P'
             OR is_data_type-typ = 'N' OR is_data_type-typ = 'F' )
           AND lv_length <= 0.
      lv_length = 13.
    ENDIF.

    IF lv_length > 0.
      rv_attrs = | size="{ lv_length }"|.
    ENDIF.
    rv_attrs = rv_attrs && | class="{ data_type_class( iv_type        = is_data_type-typ
                                                       iv_extra_class = iv_extra_class ) }"|.
  ENDMETHOD.

  METHOD data_type_class.
    rv_class = COND string(
      WHEN iv_type = 'D' THEN `gg-type-date`
      WHEN iv_type = 'T' THEN `gg-type-time`
      WHEN iv_type = 'I' OR iv_type = 'P' OR iv_type = 'N' OR iv_type = 'F'
        THEN `gg-type-number`
      ELSE `gg-type-text` ).
    IF iv_extra_class IS NOT INITIAL.
      rv_class = |{ iv_extra_class } { rv_class }|.
    ENDIF.
  ENDMETHOD.

  METHOD dynpro_type_attrs.
    DATA lv_length TYPE i.

    lv_length = is_data_type-length.
    IF is_data_type-typ = 'D'.
      lv_length = 10.
    ELSEIF is_data_type-typ = 'T'.
      lv_length = 8.
    ELSEIF ( is_data_type-typ = 'I' OR is_data_type-typ = 'P'
             OR is_data_type-typ = 'N' OR is_data_type-typ = 'F' )
           AND lv_length <= 0.
      lv_length = 13.
    ENDIF.
    IF lv_length > 0.
      rv_attrs = | size="{ lv_length }"|.
    ENDIF.
    DATA(lv_class) = data_type_class(
      iv_type        = is_data_type-typ
      iv_extra_class = iv_extra_class ).
    rv_attrs = rv_attrs && | class="{ lv_class }"|.
  ENDMETHOD.

  METHOD external_value_attrs.
    IF iv_type = 'D' OR iv_type = 'T'.
      rv_attrs = | data-abap-type="{ zcl_gg_host_html=>escape_attribute( iv_type ) }" data-abap-value="{ zcl_gg_host_html=>escape_attribute( iv_value ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD state_attrs.
    IF is_state-visible = abap_false OR is_state-no_display = abap_true.
      rv_attrs = rv_attrs && ` hidden`.
    ENDIF.
    IF is_state-enabled = abap_false.
      rv_attrs = rv_attrs && ` disabled aria-disabled="true"`.
    ENDIF.
    IF is_state-obligatory = abap_true.
      rv_attrs = rv_attrs && ` required aria-required="true"`.
    ENDIF.
    IF iv_readonly = abap_true.
      rv_attrs = rv_attrs && ` readonly aria-readonly="true"`.
    ENDIF.
  ENDMETHOD.

  METHOD dynpro_attrs.
    IF is_state-visible = abap_false.
      rv_attrs = rv_attrs && ` hidden`.
    ENDIF.
    IF is_state-no_display = abap_true.
      rv_attrs = rv_attrs && ` hidden`.
    ENDIF.
    IF is_state-enabled = abap_false.
      rv_attrs = rv_attrs && ` disabled aria-disabled="true"`.
    ENDIF.
    IF is_state-required = abap_true.
      rv_attrs = rv_attrs && ` required aria-required="true"`.
    ELSEIF is_state-recommended = abap_true.
      rv_attrs = rv_attrs && ` aria-required="true"`.
    ENDIF.
    IF iv_readonly = abap_true.
      rv_attrs = rv_attrs && ` readonly aria-readonly="true"`.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

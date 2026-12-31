CLASS zcl_gg_host_dynpro DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_result,
             screen             TYPE zif_gg_dynpro_types_v1=>ty_screen_number,
             terminal           TYPE string,
             terminal_state     TYPE abap_bool,
             messages           TYPE zcl_gg_host_session=>ty_messages,
             help_text          TYPE string,
             help_name          TYPE zif_gg_dynpro_types_v1=>ty_field_name,
             help_values        TYPE zif_gg_dynpro_types_v1=>ty_values,
             status             TYPE zif_gg_session_types_v1=>ty_gui_status,
             title              TYPE string,
             cursor             TYPE zif_gg_session_types_v1=>ty_dialog_cursor,
             modal_position     TYPE zif_gg_session_types_v1=>ty_modal_position,
             modal_returned     TYPE abap_bool,
             popup_continuation TYPE string,
             popup_context      TYPE zif_gg_dynpro_types_v1=>ty_module_context,
             popup              TYPE zif_gg_compatibility_v1=>ty_popup,
             values             TYPE zif_gg_dynpro_types_v1=>ty_values,
             lines              TYPE zcl_gg_host_list=>ty_text_lines,
             render_lines       TYPE zcl_gg_host_list=>ty_render_lines,
             list_return_screen TYPE zif_gg_dynpro_types_v1=>ty_screen_number,
             live_list          TYPE REF TO zcl_gg_host_list,
             states             TYPE zif_gg_dynpro_types_v1=>ty_states,
             screens            TYPE zcl_gg_host_dynpro_builder=>ty_screens,
             controls           TYPE zcl_gg_host_dynpro_builder=>ty_controls,
             context_menu       TYPE REF TO cl_ctmenu,
             context_field      TYPE zif_gg_dynpro_types_v1=>ty_field_name,
             flow               TYPE zcl_gg_host_dynpro_flow=>ty_steps,
             navigation         TYPE zif_gg_host_html_v1=>ty_navigation,
             submit             TYPE zif_gg_session_types_v1=>ty_submit,
             session_id         TYPE string,
             page_id            TYPE string,
             page_kind          TYPE string,
             html               TYPE string,
             page               TYPE zif_gg_host_html_v1=>ty_page,
           END OF ty_result.

* The screen as the user saw it: its field states, GUI status and title.
* PAI runs against it; PBO runs once, after PAI. Without it the
* host runs the screen's PBO first, as the display before the input.
    TYPES: BEGIN OF ty_shown,
             screen TYPE zif_gg_dynpro_types_v1=>ty_screen_number,
             states TYPE zif_gg_dynpro_types_v1=>ty_states,
             status TYPE zif_gg_session_types_v1=>ty_gui_status,
             title  TYPE string,
           END OF ty_shown.

    CLASS-METHODS shown
      IMPORTING
        is_result       TYPE ty_result
      RETURNING
        VALUE(rs_shown) TYPE ty_shown.

    CLASS-METHODS run
      IMPORTING
        io_program             TYPE REF TO zif_gg_dynpro_v1
        iv_ucomm               TYPE zif_gg_dynpro_types_v1=>ty_ucomm DEFAULT 'BACK'
        iv_submitted           TYPE abap_bool DEFAULT abap_true
        it_values              TYPE zif_gg_dynpro_types_v1=>ty_values OPTIONAL
        iv_field               TYPE zif_gg_dynpro_types_v1=>ty_field_name OPTIONAL
        iv_row                 TYPE i OPTIONAL
        iv_cursor_field        TYPE zif_gg_dynpro_types_v1=>ty_field_name OPTIONAL
        iv_cursor_row          TYPE i OPTIONAL
        iv_value_request       TYPE zif_gg_dynpro_types_v1=>ty_field_name OPTIONAL
        iv_help_request        TYPE zif_gg_dynpro_types_v1=>ty_field_name OPTIONAL
        iv_popup_action        TYPE string OPTIONAL
        it_popup_values        TYPE zif_gg_dynpro_types_v1=>ty_values OPTIONAL
        it_popup_answers       TYPE zif_gg_compatibility_v1=>ty_popup_answers OPTIONAL
        is_modal_position      TYPE zif_gg_session_types_v1=>ty_modal_position OPTIONAL
        io_resumable           TYPE REF TO zif_gg_resumable_v1 OPTIONAL
        iv_resume_continuation TYPE string OPTIONAL
        is_resume_context      TYPE zif_gg_dynpro_types_v1=>ty_module_context OPTIONAL
* The screen whose CALL SCREEN started the current screen sequence; LEAVE TO
* SCREEN 0 returns there and continues after that CALL SCREEN.
        iv_return_screen       TYPE zif_gg_dynpro_types_v1=>ty_screen_number OPTIONAL
* Where the window of that screen stands, if it is itself in one.
        is_return_position     TYPE zif_gg_session_types_v1=>ty_modal_position OPTIONAL
* The program returns from a CALL TRANSACTION or SUBMIT AND RETURN: the rest
* of the interrupted module runs first, then the screen's PBO. What the rest
* does, a LEAVE PROGRAM or another call included, is handled as in PAI.
        iv_resume_first        TYPE abap_bool DEFAULT abap_false
        iv_screen              TYPE zif_gg_dynpro_types_v1=>ty_screen_number OPTIONAL
        iv_session_id          TYPE string OPTIONAL
        iv_page_id             TYPE string OPTIONAL
        iv_action_receipt      TYPE string OPTIONAL
        is_shown               TYPE ty_shown OPTIONAL
      RETURNING
        VALUE(rs_result)       TYPE ty_result.

* The screen attributes of the running dynpro program, kept per GUI session
* by zcl_gg_host_windows.
    CLASS-METHODS save_state
      RETURNING
        VALUE(rr_state) TYPE REF TO data.

    CLASS-METHODS restore_state
      IMPORTING
        ir_state TYPE REF TO data.

    "! The screen shown has a required field without a value, so it cannot be
    "! skipped.
    CLASS-METHODS misses_required
      IMPORTING
        is_result        TYPE ty_result
      RETURNING
        VALUE(rv_misses) TYPE abap_bool.

  PRIVATE SECTION.
* The field attributes the screens are defined with. Each PBO starts from
* them, and LOOP AT SCREEN changes them from there.
    CLASS-DATA mt_static_states TYPE zif_gg_dynpro_types_v1=>ty_states.
    CLASS-DATA mt_static_controls TYPE zcl_gg_host_dynpro_builder=>ty_controls.

    TYPES: BEGIN OF ty_static_state,
             states   TYPE zif_gg_dynpro_types_v1=>ty_states,
             controls TYPE zcl_gg_host_dynpro_builder=>ty_controls,
           END OF ty_static_state.

    TYPES: BEGIN OF ty_active_subscreen,
             area   TYPE zif_gg_dynpro_types_v1=>ty_field_name,
             screen TYPE zif_gg_dynpro_types_v1=>ty_screen_number,
           END OF ty_active_subscreen.
    TYPES ty_active_subscreens TYPE STANDARD TABLE OF ty_active_subscreen
      WITH DEFAULT KEY.

    "! The subscreens the shown screen called in its PBO, from the screen
    "! fields that name them.
    CLASS-METHODS shown_subscreens
      IMPORTING
        it_steps             TYPE zcl_gg_host_dynpro_flow=>ty_steps
        iv_screen            TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        it_values            TYPE zif_gg_dynpro_types_v1=>ty_values
      CHANGING
        ct_active_subscreens TYPE ty_active_subscreens
        ct_active_screens    TYPE zcl_gg_host_dynpro_builder=>ty_screens.

    "! Takes over the shown screen; false when there is none to take over
    "! and its PBO runs first.
    CLASS-METHODS apply_shown
      IMPORTING
        is_shown   TYPE ty_shown
        iv_screen  TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        io_session TYPE REF TO zcl_gg_host_session
      EXPORTING
        ev_applied TYPE abap_bool
      CHANGING
        ct_states  TYPE zif_gg_dynpro_types_v1=>ty_states.

    "! The PBO of a program whose flow logic has modules but no steps.
    CLASS-METHODS run_output_modules
      IMPORTING
        io_program TYPE REF TO zif_gg_dynpro_v1
        io_flow    TYPE REF TO zcl_gg_host_dynpro_flow
        io_session TYPE REF TO zcl_gg_host_session
        iv_screen  TYPE zif_gg_dynpro_types_v1=>ty_screen_number
      CHANGING
        cs_context TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_values  TYPE zif_gg_dynpro_types_v1=>ty_values
        ct_states  TYPE zif_gg_dynpro_types_v1=>ty_states.
    CLASS-DATA mv_run_id TYPE i.

    CLASS-METHODS next_run_id
      RETURNING
        VALUE(rv_id) TYPE string.

    CLASS-METHODS validate_submission
      IMPORTING
        io_session        TYPE REF TO zcl_gg_host_session
        it_controls       TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_active_screens TYPE zcl_gg_host_dynpro_builder=>ty_screens OPTIONAL
        iv_screen         TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_ucomm          TYPE zif_gg_dynpro_types_v1=>ty_ucomm
        iv_submitted      TYPE abap_bool
        io_menu           TYPE REF TO cl_ctmenu OPTIONAL
        iv_from_program   TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(rv_allowed) TYPE abap_bool.

    CLASS-METHODS context_command_present
      IMPORTING
        io_menu           TYPE REF TO object
        iv_ucomm          TYPE zif_gg_dynpro_types_v1=>ty_ucomm
      RETURNING
        VALUE(rv_present) TYPE abap_bool.

    CLASS-METHODS context_command_enabled
      IMPORTING
        io_menu           TYPE REF TO object
        iv_ucomm          TYPE zif_gg_dynpro_types_v1=>ty_ucomm
      RETURNING
        VALUE(rv_enabled) TYPE abap_bool.

    CLASS-METHODS prepare_context_menu
      IMPORTING
        io_program    TYPE REF TO zif_gg_dynpro_v1
        io_session    TYPE REF TO zcl_gg_host_session
        iv_screen     TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        it_controls   TYPE zcl_gg_host_dynpro_builder=>ty_controls
      CHANGING
        co_menu       TYPE REF TO cl_ctmenu
        cv_menu_field TYPE zif_gg_dynpro_types_v1=>ty_field_name.

    CLASS-METHODS restore_cursor
      IMPORTING
        io_session      TYPE REF TO zcl_gg_host_session
        iv_cursor_field TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_cursor_row   TYPE i.

    CLASS-METHODS refresh_after_input
      IMPORTING
        io_program    TYPE REF TO zif_gg_dynpro_v1
        io_flow       TYPE REF TO zcl_gg_host_dynpro_flow
        io_session    TYPE REF TO zcl_gg_host_session
        iv_screen     TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_submitted  TYPE abap_bool
        iv_allowed    TYPE abap_bool
        it_controls   TYPE zcl_gg_host_dynpro_builder=>ty_controls
      CHANGING
        cs_context    TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_values     TYPE zif_gg_dynpro_types_v1=>ty_values
        ct_states     TYPE zif_gg_dynpro_types_v1=>ty_states
        co_menu       TYPE REF TO cl_ctmenu
        cv_menu_field TYPE zif_gg_dynpro_types_v1=>ty_field_name.

    CLASS-METHODS add_page_actions
      IMPORTING
        iv_terminal TYPE abap_bool
      CHANGING
        ct_actions  TYPE zif_gg_host_html_v1=>ty_actions.

    "! A radio group holds one selection. A submitted radio therefore clears
    "! the other members of its group, including a default set in
    "! INITIALIZATION, so the program never sees two selected buttons.
    CLASS-METHODS clear_radio_siblings
      IMPORTING
        it_input    TYPE zif_gg_dynpro_types_v1=>ty_values
        it_controls TYPE zcl_gg_host_dynpro_builder=>ty_controls
      CHANGING
        ct_values   TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS apply_cfw_ok_code
      IMPORTING
        iv_ok_code TYPE zif_gg_dynpro_types_v1=>ty_field_name
      CHANGING
        ct_values  TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS ok_code_field
      IMPORTING
        it_screens      TYPE zcl_gg_host_dynpro_builder=>ty_screens
        iv_screen       TYPE zif_gg_dynpro_types_v1=>ty_screen_number
      RETURNING
        VALUE(rv_field) TYPE zif_gg_dynpro_types_v1=>ty_field_name.

    CLASS-METHODS set_ok_code
      IMPORTING
        iv_field  TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_ucomm  TYPE csequence
      CHANGING
        ct_values TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS command_on_active_subscreen
      IMPORTING
        it_controls       TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_active_screens TYPE zcl_gg_host_dynpro_builder=>ty_screens
        iv_ucomm          TYPE zif_gg_dynpro_types_v1=>ty_ucomm
      RETURNING
        VALUE(rv_allowed) TYPE abap_bool.

* A dialog box closes with its title; the screen below still has its own.
    CLASS-METHODS drop_dialog_title
      IMPORTING
        io_session TYPE REF TO zcl_gg_host_session
        iv_modal   TYPE abap_bool.

    CLASS-METHODS keep_window_title
      IMPORTING
        io_session TYPE REF TO zcl_gg_host_session
        is_screen  TYPE zif_gg_dynpro_types_v1=>ty_screen
        is_result  TYPE ty_result.

* The screen the page shows. Calling one the program does not have is a
* runtime error.
    CLASS-METHODS shown_screen
      IMPORTING
        it_screens       TYPE zcl_gg_host_dynpro_builder=>ty_screens
        iv_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_terminal      TYPE abap_bool
        iv_title         TYPE string
      RETURNING
        VALUE(rs_screen) TYPE zif_gg_dynpro_types_v1=>ty_screen.

    CLASS-METHODS render_terminal_page
      IMPORTING
        iv_session_id TYPE string
        iv_page_id    TYPE string
      CHANGING
        cs_result     TYPE ty_result.

* A list a module writes has the title, the settings and the page events of
* the program, like the list of a report.
    CLASS-METHODS prepare_list
      IMPORTING
        io_program TYPE REF TO zif_gg_dynpro_v1
        io_list    TYPE REF TO zcl_gg_host_list
        io_session TYPE REF TO zcl_gg_host_session.

* sy-repid in a module: the program the class was converted from.
    CLASS-METHODS program_name
      IMPORTING
        io_program        TYPE REF TO zif_gg_dynpro_v1
      RETURNING
        VALUE(rv_program) TYPE zif_gg_session_types_v1=>ty_program.

    CLASS-METHODS render_controls_html
      IMPORTING
        iv_session_id  TYPE string
        iv_page_id     TYPE string
        it_controls    TYPE zcl_gg_host_dynpro_builder=>ty_controls
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS apply_action_receipt
      IMPORTING
        iv_receipt         TYPE string
        iv_previous_status TYPE string
      CHANGING
        ct_values          TYPE zif_gg_dynpro_types_v1=>ty_values
        cs_status          TYPE zif_gg_session_types_v1=>ty_gui_status
        ct_messages        TYPE zcl_gg_host_session=>ty_messages.

    CLASS-METHODS previous_status
      IMPORTING
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
      RETURNING
        VALUE(rv_status) TYPE string.

    CLASS-METHODS capture_navigation
      IMPORTING
        io_session TYPE REF TO zcl_gg_host_session
        ix_flow    TYPE REF TO zcx_gg_control_flow
      CHANGING
        cs_result  TYPE ty_result.

* The fields a PAI module checks: those of the FIELD statement that calls it
* or of the CHAIN it is in. An error message keeps them ready for input.
    CLASS-METHODS field_context
      IMPORTING
        it_steps         TYPE zcl_gg_host_dynpro_flow=>ty_steps
        is_step          TYPE zcl_gg_host_dynpro_flow=>ty_step
      RETURNING
        VALUE(rt_fields) TYPE string_table.

* After an error or warning in PAI only the fields of its FIELD statement or
* CHAIN stay ready for input.
    CLASS-METHODS lock_after_error
      IMPORTING
        io_session TYPE REF TO zcl_gg_host_session
      CHANGING
        ct_states  TYPE zif_gg_dynpro_types_v1=>ty_states.

    CLASS-METHODS process_requests
      IMPORTING
        io_program       TYPE REF TO zif_gg_dynpro_v1
        io_flow          TYPE REF TO zcl_gg_host_dynpro_flow
        io_session       TYPE REF TO zcl_gg_host_session
        iv_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_value_request TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_help_request  TYPE zif_gg_dynpro_types_v1=>ty_field_name
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
      CHANGING
        cs_context       TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_help_values   TYPE zif_gg_dynpro_types_v1=>ty_values
        cv_help_text     TYPE string.

    CLASS-METHODS process_modules
      IMPORTING
        io_program       TYPE REF TO zif_gg_dynpro_v1
        io_flow          TYPE REF TO zcl_gg_host_dynpro_flow
        io_session       TYPE REF TO zcl_gg_host_session
        iv_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_submitted     TYPE abap_bool
        iv_ucomm         TYPE zif_gg_dynpro_types_v1=>ty_ucomm
        iv_ok_code       TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_value_request TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_help_request  TYPE zif_gg_dynpro_types_v1=>ty_field_name
        it_controls      TYPE zcl_gg_host_dynpro_builder=>ty_controls
        iv_next_screen   TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_replay_pbo    TYPE abap_bool DEFAULT abap_true
        iv_after_module  TYPE zif_gg_dynpro_types_v1=>ty_module_name OPTIONAL
      CHANGING
        cs_context       TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_values        TYPE zif_gg_dynpro_types_v1=>ty_values
        ct_states        TYPE zif_gg_dynpro_types_v1=>ty_states
        cv_help_text     TYPE string
        ct_help_values   TYPE zif_gg_dynpro_types_v1=>ty_values
        co_menu          TYPE REF TO cl_ctmenu
        cv_menu_field    TYPE zif_gg_dynpro_types_v1=>ty_field_name.

    CLASS-METHODS is_exit_command
      IMPORTING
        io_session     TYPE REF TO zcl_gg_host_session
        it_controls    TYPE zcl_gg_host_dynpro_builder=>ty_controls
        iv_screen      TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_ucomm       TYPE zif_gg_dynpro_types_v1=>ty_ucomm
      RETURNING
        VALUE(rv_exit) TYPE abap_bool.

    CLASS-METHODS empty_required
      IMPORTING
        it_states        TYPE zif_gg_dynpro_types_v1=>ty_states
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
        it_controls      TYPE zcl_gg_host_dynpro_builder=>ty_controls
        iv_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen_number
      RETURNING
        VALUE(rt_states) TYPE zif_gg_dynpro_types_v1=>ty_states.

    CLASS-METHODS check_required
      IMPORTING
        io_session  TYPE REF TO zcl_gg_host_session
        it_controls TYPE zcl_gg_host_dynpro_builder=>ty_controls
        iv_screen   TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_exit     TYPE abap_bool
        it_values   TYPE zif_gg_dynpro_types_v1=>ty_values
        it_states   TYPE zif_gg_dynpro_types_v1=>ty_states.

    CLASS-METHODS follow_next_screen
      IMPORTING
        io_session TYPE REF TO zcl_gg_host_session
        iv_screen  TYPE zif_gg_dynpro_types_v1=>ty_screen_number.

    CLASS-METHODS seed_table_states
      IMPORTING
        it_controls TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_values   TYPE zif_gg_dynpro_types_v1=>ty_values
      CHANGING
        ct_states   TYPE zif_gg_dynpro_types_v1=>ty_states.

    CLASS-METHODS table_line_count
      IMPORTING
        it_values       TYPE zif_gg_dynpro_types_v1=>ty_values
        iv_container    TYPE zif_gg_dynpro_types_v1=>ty_field_name
      RETURNING
        VALUE(rv_lines) TYPE i.

    CLASS-METHODS table_value_count
      IMPORTING
        it_values       TYPE zif_gg_dynpro_types_v1=>ty_values
        iv_container    TYPE zif_gg_dynpro_types_v1=>ty_field_name
      RETURNING
        VALUE(rv_lines) TYPE i.

    CLASS-METHODS table_loop_bounds
      IMPORTING
        iv_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_table_control TYPE zif_gg_dynpro_types_v1=>ty_field_name
        it_controls      TYPE zcl_gg_host_dynpro_builder=>ty_controls
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
      EXPORTING
        ev_lines         TYPE i
        ev_start         TYPE i
        ev_end           TYPE i
        ev_visible       TYPE i.

    CLASS-METHODS execute_output_step
      IMPORTING
        io_program       TYPE REF TO zif_gg_dynpro_v1
        io_session       TYPE REF TO zcl_gg_host_session
        iv_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        is_step          TYPE zcl_gg_host_dynpro_flow=>ty_step
        iv_table_control TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_table_start   TYPE i
        iv_table_end     TYPE i
        iv_table_lines   TYPE i
      CHANGING
        cs_context       TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_values        TYPE zif_gg_dynpro_types_v1=>ty_values
        ct_states        TYPE zif_gg_dynpro_types_v1=>ty_states.

    CLASS-METHODS execute_input_step
      IMPORTING
        io_program       TYPE REF TO zif_gg_dynpro_v1
        io_session       TYPE REF TO zcl_gg_host_session
        iv_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        is_step          TYPE zcl_gg_host_dynpro_flow=>ty_step
        iv_ucomm         TYPE zif_gg_dynpro_types_v1=>ty_ucomm
        iv_ok_code       TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_table_control TYPE zif_gg_dynpro_types_v1=>ty_field_name
        iv_table_start   TYPE i
        iv_table_end     TYPE i
        iv_table_lines   TYPE i
      CHANGING
        cs_context       TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_values        TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS execute_subscreen_output
      IMPORTING
        io_program TYPE REF TO zif_gg_dynpro_v1
        io_flow    TYPE REF TO zcl_gg_host_dynpro_flow
        io_session TYPE REF TO zcl_gg_host_session
        iv_screen  TYPE zif_gg_dynpro_types_v1=>ty_screen_number
      CHANGING
        cs_context TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_values  TYPE zif_gg_dynpro_types_v1=>ty_values
        ct_states  TYPE zif_gg_dynpro_types_v1=>ty_states.

    CLASS-METHODS execute_subscreen_input
      IMPORTING
        io_program TYPE REF TO zif_gg_dynpro_v1
        io_flow    TYPE REF TO zcl_gg_host_dynpro_flow
        io_session TYPE REF TO zcl_gg_host_session
        iv_screen  TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_ucomm   TYPE zif_gg_dynpro_types_v1=>ty_ucomm
        iv_ok_code TYPE zif_gg_dynpro_types_v1=>ty_field_name
      CHANGING
        cs_context TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_values  TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS resolve_subscreen
      IMPORTING
        is_call          TYPE zif_gg_dynpro_types_v1=>ty_subscreen_call
        it_values        TYPE zif_gg_dynpro_types_v1=>ty_values
      RETURNING
        VALUE(rv_screen) TYPE zif_gg_dynpro_types_v1=>ty_screen_number.

    CLASS-METHODS modal_return_screen
      IMPORTING
        iv_screen        TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        it_screens       TYPE zcl_gg_host_dynpro_builder=>ty_screens
      RETURNING
        VALUE(rv_screen) TYPE zif_gg_dynpro_types_v1=>ty_screen_number.

    CLASS-METHODS process_frontend
      IMPORTING
        iv_ok_code   TYPE zif_gg_dynpro_types_v1=>ty_field_name
      EXPORTING
        ev_kind      TYPE string
      CHANGING
        cv_ucomm     TYPE zif_gg_dynpro_types_v1=>ty_ucomm
        cv_submitted TYPE abap_bool
        ct_values    TYPE zif_gg_dynpro_types_v1=>ty_values.

* Passes a message of a control on to the session.
    CLASS-METHODS send_control_message
      IMPORTING
        io_session TYPE REF TO zcl_gg_host_session.

    CLASS-METHODS dispatch_after_input
      IMPORTING
        io_program TYPE REF TO zif_gg_dynpro_v1
        io_session TYPE REF TO zcl_gg_host_session
      CHANGING
        ct_values  TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS destination_pbo
      IMPORTING
        io_program        TYPE REF TO zif_gg_dynpro_v1
        io_flow           TYPE REF TO zcl_gg_host_dynpro_flow
        io_session        TYPE REF TO zcl_gg_host_session
        io_resumable      TYPE REF TO zif_gg_resumable_v1 OPTIONAL
        iv_screen         TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        iv_resume_enabled TYPE abap_bool
        iv_continuation   TYPE string
        iv_execute_pbo    TYPE abap_bool
      CHANGING
        cs_context        TYPE zif_gg_dynpro_types_v1=>ty_module_context
        ct_values         TYPE zif_gg_dynpro_types_v1=>ty_values
        ct_states         TYPE zif_gg_dynpro_types_v1=>ty_states.

ENDCLASS.

CLASS zcl_gg_host_dynpro IMPLEMENTATION.

  METHOD save_state.
    DATA lr_state TYPE REF TO ty_static_state.

    CREATE DATA lr_state.
    lr_state->states = mt_static_states.
    lr_state->controls = mt_static_controls.
    rr_state = lr_state.
  ENDMETHOD.

  METHOD restore_state.
    FIELD-SYMBOLS <ls_state> TYPE ty_static_state.

    CLEAR: mt_static_states, mt_static_controls.
    IF ir_state IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN ir_state->* TO <ls_state>.
    mt_static_states = <ls_state>-states.
    mt_static_controls = <ls_state>-controls.
  ENDMETHOD.

  METHOD run.
    DATA lo_builder TYPE REF TO zcl_gg_host_dynpro_builder.
    DATA lo_flow TYPE REF TO zcl_gg_host_dynpro_flow.
    DATA lo_list TYPE REF TO zcl_gg_host_list.
    DATA lo_session TYPE REF TO zcl_gg_host_session.
    DATA lt_values TYPE zif_gg_dynpro_types_v1=>ty_values.
    DATA lt_states TYPE zif_gg_dynpro_types_v1=>ty_states.
    DATA lt_screens TYPE zcl_gg_host_dynpro_builder=>ty_screens.
    DATA lt_controls TYPE zcl_gg_host_dynpro_builder=>ty_controls.
    DATA lt_steps TYPE zcl_gg_host_dynpro_flow=>ty_steps.
    DATA lv_screen TYPE zif_gg_dynpro_types_v1=>ty_screen_number.
    DATA lv_ok_code TYPE zif_gg_dynpro_types_v1=>ty_field_name.
    DATA lx_flow TYPE REF TO zcx_gg_control_flow.
    DATA ls_screen TYPE zif_gg_dynpro_types_v1=>ty_screen.
    DATA lv_session_id TYPE string.
    DATA lv_page_id TYPE string.
    DATA ls_context TYPE zif_gg_dynpro_types_v1=>ty_module_context.
    DATA ls_screen_call TYPE zif_gg_session_types_v1=>ty_screen_call.
    DATA lv_returned_from_modal TYPE abap_bool.
    DATA ls_input_value TYPE zif_gg_dynpro_types_v1=>ty_value.
    DATA lt_dynamic_lists TYPE zcl_gg_host_compatibility=>ty_selection_lists.
    FIELD-SYMBOLS <ls_value> TYPE zif_gg_dynpro_types_v1=>ty_value.
    FIELD-SYMBOLS <ls_control> TYPE zcl_gg_host_dynpro_builder=>ty_control_record.
    DATA ls_state TYPE zif_gg_dynpro_types_v1=>ty_state.
    DATA lo_context_menu_provider TYPE REF TO zif_gg_context_menu_v1.
    DATA lo_context_menu TYPE REF TO cl_ctmenu.
    DATA lv_context_menu_field TYPE zif_gg_dynpro_types_v1=>ty_field_name.
    DATA lv_list_page TYPE abap_bool.
    DATA lv_controls_html TYPE string.
    DATA(lv_previous_status) = previous_status( it_values ).
* The frontend services reach the browser only through the page this run
* renders, so its layer is current only while it runs.
    DATA(lo_previous_compatibility) = zcl_gg_host_compatibility=>current( ).

    lo_builder = NEW zcl_gg_host_dynpro_builder( ).
    lo_flow = NEW zcl_gg_host_dynpro_flow( ).
    lo_list = NEW zcl_gg_host_list( ).
    lo_session = zcl_gg_host_session=>for_program(
      iv_session_id = iv_session_id
      io_list       = lo_list
      iv_program    = program_name( io_program )
      iv_processor  = zif_gg_session_types_v1=>processor_dynpro ).
    prepare_list(
      io_program = io_program
      io_list    = lo_list
      io_session = lo_session ).
    lo_session->zif_gg_session_v1~get_compatibility( )->set_popup_request(
      iv_action  = iv_popup_action
      it_values  = it_popup_values
      it_earlier = it_popup_answers ).

    zcl_gg_host_compatibility=>clear_selection_list_values( ).
    io_program->build_screens( lo_builder ).
    io_program->build_flow_logic( lo_flow ).
    lt_screens = lo_builder->get_screens( ).
    lt_controls = lo_builder->get_controls( ).
    lt_steps = lo_flow->get_steps( ).
    LOOP AT lt_controls INTO DATA(ls_control).
      INSERT VALUE #(
        container    = COND #( WHEN ls_control-kind = 'TABLE_COLUMN'
                            THEN ls_control-parent ELSE `` )
        name         = COND #( WHEN ls_control-state_name IS INITIAL
                               THEN ls_control-name ELSE ls_control-state_name )
        row          = 0
        text         = ls_control-text
        fixed_values = ls_control-fixed_values
        modif_id     = ls_control-modif_id
        group1       = ls_control-group
        group2       = ls_control-group2
        group3       = ls_control-group3
        group4       = ls_control-group4
        visible      = ls_control-visible
        enabled      = ls_control-enabled
        input        = ls_control-input
        output       = xsdbool( ls_control-kind = 'OUTPUT'
                             OR ls_control-kind = 'INPUT' )
        required     = ls_control-required
        intensified  = abap_false
        no_display   = abap_false
        password     = ls_control-password
        value_help   = ls_control-value_help ) INTO TABLE lt_states.
    ENDLOOP.
    mt_static_states = lt_states.
    mt_static_controls = lt_controls.
    io_program->initialization(
      EXPORTING
        io_session = lo_session
      CHANGING
        ct_values  = lt_values ).

    LOOP AT it_values INTO ls_input_value.
      READ TABLE lt_values ASSIGNING <ls_value>
        WITH KEY container = ls_input_value-container
                 name = ls_input_value-name
                 row = ls_input_value-row.
      IF sy-subrc = 0.
        <ls_value>-value = ls_input_value-value.
      ELSE.
        INSERT ls_input_value INTO TABLE lt_values.
      ENDIF.
    ENDLOOP.
    lv_screen = COND #(
      WHEN iv_screen IS INITIAL THEN io_program->get_initial_screen( )
      ELSE iv_screen ).
* The screen the user saw is the one PAI works on; its PBO is not run again.
    apply_shown(
      EXPORTING
        is_shown   = is_shown
        iv_screen  = lv_screen
        io_session = lo_session
      IMPORTING
        ev_applied = DATA(lv_applied)
      CHANGING
        ct_states  = lt_states ).
    DATA(lv_replay_pbo) = xsdbool( lv_applied = abap_false ).
    lv_ok_code = ok_code_field(
      it_screens = lt_screens
      iv_screen  = lv_screen ).
    IF iv_submitted = abap_true AND iv_ucomm IS NOT INITIAL.
      set_ok_code(
        EXPORTING
          iv_field  = lv_ok_code
          iv_ucomm  = iv_ucomm
        CHANGING
          ct_values = lt_values ).
    ENDIF.

    seed_table_states(
      EXPORTING
        it_controls = lt_controls
        it_values   = lt_values
      CHANGING
        ct_states   = lt_states ).

    clear_radio_siblings(
      EXPORTING
        it_input    = it_values
        it_controls = lt_controls
      CHANGING
        ct_values   = lt_values ).

    restore_cursor(
      io_session      = lo_session
      iv_cursor_field = iv_cursor_field
      iv_cursor_row   = iv_cursor_row ).

    ls_context-field = iv_field.
    ls_context-row = iv_row.
    ls_context-loop_index = COND #( WHEN iv_row IS INITIAL THEN 0 ELSE 1 ).
    ls_context-cursor_field = iv_cursor_field.
    ls_context-cursor_row = iv_cursor_row.
    LOOP AT lt_values INTO ls_input_value.
      IF ls_input_value-container IS NOT INITIAL.
        ls_context-table_control = ls_input_value-container.
        IF ls_context-field IS INITIAL.
          ls_context-field = ls_input_value-name.
        ENDIF.
        IF ls_context-row IS INITIAL.
          ls_context-row = ls_input_value-row.
          ls_context-loop_index = 1.
        ENDIF.
        EXIT.
      ENDIF.
    ENDLOOP.
    IF ls_context-table_control IS NOT INITIAL.
      ls_context-loop_lines = table_value_count(
        it_values    = lt_values
        iv_container = ls_context-table_control ).
    ENDIF.

    rs_result-modal_position = is_modal_position.
    rs_result-help_name = COND #( WHEN iv_value_request IS INITIAL
                                  THEN iv_help_request
                                  ELSE iv_value_request ).
    lo_session->set_processor(
      iv_processor = zif_gg_session_types_v1=>processor_dynpro
      iv_screen    = lv_screen ).
    TRY.
        IF iv_resume_first = abap_true
            AND iv_resume_continuation IS NOT INITIAL
            AND io_resumable IS BOUND.
          io_resumable->resume(
            is_resume  = VALUE #( continuation = VALUE #( id = iv_resume_continuation ) module_context = is_resume_context )
            io_session = lo_session ).
          io_program->initialization(
            EXPORTING
              io_session = lo_session
            CHANGING
              ct_values  = lt_values ).
        ENDIF.
        process_modules(
          EXPORTING
            io_program       = io_program
            io_flow          = lo_flow
            io_session       = lo_session
            iv_screen        = lv_screen
            iv_submitted     = xsdbool( iv_submitted = abap_true OR is_resume_context-module IS NOT INITIAL )
            iv_after_module  = is_resume_context-module
            iv_ucomm         = iv_ucomm
            iv_ok_code       = lv_ok_code
            iv_value_request = iv_value_request
            iv_help_request  = iv_help_request
            it_controls      = lt_controls
            iv_next_screen   = VALUE #( lt_screens[ number = lv_screen ]-next_screen OPTIONAL )
            iv_replay_pbo    = lv_replay_pbo
          CHANGING
            cs_context       = ls_context
            ct_values        = lt_values
            ct_states        = lt_states
            cv_help_text     = rs_result-help_text
            ct_help_values   = rs_result-help_values
            co_menu          = lo_context_menu
            cv_menu_field    = lv_context_menu_field ).
      CATCH zcx_gg_control_flow INTO lx_flow.
        rs_result-terminal = lx_flow->mv_operation.
        rs_result-popup_continuation = lx_flow->mv_continuation.
        rs_result-popup_context = ls_context.
        rs_result-terminal_state = xsdbool(
          lx_flow->mv_kind = zcx_gg_control_flow=>kind_leave_program
          OR lx_flow->mv_kind = zcx_gg_control_flow=>kind_leave_to_transaction ).
* The cursor belongs to the screen; the next one places its own.
        IF lx_flow->mv_kind = zcx_gg_control_flow=>kind_call_screen
            OR lx_flow->mv_kind = zcx_gg_control_flow=>kind_leave_screen
            OR lx_flow->mv_kind = zcx_gg_control_flow=>kind_leave_list
            OR lx_flow->mv_kind = zcx_gg_control_flow=>kind_leave_to_screen.
          lo_session->zif_gg_dialog_session_v1~set_cursor( VALUE #( ) ).
        ENDIF.
        CASE lx_flow->mv_kind.
          WHEN zcx_gg_control_flow=>kind_call_screen.
            ls_screen_call = lo_session->get_screen_call( ).
            lv_screen = ls_screen_call-screen.
            rs_result-modal_position = ls_screen_call-modal.
          WHEN zcx_gg_control_flow=>kind_leave_screen
              OR zcx_gg_control_flow=>kind_leave_list
              OR zcx_gg_control_flow=>kind_leave_to_screen.
            lv_screen = lo_session->get_next_screen( ).
            IF lv_screen = '0000'.
              DATA(lv_modal_parent) = COND zif_gg_dynpro_types_v1=>ty_screen_number(
                WHEN iv_return_screen IS NOT INITIAL THEN iv_return_screen
                ELSE modal_return_screen(
                  iv_screen  = COND #( WHEN iv_screen IS INITIAL
                                       THEN io_program->get_initial_screen( )
                                       ELSE iv_screen )
                  it_screens = lt_screens ) ).
              IF lv_modal_parent IS NOT INITIAL.
                lv_screen = lv_modal_parent.
                lv_returned_from_modal = abap_true.
              ENDIF.
            ENDIF.
        ENDCASE.
        IF lv_returned_from_modal = abap_true.
          rs_result-terminal_state = abap_false.
          CLEAR rs_result-terminal.
          drop_dialog_title(
            io_session = lo_session
            iv_modal   = xsdbool( is_modal_position IS NOT INITIAL
              OR VALUE #( lt_screens[ number = iv_screen ]-modal OPTIONAL ) = abap_true ) ).
          rs_result-modal_position = is_return_position.
        ENDIF.
        lo_session->set_processor(
          iv_processor = zif_gg_session_types_v1=>processor_dynpro
          iv_screen    = lv_screen ).
    ENDTRY.

    lock_after_error(
      EXPORTING
        io_session = lo_session
      CHANGING
        ct_states  = lt_states ).

    lt_dynamic_lists = zcl_gg_host_compatibility=>get_selection_list_values( ).
    LOOP AT lt_dynamic_lists INTO DATA(ls_dynamic_list).
      READ TABLE lt_controls ASSIGNING <ls_control>
        WITH KEY name = ls_dynamic_list-id.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      CLEAR <ls_control>-fixed_values.
      LOOP AT ls_dynamic_list-values INTO DATA(ls_dynamic_value).
        APPEND VALUE #(
          key  = ls_dynamic_value-key
          text = ls_dynamic_value-text )
          TO <ls_control>-fixed_values.
      ENDLOOP.
    ENDLOOP.

    capture_navigation(
      EXPORTING
        io_session = lo_session
        ix_flow    = lx_flow
      CHANGING
        cs_result  = rs_result ).

    destination_pbo(
      EXPORTING
        io_program        = io_program
        io_flow           = lo_flow
        io_session        = lo_session
        io_resumable      = io_resumable
        iv_screen         = lv_screen
        iv_resume_enabled = xsdbool( iv_submitted = abap_false AND iv_resume_first = abap_false )
        iv_continuation   = iv_resume_continuation
        iv_execute_pbo    = abap_false
      CHANGING
        cs_context        = ls_context
        ct_values         = lt_values
        ct_states         = lt_states ).

    rs_result-modal_returned = lv_returned_from_modal.

    IF lx_flow IS BOUND
        AND ( lx_flow->mv_kind = zcx_gg_control_flow=>kind_call_screen
        OR lx_flow->mv_kind = zcx_gg_control_flow=>kind_leave_screen
        OR lx_flow->mv_kind = zcx_gg_control_flow=>kind_leave_list
        OR lx_flow->mv_kind = zcx_gg_control_flow=>kind_leave_to_screen )
        AND lv_screen IS NOT INITIAL.
      destination_pbo(
        EXPORTING
          io_program        = io_program
          io_flow           = lo_flow
          io_session        = lo_session
          io_resumable      = io_resumable
          iv_screen         = lv_screen
          iv_resume_enabled = lv_returned_from_modal
          iv_continuation   = iv_resume_continuation
          iv_execute_pbo    = abap_true
        CHANGING
          cs_context        = ls_context
          ct_values         = lt_values
          ct_states         = lt_states ).
    ENDIF.

    rs_result-screen = lv_screen.
    rs_result-values = lt_values.
    rs_result-states = lt_states.
    rs_result-screens = lt_screens.
    rs_result-controls = lt_controls.
    rs_result-context_menu = lo_context_menu.
    rs_result-context_field = lv_context_menu_field.
    rs_result-flow = lt_steps.
    rs_result-messages = lo_session->get_messages( ).
    rs_result-popup = lo_session->zif_gg_session_v1~get_compatibility( )->get_popup( ).
    rs_result-status = lo_session->get_status( ).
    apply_action_receipt(
      EXPORTING
        iv_receipt         = iv_action_receipt
        iv_previous_status = lv_previous_status
      CHANGING
        ct_values          = lt_values
        cs_status          = rs_result-status
        ct_messages        = rs_result-messages ).
    rs_result-values = lt_values.
    rs_result-title = lo_session->get_title( ).
    rs_result-cursor = lo_session->get_cursor( ).
    rs_result-lines = lo_list->finish_output( ).
    rs_result-live_list = lo_list.
    rs_result-render_lines = lo_list->get_render_lines( ).
    ls_screen = shown_screen(
      it_screens  = lt_screens
      iv_screen   = lv_screen
      iv_terminal = rs_result-terminal_state
      iv_title    = lo_session->get_window_title( ) ).
    keep_window_title(
      io_session = lo_session
      is_screen  = ls_screen
      is_result  = rs_result ).
    lv_session_id = COND #( WHEN iv_session_id IS INITIAL
      THEN next_run_id( ) ELSE iv_session_id ).
    lv_page_id = COND #( WHEN iv_page_id IS INITIAL
      THEN |{ lv_session_id }-1| ELSE iv_page_id ).
    rs_result-session_id = lv_session_id.
    rs_result-page_id = lv_page_id.
    lv_controls_html = render_controls_html(
      iv_session_id = lv_session_id
      iv_page_id    = lv_page_id
      it_controls   = lt_controls ).
    lv_list_page = xsdbool(
      lo_session->is_dialog_suppressed( ) = abap_true
      OR lo_list->is_entered( ) = abap_true ).
    rs_result-page_kind = COND #( WHEN lv_list_page = abap_true
                                  THEN zif_gg_host_html_v1=>page_list
                                  ELSE zif_gg_host_html_v1=>page_dynpro ).
    rs_result-list_return_screen = COND #(
      WHEN lv_list_page = abap_true
      THEN COND #( WHEN lo_session->get_next_screen( ) IS INITIAL
                         OR lo_session->get_next_screen( ) = '0000'
                   THEN iv_screen
                   ELSE lo_session->get_next_screen( ) ) ).
    rs_result-title = COND string(
      WHEN lv_list_page = abap_true AND lo_list->get_title( ) IS NOT INITIAL
      THEN lo_list->get_title( )
      ELSE rs_result-title ).
    zcl_gg_gui_runtime=>set_window_title( COND #( WHEN rs_result-title IS INITIAL THEN ls_screen-title ELSE rs_result-title ) ).
* What the frontend services handed to the browser goes with either page.
    DATA(lt_frontend_actions) = CAST zcl_gg_host_compatibility(
      lo_session->zif_gg_session_v1~get_compatibility( ) )->get_downloads( ).
    rs_result-html = COND string(
      WHEN lv_list_page = abap_true
      THEN zcl_gg_host_renderer=>render_list(
        iv_session_id   = lv_session_id
        iv_page_id      = lv_page_id
        iv_title        = COND string( WHEN rs_result-title IS INITIAL THEN 'ABAP list' ELSE rs_result-title )
        it_lines        = rs_result-render_lines
        is_context      = VALUE #( processor = zif_gg_session_types_v1=>processor_list )
        is_status       = rs_result-status
        it_actions      = VALUE #( ( kind = zif_gg_host_html_v1=>action_back ) )
        it_messages     = rs_result-messages
        is_list_outcome = VALUE #( downloads = lt_frontend_actions ) )
      ELSE zcl_gg_host_renderer=>render_dynpro(
        iv_session_id     = lv_session_id
        iv_page_id        = lv_page_id
        is_screen         = ls_screen
        iv_title          = rs_result-title
        is_modal_position = rs_result-modal_position
        is_status         = rs_result-status
        is_cursor         = rs_result-cursor
        it_controls       = lt_controls
        it_values         = lt_values
        it_states         = lt_states
        iv_help_text      = rs_result-help_text
        iv_help_name      = CONV string( rs_result-help_name )
        it_help_values    = rs_result-help_values
        is_popup          = rs_result-popup
        it_messages       = rs_result-messages
        io_menu           = lo_context_menu
        iv_menu_field     = CONV string( lv_context_menu_field )
        iv_controls_html  = lv_controls_html
        iv_dialogs_html   = zcl_gg_gui_runtime=>render_dialogs_html(
          zcl_gg_host_renderer=>sapevent_transport(
            iv_session_id = lv_session_id
            iv_page_id    = lv_page_id ) )
        it_downloads      = lt_frontend_actions ) ).
    rs_result-html = zcl_gg_host_renderer=>with_docks(
      iv_html  = rs_result-html
      is_docks = zcl_gg_gui_runtime=>render_docks(
        iv_screen   = COND #( WHEN lv_list_page = abap_true THEN `0120` ELSE CONV string( ls_screen-number ) )
        is_sapevent = zcl_gg_host_renderer=>sapevent_transport(
          iv_session_id = lv_session_id
          iv_page_id    = lv_page_id ) ) ).
    render_terminal_page(
      EXPORTING
        iv_session_id = lv_session_id
        iv_page_id    = lv_page_id
      CHANGING
        cs_result     = rs_result ).
    rs_result-page = VALUE #(
      session_id = lv_session_id
      page_id    = lv_page_id
      kind       = rs_result-page_kind
      processor  = COND #( WHEN rs_result-page_kind = zif_gg_host_html_v1=>page_list
                           THEN zif_gg_session_types_v1=>processor_list
                           ELSE zif_gg_session_types_v1=>processor_dynpro )
      screen     = rs_result-screen
      status     = rs_result-status
      terminal   = rs_result-terminal_state
      messages   = rs_result-messages
      title      = COND string( WHEN rs_result-title IS INITIAL THEN ls_screen-title ELSE rs_result-title )
      html       = rs_result-html ).
    add_page_actions(
      EXPORTING
        iv_terminal = rs_result-terminal_state
      CHANGING
        ct_actions  = rs_result-page-actions ).
    zcl_gg_host_compatibility=>set_current( lo_previous_compatibility ).
  ENDMETHOD.

  METHOD process_modules.
    DATA lv_after_module TYPE zif_gg_dynpro_types_v1=>ty_module_name.
    DATA lv_submit_allowed TYPE abap_bool.
    DATA lt_steps TYPE zcl_gg_host_dynpro_flow=>ty_steps.
    DATA ls_step TYPE zcl_gg_host_dynpro_flow=>ty_step.
    DATA ls_module TYPE zcl_gg_host_dynpro_flow=>ty_module.
    DATA lv_table_control TYPE zif_gg_dynpro_types_v1=>ty_field_name.
    DATA lv_table_lines TYPE i.
    DATA lv_table_start TYPE i.
    DATA lv_table_end TYPE i.
    DATA lv_has_steps TYPE abap_bool.
    DATA lv_subscreen TYPE zif_gg_dynpro_types_v1=>ty_screen_number.
    DATA lt_active_screens TYPE zcl_gg_host_dynpro_builder=>ty_screens.
    DATA lt_active_subscreens TYPE ty_active_subscreens.
    DATA lv_event_kind TYPE string.
    DATA lv_ucomm TYPE zif_gg_dynpro_types_v1=>ty_ucomm.
    DATA lv_submitted TYPE abap_bool.

    lt_steps = io_flow->get_steps( ).
    lv_has_steps = xsdbool(
      line_exists( lt_steps[ screen = iv_screen phase = 'PBO' ] )
      OR line_exists( lt_steps[ screen = iv_screen phase = 'PAI' ] ) ).

* The screen starts with its static next screen; SET SCREEN in PBO or PAI
* replaces it. A screen built without one stays where it is.
    io_session->zif_gg_dialog_session_v1~set_next_screen( COND #(
      WHEN iv_next_screen IS INITIAL THEN iv_screen
      ELSE iv_next_screen ) ).

    IF iv_replay_pbo = abap_false.
      shown_subscreens(
        EXPORTING
          it_steps             = lt_steps
          iv_screen            = iv_screen
          it_values            = ct_values
        CHANGING
          ct_active_subscreens = lt_active_subscreens
          ct_active_screens    = lt_active_screens ).
    ELSEIF lv_has_steps = abap_true.
      LOOP AT lt_steps INTO ls_step
          WHERE screen = iv_screen AND phase = 'PBO'.
        CASE ls_step-kind.
          WHEN 'BEGIN_TABLE_LOOP'.
            lv_table_control = ls_step-table_loop-table_control.
            table_loop_bounds(
              EXPORTING
                iv_screen        = iv_screen
                iv_table_control = lv_table_control
                it_controls      = it_controls
                it_values        = ct_values
              IMPORTING
                ev_lines         = lv_table_lines
                ev_start         = lv_table_start
                ev_end           = lv_table_end
                ev_visible       = cs_context-loop_count ).
          WHEN 'END_TABLE_LOOP'.
            CLEAR: lv_table_control, lv_table_lines, lv_table_start, lv_table_end.
          WHEN 'SUBSCREEN'.
            lv_subscreen = resolve_subscreen(
              is_call   = ls_step-subscreen
              it_values = ct_values ).
            IF lv_subscreen IS NOT INITIAL AND lv_subscreen <> '0000'.
              DELETE lt_active_subscreens
                WHERE area = ls_step-subscreen-area.
              APPEND VALUE #( area   = ls_step-subscreen-area
                              screen = lv_subscreen ) TO lt_active_subscreens.
              IF NOT line_exists( lt_active_screens[ number = lv_subscreen ] ).
                APPEND VALUE #( number = lv_subscreen ) TO lt_active_screens.
              ENDIF.
              execute_subscreen_output(
                EXPORTING
                  io_program = io_program
                  io_flow    = io_flow
                  io_session = io_session
                  iv_screen  = lv_subscreen
                CHANGING
                  cs_context = cs_context
                  ct_values  = ct_values
                  ct_states  = ct_states ).
            ENDIF.
          WHEN 'MODULE'.
            execute_output_step(
              EXPORTING
                io_program       = io_program
                io_session       = io_session
                iv_screen        = iv_screen
                is_step          = ls_step
                iv_table_control = lv_table_control
                iv_table_start   = lv_table_start
                iv_table_end     = lv_table_end
                iv_table_lines   = lv_table_lines
              CHANGING
                cs_context       = cs_context
                ct_values        = ct_values
                ct_states        = ct_states ).
        ENDCASE.
      ENDLOOP.
    ELSE.
      run_output_modules(
        EXPORTING
          io_program = io_program
          io_flow    = io_flow
          io_session = io_session
          iv_screen  = iv_screen
        CHANGING
          cs_context = cs_context
          ct_values  = ct_values
          ct_states  = ct_states ).
    ENDIF.

    prepare_context_menu(
      EXPORTING
        io_program    = io_program
        io_session    = io_session
        iv_screen     = iv_screen
        it_controls   = it_controls
      CHANGING
        co_menu       = co_menu
        cv_menu_field = cv_menu_field ).

* Control Framework: the controls get what their HTML posted, and a system
* event goes to its handlers, before PAI. After a system event PAI
* runs only when a handler set a new OK code.
    lv_ucomm = iv_ucomm.
    lv_submitted = iv_submitted.
    lv_after_module = iv_after_module.
    process_frontend(
      EXPORTING
        iv_ok_code   = iv_ok_code
      IMPORTING
        ev_kind      = lv_event_kind
      CHANGING
        cv_ucomm     = lv_ucomm
        cv_submitted = lv_submitted
        ct_values    = ct_values ).
    send_control_message( io_session ).

    lv_submit_allowed = validate_submission(
      io_session        = io_session
      it_controls       = it_controls
      it_active_screens = lt_active_screens
      iv_screen         = iv_screen
      iv_ucomm          = lv_ucomm
      iv_submitted      = lv_submitted
      io_menu           = co_menu
      iv_from_program   = xsdbool( lv_event_kind = 'S' ) ).

    DATA(lv_exit_command) = is_exit_command( io_session  = io_session
                                             it_controls = it_controls
                                             iv_screen   = iv_screen
                                             iv_ucomm    = lv_ucomm ).
    IF lv_submitted = abap_true AND lv_submit_allowed = abap_true.
      check_required( io_session  = io_session
                      it_controls = it_controls
                      iv_screen   = iv_screen
                      iv_exit     = lv_exit_command
                      it_values   = ct_values
                      it_states   = ct_states ).
      IF lv_has_steps = abap_true.
        CLEAR lv_table_control.
        LOOP AT lt_steps INTO ls_step
            WHERE screen = iv_screen AND phase = 'PAI'.
          IF lv_after_module IS NOT INITIAL.
            IF ls_step-kind = 'MODULE' AND ls_step-module-name = lv_after_module.
              CLEAR lv_after_module.
            ENDIF.
            CONTINUE.
          ENDIF.
          CASE ls_step-kind.
            WHEN 'BEGIN_TABLE_LOOP'.
              lv_table_control = ls_step-table_loop-table_control.
              table_loop_bounds(
                EXPORTING
                  iv_screen        = iv_screen
                  iv_table_control = lv_table_control
                  it_controls      = it_controls
                  it_values        = ct_values
                IMPORTING
                  ev_lines         = lv_table_lines
                  ev_start         = lv_table_start
                  ev_end           = lv_table_end
                  ev_visible       = cs_context-loop_count ).
            WHEN 'END_TABLE_LOOP'.
              CLEAR: lv_table_control, lv_table_lines, lv_table_start, lv_table_end.
            WHEN 'SUBSCREEN'.
              lv_subscreen = resolve_subscreen(
                is_call   = ls_step-subscreen
                it_values = ct_values ).
              IF lv_subscreen IS INITIAL OR lv_subscreen = '0000'.
                READ TABLE lt_active_subscreens INTO DATA(ls_active_subscreen)
                  WITH KEY area = ls_step-subscreen-area.
                lv_subscreen = COND #( WHEN sy-subrc = 0
                                       THEN ls_active_subscreen-screen
                                       ELSE lv_subscreen ).
              ENDIF.
              IF lv_subscreen IS NOT INITIAL AND lv_subscreen <> '0000'.
                execute_subscreen_input(
                  EXPORTING
                    io_program = io_program
                    io_flow    = io_flow
                    io_session = io_session
                    iv_screen  = lv_subscreen
                    iv_ucomm   = lv_ucomm
                    iv_ok_code = iv_ok_code
                  CHANGING
                    cs_context = cs_context
                    ct_values  = ct_values ).
              ENDIF.
            WHEN 'MODULE'.
              IF ls_step-module-at_exit_command = abap_true AND lv_exit_command = abap_false.
                CONTINUE.
              ENDIF.
              io_session->set_field_context( field_context( it_steps = lt_steps
                                                            is_step  = ls_step ) ).
              execute_input_step(
                EXPORTING
                  io_program       = io_program
                  io_session       = io_session
                  iv_screen        = iv_screen
                  is_step          = ls_step
                  iv_ucomm         = lv_ucomm
                  iv_ok_code       = iv_ok_code
                  iv_table_control = lv_table_control
                  iv_table_start   = lv_table_start
                  iv_table_end     = lv_table_end
                  iv_table_lines   = lv_table_lines
                CHANGING
                  cs_context       = cs_context
                  ct_values        = ct_values ).
          ENDCASE.
        ENDLOOP.
      ELSE.
        LOOP AT io_flow->get_modules( ) INTO ls_module
            WHERE screen = iv_screen AND phase = 'PAI'.
          IF lv_after_module IS NOT INITIAL.
            IF ls_module-module-name = lv_after_module.
              CLEAR lv_after_module.
            ENDIF.
            CONTINUE.
          ENDIF.
          IF ls_module-module-at_exit_command = abap_true AND lv_exit_command = abap_false.
            CONTINUE.
          ENDIF.
          io_session->set_event( 'PROCESS AFTER INPUT' ).
          cs_context-screen = iv_screen.
          cs_context-module = ls_module-module-name.
          cs_context-ucomm = lv_ucomm.
          io_program->process_input_module(
            EXPORTING
              is_context = cs_context
              io_session = io_session
            CHANGING
              ct_values  = ct_values ).
          apply_cfw_ok_code(
            EXPORTING
              iv_ok_code = iv_ok_code
            CHANGING
              ct_values  = ct_values ).
        ENDLOOP.
      ENDIF.
      follow_next_screen( io_session = io_session
                          iv_screen  = iv_screen ).
    ENDIF.

* An application event the program did not dispatch in PAI goes to its
* handlers now, before the PBO that follows PAI.
    IF lv_event_kind = 'A'.
      dispatch_after_input(
        EXPORTING
          io_program = io_program
          io_session = io_session
        CHANGING
          ct_values  = ct_values ).
    ENDIF.
    send_control_message( io_session ).

    refresh_after_input(
      EXPORTING
        io_program    = io_program
        io_flow       = io_flow
        io_session    = io_session
        iv_screen     = iv_screen
        iv_submitted  = lv_submitted
        iv_allowed    = lv_submit_allowed
        it_controls   = it_controls
      CHANGING
        cs_context    = cs_context
        ct_values     = ct_values
        ct_states     = ct_states
        co_menu       = co_menu
        cv_menu_field = cv_menu_field ).

    process_requests( EXPORTING io_program = io_program
                                io_flow = io_flow
                                io_session = io_session
      iv_screen = iv_screen
                                iv_value_request = iv_value_request
                                iv_help_request = iv_help_request
      it_values = ct_values CHANGING cs_context = cs_context ct_help_values = ct_help_values cv_help_text = cv_help_text ).
  ENDMETHOD.

  METHOD process_requests.
    IF iv_value_request IS NOT INITIAL.
      cs_context-screen = iv_screen.
      cs_context-field = iv_value_request.
      LOOP AT io_flow->get_modules( ) INTO DATA(ls_module)
          WHERE screen = iv_screen AND phase = 'POV'.
        io_session->set_event( 'PROCESS ON VALUE-REQUEST' ).
        cs_context-module = ls_module-module-name.
        ct_help_values = io_program->process_on_value_request(
          is_context = cs_context
          it_values  = it_values
          io_session = io_session ).
      ENDLOOP.
    ENDIF.

    IF iv_help_request IS NOT INITIAL.
      cs_context-screen = iv_screen.
      cs_context-field = iv_help_request.
      LOOP AT io_flow->get_modules( ) INTO ls_module
          WHERE screen = iv_screen AND phase = 'POH'.
        io_session->set_event( 'PROCESS ON HELP-REQUEST' ).
        cs_context-module = ls_module-module-name.
        cv_help_text = io_program->process_on_help_request(
          is_context = cs_context
          it_values  = it_values
          io_session = io_session ).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD is_exit_command.
* The functions of type E of the screen's status run AT EXIT-COMMAND. A
* status without function keys, set by hand, leaves that to BACK; ECAN is
* the workbench's own way out.
    DATA(ls_status) = io_session->get_status( ).
    DATA(lt_exit_ucomm) = ls_status-exit_ucomm.
    rv_exit = xsdbool(
      iv_ucomm = 'ECAN'
      OR ( iv_ucomm = 'BACK' AND ls_status-pf_actions IS INITIAL )
      OR line_exists( lt_exit_ucomm[ table_line = iv_ucomm ] )
      OR line_exists( it_controls[ screen       = iv_screen
                                   ucomm        = iv_ucomm
                                   exit_command = abap_true ] ) ).
  ENDMETHOD.

  METHOD check_required.
* PAI starts only with every required field filled, unless a
* function of type E runs AT EXIT-COMMAND. The fields stay open and the
* cursor goes to the first empty one.
    IF iv_exit = abap_true.
      RETURN.
    ENDIF.
    LOOP AT empty_required(
        it_states   = it_states
        it_values   = it_values
        it_controls = it_controls
        iv_screen   = iv_screen ) INTO DATA(ls_state).
      io_session->zif_gg_dialog_session_v1~set_cursor( VALUE #( field = ls_state-name row = ls_state-row ) ).
      io_session->zif_gg_session_v1~message( VALUE #(
        type  = zif_gg_session_types_v1=>message_type_error
        text  = `Fill in all required entry fields`
        field = ls_state-name ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD misses_required.
    rv_misses = xsdbool( empty_required(
      it_states   = is_result-states
      it_values   = is_result-values
      it_controls = is_result-controls
      iv_screen   = is_result-screen ) IS NOT INITIAL ).
  ENDMETHOD.

  METHOD empty_required.
    LOOP AT it_states INTO DATA(ls_state)
        WHERE required = abap_true AND input = abap_true.
      IF ls_state-visible = abap_false OR ls_state-enabled = abap_false
          OR ( ls_state-container IS NOT INITIAL AND ls_state-row = 0 ).
        CONTINUE.
      ENDIF.
      IF NOT line_exists( it_controls[ screen = iv_screen name = ls_state-name ] )
          AND NOT line_exists( it_controls[ screen = iv_screen state_name = ls_state-name ] ).
        CONTINUE.
      ENDIF.
      READ TABLE it_values INTO DATA(ls_value)
        WITH KEY container = ls_state-container name = ls_state-name row = ls_state-row.
      IF sy-subrc = 0 AND ls_value-value IS NOT INITIAL.
        CONTINUE.
      ENDIF.
      INSERT ls_state INTO TABLE rt_states.
    ENDLOOP.
  ENDMETHOD.

  METHOD shown.
    rs_shown = VALUE #(
      screen = is_result-screen
      states = is_result-states
      status = is_result-status
      title  = is_result-title ).
  ENDMETHOD.

  METHOD apply_shown.
    CLEAR ev_applied.
    IF is_shown-screen IS INITIAL OR is_shown-screen <> iv_screen.
      RETURN.
    ENDIF.
    ev_applied = abap_true.
    ct_states = is_shown-states.
    IF is_shown-status IS NOT INITIAL.
      io_session->zif_gg_dialog_session_v1~set_status( is_shown-status ).
    ENDIF.
    io_session->zif_gg_dialog_session_v1~set_title( is_shown-title ).
  ENDMETHOD.

  METHOD run_output_modules.
    LOOP AT io_flow->get_modules( ) INTO DATA(ls_module)
        WHERE screen = iv_screen AND phase = 'PBO'.
      io_session->set_event( 'PROCESS BEFORE OUTPUT' ).
      cs_context-screen = iv_screen.
      cs_context-module = ls_module-module-name.
      CLEAR cs_context-ucomm.
      io_program->process_output_module(
        EXPORTING
          is_context = cs_context
          io_session = io_session
        CHANGING
          ct_values  = ct_values
          ct_states  = ct_states ).
    ENDLOOP.
  ENDMETHOD.

  METHOD shown_subscreens.
    LOOP AT it_steps INTO DATA(ls_step)
        WHERE screen = iv_screen AND phase = 'PBO' AND kind = 'SUBSCREEN'.
      DATA(lv_subscreen) = resolve_subscreen(
        is_call   = ls_step-subscreen
        it_values = it_values ).
      IF lv_subscreen IS INITIAL OR lv_subscreen = '0000'.
        CONTINUE.
      ENDIF.
      DELETE ct_active_subscreens WHERE area = ls_step-subscreen-area.
      APPEND VALUE #( area   = ls_step-subscreen-area
                      screen = lv_subscreen ) TO ct_active_subscreens.
      IF NOT line_exists( ct_active_screens[ number = lv_subscreen ] ).
        APPEND VALUE #( number = lv_subscreen ) TO ct_active_screens.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD follow_next_screen.
* At the end of PAI the next screen follows, unless it is this one.
    DATA(lv_next_screen) = io_session->get_next_screen( ).
    IF lv_next_screen <> iv_screen.
      io_session->zif_gg_dialog_session_v1~leave_to_screen( lv_next_screen ).
    ENDIF.
  ENDMETHOD.

  METHOD seed_table_states.
    DATA ls_state TYPE zif_gg_dynpro_types_v1=>ty_state.

    LOOP AT it_controls INTO DATA(ls_table_column)
        WHERE kind = 'TABLE_COLUMN'.
      LOOP AT it_values INTO DATA(ls_value)
          WHERE container = ls_table_column-parent
            AND name = ls_table_column-name
            AND row > 0.
        READ TABLE ct_states INTO ls_state
          WITH KEY container = ls_table_column-parent
                   name = COND #( WHEN ls_table_column-state_name IS INITIAL
                                  THEN ls_table_column-name
                                  ELSE ls_table_column-state_name )
                   row = 0.
        IF sy-subrc = 0.
          ls_state-row = ls_value-row.
          INSERT ls_state INTO TABLE ct_states.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD table_line_count.
    LOOP AT it_values INTO DATA(ls_value)
        WHERE container = iv_container.
      IF ls_value-row > rv_lines.
        rv_lines = ls_value-row.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD table_value_count.
    LOOP AT it_values TRANSPORTING NO FIELDS
        WHERE container = iv_container.
      rv_lines = rv_lines + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD table_loop_bounds.
    DATA lv_visible_rows TYPE i.

* The program's CONTROLS structure says how many lines the table has and
* which one is shown first; without LINES the table's rows count.
    ev_lines = table_line_count(
      it_values    = it_values
      iv_container = iv_table_control ).
    READ TABLE it_values INTO DATA(ls_lines)
      WITH KEY container = `` name = |{ iv_table_control }-LINES| row = 0.
    IF sy-subrc = 0 AND ls_lines-value CO ' 0123456789' AND CONV i( ls_lines-value ) > 0.
      ev_lines = ls_lines-value.
    ENDIF.
    ev_start = 1.
    READ TABLE it_values INTO DATA(ls_top_line)
      WITH KEY container = `` name = |{ iv_table_control }-TOP_LINE| row = 0.
    IF sy-subrc = 0 AND ls_top_line-value CO ' 0123456789' AND ls_top_line-value IS NOT INITIAL.
      ev_start = ls_top_line-value.
    ENDIF.
    IF ev_start <= 0.
      ev_start = 1.
    ENDIF.
    READ TABLE it_controls INTO DATA(ls_control)
      WITH KEY screen = iv_screen kind = 'TABLE_CONTROL'
               name = iv_table_control.
    IF sy-subrc = 0.
      lv_visible_rows = ls_control-visible_rows.
    ENDIF.
    IF lv_visible_rows <= 0.
      lv_visible_rows = 1.
    ENDIF.
    ev_visible = lv_visible_rows.
    ev_end = ev_start + lv_visible_rows - 1.
    IF ev_end > ev_lines.
      ev_end = ev_lines.
    ENDIF.
  ENDMETHOD.

  METHOD execute_output_step.
    DATA lv_table_row TYPE i.
    DATA ls_context TYPE zif_gg_dynpro_types_v1=>ty_module_context.

    io_session->set_event( 'PROCESS BEFORE OUTPUT' ).
    ls_context = cs_context.
    ls_context-screen = iv_screen.
    ls_context-module = is_step-module-name.
    CLEAR ls_context-ucomm.
    IF iv_table_control IS INITIAL.
      CLEAR: ls_context-table_control, ls_context-row,
             ls_context-loop_index, ls_context-loop_lines.
      io_program->process_output_module(
        EXPORTING
          is_context = ls_context
          io_session = io_session
        CHANGING
          ct_values  = ct_values
          ct_states  = ct_states ).
    ELSEIF iv_table_end >= iv_table_start.
      lv_table_row = iv_table_start.
      WHILE lv_table_row <= iv_table_end.
        ls_context-table_control = iv_table_control.
        ls_context-row = lv_table_row.
        ls_context-loop_index = lv_table_row - iv_table_start + 1.
        ls_context-loop_lines = iv_table_lines.
        io_program->process_output_module(
          EXPORTING
            is_context = ls_context
            io_session = io_session
          CHANGING
            ct_values  = ct_values
            ct_states  = ct_states ).
        lv_table_row = lv_table_row + 1.
      ENDWHILE.
    ENDIF.
  ENDMETHOD.

  METHOD lock_after_error.
    DATA lv_raised TYPE abap_bool.
    DATA lt_open TYPE string_table.

    io_session->get_error_fields(
      IMPORTING
        ev_raised = lv_raised
        et_fields = lt_open ).
    IF lv_raised = abap_false.
      RETURN.
    ENDIF.
    IF lt_open IS NOT INITIAL.
      io_session->zif_gg_dialog_session_v1~set_cursor( VALUE #( field = lt_open[ 1 ] ) ).
    ENDIF.
    LOOP AT ct_states ASSIGNING FIELD-SYMBOL(<ls_state>) WHERE input = abap_true.
      IF NOT line_exists( lt_open[ table_line = <ls_state>-name ] ).
        <ls_state>-input = abap_false.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD field_context.
    DATA lv_index TYPE i.

    lv_index = is_step-order - 1.
    IF is_step-chain_depth = 0.
      READ TABLE it_steps INTO DATA(ls_previous) INDEX lv_index.
      IF sy-subrc = 0 AND ls_previous-kind = 'FIELD' AND ls_previous-chain_depth = 0.
        APPEND ls_previous-field TO rt_fields.
      ENDIF.
      RETURN.
    ENDIF.
    WHILE lv_index > 0.
      READ TABLE it_steps INTO DATA(ls_step) INDEX lv_index.
      IF ls_step-kind = 'BEGIN_CHAIN'.
        EXIT.
      ENDIF.
      lv_index = lv_index - 1.
    ENDWHILE.
    LOOP AT it_steps INTO ls_step FROM lv_index + 1.
      CASE ls_step-kind.
        WHEN 'END_CHAIN'.
          EXIT.
        WHEN 'FIELD'.
          APPEND ls_step-field TO rt_fields.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD execute_input_step.
    DATA lv_table_row TYPE i.

    IF is_step-module-on_request = abap_true
        AND ( iv_ucomm = 'RESET' OR iv_ucomm = 'BACK' OR iv_ucomm = 'CANCEL' ).
      RETURN.
    ENDIF.
    io_session->set_event( 'PROCESS AFTER INPUT' ).
    cs_context-screen = iv_screen.
    cs_context-module = is_step-module-name.
    cs_context-ucomm = iv_ucomm.
    IF iv_table_control IS INITIAL.
      io_program->process_input_module(
        EXPORTING
          is_context = cs_context
          io_session = io_session
        CHANGING
          ct_values  = ct_values ).
      apply_cfw_ok_code(
        EXPORTING
          iv_ok_code = iv_ok_code
        CHANGING
          ct_values  = ct_values ).
    ELSEIF iv_table_end >= iv_table_start.
      lv_table_row = iv_table_start.
      WHILE lv_table_row <= iv_table_end.
        cs_context-table_control = iv_table_control.
        cs_context-row = lv_table_row.
        cs_context-loop_index = lv_table_row - iv_table_start + 1.
        cs_context-loop_lines = iv_table_lines.
        io_program->process_input_module(
          EXPORTING
            is_context = cs_context
            io_session = io_session
          CHANGING
            ct_values  = ct_values ).
        apply_cfw_ok_code(
          EXPORTING
            iv_ok_code = iv_ok_code
          CHANGING
            ct_values  = ct_values ).
        lv_table_row = lv_table_row + 1.
      ENDWHILE.
    ENDIF.
  ENDMETHOD.

  METHOD execute_subscreen_output.
    LOOP AT io_flow->get_steps( ) INTO DATA(ls_step)
        WHERE screen = iv_screen AND phase = 'PBO' AND kind = 'MODULE'.
      execute_output_step(
        EXPORTING
          io_program       = io_program
          io_session       = io_session
          iv_screen        = iv_screen
          is_step          = ls_step
          iv_table_control = ``
          iv_table_start   = 1
          iv_table_end     = 0
          iv_table_lines   = 0
        CHANGING
          cs_context       = cs_context
          ct_values        = ct_values
          ct_states        = ct_states ).
    ENDLOOP.
  ENDMETHOD.

  METHOD execute_subscreen_input.
    LOOP AT io_flow->get_steps( ) INTO DATA(ls_step)
        WHERE screen = iv_screen AND phase = 'PAI' AND kind = 'MODULE'.
      execute_input_step(
        EXPORTING
          io_program       = io_program
          io_session       = io_session
          iv_screen        = iv_screen
          is_step          = ls_step
          iv_ucomm         = iv_ucomm
          iv_ok_code       = iv_ok_code
          iv_table_control = ``
          iv_table_start   = 1
          iv_table_end     = 0
          iv_table_lines   = 0
        CHANGING
          cs_context       = cs_context
          ct_values        = ct_values ).
    ENDLOOP.
  ENDMETHOD.

  METHOD resolve_subscreen.
    DATA ls_subscreen_value TYPE zif_gg_dynpro_types_v1=>ty_value.

    rv_screen = is_call-screen.
    IF rv_screen IS INITIAL AND is_call-screen_field IS NOT INITIAL.
      READ TABLE it_values INTO ls_subscreen_value
        WITH KEY container = ``
                 name = is_call-screen_field
                 row = 0.
      IF sy-subrc = 0.
        rv_screen = ls_subscreen_value-value.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD modal_return_screen.
    READ TABLE it_screens INTO DATA(ls_screen) WITH KEY number = iv_screen.
    IF sy-subrc <> 0 OR ls_screen-modal = abap_false.
      RETURN.
    ENDIF.
    LOOP AT it_screens INTO DATA(ls_parent) WHERE modal = abap_false.
      rv_screen = ls_parent-number.
      EXIT.
    ENDLOOP.
  ENDMETHOD.

  METHOD process_frontend.
    ev_kind = cl_gui_cfw=>process_frontend( ).
    IF ev_kind <> 'S'.
      RETURN.
    ENDIF.
    cv_ucomm = cl_gui_cfw=>consume_new_ok_code( ).
    IF cv_ucomm IS INITIAL.
      cv_submitted = abap_false.
      RETURN.
    ENDIF.
    set_ok_code(
      EXPORTING
        iv_field  = iv_ok_code
        iv_ucomm  = cv_ucomm
      CHANGING
        ct_values = ct_values ).
  ENDMETHOD.

  METHOD send_control_message.
    DATA(lv_text) = cl_gui_cfw=>consume_message( ).
    IF lv_text IS NOT INITIAL.
      io_session->zif_gg_session_v1~message(
        is_message = VALUE #( type = zif_gg_session_types_v1=>message_type_success )
        ia_text    = lv_text ).
    ENDIF.
  ENDMETHOD.

  METHOD dispatch_after_input.
    IF cl_gui_cfw=>dispatch_pending( ) = abap_false.
      RETURN.
    ENDIF.
* The handlers changed the program's fields after PAI took them over; the
* screen values take them back for the PBO that follows.
    io_program->initialization(
      EXPORTING
        io_session = io_session
      CHANGING
        ct_values  = ct_values ).
  ENDMETHOD.

  METHOD destination_pbo.
    DATA lo_resumable TYPE REF TO zif_gg_resumable_v1.
    DATA lt_steps TYPE zcl_gg_host_dynpro_flow=>ty_steps.
    DATA lv_subscreen TYPE zif_gg_dynpro_types_v1=>ty_screen_number.

    IF iv_resume_enabled = abap_true AND iv_continuation IS NOT INITIAL.
      TRY.
          lo_resumable = io_resumable.
        CATCH cx_root.
          CLEAR lo_resumable.
      ENDTRY.
      IF lo_resumable IS NOT BOUND.
        TRY.
            lo_resumable ?= io_program.
          CATCH cx_root.
            CLEAR lo_resumable.
        ENDTRY.
      ENDIF.
      IF lo_resumable IS BOUND.
        TRY.
            lo_resumable->resume(
              is_resume  = VALUE #(
                continuation = VALUE #( id = iv_continuation )
                subrc        = 0 )
              io_session = io_session ).
            io_program->initialization(
              EXPORTING
                io_session = io_session
              CHANGING
                ct_values  = ct_values ).
          CATCH zcx_gg_control_flow.
        ENDTRY.
      ENDIF.
    ENDIF.
    IF iv_execute_pbo = abap_false.
      RETURN.
    ENDIF.

    ct_states = mt_static_states.
    seed_table_states(
      EXPORTING
        it_controls = mt_static_controls
        it_values   = ct_values
      CHANGING
        ct_states   = ct_states ).
    lt_steps = io_flow->get_steps( ).
    IF line_exists( lt_steps[ screen = iv_screen phase = 'PBO' ] ).
      LOOP AT lt_steps INTO DATA(ls_step)
          WHERE screen = iv_screen AND phase = 'PBO'.
        CASE ls_step-kind.
          WHEN 'MODULE'.
            execute_output_step(
              EXPORTING
                io_program       = io_program
                io_session       = io_session
                iv_screen        = iv_screen
                is_step          = ls_step
                iv_table_control = ``
                iv_table_start   = 1
                iv_table_end     = 0
                iv_table_lines   = 0
              CHANGING
                cs_context       = cs_context
                ct_values        = ct_values
                ct_states        = ct_states ).
          WHEN 'SUBSCREEN'.
            lv_subscreen = resolve_subscreen(
              is_call   = ls_step-subscreen
              it_values = ct_values ).
            IF lv_subscreen IS NOT INITIAL AND lv_subscreen <> '0000'.
              execute_subscreen_output(
                EXPORTING
                  io_program = io_program
                  io_flow    = io_flow
                  io_session = io_session
                  iv_screen  = lv_subscreen
                CHANGING
                  cs_context = cs_context
                  ct_values  = ct_values
                  ct_states  = ct_states ).
            ENDIF.
        ENDCASE.
      ENDLOOP.
    ELSE.
      LOOP AT io_flow->get_modules( ) INTO DATA(ls_module)
          WHERE screen = iv_screen AND phase = 'PBO'.
        io_session->set_event( 'PROCESS BEFORE OUTPUT' ).
        cs_context-screen = iv_screen.
        cs_context-module = ls_module-module-name.
        CLEAR cs_context-ucomm.
        io_program->process_output_module(
          EXPORTING
            is_context = cs_context
            io_session = io_session
          CHANGING
            ct_values  = ct_values
            ct_states  = ct_states ).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD refresh_after_input.
* PBO follows PAI: it shows what PAI changed, the fields, the
* controls and the GUI status.
    IF iv_submitted <> abap_true OR iv_allowed <> abap_true.
      RETURN.
    ENDIF.
    destination_pbo(
      EXPORTING
        io_program        = io_program
        io_flow           = io_flow
        io_session        = io_session
        iv_screen         = iv_screen
        iv_resume_enabled = abap_false
        iv_continuation   = ``
        iv_execute_pbo    = abap_true
      CHANGING
        cs_context        = cs_context
        ct_values         = ct_values
        ct_states         = ct_states ).
    prepare_context_menu(
      EXPORTING
        io_program    = io_program
        io_session    = io_session
        iv_screen     = iv_screen
        it_controls   = it_controls
      CHANGING
        co_menu       = co_menu
        cv_menu_field = cv_menu_field ).
  ENDMETHOD.

  METHOD restore_cursor.
    IF iv_cursor_field IS INITIAL.
      RETURN.
    ENDIF.
    io_session->zif_gg_session_v1~get_dialog( )->set_cursor( VALUE #(
      field = iv_cursor_field
      row   = iv_cursor_row ) ).
  ENDMETHOD.

  METHOD prepare_context_menu.
    DATA lo_context_menu_provider TYPE REF TO zif_gg_context_menu_v1.
    DATA ls_context_control TYPE zcl_gg_host_dynpro_builder=>ty_control_record.

    CLEAR: co_menu, cv_menu_field.
    READ TABLE it_controls INTO ls_context_control
      WITH KEY screen = iv_screen kind = 'INPUT' context_menu = abap_true.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    TRY.
        lo_context_menu_provider ?= io_program.
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lo_context_menu_provider IS BOUND.
      co_menu = lo_context_menu_provider->get_context_menu(
        iv_field   = ls_context_control-name
        io_session = io_session ).
      cv_menu_field = ls_context_control-name.
    ENDIF.
  ENDMETHOD.

  METHOD validate_submission.
    DATA(ls_status) = io_session->get_status( ).
    rv_allowed = abap_true.
* An OK code an event handler set with cl_gui_cfw=>set_new_ok_code is the
* program's own; only codes the user chose are checked against the screen.
    IF iv_from_program = abap_true.
      RETURN.
    ENDIF.
    IF iv_submitted = abap_true
        AND iv_ucomm <> 'GG_TREE_EVENT'
        AND io_menu IS BOUND
        AND context_command_present(
          io_menu  = io_menu
          iv_ucomm = iv_ucomm ) = abap_true
        AND context_command_enabled(
          io_menu  = io_menu
          iv_ucomm = iv_ucomm ) = abap_false.
      rv_allowed = abap_false.
      io_session->zif_gg_session_v1~message( VALUE #(
        type = zif_gg_session_types_v1=>message_type_error
        text = |Context command { iv_ucomm } is disabled| ) ).
      RETURN.
    ENDIF.
    IF iv_submitted = abap_true
        AND iv_ucomm <> 'GG_TREE_EVENT'
        AND iv_ucomm <> 'BACK'
        AND line_exists( ls_status-excluded_ucomm[ table_line = iv_ucomm ] ).
      rv_allowed = abap_false.
      io_session->zif_gg_session_v1~message( VALUE #(
        type = zif_gg_session_types_v1=>message_type_error
        text = |Command { iv_ucomm } is excluded on dynpro screen { iv_screen }| ) ).
      RETURN.
    ENDIF.
* Enter submits an empty function code, which no status has to activate.
    IF iv_submitted = abap_true
        AND iv_ucomm IS NOT INITIAL
        AND iv_ucomm <> 'GG_TREE_EVENT'
        AND iv_ucomm <> 'BACK'
        AND NOT line_exists( it_controls[ screen = iv_screen ucomm = iv_ucomm ] )
        AND NOT line_exists( ls_status-active_ucomm[ table_line = iv_ucomm ] )
        AND command_on_active_subscreen(
          it_controls       = it_controls
          it_active_screens = it_active_screens
          iv_ucomm          = iv_ucomm ) = abap_false.
      rv_allowed = abap_false.
      io_session->zif_gg_session_v1~message( VALUE #(
        type = zif_gg_session_types_v1=>message_type_error
        text = |Command { iv_ucomm } is not available on dynpro screen { iv_screen }| ) ).
    ENDIF.
  ENDMETHOD.

  METHOD context_command_present.
    IF io_menu IS NOT BOUND.
      RETURN.
    ENDIF.
    LOOP AT zcl_gg_context_menu_state=>get_items( io_menu = io_menu ) INTO DATA(ls_item).
      IF ls_item-fcode = iv_ucomm.
        rv_present = abap_true.
        RETURN.
      ENDIF.
      IF ls_item-submenu IS BOUND
          AND context_command_present(
            io_menu  = ls_item-submenu
            iv_ucomm = iv_ucomm ) = abap_true.
        rv_present = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD context_command_enabled.
    IF io_menu IS NOT BOUND.
      RETURN.
    ENDIF.
    LOOP AT zcl_gg_context_menu_state=>get_items( io_menu = io_menu ) INTO DATA(ls_item).
      IF ls_item-fcode = iv_ucomm.
        rv_enabled = xsdbool( ls_item-disabled = abap_false
                              AND ls_item-hidden = abap_false ).
        RETURN.
      ENDIF.
      IF ls_item-submenu IS BOUND
          AND context_command_present(
            io_menu  = ls_item-submenu
            iv_ucomm = iv_ucomm ) = abap_true.
        rv_enabled = context_command_enabled(
          io_menu  = ls_item-submenu
          iv_ucomm = iv_ucomm ).
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD command_on_active_subscreen.
    rv_allowed = abap_false.
    LOOP AT it_active_screens INTO DATA(ls_screen).
      IF line_exists( it_controls[ screen = ls_screen-number ucomm = iv_ucomm ] ).
        rv_allowed = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD clear_radio_siblings.
    FIELD-SYMBOLS <ls_value> TYPE zif_gg_dynpro_types_v1=>ty_value.

    LOOP AT it_input INTO DATA(ls_input)
        WHERE container IS INITIAL AND value = 'X'.
      READ TABLE it_controls INTO DATA(ls_selected)
        WITH KEY kind = 'RADIOBUTTON' name = ls_input-name.
      IF sy-subrc <> 0 OR ls_selected-group IS INITIAL.
        CONTINUE.
      ENDIF.
      LOOP AT it_controls INTO DATA(ls_sibling)
          WHERE kind = 'RADIOBUTTON'
            AND screen = ls_selected-screen
            AND group = ls_selected-group
            AND name <> ls_selected-name.
        READ TABLE ct_values ASSIGNING <ls_value>
          WITH KEY container = `` name = ls_sibling-name row = 0.
        IF sy-subrc = 0.
          CLEAR <ls_value>-value.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD add_page_actions.
    IF iv_terminal = abap_false.
      APPEND VALUE #( kind = zif_gg_host_html_v1=>action_submit ) TO ct_actions.
      APPEND VALUE #( kind  = zif_gg_host_html_v1=>action_back
                      ucomm = 'BACK' ) TO ct_actions.
    ENDIF.
  ENDMETHOD.

  METHOD drop_dialog_title.
    IF iv_modal = abap_true.
      io_session->zif_gg_dialog_session_v1~set_title( `` ).
    ENDIF.
  ENDMETHOD.

  METHOD keep_window_title.
* The title of a dialog box is that of its own window.
    IF is_screen-modal = abap_true OR is_result-modal_position IS NOT INITIAL.
      RETURN.
    ENDIF.
    io_session->set_window_title( COND #( WHEN is_result-title IS INITIAL THEN is_screen-title ELSE is_result-title ) ).
  ENDMETHOD.

  METHOD shown_screen.
    READ TABLE it_screens INTO rs_screen WITH KEY number = iv_screen.
    IF sy-subrc <> 0
        AND iv_screen IS NOT INITIAL
        AND iv_screen <> '0000'
        AND iv_terminal = abap_false.
      RAISE EXCEPTION TYPE zcx_gg_runtime_error
        EXPORTING
          iv_error = zcx_gg_runtime_error=>dynpro_not_found
          iv_text  = |Screen { iv_screen } does not exist|.
    ENDIF.
* Without SET TITLEBAR the window keeps its title, which is SAP before the
* program has shown anything.
    IF rs_screen-title IS INITIAL.
      rs_screen-title = COND #( WHEN iv_title IS INITIAL THEN `SAP` ELSE iv_title ).
    ENDIF.
  ENDMETHOD.

  METHOD render_terminal_page.
    IF cs_result-terminal_state = abap_true.
      cs_result-page_kind = zif_gg_host_html_v1=>page_terminal.
      cs_result-html = zcl_gg_host_renderer=>render_terminal(
        iv_session_id = iv_session_id
        iv_page_id    = iv_page_id
        iv_title      = 'Terminal'
        iv_text       = cs_result-terminal
        it_messages   = cs_result-messages ).
    ENDIF.
  ENDMETHOD.

  METHOD prepare_list.
    DATA lo_object TYPE REF TO object.
    DATA lo_transaction TYPE REF TO zif_gg_transaction_v1.
    DATA lo_events TYPE REF TO zif_gg_list_processing_v1.
    DATA ls_transaction TYPE zif_gg_transaction_v1=>ty_transaction.

    TRY.
        lo_object = CAST zcl_gg_host_report_dynpro( io_program )->get_provider( ).
      CATCH cx_sy_move_cast_error.
        lo_object = io_program.
    ENDTRY.
    TRY.
        lo_transaction ?= lo_object.
        DATA(lv_class_name) = cl_abap_classdescr=>get_class_name( lo_object ).
        REPLACE FIRST OCCURRENCE OF '\CLASS=' IN lv_class_name WITH ''.
        CALL METHOD (lv_class_name)=>('ZIF_GG_TRANSACTION_V1~GET_TRANSACTION')
          RECEIVING
            rs_transaction = ls_transaction.
      CATCH cx_sy_move_cast_error.
        CLEAR ls_transaction.
    ENDTRY.
    io_list->use_standard_heading( ls_transaction-description ).
    TRY.
        lo_events ?= lo_object.
      CATCH cx_sy_move_cast_error.
        RETURN.
    ENDTRY.
    io_list->set_handler(
      io_session = io_session
      io_handler = lo_events ).
    io_list->apply_settings( lo_events->get_settings( io_session ) ).
  ENDMETHOD.

  METHOD program_name.
    DATA lo_transaction TYPE REF TO zif_gg_transaction_v1.
    DATA lo_report_dynpro TYPE REF TO zcl_gg_host_report_dynpro.
    DATA ls_transaction TYPE zif_gg_transaction_v1=>ty_transaction.

    TRY.
        lo_report_dynpro ?= io_program.
        rv_program = lo_report_dynpro->get_program( ).
      CATCH cx_sy_move_cast_error.
        TRY.
            lo_transaction ?= io_program.
            DATA(lv_class_name) = cl_abap_classdescr=>get_class_name( io_program ).
            REPLACE FIRST OCCURRENCE OF '\CLASS=' IN lv_class_name WITH ''.
            CALL METHOD (lv_class_name)=>('ZIF_GG_TRANSACTION_V1~GET_TRANSACTION')
              RECEIVING
                rs_transaction = ls_transaction.
            rv_program = ls_transaction-program.
          CATCH cx_sy_move_cast_error.
            CLEAR rv_program.
        ENDTRY.
    ENDTRY.
  ENDMETHOD.

  METHOD render_controls_html.
    READ TABLE it_controls INTO DATA(ls_custom_control)
      WITH KEY kind = 'CUSTOM_CONTROL'.
    IF sy-subrc = 0.
      rv_html = zcl_gg_gui_runtime=>render_html(
        iv_document        = abap_false
        iv_container_name  = CONV string( ls_custom_control-name )
        is_sapevent        = zcl_gg_host_renderer=>sapevent_transport(
          iv_session_id = iv_session_id
          iv_page_id    = iv_page_id )
        iv_without_dialogs = abap_true ).
    ELSE.
      rv_html = zcl_gg_gui_runtime=>render_html(
        iv_document        = abap_false
        is_sapevent        = zcl_gg_host_renderer=>sapevent_transport(
          iv_session_id = iv_session_id
          iv_page_id    = iv_page_id )
        iv_without_dialogs = abap_true ).
    ENDIF.
  ENDMETHOD.

  METHOD apply_cfw_ok_code.
    DATA(lv_new_code) = cl_gui_cfw=>consume_new_ok_code( ).
    IF lv_new_code IS INITIAL.
      RETURN.
    ENDIF.
    set_ok_code(
      EXPORTING
        iv_field  = iv_ok_code
        iv_ucomm  = lv_new_code
      CHANGING
        ct_values = ct_values ).
  ENDMETHOD.

  METHOD ok_code_field.
    READ TABLE it_screens INTO DATA(ls_screen) WITH KEY number = iv_screen.
    IF sy-subrc = 0 AND ls_screen-ok_code IS NOT INITIAL.
      rv_field = ls_screen-ok_code.
    ELSE.
      rv_field = 'GV_OK_CODE'.
    ENDIF.
  ENDMETHOD.

  METHOD set_ok_code.
    READ TABLE ct_values ASSIGNING FIELD-SYMBOL(<ls_value>)
      WITH KEY container = `` name = iv_field row = 0.
    IF sy-subrc = 0.
      <ls_value>-value = iv_ucomm.
    ELSE.
      INSERT VALUE #( name = iv_field value = iv_ucomm ) INTO TABLE ct_values.
    ENDIF.
  ENDMETHOD.

  METHOD apply_action_receipt.
    " Action receipts are host chrome, not application effects. The program
    " must own any status or message returned after a dispatch.
    RETURN.
  ENDMETHOD.

  METHOD previous_status.
    READ TABLE it_values INTO DATA(ls_value)
      WITH KEY container = `` name = 'GV_STATUS' row = 0.
    IF sy-subrc = 0.
      rv_status = ls_value-value.
    ENDIF.
  ENDMETHOD.

  METHOD next_run_id.
    mv_run_id = mv_run_id + 1.
    rv_id = |DYNPRO-{ mv_run_id }|.
  ENDMETHOD.

  METHOD capture_navigation.
    DATA ls_continuation TYPE zif_gg_session_types_v1=>ty_continuation.
    DATA ls_screen_call TYPE zif_gg_session_types_v1=>ty_screen_call.
    DATA ls_transaction_call TYPE zif_gg_session_types_v1=>ty_transaction_call.
    DATA ls_submit_call TYPE zif_gg_session_types_v1=>ty_submit.

    IF ix_flow IS NOT BOUND.
      RETURN.
    ENDIF.
    ls_continuation = io_session->get_continuation( ).
    CASE ix_flow->mv_kind.
      WHEN zcx_gg_control_flow=>kind_call_screen.
        ls_screen_call = io_session->get_screen_call( ).
        cs_result-navigation = VALUE #(
          kind         = ix_flow->mv_kind
          target       = ls_screen_call-screen
          continuation = ls_continuation-id
          modal        = abap_true ).
      WHEN zcx_gg_control_flow=>kind_call_transaction
          OR zcx_gg_control_flow=>kind_leave_to_transaction.
        ls_transaction_call = io_session->get_transaction_call( ).
        cs_result-navigation = VALUE #(
          kind              = ix_flow->mv_kind
          target            = ls_transaction_call-tcode
          continuation      = ls_continuation-id
          skip_first_screen = ls_transaction_call-skip_first_screen
          initial_values    = ls_transaction_call-initial_values
          initial_ucomm     = ls_transaction_call-initial_ucomm ).
      WHEN zcx_gg_control_flow=>kind_submit_return.
        ls_submit_call = io_session->get_submit_call( ).
        cs_result-navigation = VALUE #(
          kind         = ix_flow->mv_kind
          target       = ls_submit_call-program
          continuation = ls_continuation-id ).
        cs_result-submit = ls_submit_call.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.

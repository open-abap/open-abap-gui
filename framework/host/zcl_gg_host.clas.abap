CLASS zcl_gg_host DEFINITION PUBLIC FINAL CREATE PUBLIC.

* Drives one run of an executable program written against zif_gg_report_v1 and
* returns what came out of it.
*
* Drives the report lifecycle and projects each result into the typed HTML
* page contract. Stateful request sequencing belongs to zcl_gg_host_runtime;
* unsupported control-flow operations remain explicit in ty_result.

  PUBLIC SECTION.
* One interactive event of the list processor: a line chosen (LINE), a
* function (COMMAND) or a function key (PF) on the list shown at that time.
* A run replays the steps that lead to the list shown, each on the level the
* step before it left.
    TYPES: BEGIN OF ty_list_step,
             kind         TYPE string,
             line         TYPE i,
             cursor_field TYPE zif_gg_session_types_v1=>ty_name,
             cursor_value TYPE string,
             column       TYPE i,
             ucomm        TYPE zif_gg_list_proc_types_v1=>ty_ucomm,
             pf_key       TYPE i,
           END OF ty_list_step.
    TYPES ty_list_steps TYPE STANDARD TABLE OF ty_list_step WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_result,
             lines               TYPE zcl_gg_host_list=>ty_text_lines,
             render_lines        TYPE zcl_gg_host_list=>ty_render_lines,
             model_events        TYPE zcl_gg_host_list=>ty_model_events,
             line_formats        TYPE zcl_gg_host_list=>ty_line_formats,
             messages            TYPE zcl_gg_host_session=>ty_messages,
             values              TYPE zif_gg_selection_screen_types=>ty_values,
             states              TYPE zif_gg_selection_screen_types=>ty_states,
             blocks              TYPE zcl_gg_host_screen=>ty_blocks,
             elements            TYPE zcl_gg_host_screen=>ty_elements,
             screen_snapshot     TYPE zcl_gg_host_screen=>ty_snapshot,
             dynamic_selection   TYPE zif_gg_compatibility_v1=>ty_dynamic_selection,
             memory_render_lines TYPE zcl_gg_host_list=>ty_render_lines,
             help_text           TYPE string,
             help_name           TYPE string,
             terminal            TYPE string,
             dialog_suppressed   TYPE abap_bool,
             settings            TYPE zif_gg_list_proc_types_v1=>ty_settings,
             status              TYPE zif_gg_session_types_v1=>ty_gui_status,
             title               TYPE string,
             submit              TYPE zif_gg_session_types_v1=>ty_submit,
             transaction_call    TYPE zif_gg_session_types_v1=>ty_transaction_call,
             navigation          TYPE zif_gg_host_html_v1=>ty_navigation,
             selection_active    TYPE abap_bool,
             unsupported         TYPE string,
             session_id          TYPE string,
             page_id             TYPE string,
             page_kind           TYPE string,
             html                TYPE string,
             page                TYPE zif_gg_host_html_v1=>ty_page,
             pages               TYPE zif_gg_host_html_v1=>ty_pages,
* What the list processor did with a function of its own (Find, Save).
             list_outcome        TYPE zcl_gg_host_list_processor=>ty_outcome,
* The events that led to the list shown, and its level (sy-lsind).
             list_path           TYPE ty_list_steps,
             live_list           TYPE REF TO zcl_gg_host_list,
             live_screen         TYPE REF TO zcl_gg_host_screen,
             list_cursor         TYPE i,
             list_level          TYPE i,
* What a selection screen leaves to the next request: its controls, the lists
* of its dropdowns, and the values rejected input would have replaced.
             controls            TYPE REF TO data,
             selection_lists     TYPE zcl_gg_host_compatibility=>ty_selection_lists,
             selection_status    TYPE zif_gg_session_types_v1=>ty_gui_status,
             accepted_values     TYPE zif_gg_selection_screen_types=>ty_values,
* The entries the value help of a selection screen offers.
             help_values         TYPE zif_gg_dynpro_types_v1=>ty_values,
* The popup the program asks with; the step runs again with the answer.
             popup               TYPE zif_gg_compatibility_v1=>ty_popup,
           END OF ty_result.

    CLASS-METHODS run
      IMPORTING
        io_report              TYPE REF TO zif_gg_report_v1
        io_submit_report       TYPE REF TO zif_gg_report_v1 OPTIONAL
* The events of a list a program without a report shows.
        io_list_processing     TYPE REF TO zif_gg_list_processing_v1 OPTIONAL
        iv_program             TYPE zif_gg_session_types_v1=>ty_program OPTIONAL
        iv_selection_screen    TYPE zif_gg_selection_screen_types=>ty_screen_number DEFAULT '1000'
        iv_selection_tab       TYPE zif_gg_session_types_v1=>ty_ucomm OPTIONAL
        iv_resume_subrc        TYPE i DEFAULT 0
        iv_batch               TYPE abap_bool DEFAULT abap_false
        it_input               TYPE zif_gg_selection_screen_types=>ty_values OPTIONAL
        it_dynamic_input       TYPE zif_gg_selection_screen_types=>ty_values OPTIONAL
        it_retry_input         TYPE zif_gg_selection_screen_types=>ty_values OPTIONAL
        iv_ucomm               TYPE zif_gg_session_types_v1=>ty_ucomm DEFAULT 'ONLI'
        iv_dynamic_action      TYPE string OPTIONAL
        iv_value_request       TYPE zif_gg_selection_screen_types=>ty_name OPTIONAL
        iv_help_name           TYPE zif_gg_selection_screen_types=>ty_name OPTIONAL
        iv_exit_ucomm          TYPE zif_gg_selection_screen_types=>ty_ucomm OPTIONAL
        iv_line_index          TYPE i OPTIONAL
        iv_user_command        TYPE zif_gg_list_proc_types_v1=>ty_ucomm OPTIONAL
        iv_cursor_field        TYPE zif_gg_session_types_v1=>ty_name OPTIONAL
        iv_cursor_value        TYPE string OPTIONAL
        iv_cursor_column       TYPE i OPTIONAL
        iv_pf_key              TYPE i OPTIONAL
        iv_session_id          TYPE string OPTIONAL
        iv_page_id             TYPE string OPTIONAL
        iv_can_back            TYPE abap_bool DEFAULT abap_false
        iv_pause_at_navigation TYPE abap_bool DEFAULT abap_false
        iv_stop_before_start   TYPE abap_bool DEFAULT abap_false
        iv_present_selection   TYPE abap_bool DEFAULT abap_false
* What the run before said, for the status bar of the screen it returns to.
        it_messages            TYPE zcl_gg_host_session=>ty_messages OPTIONAL
        iv_action_receipt      TYPE string OPTIONAL
        is_resume_navigation   TYPE zif_gg_host_html_v1=>ty_navigation OPTIONAL
        is_resume_submit       TYPE zif_gg_session_types_v1=>ty_submit OPTIONAL
        iv_list_value          TYPE string OPTIONAL
        iv_list_target         TYPE string OPTIONAL
        is_list_find           TYPE zcl_gg_host_list_processor=>ty_find OPTIONAL
        it_list_path           TYPE ty_list_steps OPTIONAL
        is_previous            TYPE ty_result OPTIONAL
        is_selection           TYPE ty_result OPTIONAL
        iv_list_cursor         TYPE i OPTIONAL
      RETURNING
        VALUE(rs_result)       TYPE ty_result.

    "! The values a submitted report starts with: those of the SUBMIT and of
    "! the variant it names.
    CLASS-METHODS merge_submit_values
      IMPORTING
        is_submit        TYPE zif_gg_session_types_v1=>ty_submit
      RETURNING
        VALUE(rt_values) TYPE zif_gg_selection_screen_types=>ty_values.

  PRIVATE SECTION.
    CLASS-DATA mv_run_id TYPE i.

    TYPES ty_event_screens TYPE STANDARD TABLE OF zif_gg_selection_screen_types=>ty_screen_number
      WITH DEFAULT KEY.

    TYPES ty_radio_groups TYPE STANDARD TABLE OF zif_gg_selection_screen_types=>ty_group
      WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_flow_result,
             ended            TYPE abap_bool,
             call_selection   TYPE abap_bool,
             call_screen      TYPE abap_bool,
             call_transaction TYPE abap_bool,
             submit_return    TYPE abap_bool,
             unsupported      TYPE string,
             terminal         TYPE string,
           END OF ty_flow_result.

    CLASS-METHODS interpret_flow
      IMPORTING
        ix_flow          TYPE REF TO zcx_gg_control_flow
      RETURNING
        VALUE(rs_result) TYPE ty_flow_result.

    CLASS-METHODS finish_selection
      IMPORTING io_report             TYPE REF TO zif_gg_report_v1
                io_session            TYPE REF TO zcl_gg_host_session
                it_values             TYPE zif_gg_selection_screen_types=>ty_values
                iv_unsupported        TYPE ty_result-unsupported
      RETURNING VALUE(rv_unsupported) TYPE ty_result-unsupported.

    CLASS-METHODS retry_selection
      IMPORTING
        iv_screen   TYPE zif_gg_selection_screen_types=>ty_screen_number
        io_report   TYPE REF TO zif_gg_report_v1
        io_session  TYPE REF TO zcl_gg_host_session
        it_input    TYPE zif_gg_selection_screen_types=>ty_values
        it_states   TYPE zif_gg_selection_screen_types=>ty_states
        it_elements TYPE zcl_gg_host_screen=>ty_elements
      CHANGING
        cv_active   TYPE abap_bool
        ct_values   TYPE zif_gg_selection_screen_types=>ty_values
        cv_ended    TYPE abap_bool.

    CLASS-METHODS resume_selection_call
      IMPORTING
        io_report  TYPE REF TO zif_gg_report_v1
        io_session TYPE REF TO zcl_gg_host_session
        it_input   TYPE zif_gg_selection_screen_types=>ty_values
      CHANGING
        ct_values  TYPE zif_gg_selection_screen_types=>ty_values
        cv_ended   TYPE abap_bool.

    CLASS-METHODS run_value_request
      IMPORTING
        io_report     TYPE REF TO zif_gg_report_v1
        io_session    TYPE REF TO zcl_gg_host_session
        iv_name       TYPE zif_gg_selection_screen_types=>ty_name
        iv_screen     TYPE zif_gg_selection_screen_types=>ty_screen_number
        is_range      TYPE abap_bool
        it_dictionary TYPE zif_gg_selection_screen_types=>ty_fixed_values
      CHANGING
        ct_values     TYPE zif_gg_selection_screen_types=>ty_values
        cs_result     TYPE ty_result.

    CLASS-METHODS run_interactive_events
      IMPORTING
        io_handler           TYPE REF TO zif_gg_list_processing_v1
        io_report            TYPE REF TO zif_gg_report_v1
        io_list              TYPE REF TO zcl_gg_host_list
        io_list_session      TYPE REF TO zif_gg_list_session_v1
        io_session           TYPE REF TO zcl_gg_host_session
        it_steps             TYPE ty_list_steps
        is_resume_navigation TYPE zif_gg_host_html_v1=>ty_navigation
      CHANGING
        cv_ended             TYPE abap_bool.

    "! An event that called a screen or a program goes on behind the call.
    CLASS-METHODS resume_list_event
      IMPORTING
        io_report     TYPE REF TO zif_gg_report_v1
        io_list       TYPE REF TO zcl_gg_host_list
        io_session    TYPE REF TO zcl_gg_host_session
        is_navigation TYPE zif_gg_host_html_v1=>ty_navigation.

    "! Ends the event, or suspends it at such a call, and passes the flow on.
    CLASS-METHODS end_list_event
      IMPORTING
        io_list TYPE REF TO zcl_gg_host_list
        ix_flow TYPE REF TO zcx_gg_control_flow OPTIONAL.

    CLASS-METHODS run_list_event
      IMPORTING
        io_handler      TYPE REF TO zif_gg_list_processing_v1
        io_list         TYPE REF TO zcl_gg_host_list
        io_list_session TYPE REF TO zif_gg_list_session_v1
        io_session      TYPE REF TO zcl_gg_host_session
        is_step         TYPE ty_list_step.

    "! The path to the list shown after this request: the steps so far, and
    "! the event of the request, unless the list processor runs it itself.
    CLASS-METHODS list_path
      IMPORTING
        it_path         TYPE ty_list_steps OPTIONAL
        iv_line_index   TYPE i
        iv_user_command TYPE zif_gg_list_proc_types_v1=>ty_ucomm
        iv_cursor_field TYPE zif_gg_session_types_v1=>ty_name
        iv_cursor_value TYPE string
        iv_pf_key       TYPE i
        iv_cursor_line  TYPE i
        iv_column       TYPE i
      RETURNING
        VALUE(rt_path)  TYPE ty_list_steps.

    CLASS-METHODS resume_screen_call
      IMPORTING
        io_report       TYPE REF TO zif_gg_report_v1
        io_session      TYPE REF TO zcl_gg_host_session
      RETURNING
        VALUE(rv_ended) TYPE abap_bool.

    CLASS-METHODS resume_submit_return
      IMPORTING
        io_report        TYPE REF TO zif_gg_report_v1
        io_submit_report TYPE REF TO zif_gg_report_v1
        io_session       TYPE REF TO zcl_gg_host_session
      RETURNING
        VALUE(rv_ended)  TYPE abap_bool.

    CLASS-METHODS resume_navigation
      IMPORTING
        io_report        TYPE REF TO zif_gg_report_v1
        io_submit_report TYPE REF TO zif_gg_report_v1 OPTIONAL
        io_session       TYPE REF TO zcl_gg_host_session
        is_navigation    TYPE zif_gg_host_html_v1=>ty_navigation
        is_submit        TYPE zif_gg_session_types_v1=>ty_submit OPTIONAL
        it_input         TYPE zif_gg_selection_screen_types=>ty_values
        iv_resume_subrc  TYPE i DEFAULT 0
        iv_pai_done      TYPE abap_bool DEFAULT abap_false
      CHANGING
        ct_values        TYPE zif_gg_selection_screen_types=>ty_values
        ct_states        TYPE zif_gg_selection_screen_types=>ty_states
        cv_ended         TYPE abap_bool.

    CLASS-METHODS start_or_resume
      IMPORTING
        io_report            TYPE REF TO zif_gg_report_v1
        io_submit_report     TYPE REF TO zif_gg_report_v1 OPTIONAL
        io_session           TYPE REF TO zcl_gg_host_session
        is_resume_navigation TYPE zif_gg_host_html_v1=>ty_navigation
        is_resume_submit     TYPE zif_gg_session_types_v1=>ty_submit OPTIONAL
        it_input             TYPE zif_gg_selection_screen_types=>ty_values
        iv_resume_subrc      TYPE i DEFAULT 0
        iv_pai_done          TYPE abap_bool DEFAULT abap_false
      CHANGING
        ct_values            TYPE zif_gg_selection_screen_types=>ty_values
        ct_states            TYPE zif_gg_selection_screen_types=>ty_states
        cv_ended             TYPE abap_bool.

    CLASS-METHODS start_or_stop
      IMPORTING
        io_report                  TYPE REF TO zif_gg_report_v1
        io_submit_report           TYPE REF TO zif_gg_report_v1 OPTIONAL
        io_session                 TYPE REF TO zcl_gg_host_session
        is_resume_navigation       TYPE zif_gg_host_html_v1=>ty_navigation
        is_resume_submit           TYPE zif_gg_session_types_v1=>ty_submit OPTIONAL
        it_input                   TYPE zif_gg_selection_screen_types=>ty_values
        iv_stop_before_start       TYPE abap_bool
        iv_resume_subrc            TYPE i DEFAULT 0
        iv_pai_done                TYPE abap_bool DEFAULT abap_false
      CHANGING
        ct_values                  TYPE zif_gg_selection_screen_types=>ty_values
        ct_states                  TYPE zif_gg_selection_screen_types=>ty_states
        cv_ended                   TYPE abap_bool
        cv_selection_screen_active TYPE abap_bool.

* Rejects the first mandatory field of a screen that is ready for input and
* has nothing in it.
    CLASS-METHODS validate_required
      IMPORTING
        it_elements TYPE zcl_gg_host_screen=>ty_elements
        it_states   TYPE zif_gg_selection_screen_types=>ty_states
        it_values   TYPE zif_gg_selection_screen_types=>ty_values
        iv_screen   TYPE zif_gg_selection_screen_types=>ty_screen_number
        io_session  TYPE REF TO zcl_gg_host_session.

* The error message for an input the field's type cannot hold, or empty when
* it can. Numbers, dates and times are checked: a move into C or N does not
* fail, whatever the input.
    CLASS-METHODS conversion_error
      IMPORTING
        iv_name        TYPE zif_gg_selection_screen_types=>ty_name
        is_data_type   TYPE zif_gg_selection_screen_types=>ty_data_type
        iv_value       TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.

    CLASS-METHODS is_valid_date
      IMPORTING
        iv_value        TYPE string
      RETURNING
        VALUE(rv_valid) TYPE abap_bool.

    CLASS-METHODS input_conversion_error
      IMPORTING
        it_elements    TYPE zcl_gg_host_screen=>ty_elements
        is_input       TYPE zif_gg_selection_screen_types=>ty_value
      RETURNING
        VALUE(rv_text) TYPE string.

* True when iv_screen carries at least one element the user can act on, so
* starting the program interactively has to send that screen first instead of
* running straight into START-OF-SELECTION. Comments, lines, blank lines,
* NO-DISPLAY fields and function keys alone are not a reason to stop.
    CLASS-METHODS has_interactive_selection
      IMPORTING
        it_elements     TYPE zcl_gg_host_screen=>ty_elements
        it_states       TYPE zif_gg_selection_screen_types=>ty_states
        iv_screen       TYPE zif_gg_selection_screen_types=>ty_screen_number
      RETURNING
        VALUE(rv_found) TYPE abap_bool.

    CLASS-METHODS initialize_selection
      IMPORTING
        io_report    TYPE REF TO zif_gg_report_v1
        io_session   TYPE REF TO zcl_gg_host_session
        is_selection TYPE ty_result
      CHANGING
        ct_values    TYPE zif_gg_selection_screen_types=>ty_values.

* ON END OF belongs to the dialog for multiple selections: it is raised only
* when the select-option holds what the fields on the screen cannot.
    CLASS-METHODS needs_multiple_selection
      IMPORTING
        it_ranges        TYPE zif_gg_selection_screen_types=>ty_ranges
      RETURNING
        VALUE(rv_needed) TYPE abap_bool.

* The selection screens a round trip runs events for.
    CLASS-METHODS event_screens
      IMPORTING
        io_screen         TYPE REF TO zcl_gg_host_screen
        it_elements       TYPE zcl_gg_host_screen=>ty_elements
        iv_screen         TYPE zif_gg_selection_screen_types=>ty_screen_number
      RETURNING
        VALUE(rt_screens) TYPE ty_event_screens.

    CLASS-METHODS run_selection_output
      IMPORTING
        io_report   TYPE REF TO zif_gg_report_v1
        io_session  TYPE REF TO zcl_gg_host_session
        it_elements TYPE zcl_gg_host_screen=>ty_elements
        it_screens  TYPE ty_event_screens
      CHANGING
        ct_values   TYPE zif_gg_selection_screen_types=>ty_values
        ct_states   TYPE zif_gg_selection_screen_types=>ty_states.

* CALL SELECTION-SCREEN sends the screen: its OUTPUT event runs before it is
* shown.
    CLASS-METHODS called_navigation
      IMPORTING is_navigation        TYPE zif_gg_host_html_v1=>ty_navigation
                is_resume_navigation TYPE zif_gg_host_html_v1=>ty_navigation
                iv_selection_active  TYPE abap_bool
      RETURNING VALUE(rs_navigation) TYPE zif_gg_host_html_v1=>ty_navigation.

    CLASS-METHODS send_called_selection
      IMPORTING
        io_report   TYPE REF TO zif_gg_report_v1
        io_screen   TYPE REF TO zcl_gg_host_screen
        io_session  TYPE REF TO zcl_gg_host_session
        it_elements TYPE zcl_gg_host_screen=>ty_elements
        iv_screen   TYPE zif_gg_selection_screen_types=>ty_screen_number
        iv_sent     TYPE abap_bool
      CHANGING
        ct_values   TYPE zif_gg_selection_screen_types=>ty_values
        ct_states   TYPE zif_gg_selection_screen_types=>ty_states.

* The name LOOP AT SCREEN gives the label of a selection screen field.
    CLASS-METHODS label_name
      IMPORTING
        iv_name        TYPE zif_gg_selection_screen_types=>ty_name
      RETURNING
        VALUE(rv_name) TYPE zif_gg_selection_screen_types=>ty_name.

    CLASS-METHODS run_selection_events
      IMPORTING
        io_report           TYPE REF TO zif_gg_report_v1
        is_selection        TYPE ty_result
        io_screen           TYPE REF TO zcl_gg_host_screen
        io_list             TYPE REF TO zcl_gg_host_list
        io_session          TYPE REF TO zcl_gg_host_session
        it_elements         TYPE zcl_gg_host_screen=>ty_elements
        iv_selection_screen TYPE zif_gg_selection_screen_types=>ty_screen_number
        iv_ucomm            TYPE zif_gg_session_types_v1=>ty_ucomm
        iv_value_request    TYPE zif_gg_selection_screen_types=>ty_name
        iv_help_name        TYPE zif_gg_selection_screen_types=>ty_name
        iv_exit_ucomm       TYPE zif_gg_session_types_v1=>ty_ucomm
        it_input            TYPE zif_gg_selection_screen_types=>ty_values
        it_dynamic_input    TYPE zif_gg_selection_screen_types=>ty_values
        iv_dynamic_action   TYPE string
* True while the screen is only being sent. The PBO events still run so the
* program can shape the screen, but the validation events belong to PAI and
* must not fire before the user has submitted anything.
        iv_initial_display  TYPE abap_bool DEFAULT abap_false
      CHANGING
        ct_values           TYPE zif_gg_selection_screen_types=>ty_values
        ct_states           TYPE zif_gg_selection_screen_types=>ty_states
        ct_radio_groups     TYPE ty_radio_groups
        cs_result           TYPE ty_result.

    CLASS-METHODS next_run_id
      RETURNING
        VALUE(rv_id) TYPE string.

* Back, Exit and Cancel run AT SELECTION-SCREEN ON EXIT-COMMAND alone: the
* screen is left without checking its input or running its PAI events. Save
* (SPOS) saves the entries as a variant, which the host cannot do yet: it
* says so, and the screen stays as it is.
    CLASS-METHODS skips_selection_pai
      IMPORTING
        iv_ucomm       TYPE zif_gg_session_types_v1=>ty_ucomm
        iv_exit_ucomm  TYPE zif_gg_session_types_v1=>ty_ucomm
        io_session     TYPE REF TO zcl_gg_host_session
      RETURNING
        VALUE(rv_skip) TYPE abap_bool.

    CLASS-METHODS run_selection_pai
      IMPORTING
        io_report         TYPE REF TO zif_gg_report_v1
        io_screen         TYPE REF TO zcl_gg_host_screen
        io_session        TYPE REF TO zcl_gg_host_session
        it_elements       TYPE zcl_gg_host_screen=>ty_elements
        it_states         TYPE zif_gg_selection_screen_types=>ty_states
        iv_screen         TYPE zif_gg_selection_screen_types=>ty_screen_number
        iv_ucomm          TYPE zif_gg_session_types_v1=>ty_ucomm
        iv_dynamic_action TYPE string
        it_dynamic_input  TYPE zif_gg_selection_screen_types=>ty_values
      CHANGING
        ct_values         TYPE zif_gg_selection_screen_types=>ty_values
        ct_radio_groups   TYPE ty_radio_groups.

    CLASS-METHODS navigation_for
      IMPORTING
        ix_flow              TYPE REF TO zcx_gg_control_flow
        io_session           TYPE REF TO zcl_gg_host_session
      RETURNING
        VALUE(rs_navigation) TYPE zif_gg_host_html_v1=>ty_navigation.

    CLASS-METHODS render_result
      IMPORTING
        iv_session_id          TYPE string
        iv_page_id             TYPE string
        iv_program             TYPE zif_gg_session_types_v1=>ty_program
        iv_selection_screen    TYPE zif_gg_selection_screen_types=>ty_screen_number
        iv_selection_active    TYPE abap_bool
        iv_can_back            TYPE abap_bool
        iv_pause_at_navigation TYPE abap_bool
        iv_navigation          TYPE zif_gg_host_html_v1=>ty_navigation
        io_list                TYPE REF TO zcl_gg_host_list
      CHANGING
        cs_result              TYPE ty_result.

    CLASS-METHODS apply_selection_lists
      CHANGING
        ct_states TYPE zif_gg_selection_screen_types=>ty_states.

    CLASS-METHODS apply_action_receipt
      IMPORTING
        iv_receipt  TYPE string
      CHANGING
        cs_status   TYPE zif_gg_session_types_v1=>ty_gui_status
        ct_messages TYPE zcl_gg_host_session=>ty_messages.

ENDCLASS.

CLASS zcl_gg_host IMPLEMENTATION.

  METHOD initialize_selection.
* INITIALIZATION runs when the program starts. After that the screen goes on
* from the values, texts and status it had.
    IF is_selection-page_kind <> zif_gg_host_html_v1=>page_selection.
      io_session->set_event( 'INITIALIZATION' ).
      io_report->initialization(
        EXPORTING
          io_session = io_session
        CHANGING
          ct_values  = ct_values ).
      RETURN.
    ENDIF.
    LOOP AT is_selection-values INTO DATA(ls_value).
      ls_value = VALUE #( is_selection-accepted_values[ name = ls_value-name ] DEFAULT ls_value ).
      IF line_exists( ct_values[ name = ls_value-name ] ).
        MODIFY TABLE ct_values FROM ls_value.
      ENDIF.
    ENDLOOP.
    io_session->zif_gg_session_v1~get_list( )->set_title( is_selection-title ).
    io_session->zif_gg_dialog_session_v1~set_status( is_selection-selection_status ).
    cl_gui_cfw=>process_frontend( ).
    cl_gui_cfw=>dispatch_pending( ).
  ENDMETHOD.

  METHOD run_selection_events.
    DATA lv_selection_ucomm TYPE zif_gg_selection_screen_types=>ty_ucomm.
    DATA lt_rejected_input TYPE zif_gg_selection_screen_types=>ty_values.
    DATA lv_first_conversion_error TYPE string.
    DATA lv_first_rejected_name TYPE zif_gg_selection_screen_types=>ty_name.

* The current command may be a tab click; its outgoing tab still owns PAI.
    DATA(lt_event_screens) = event_screens(
      io_screen   = io_screen
      it_elements = it_elements
      iv_screen   = iv_selection_screen ).

    initialize_selection(
      EXPORTING
        io_report    = io_report
        io_session   = io_session
        is_selection = is_selection
      CHANGING
        ct_values    = ct_values ).

    IF iv_help_name IS NOT INITIAL.
      cs_result-help_name = iv_help_name.
      io_session->set_event( 'AT SELECTION-SCREEN ON HELP-REQUEST' ).
* What the event writes is not shown.
      io_list->begin_discard( ).
      cs_result-help_text = io_report->at_selection_screen_help_req(
         iv_screen = iv_selection_screen
        iv_name    = iv_help_name
        it_values  = ct_values
        io_session = io_session ).
      io_list->end_discard( ).
    ENDIF.

    IF iv_exit_ucomm IS NOT INITIAL.
      lv_selection_ucomm = iv_exit_ucomm.
      io_session->set_event( 'AT SELECTION-SCREEN ON EXIT-COMMAND' ).
      io_report->at_selection_screen_on_exit(
         iv_screen = iv_selection_screen
        iv_ucomm   = lv_selection_ucomm
        it_values  = ct_values
        io_session = io_session ).
    ENDIF.

* Input the field's type cannot hold never reaches the program: the screen
* keeps it and rejects it before any PAI event. Until then the program goes on
* seeing the value the field held before.
    LOOP AT it_input INTO DATA(ls_input_before_output).
      IF line_exists( ct_values[ name = ls_input_before_output-name ] ).
        DATA(lv_conversion_error) = input_conversion_error(
          it_elements = it_elements
          is_input    = ls_input_before_output ).
        IF lv_conversion_error IS INITIAL.
          MODIFY TABLE ct_values FROM ls_input_before_output.
        ELSE.
          INSERT ls_input_before_output INTO TABLE lt_rejected_input.
          IF lv_first_conversion_error IS INITIAL.
            lv_first_conversion_error = lv_conversion_error.
            lv_first_rejected_name = ls_input_before_output-name.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDLOOP.

* A screen on display has had its OUTPUT event; the next one follows the PAI.
    IF is_selection-page_kind <> zif_gg_host_html_v1=>page_selection.
      run_selection_output(
        EXPORTING
          io_report   = io_report
          io_session  = io_session
          it_elements = it_elements
          it_screens  = lt_event_screens
        CHANGING
          ct_values   = ct_values
          ct_states   = ct_states ).
    ELSE.
      LOOP AT is_selection-states INTO DATA(ls_shown_state).
        IF line_exists( ct_states[ name = ls_shown_state-name ] ).
          MODIFY TABLE ct_states FROM ls_shown_state.
        ENDIF.
      ENDLOOP.
    ENDIF.

    io_session->set_selection_ucomm( iv_ucomm ).
    IF skips_selection_pai( iv_ucomm      = iv_ucomm
                            iv_exit_ucomm = iv_exit_ucomm
                            io_session    = io_session ) = abap_true.
      RETURN.
    ENDIF.
    IF iv_ucomm <> 'ONLI'
        AND iv_ucomm <> 'ECAN'
        AND NOT line_exists( it_elements[ ucomm = iv_ucomm ] ).
      io_session->zif_gg_session_v1~message( VALUE #(
        type = zif_gg_session_types_v1=>message_type_error
        text = |Undeclared selection command { iv_ucomm }| ) ).
    ENDIF.

    IF iv_value_request IS NOT INITIAL.
      run_value_request(
        EXPORTING
          io_report     = io_report
          io_session    = io_session
          iv_name       = iv_value_request
          iv_screen     = iv_selection_screen
          is_range      = xsdbool( line_exists( it_elements[ name = iv_value_request kind = 'SELECT_OPTION' ] ) )
          it_dictionary = VALUE #( it_elements[ name = iv_value_request ]-dictionary_values OPTIONAL )
        CHANGING
          ct_values     = ct_values
          cs_result     = cs_result ).
    ENDIF.

* Neither the first display nor a help request reaches the PAI.
    IF iv_initial_display = abap_true AND iv_ucomm = 'ONLI'.
      RETURN.
    ENDIF.

* Cancel leaves the screen without looking at its fields.
    IF lv_first_conversion_error IS NOT INITIAL AND iv_ucomm <> 'ECAN'.
      LOOP AT lt_rejected_input INTO DATA(ls_rejected_input).
        INSERT ct_values[ name = ls_rejected_input-name ] INTO TABLE cs_result-accepted_values.
        MODIFY TABLE ct_values FROM ls_rejected_input.
      ENDLOOP.
      io_session->zif_gg_session_v1~message( VALUE #(
        type  = zif_gg_session_types_v1=>message_type_error
        text  = lv_first_conversion_error
        field = lv_first_rejected_name ) ).
    ENDIF.

* An empty mandatory field stops every command before the program sees it.
    LOOP AT lt_event_screens INTO DATA(lv_event_screen).
      validate_required(
        it_elements = it_elements
        it_states   = ct_states
        it_values   = ct_values
        iv_screen   = lv_event_screen
        io_session  = io_session ).
    ENDLOOP.

    LOOP AT lt_event_screens INTO lv_event_screen.
      io_session->set_processor(
        iv_processor = zif_gg_session_types_v1=>processor_selection
        iv_screen    = lv_event_screen ).

      run_selection_pai(
        EXPORTING
          io_report         = io_report
          io_screen         = io_screen
          io_session        = io_session
          it_elements       = it_elements
          it_states         = ct_states
          iv_screen         = lv_event_screen
          iv_ucomm          = iv_ucomm
          iv_dynamic_action = iv_dynamic_action
          it_dynamic_input  = it_dynamic_input
        CHANGING
          ct_values         = ct_values
          ct_radio_groups   = ct_radio_groups ).
    ENDLOOP.

* The screen stays, so it is sent again, with the tab selected just now. Its
* fields start from their declaration each time, not from the last change.
    IF iv_initial_display = abap_true.
      ct_states = io_screen->get_states( ).
      io_screen->select_tab( iv_ucomm ).
      lt_event_screens = event_screens(
        io_screen   = io_screen
        it_elements = it_elements
        iv_screen   = iv_selection_screen ).
      run_selection_output(
        EXPORTING
          io_report   = io_report
          io_session  = io_session
          it_elements = it_elements
          it_screens  = lt_event_screens
        CHANGING
          ct_values   = ct_values
          ct_states   = ct_states ).
    ENDIF.
  ENDMETHOD.

  METHOD event_screens.
* The displayed subscreen is processed before its enclosing selection screen.
    DATA(ls_snapshot) = io_screen->get_snapshot( iv_screen = iv_screen ).
    LOOP AT ls_snapshot-tabs INTO DATA(ls_tab) WHERE name = ls_snapshot-selected_tab.
      IF ls_tab-subscreen IS NOT INITIAL
          AND ls_tab-subscreen <> iv_screen
          AND line_exists( it_elements[ name = ls_tab-name screen = iv_screen ] ).
        APPEND ls_tab-subscreen TO rt_screens.
      ENDIF.
    ENDLOOP.
    APPEND iv_screen TO rt_screens.
  ENDMETHOD.

  METHOD run_selection_output.
* The label of a field is a screen element of its own, in the same modification
* group, so LOOP AT SCREEN sees both. What it does to the label goes back into
* the state of the field.
    DATA lt_screen_states TYPE zif_gg_selection_screen_types=>ty_states.
    DATA ls_label TYPE zif_gg_selection_screen_types=>ty_state.

    LOOP AT it_screens INTO DATA(lv_screen).
      CLEAR lt_screen_states.
      LOOP AT ct_states INTO DATA(ls_state).
        IF NOT line_exists( it_elements[ name = ls_state-name screen = lv_screen ] ).
          CONTINUE.
        ENDIF.
        CLEAR ls_state-label_hidden.
        INSERT ls_state INTO TABLE lt_screen_states.
        ls_label = VALUE #(
          name     = label_name( ls_state-name )
          text     = ls_state-text
          modif_id = ls_state-modif_id
          visible  = abap_true
          enabled  = abap_true
          output   = abap_true ).
        INSERT ls_label INTO TABLE lt_screen_states.
      ENDLOOP.
      io_session->set_processor(
        iv_processor = zif_gg_session_types_v1=>processor_selection
        iv_screen    = lv_screen ).
      io_session->set_event( 'AT SELECTION-SCREEN OUTPUT' ).
      io_report->at_selection_screen_output(
        EXPORTING
          iv_screen  = lv_screen
          io_session = io_session
        CHANGING
          ct_values  = ct_values
          ct_states  = lt_screen_states ).
      LOOP AT lt_screen_states INTO ls_state.
        IF NOT line_exists( ct_states[ name = ls_state-name ] ).
          CONTINUE.
        ENDIF.
        ls_label = VALUE #( lt_screen_states[ name = label_name( ls_state-name ) ] OPTIONAL ).
        ls_state-label_hidden = xsdbool( ls_label-name IS NOT INITIAL
          AND ( ls_label-visible = abap_false OR ls_label-password = abap_true ) ).
        MODIFY TABLE ct_states FROM ls_state.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD called_navigation.
* A called selection screen that is shown again, after Check, a message or a
* help request, still belongs to its CALL SELECTION-SCREEN.
    rs_navigation = is_navigation.
    IF iv_selection_active = abap_true
        AND is_resume_navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen
        AND ( is_navigation-kind IS INITIAL OR is_navigation-kind = zcx_gg_control_flow=>kind_message ).
      rs_navigation = is_resume_navigation.
    ENDIF.
  ENDMETHOD.

  METHOD send_called_selection.
    IF iv_sent = abap_true.
      RETURN.
    ENDIF.
    TRY.
        run_selection_output(
          EXPORTING
            io_report   = io_report
            io_session  = io_session
            it_elements = it_elements
            it_screens  = event_screens( io_screen   = io_screen
                                         it_elements = it_elements
                                         iv_screen   = iv_screen )
          CHANGING
            ct_values   = ct_values
            ct_states   = ct_states ).
      CATCH zcx_gg_control_flow.
* The event has sent its message; the screen is shown with it.
        RETURN.
    ENDTRY.
  ENDMETHOD.

  METHOD label_name.
    rv_name = |%_{ iv_name }_%_APP_%-TEXT|.
  ENDMETHOD.

  METHOD skips_selection_pai.
    IF iv_ucomm = zif_gg_session_types_v1=>command_save_variant.
      io_session->zif_gg_session_v1~message( VALUE #(
        type = zif_gg_session_types_v1=>message_type_warning
        text = 'Todo: Save variant' ) ).
      rv_skip = abap_true.
      RETURN.
    ENDIF.
    rv_skip = xsdbool( iv_exit_ucomm IS NOT INITIAL OR iv_ucomm = 'ECAN' ).
  ENDMETHOD.

  METHOD run_selection_pai.
    DATA lv_selection_ucomm TYPE zif_gg_selection_screen_types=>ty_ucomm.

* Input fields have a state; a tab label in the values has none.
    LOOP AT it_elements INTO DATA(ls_element) WHERE screen = iv_screen AND name IS NOT INITIAL.
      IF NOT line_exists( it_states[ name = ls_element-name ] )
          OR NOT line_exists( ct_values[ name = ls_element-name ] ).
        CONTINUE.
      ENDIF.
      io_session->set_event( 'AT SELECTION-SCREEN ON FIELD' ).
      io_report->at_selection_screen_on_field(
        EXPORTING
          iv_screen  = iv_screen
          iv_name    = ls_element-name
          io_session = io_session
        CHANGING
          ct_values  = ct_values ).
    ENDLOOP.

    LOOP AT it_states INTO DATA(ls_state).
      IF NOT line_exists( it_elements[ name = ls_state-name screen = iv_screen ] ).
        CONTINUE.
      ENDIF.
      IF ls_state-group1 IS NOT INITIAL
          AND NOT line_exists( ct_radio_groups[ table_line = ls_state-group1 ] ).
        APPEND ls_state-group1 TO ct_radio_groups.
        io_session->set_event( 'AT SELECTION-SCREEN ON RADIOBUTTON GROUP' ).
        io_report->at_selection_screen_on_radio(
          EXPORTING
            iv_screen  = iv_screen
            iv_group   = ls_state-group1
            io_session = io_session
          CHANGING
            ct_values  = ct_values ).
      ENDIF.
    ENDLOOP.

    LOOP AT io_screen->get_blocks( ) INTO DATA(ls_block).
      IF ls_block-screen <> iv_screen.
        CONTINUE.
      ENDIF.
      io_session->set_event( 'AT SELECTION-SCREEN ON BLOCK' ).
      io_report->at_selection_screen_on_block(
        EXPORTING
          iv_screen  = iv_screen
          iv_block   = ls_block-block-name
          io_session = io_session
        CHANGING
          ct_values  = ct_values ).
    ENDLOOP.

    LOOP AT ct_values INTO DATA(ls_value).
      IF NOT line_exists( it_elements[ name = ls_value-name screen = iv_screen ] ).
        CONTINUE.
      ENDIF.
      IF needs_multiple_selection( ls_value-ranges ) = abap_true.
        io_session->set_event( 'AT SELECTION-SCREEN ON END OF' ).
        io_report->at_selection_screen_on_end_of(
          EXPORTING
            iv_screen  = iv_screen
            iv_name    = ls_value-name
            io_session = io_session
          CHANGING
            ct_values  = ct_values ).
      ENDIF.
    ENDLOOP.

    DATA(ls_context) = io_session->zif_gg_session_v1~get_context( ).
    io_session->zif_gg_session_v1~get_compatibility( )->set_selection_context(
      iv_report = CONV string( ls_context-program-program )
      it_values = ct_values
      it_states = it_states
      iv_screen = ls_context-selection-screen ).

    io_session->zif_gg_session_v1~get_compatibility( )->set_dynamic_selection_request(
      iv_action = iv_dynamic_action
      it_values = it_dynamic_input ).

    io_session->set_event( 'AT SELECTION-SCREEN' ).
    lv_selection_ucomm = iv_ucomm.
    io_report->at_selection_screen(
      EXPORTING
        iv_screen  = iv_screen
        iv_ucomm   = lv_selection_ucomm
        io_session = io_session
      CHANGING
        ct_values  = ct_values ).
  ENDMETHOD.

  METHOD needs_multiple_selection.
    rv_needed = xsdbool( lines( it_ranges ) > 1 ).
    LOOP AT it_ranges TRANSPORTING NO FIELDS
        WHERE sign = zif_gg_selection_screen_types=>sign_exclude
        OR ( option <> zif_gg_selection_screen_types=>option_eq
        AND option <> zif_gg_selection_screen_types=>option_bt
        AND option <> zif_gg_selection_screen_types=>option_cp ).
      rv_needed = abap_true.
    ENDLOOP.
  ENDMETHOD.

  METHOD apply_selection_lists.
    LOOP AT zcl_gg_host_compatibility=>get_selection_list_values( ) INTO DATA(ls_list).
      READ TABLE ct_states ASSIGNING FIELD-SYMBOL(<ls_state>)
        WITH KEY name = ls_list-id.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      CLEAR <ls_state>-fixed_values.
      LOOP AT ls_list-values INTO DATA(ls_value).
        APPEND VALUE #(
          key  = ls_value-key
          text = ls_value-text )
          TO <ls_state>-fixed_values.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD apply_action_receipt.
    " Action receipts are host chrome, not application effects. The report
    " must own any status or message returned after a dispatch.
    RETURN.
  ENDMETHOD.

  METHOD run.
    DATA lt_values  TYPE zif_gg_selection_screen_types=>ty_values.
    DATA lt_states  TYPE zif_gg_selection_screen_types=>ty_states.
    DATA lt_radio_groups TYPE STANDARD TABLE OF zif_gg_selection_screen_types=>ty_group
      WITH DEFAULT KEY.
    DATA lv_ended   TYPE abap_bool.
    DATA lo_handler TYPE REF TO zif_gg_list_processing_v1.
    DATA lo_list    TYPE REF TO zcl_gg_host_list.
    DATA lo_list_session TYPE REF TO zif_gg_list_session_v1.
    DATA lo_screen  TYPE REF TO zcl_gg_host_screen.
    DATA lo_session TYPE REF TO zcl_gg_host_session.
    DATA lx_flow    TYPE REF TO zcx_gg_control_flow.
    DATA lv_call_selection TYPE abap_bool.
    DATA lv_call_screen TYPE abap_bool.
    DATA lv_call_transaction TYPE abap_bool.
    DATA lv_submit_return TYPE abap_bool.
    DATA lv_selection_screen_active TYPE abap_bool.
    DATA lv_session_id TYPE string.
    DATA lv_page_id TYPE string.
    DATA lv_display_screen TYPE zif_gg_selection_screen_types=>ty_screen_number.
    DATA lt_elements TYPE zcl_gg_host_screen=>ty_elements.
    DATA lv_stop_before_start TYPE abap_bool.

    lv_session_id = COND #( WHEN iv_session_id IS INITIAL
      THEN next_run_id( ) ELSE iv_session_id ).
    lv_page_id = COND #( WHEN iv_page_id IS INITIAL
      THEN |{ lv_session_id }-1| ELSE iv_page_id ).
    lv_display_screen = iv_selection_screen.
    IF is_previous-live_list IS BOUND AND is_previous-page_kind = zif_gg_host_html_v1=>page_list.
      rs_result = is_previous.
      CLEAR: rs_result-navigation, rs_result-messages, rs_result-list_outcome.
      lo_list = is_previous-live_list.
      lo_list->activate_level( is_previous-list_level ).
      lo_list->accept_input( it_input ).
      lo_screen = is_previous-live_screen.
      lt_values = is_previous-values.
      lt_states = is_previous-states.
      lt_elements = is_previous-elements.
      lo_session = zcl_gg_host_session=>for_program(
        iv_session_id     = lv_session_id
        io_list           = lo_list
        iv_program        = iv_program
        iv_batch          = iv_batch
        it_request_values = it_input ).
      lo_list_session = lo_session->zif_gg_session_v1~get_list( ).
      lo_handler = COND #( WHEN io_report IS BOUND
                           THEN io_report->get_list_processing( lo_session )
                           ELSE io_list_processing ).
      lo_list->set_handler( io_session = lo_session
                            io_handler = lo_handler ).
    ELSE.
      zcl_gg_gui_runtime=>restore_state( is_selection-controls ).
      zcl_gg_gui_runtime=>clear_external_html( ).

      lo_list   = NEW zcl_gg_host_list( ).
      lo_screen = NEW zcl_gg_host_screen( ).
      zcl_gg_host_compatibility=>restore_selection_list_values( is_selection-selection_lists ).
      lo_session = zcl_gg_host_session=>for_program(
        iv_session_id     = lv_session_id
        io_list           = lo_list
        iv_program        = iv_program
        iv_batch          = iv_batch
        it_request_values = it_input ).
      lo_list_session = lo_session->zif_gg_session_v1~get_list( ).

      lo_list->use_standard_heading( ).

      TRY.
          lo_handler = io_report->get_list_processing( lo_session ).
          lo_list->set_handler(
            io_session = lo_session
            io_handler = lo_handler ).
          IF lo_handler IS BOUND.
            lo_list->apply_settings( lo_handler->get_settings( lo_session ) ).
          ENDIF.

          lo_session->set_event( 'LOAD-OF-PROGRAM' ).
          io_report->load_of_program( lo_session ).

          io_report->build_screen( lo_screen ).
          lt_values = lo_screen->get_values( ).
          lt_states = lo_screen->get_states( ).
          lt_elements = lo_screen->get_elements( ).
          IF iv_selection_tab IS NOT INITIAL.
            lo_screen->select_tab( iv_selection_tab ).
          ENDIF.

* Starting a program interactively sends its selection screen and waits for
* Execute. On that first send only the PBO events run and
* nothing is validated, so the screen carries no complaint about fields nobody
* has filled in yet. START-OF-SELECTION follows the user's submit.
          lv_stop_before_start = iv_stop_before_start.
          IF lv_stop_before_start = abap_false
              AND iv_present_selection = abap_true
              AND iv_batch = abap_false
              AND has_interactive_selection( it_elements = lt_elements
                                           it_states     = lt_states
                                           iv_screen     = lv_display_screen ) = abap_true.
            lv_stop_before_start = abap_true.
          ENDIF.

          run_selection_events(
            EXPORTING
            io_report           = io_report
            is_selection        = is_selection
            io_screen           = lo_screen
            io_list             = lo_list
            io_session          = lo_session
            it_elements         = lt_elements
            iv_selection_screen = iv_selection_screen
            iv_ucomm            = iv_ucomm
            iv_value_request    = iv_value_request
            iv_help_name        = iv_help_name
            iv_exit_ucomm       = iv_exit_ucomm
            it_input            = it_input
            it_dynamic_input    = it_dynamic_input
            iv_dynamic_action   = iv_dynamic_action
            iv_initial_display  = lv_stop_before_start
            CHANGING
            ct_values           = lt_values
            ct_states           = lt_states
            ct_radio_groups     = lt_radio_groups
            cs_result           = rs_result ).

          apply_selection_lists( CHANGING ct_states = lt_states ).

          start_or_stop(
            EXPORTING
            io_report                  = io_report
            io_submit_report           = io_submit_report
            io_session                 = lo_session
            is_resume_navigation       = is_resume_navigation
            is_resume_submit           = is_resume_submit
            it_input                   = it_input
            iv_stop_before_start       = lv_stop_before_start
            iv_resume_subrc            = iv_resume_subrc
            iv_pai_done                = xsdbool( is_resume_navigation-target = CONV string( iv_selection_screen ) )
            CHANGING
            ct_values                  = lt_values
            ct_states                  = lt_states
            cv_ended                   = lv_ended
            cv_selection_screen_active = lv_selection_screen_active ).
        CATCH zcx_gg_control_flow INTO lx_flow.
          DATA(ls_flow_result) = interpret_flow( lx_flow ).
          lv_ended = ls_flow_result-ended.
          lv_call_selection = ls_flow_result-call_selection.
          lv_call_screen = ls_flow_result-call_screen.
          lv_call_transaction = ls_flow_result-call_transaction.
          lv_submit_return = ls_flow_result-submit_return.
          rs_result-unsupported = ls_flow_result-unsupported.
          rs_result-terminal = ls_flow_result-terminal.
          rs_result-transaction_call = lo_session->get_transaction_call( ).
          rs_result-navigation = navigation_for(
            ix_flow    = lx_flow
            io_session = lo_session ).
          lv_selection_screen_active = xsdbool(
            lx_flow->mv_kind = zcx_gg_control_flow=>kind_message ).
* VRM_SET_VALUES lists outlive an error message in PAI.
          apply_selection_lists( CHANGING ct_states = lt_states ).
      ENDTRY.
      rs_result-navigation = called_navigation(
        is_navigation        = rs_result-navigation
        is_resume_navigation = is_resume_navigation
        iv_selection_active  = lv_selection_screen_active ).

      DATA(lv_paused) = xsdbool(
        iv_pause_at_navigation = abap_true
        AND rs_result-navigation-kind IS NOT INITIAL ).
      lv_ended = xsdbool(
        lv_ended = abap_true OR lv_paused = abap_true ).
      lv_selection_screen_active = xsdbool(
        lv_selection_screen_active = abap_true
        OR ( lv_paused = abap_true
        AND rs_result-navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen ) ).
      lv_display_screen = COND #(
        WHEN lv_paused = abap_true
        AND rs_result-navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen
        THEN rs_result-navigation-target
        ELSE lv_display_screen ).
      IF lv_paused = abap_true
          AND rs_result-navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen.
        send_called_selection(
          EXPORTING
            io_report   = io_report
            io_screen   = lo_screen
            io_session  = lo_session
            it_elements = lt_elements
            iv_screen   = lv_display_screen
            iv_sent     = lv_stop_before_start
          CHANGING
            ct_values   = lt_values
            ct_states   = lt_states ).
      ENDIF.
      IF lv_paused = abap_false.
        retry_selection(
          EXPORTING
            iv_screen   = iv_selection_screen
            io_report   = io_report
            io_session  = lo_session
            it_input    = it_retry_input
            it_states   = lt_states
            it_elements = lt_elements
          CHANGING
            cv_active   = lv_selection_screen_active
            ct_values   = lt_values
            cv_ended    = lv_ended ).

        IF lv_call_selection = abap_true.
          resume_selection_call(
            EXPORTING
            io_report  = io_report
            io_session = lo_session
            it_input   = it_input
            CHANGING
            ct_values  = lt_values
            cv_ended   = lv_ended ).
        ENDIF.

        IF lv_call_screen = abap_true OR lv_call_transaction = abap_true.
          lv_ended = resume_screen_call(
            io_report  = io_report
            io_session = lo_session ).
        ENDIF.

        IF lv_submit_return = abap_true AND io_submit_report IS BOUND.
          lv_ended = resume_submit_return(
            io_report        = io_report
            io_submit_report = io_submit_report
            io_session       = lo_session ).
        ENDIF.
      ENDIF.

      IF lv_ended = abap_false.
        rs_result-unsupported = finish_selection(
          io_report      = io_report
          io_session     = lo_session
          it_values      = lt_values
          iv_unsupported = rs_result-unsupported ).
      ENDIF.

    ENDIF.
    rs_result-list_path = list_path(
      it_path         = it_list_path
      iv_line_index   = iv_line_index
      iv_user_command = iv_user_command
      iv_cursor_field = iv_cursor_field
      iv_cursor_value = iv_cursor_value
      iv_pf_key       = iv_pf_key
      iv_cursor_line  = iv_list_cursor
      iv_column       = iv_cursor_column ).
    TRY.
* The controls of a list, such as an ALV on the full screen, get their event
* before the list does. Its handler may leave the list or send a message.
        cl_gui_cfw=>process_frontend( ).
        cl_gui_cfw=>dispatch_pending( ).
        run_interactive_events(
          EXPORTING
            io_handler           = lo_handler
            io_report            = io_report
            io_list              = lo_list
            io_list_session      = lo_list_session
            io_session           = lo_session
            is_resume_navigation = is_resume_navigation
            it_steps             = COND #( WHEN is_previous-live_list IS BOUND
              THEN list_path( iv_line_index = iv_line_index iv_user_command = iv_user_command
                              iv_cursor_field = iv_cursor_field iv_cursor_value = iv_cursor_value iv_pf_key = iv_pf_key
                              iv_cursor_line = iv_list_cursor iv_column = iv_cursor_column )
              ELSE rs_result-list_path )
          CHANGING
            cv_ended             = lv_ended ).
      CATCH zcx_gg_control_flow INTO lx_flow.
        DATA(ls_interactive_flow) = interpret_flow( lx_flow ).
        lv_ended = ls_interactive_flow-ended.
        lv_call_selection = ls_interactive_flow-call_selection.
        lv_call_screen = ls_interactive_flow-call_screen.
        lv_call_transaction = ls_interactive_flow-call_transaction.
        lv_submit_return = ls_interactive_flow-submit_return.
        rs_result-unsupported = ls_interactive_flow-unsupported.
        rs_result-terminal = ls_interactive_flow-terminal.
        rs_result-transaction_call = lo_session->get_transaction_call( ).
        rs_result-navigation = navigation_for(
          ix_flow    = lx_flow
          io_session = lo_session ).
        lv_selection_screen_active = xsdbool(
          lx_flow->mv_kind = zcx_gg_control_flow=>kind_message ).
    ENDTRY.

    rs_result-lines    = lo_list->finish_output( ).
    rs_result-list_cursor = COND #( WHEN iv_list_cursor > 0 THEN iv_list_cursor ELSE is_previous-list_cursor ).
    rs_result-live_list = lo_list.
    rs_result-live_screen = lo_screen.
    rs_result-list_level = lo_list->get_context( )-level.
    IF iv_ucomm <> 'ONLI'.
      lo_screen->select_tab( iv_ucomm ).
    ELSEIF iv_selection_tab IS NOT INITIAL.
      lo_screen->select_tab( iv_selection_tab ).
    ENDIF.
    rs_result-render_lines = lo_list->get_render_lines( ).
    rs_result-model_events = lo_list->get_model_events( ).
    rs_result-line_formats = lo_list->get_line_formats( ).
    rs_result-messages = COND #( WHEN lo_session->get_messages( ) IS INITIAL
                                 THEN it_messages
                                 ELSE lo_session->get_messages( ) ).
    rs_result-values   = lt_values.
    rs_result-states   = lt_states.
    rs_result-blocks   = lo_screen->get_blocks( ).
    rs_result-elements = lo_screen->get_elements( ).
    rs_result-screen_snapshot = lo_screen->get_snapshot(
      iv_screen = lv_display_screen
      it_values = lt_values
      it_states = lt_states ).
    rs_result-dynamic_selection = lo_session->zif_gg_session_v1~get_compatibility( )->get_dynamic_selection( ).
    rs_result-memory_render_lines = lo_session->get_list_render_from_memory( ).
* In the background a program shows no screen at all.
    rs_result-dialog_suppressed = xsdbool( lo_session->is_dialog_suppressed( ) = abap_true
                                           OR iv_batch = abap_true ).
    rs_result-settings = lo_list->get_settings( ).
    IF lv_selection_screen_active = abap_true.
      rs_result-status = lo_session->get_status( ).
      rs_result-selection_status = rs_result-status.
    ELSE.
      rs_result-status = zcl_gg_host_list_processor=>list_status(
        is_status         = lo_list->get_status( )
        iv_line_selection = lo_list->get_settings( )-line_selection ).
    ENDIF.
    rs_result-list_outcome-find = is_list_find.
    IF lv_selection_screen_active = abap_false
        AND zcl_gg_host_list_processor=>is_function( iv_user_command ) = abap_true.
      rs_result-list_outcome = zcl_gg_host_list_processor=>process(
        iv_ucomm  = iv_user_command
        iv_value  = iv_list_value
        iv_target = iv_list_target
        iv_cursor = rs_result-list_cursor
        is_find   = is_list_find
        it_lines  = rs_result-render_lines ).
      IF rs_result-list_outcome-message IS NOT INITIAL.
        APPEND VALUE #( type = zif_gg_session_types_v1=>message_type_success
                        text = rs_result-list_outcome-message ) TO rs_result-messages.
      ENDIF.
    ENDIF.
    apply_action_receipt(
      EXPORTING
        iv_receipt  = iv_action_receipt
      CHANGING
        cs_status   = rs_result-status
        ct_messages = rs_result-messages ).
    IF rs_result-navigation-kind = zcx_gg_control_flow=>kind_popup.
      rs_result-popup = lo_session->zif_gg_session_v1~get_compatibility( )->get_popup( ).
    ENDIF.
    rs_result-title    = lo_list->get_title( ).
    rs_result-submit   = lo_session->get_submit_call( ).
    rs_result-selection_active = lv_selection_screen_active.
    rs_result-session_id = lv_session_id.
    rs_result-page_id = lv_page_id.
    render_result(
      EXPORTING
        iv_session_id          = lv_session_id
        iv_page_id             = lv_page_id
        iv_program             = iv_program
        iv_selection_screen    = lv_display_screen
        iv_selection_active    = lv_selection_screen_active
        iv_can_back            = iv_can_back
        iv_pause_at_navigation = iv_pause_at_navigation
        iv_navigation          = rs_result-navigation
        io_list                = lo_list
      CHANGING
        cs_result              = rs_result ).
    IF rs_result-page_kind = zif_gg_host_html_v1=>page_selection
        OR rs_result-page_kind = zif_gg_host_html_v1=>page_list.
      lo_session->set_window_title( rs_result-page-title ).
    ENDIF.
  ENDMETHOD.

  METHOD next_run_id.
    mv_run_id = mv_run_id + 1.
    rv_id = |RUN-{ mv_run_id }|.
  ENDMETHOD.

  METHOD navigation_for.
    DATA ls_continuation TYPE zif_gg_session_types_v1=>ty_continuation.

* STOP goes on to END-OF-SELECTION in the same run: there is nothing to
* continue to, so it is no navigation to pause at.
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_stop.
      RETURN.
    ENDIF.
    ls_continuation = io_session->get_continuation( ).
    rs_navigation-kind = ix_flow->mv_kind.
    rs_navigation-continuation = ls_continuation-id.
    CASE ix_flow->mv_kind.
      WHEN zcx_gg_control_flow=>kind_call_selection_screen.
        DATA(ls_selection_call) = io_session->get_selection_call( ).
        rs_navigation-target = ls_selection_call-screen.
        rs_navigation-modal = xsdbool(
          ls_selection_call-modal-start_row > 0
          OR ls_selection_call-modal-start_column > 0
          OR ls_selection_call-modal-end_row > 0
          OR ls_selection_call-modal-end_column > 0 ).
      WHEN zcx_gg_control_flow=>kind_call_screen.
        DATA(ls_screen_call) = io_session->get_screen_call( ).
        rs_navigation-target = ls_screen_call-screen.
        rs_navigation-modal = xsdbool(
          ls_screen_call-modal-start_row > 0
          OR ls_screen_call-modal-start_column > 0
          OR ls_screen_call-modal-end_row > 0
          OR ls_screen_call-modal-end_column > 0 ).
        rs_navigation-modal_position = ls_screen_call-modal.
      WHEN zcx_gg_control_flow=>kind_leave_to_screen.
        rs_navigation-target = io_session->get_next_screen( ).
      WHEN zcx_gg_control_flow=>kind_submit_return
          OR zcx_gg_control_flow=>kind_submit.
        DATA(ls_submit_call) = io_session->get_submit_call( ).
        rs_navigation-target = ls_submit_call-program.
      WHEN zcx_gg_control_flow=>kind_call_transaction
          OR zcx_gg_control_flow=>kind_leave_to_transaction.
        DATA(ls_transaction_call) = io_session->get_transaction_call( ).
        rs_navigation-target = ls_transaction_call-tcode.
        rs_navigation-skip_first_screen = ls_transaction_call-skip_first_screen.
        rs_navigation-initial_values = ls_transaction_call-initial_values.
        rs_navigation-initial_ucomm = ls_transaction_call-initial_ucomm.
    ENDCASE.
  ENDMETHOD.

  METHOD render_result.
    DATA lv_page_kind TYPE string.
    DATA lv_title TYPE string.
    DATA ls_page TYPE zif_gg_host_html_v1=>ty_page.
    DATA ls_context TYPE zif_gg_host_html_v1=>ty_renderer_context.
    DATA lt_actions TYPE zif_gg_host_html_v1=>ty_actions.
    DATA lv_controls_html TYPE string.

    ls_context-program = iv_program.
    ls_context-locale = 'en'.
    ls_context-date_format = 'ISO'.
    ls_context-decimal_separator = '.'.
    ls_context-thousands_separator = ','.

    IF cs_result-terminal IS NOT INITIAL.
      lv_page_kind = zif_gg_host_html_v1=>page_terminal.
      ls_context-processor = zif_gg_session_types_v1=>processor_report.
      lv_title = 'Terminal'.
      cs_result-html = zcl_gg_host_renderer=>render_terminal(
        iv_session_id = iv_session_id
        iv_page_id    = iv_page_id
        iv_title      = lv_title
        iv_text       = cs_result-terminal
        is_context    = ls_context
        it_messages   = cs_result-messages ).
    ELSEIF iv_selection_active = abap_true.
      lv_page_kind = zif_gg_host_html_v1=>page_selection.
      ls_context-processor = zif_gg_session_types_v1=>processor_selection.
      ls_context-screen = iv_selection_screen.
      lv_title = COND string(
        WHEN cs_result-title IS NOT INITIAL THEN cs_result-title
        WHEN iv_program CS 'ZCL_CV_' THEN |Selection: { iv_program }|
        ELSE 'Selection' ).
      cs_result-html = zcl_gg_host_renderer=>render_selection(
        iv_session_id        = iv_session_id
        iv_page_id           = iv_page_id
        iv_title             = lv_title
        it_values            = cs_result-values
        it_states            = cs_result-states
        it_blocks            = cs_result-blocks
        it_elements          = cs_result-elements
        it_tabs              = cs_result-screen_snapshot-tabs
        is_dynamic_selection = cs_result-dynamic_selection
        is_context           = ls_context
        is_status            = cs_result-status
        it_messages          = cs_result-messages
        iv_help_text         = cs_result-help_text
        iv_help_name         = cs_result-help_name
        it_help_values       = cs_result-help_values ).
    ELSEIF cs_result-popup-kind IS NOT INITIAL.
* The list is not shown before the event that writes it is over.
      lv_page_kind = zif_gg_host_html_v1=>page_list.
      ls_context-processor = zif_gg_session_types_v1=>processor_list.
      lv_title = COND #( WHEN cs_result-title IS INITIAL THEN 'ABAP list' ELSE cs_result-title ).
      cs_result-html = zcl_gg_host_renderer=>render_list(
        iv_session_id = iv_session_id
        iv_page_id    = iv_page_id
        iv_title      = lv_title
        it_lines      = VALUE #( )
        is_status     = cs_result-status
        is_context    = ls_context ).
    ELSEIF iv_pause_at_navigation = abap_true AND iv_navigation-kind IS NOT INITIAL.
      lv_page_kind = zif_gg_host_html_v1=>page_navigation.
      ls_context-processor = zif_gg_session_types_v1=>processor_report.
      lv_title = 'Navigation'.
      cs_result-html = zcl_gg_host_renderer=>render_navigation(
        iv_session_id = iv_session_id
        iv_page_id    = iv_page_id
        iv_title      = lv_title
        is_navigation = iv_navigation
        is_context    = ls_context ).
    ELSEIF cs_result-messages IS NOT INITIAL
        AND cs_result-lines IS INITIAL
        AND zcl_gg_gui_runtime=>has_content( ) = abap_false.
      lv_page_kind = zif_gg_host_html_v1=>page_message.
      ls_context-processor = zif_gg_session_types_v1=>processor_report.
      lv_title = 'Message'.
      cs_result-html = zcl_gg_host_renderer=>render_message(
        iv_session_id = iv_session_id
        iv_page_id    = iv_page_id
        iv_title      = lv_title
        is_context    = ls_context
        it_messages   = cs_result-messages ).
    ELSE.
      lv_page_kind = zif_gg_host_html_v1=>page_list.
      ls_context-processor = zif_gg_session_types_v1=>processor_list.
      lv_title = cs_result-title.
      IF lv_title IS INITIAL.
        lv_title = 'ABAP list'.
      ENDIF.
* The functions of the status are offered by the toolbars, the menus and
* the function keys; the list itself adds none.
      IF zcl_gg_gui_runtime=>has_content( ) = abap_true.
        zcl_gg_gui_runtime=>set_window_title( lv_title ).
        lv_controls_html = zcl_gg_gui_runtime=>render_html(
          iv_document = abap_false
          is_sapevent = zcl_gg_host_renderer=>sapevent_transport(
            iv_session_id = iv_session_id
            iv_page_id    = iv_page_id ) ).
      ENDIF.
      cs_result-html = zcl_gg_host_renderer=>render_list(
        iv_cursor        = cs_result-list_cursor
        iv_session_id    = iv_session_id
        iv_page_id       = iv_page_id
        iv_title         = lv_title
        it_lines         = io_list->get_render_lines( )
        iv_visible_page  = io_list->get_visible_page( )
        is_status        = cs_result-status
        it_actions       = lt_actions
        is_context       = ls_context
        it_messages      = cs_result-messages
        iv_controls_html = lv_controls_html
        is_list_outcome  = cs_result-list_outcome ).
    ENDIF.
    IF lv_page_kind = zif_gg_host_html_v1=>page_selection
        OR lv_page_kind = zif_gg_host_html_v1=>page_list.
      cs_result-html = zcl_gg_host_renderer=>with_docks(
        iv_html  = cs_result-html
        is_docks = zcl_gg_gui_runtime=>render_docks(
          iv_screen   = COND #( WHEN lv_page_kind = zif_gg_host_html_v1=>page_list THEN `0120`
                                ELSE CONV string( iv_selection_screen ) )
          is_sapevent = zcl_gg_host_renderer=>sapevent_transport(
            iv_session_id = iv_session_id
            iv_page_id    = iv_page_id ) ) ).
    ENDIF.
    IF lv_page_kind = zif_gg_host_html_v1=>page_selection.
      cs_result-controls = zcl_gg_gui_runtime=>save_state( ).
      cs_result-selection_lists = zcl_gg_host_compatibility=>get_selection_list_values( ).
    ENDIF.
    IF lv_page_kind <> zif_gg_host_html_v1=>page_navigation.
      cs_result-html = zcl_gg_host_renderer=>with_navigation(
        iv_html       = cs_result-html
        iv_title      = lv_title
        is_navigation = cs_result-navigation ).
    ENDIF.
    cs_result-page_kind = lv_page_kind.
    ls_page = VALUE #(
      session_id = iv_session_id
      page_id    = iv_page_id
      kind       = lv_page_kind
      processor  = ls_context-processor
      status     = cs_result-status
      terminal   = xsdbool( cs_result-terminal IS NOT INITIAL )
      navigation = cs_result-navigation
      messages   = cs_result-messages
      title      = lv_title
      html       = cs_result-html ).
    CASE lv_page_kind.
      WHEN zif_gg_host_html_v1=>page_selection.
        APPEND VALUE #( kind  = zif_gg_host_html_v1=>action_submit
                        ucomm = 'ONLI' ) TO ls_page-actions.
        APPEND VALUE #( kind  = zif_gg_host_html_v1=>action_exit
                        ucomm = 'ECAN' ) TO ls_page-actions.
      WHEN zif_gg_host_html_v1=>page_list.
        APPEND VALUE #( kind = zif_gg_host_html_v1=>action_line ) TO ls_page-actions.
        IF iv_can_back = abap_true AND cs_result-status-icon_bar IS INITIAL.
          APPEND VALUE #( kind = zif_gg_host_html_v1=>action_back ) TO ls_page-actions.
        ENDIF.
        LOOP AT cs_result-status-active_ucomm INTO DATA(lv_page_ucomm).
          IF line_exists( cs_result-status-excluded_ucomm[ table_line = lv_page_ucomm ] )
              OR line_exists( cs_result-status-icon_bar[ ucomm = lv_page_ucomm ] )
              OR ( cs_result-status-icon_bar IS NOT INITIAL
                   AND ( lv_page_ucomm = 'BACK'
                         OR lv_page_ucomm = 'CANCEL'
                         OR lv_page_ucomm = 'EXIT'
                         OR lv_page_ucomm = 'PRINT' ) ).
            CONTINUE.
          ENDIF.
          APPEND VALUE #( kind  = zif_gg_host_html_v1=>action_command
                          ucomm = lv_page_ucomm ) TO ls_page-actions.
        ENDLOOP.
      WHEN zif_gg_host_html_v1=>page_dynpro.
        APPEND VALUE #( kind  = zif_gg_host_html_v1=>action_back
                        ucomm = 'BACK' ) TO ls_page-actions.
      WHEN zif_gg_host_html_v1=>page_navigation.
        APPEND VALUE #( kind  = zif_gg_host_html_v1=>action_submit
                        ucomm = 'CONTINUE' ) TO ls_page-actions.
      WHEN OTHERS.
        CLEAR ls_page-actions.
    ENDCASE.
    cs_result-page = ls_page.
    APPEND ls_page TO cs_result-pages.
  ENDMETHOD.

  METHOD retry_selection.
    IF cv_active = abap_false OR it_input IS INITIAL.
      RETURN.
    ENDIF.

    cv_ended = abap_true.
    TRY.
        LOOP AT it_input INTO DATA(ls_input).
          IF line_exists( ct_values[ name = ls_input-name ] ).
            MODIFY TABLE ct_values FROM ls_input.
          ENDIF.
        ENDLOOP.

        validate_required(
          it_elements = it_elements
          it_states   = it_states
          it_values   = ct_values
          iv_screen   = iv_screen
          io_session  = io_session ).
        io_session->set_event( 'AT SELECTION-SCREEN' ).
        io_report->at_selection_screen(
          EXPORTING
            iv_screen  = iv_screen
            iv_ucomm   = 'ONLI'
            io_session = io_session
          CHANGING
            ct_values  = ct_values ).
        io_session->set_event( 'START-OF-SELECTION' ).
        io_report->start_of_selection(
          it_values  = ct_values
          io_session = io_session ).
        cv_ended = abap_false.
        cv_active = abap_false.
      CATCH zcx_gg_control_flow.
        RETURN.
    ENDTRY.
  ENDMETHOD.

  METHOD finish_selection.
    rv_unsupported = iv_unsupported.
    TRY.
        io_session->set_event( 'END-OF-SELECTION' ).
        io_report->end_of_selection(
          it_values  = it_values
          io_session = io_session ).
      CATCH zcx_gg_control_flow INTO DATA(lx_flow).
        IF lx_flow->mv_kind = zcx_gg_control_flow=>kind_unsupported.
          rv_unsupported = lx_flow->mv_operation.
        ENDIF.
    ENDTRY.
  ENDMETHOD.

  METHOD resume_selection_call.
    DATA lo_resumable TYPE REF TO zif_gg_resumable_v1.
    DATA ls_call TYPE zif_gg_session_types_v1=>ty_selection_screen_call.
    DATA ls_continuation TYPE zif_gg_session_types_v1=>ty_continuation.

    cv_ended = abap_false.
    ls_call = io_session->get_selection_call( ).
    ls_continuation = io_session->get_continuation( ).

    TRY.
        LOOP AT it_input INTO DATA(ls_input).
          IF line_exists( ct_values[ name = ls_input-name ] ).
            MODIFY TABLE ct_values FROM ls_input.
          ENDIF.
        ENDLOOP.

        io_session->set_event( 'AT SELECTION-SCREEN' ).
        io_report->at_selection_screen(
          EXPORTING
            iv_screen  = ls_call-screen
            iv_ucomm   = 'ONLI'
            io_session = io_session
          CHANGING
            ct_values  = ct_values ).

        lo_resumable ?= io_report.
        IF lo_resumable IS BOUND.
          lo_resumable->resume(
            is_resume  = VALUE #( continuation = ls_continuation subrc = 0 )
            io_session = io_session ).
        ENDIF.
      CATCH zcx_gg_control_flow.
        cv_ended = abap_true.
    ENDTRY.
  ENDMETHOD.

  METHOD run_value_request.
    DATA lt_requested_ranges TYPE zif_gg_selection_screen_types=>ty_ranges.

* The program handles no request for this field: the dictionary's help answers.
    IF it_dictionary IS NOT INITIAL.
      cs_result-help_name = iv_name.
      cs_result-help_values = VALUE #( FOR ls_fixed IN it_dictionary INDEX INTO lv_entry
        ( row   = lv_entry
          value = ls_fixed-key
          text  = |{ ls_fixed-key }\t{ ls_fixed-text }| ) ).
      RETURN.
    ENDIF.

    DATA(lo_compatibility) = io_session->zif_gg_session_v1~get_compatibility( ).
    lo_compatibility->clear_value_help_values( ).
    io_session->set_event( 'AT SELECTION-SCREEN ON VALUE-REQUEST' ).
    lt_requested_ranges = io_report->at_selection_screen_value_req(
      iv_screen  = iv_screen
      iv_name    = iv_name
      it_values  = ct_values
      io_session = io_session ).
* A value help in the event offers its entries on the page, and so do several
* values for a field of one; otherwise what the event left in the field is its
* new value.
    cs_result-help_name = iv_name.
    cs_result-help_values = lo_compatibility->get_value_help_values( ).
    IF cs_result-help_values IS INITIAL AND is_range = abap_false AND lines( lt_requested_ranges ) > 1.
      cs_result-help_values = VALUE #( FOR ls_range IN lt_requested_ranges INDEX INTO lv_row
        ( row   = lv_row
          value = ls_range-low ) ).
    ENDIF.
    ASSIGN ct_values[ name = iv_name ] TO FIELD-SYMBOL(<value>).
    IF sy-subrc <> 0 OR cs_result-help_values IS NOT INITIAL.
      RETURN.
    ENDIF.
    IF lt_requested_ranges IS INITIAL.
* A message of the event itself says more.
      IF io_session->get_messages( ) IS INITIAL.
        io_session->zif_gg_session_v1~message( VALUE #(
          type = zif_gg_session_types_v1=>message_type_info
          text = |No value help values returned for { iv_name }| ) ).
      ENDIF.
    ELSEIF is_range = abap_true.
      <value>-ranges = lt_requested_ranges.
    ELSE.
      <value>-value = lt_requested_ranges[ 1 ]-low.
    ENDIF.
  ENDMETHOD.

  METHOD interpret_flow.
    rs_result-ended = xsdbool( ix_flow->mv_kind <> zcx_gg_control_flow=>kind_stop ).
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_call_selection_screen.
      rs_result-call_selection = abap_true.
      rs_result-ended = abap_false.
    ENDIF.
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_call_screen.
      rs_result-call_screen = abap_true.
      rs_result-ended = abap_false.
    ENDIF.
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_call_transaction.
      rs_result-call_transaction = abap_true.
      rs_result-ended = abap_false.
    ENDIF.
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_unsupported.
      rs_result-unsupported = ix_flow->mv_operation.
    ENDIF.
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_leave_program.
      rs_result-terminal = 'LEAVE PROGRAM'.
    ENDIF.
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_leave_to_transaction.
      rs_result-terminal = ix_flow->mv_operation.
    ENDIF.
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_submit.
      rs_result-terminal = ix_flow->mv_operation.
    ENDIF.
    IF ix_flow->mv_kind = zcx_gg_control_flow=>kind_submit_return.
      rs_result-submit_return = abap_true.
      rs_result-ended = abap_false.
    ENDIF.
  ENDMETHOD.

  METHOD run_interactive_events.
    io_session->set_processor( zif_gg_session_types_v1=>processor_list ).
    IF cv_ended = abap_true OR io_handler IS NOT BOUND.
      RETURN.
    ENDIF.
    IF io_list->is_suspended( ) = abap_true.
      resume_list_event(
        io_report     = io_report
        io_list       = io_list
        io_session    = io_session
        is_navigation = is_resume_navigation ).
      RETURN.
    ENDIF.
    LOOP AT it_steps INTO DATA(ls_step).
      run_list_event(
        io_handler      = io_handler
        io_list         = io_list
        io_list_session = io_list_session
        io_session      = io_session
        is_step         = ls_step ).
    ENDLOOP.
  ENDMETHOD.

  METHOD run_list_event.
    DATA lx_flow TYPE REF TO zcx_gg_control_flow.

    io_list->finish_output( ).
    DATA(ls_step) = is_step.
* The cursor starts in the first field ready for input.
    IF ls_step-line = 0.
      ls_step-line = io_list->first_input_line( ).
    ENDIF.
* Every event of a list works on the line the cursor is in.
    IF ls_step-line > 0.
      io_list->select_line(
        iv_index  = ls_step-line
        iv_field  = ls_step-cursor_field
        iv_value  = ls_step-cursor_value
        iv_column = ls_step-column ).
    ENDIF.
* The line comes from the list the event is triggered on, before the event
* starts the next level.
    DATA(ls_line) = io_list_session->read_line( iv_index = io_list->line_number( ls_step-line ) ).
    io_list->begin_event( ls_step-line ).
* CATCH and RAISE again rather than CLEANUP, which the transpiler ignores.
    TRY.
        CASE ls_step-kind.
          WHEN 'LINE'.
            io_session->set_event( 'AT LINE-SELECTION' ).
            io_handler->at_line_selection(
              is_line    = ls_line
              io_session = io_session ).
          WHEN 'COMMAND'.
            io_session->set_event( 'AT USER-COMMAND' ).
            io_handler->at_user_command(
              iv_ucomm   = ls_step-ucomm
              is_line    = ls_line
              io_session = io_session ).
          WHEN 'PF'.
            io_session->set_event( 'AT PF' ).
            io_handler->at_pf(
              iv_key     = ls_step-pf_key
              is_line    = ls_line
              io_session = io_session ).
        ENDCASE.
      CATCH zcx_gg_control_flow INTO lx_flow.
    ENDTRY.
    end_list_event( io_list = io_list
                    ix_flow = lx_flow ).
  ENDMETHOD.

  METHOD resume_list_event.
    DATA lo_resumable TYPE REF TO zif_gg_resumable_v1.
    DATA lx_flow TYPE REF TO zcx_gg_control_flow.

    TRY.
        lo_resumable ?= io_report.
      CATCH cx_sy_move_cast_error.
        CLEAR lo_resumable.
    ENDTRY.
    IF lo_resumable IS BOUND.
      TRY.
          lo_resumable->resume(
            is_resume  = VALUE #( continuation = VALUE #( id = is_navigation-continuation ) )
            io_session = io_session ).
        CATCH zcx_gg_control_flow INTO lx_flow.
      ENDTRY.
    ENDIF.
    end_list_event( io_list = io_list
                    ix_flow = lx_flow ).
  ENDMETHOD.

  METHOD end_list_event.
    IF ix_flow IS BOUND.
      CASE ix_flow->mv_kind.
        WHEN zcx_gg_control_flow=>kind_call_screen
            OR zcx_gg_control_flow=>kind_call_transaction
            OR zcx_gg_control_flow=>kind_submit_return.
          io_list->suspend_event( ).
          RAISE EXCEPTION ix_flow.
      ENDCASE.
    ENDIF.
    io_list->end_event( ).
    IF ix_flow IS BOUND.
      RAISE EXCEPTION ix_flow.
    ENDIF.
  ENDMETHOD.

  METHOD list_path.
    rt_path = it_path.
    IF iv_line_index > 0.
      APPEND VALUE #( kind         = 'LINE'
                      line         = iv_line_index
                      cursor_field = iv_cursor_field
                      cursor_value = iv_cursor_value
                      column       = iv_column ) TO rt_path.
* Choose selects the line the cursor is in, and does nothing outside the lines.
    ELSEIF iv_user_command = zif_gg_session_types_v1=>command_pick.
      IF iv_cursor_line > 0.
        rt_path = list_path( it_path         = it_path
                             iv_line_index   = iv_cursor_line
                             iv_user_command = ``
                             iv_cursor_field = iv_cursor_field
                             iv_cursor_value = iv_cursor_value
                             iv_pf_key       = 0
                             iv_cursor_line  = iv_cursor_line
                             iv_column       = iv_column ).
      ENDIF.
* The list processor's own functions never reach AT USER-COMMAND.
    ELSEIF iv_user_command IS NOT INITIAL
        AND zcl_gg_host_list_processor=>is_function( iv_user_command ) = abap_false.
      APPEND VALUE #( kind   = 'COMMAND'
                      line   = iv_cursor_line
                      column = iv_column
                      ucomm  = iv_user_command ) TO rt_path.
    ELSEIF iv_pf_key > 0.
      APPEND VALUE #( kind   = 'PF'
                      line   = iv_cursor_line
                      column = iv_column
                      pf_key = iv_pf_key ) TO rt_path.
    ENDIF.
  ENDMETHOD.

  METHOD resume_screen_call.
    DATA lo_resumable TYPE REF TO zif_gg_resumable_v1.
    DATA ls_continuation TYPE zif_gg_session_types_v1=>ty_continuation.

    rv_ended = abap_false.
    ls_continuation = io_session->get_continuation( ).
    TRY.
        lo_resumable ?= io_report.
        IF lo_resumable IS BOUND.
          lo_resumable->resume(
            is_resume  = VALUE #( continuation = ls_continuation subrc = 0 )
            io_session = io_session ).
        ENDIF.
      CATCH zcx_gg_control_flow.
        rv_ended = abap_true.
    ENDTRY.
  ENDMETHOD.

  METHOD resume_submit_return.
    DATA ls_sub_result TYPE ty_result.
    DATA ls_submit TYPE zif_gg_session_types_v1=>ty_submit.
    DATA lt_submit_values TYPE zif_gg_selection_screen_types=>ty_values.

    rv_ended = abap_false.
    ls_submit = io_session->get_submit_call( ).
    lt_submit_values = merge_submit_values( is_submit = ls_submit ).
    ls_sub_result = run(
      io_report            = io_submit_report
      iv_program           = ls_submit-program
      it_input             = lt_submit_values
      iv_present_selection = ls_submit-via_selection_screen ).
    io_session->set_list_from_memory(
      it_lines        = ls_sub_result-lines
      it_render_lines = ls_sub_result-render_lines ).
    rv_ended = resume_screen_call(
      io_report  = io_report
      io_session = io_session ).
  ENDMETHOD.

  METHOD resume_navigation.
    DATA lo_resumable TYPE REF TO zif_gg_resumable_v1.
    DATA ls_submit_result TYPE ty_result.
    DATA lt_submit_values TYPE zif_gg_selection_screen_types=>ty_values.

    cv_ended = abap_false.
* The screen's events up to here ran with the values it was sent with.
    IF is_navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen.
      io_session->set_processor(
        iv_processor = zif_gg_session_types_v1=>processor_selection
        iv_screen    = CONV #( is_navigation-target ) ).
      LOOP AT it_input INTO DATA(ls_input).
        IF iv_pai_done = abap_false AND line_exists( ct_values[ name = ls_input-name ] ).
          MODIFY TABLE ct_values FROM ls_input.
        ENDIF.
      ENDLOOP.
      IF iv_resume_subrc = 0.
        IF iv_pai_done = abap_false.
          io_session->set_event( 'AT SELECTION-SCREEN' ).
          io_report->at_selection_screen(
            EXPORTING
              iv_screen  = CONV #( is_navigation-target )
              iv_ucomm   = 'ONLI'
              io_session = io_session
            CHANGING
              ct_values  = ct_values ).
        ENDIF.
      ELSE.
        io_session->set_event( 'AT SELECTION-SCREEN ON EXIT-COMMAND' ).
        io_report->at_selection_screen_on_exit(
          iv_screen  = CONV #( is_navigation-target )
          iv_ucomm   = 'ECAN'
          it_values  = ct_values
          io_session = io_session ).
      ENDIF.
    ENDIF.

    IF is_navigation-kind = zcx_gg_control_flow=>kind_submit_return
        AND io_submit_report IS BOUND.
      lt_submit_values = merge_submit_values( is_submit = is_submit ).
      ls_submit_result = run(
        io_report            = io_submit_report
        iv_program           = is_submit-program
        it_input             = lt_submit_values
        iv_present_selection = is_submit-via_selection_screen ).
      io_session->set_list_from_memory(
        it_lines        = ls_submit_result-lines
        it_render_lines = ls_submit_result-render_lines ).
    ENDIF.

    io_session->set_processor( zif_gg_session_types_v1=>processor_list ).
    lo_resumable ?= io_report.
    IF lo_resumable IS BOUND.
      lo_resumable->resume(
        is_resume  = VALUE #(
          continuation = VALUE #( id = is_navigation-continuation )
          subrc        = iv_resume_subrc )
        io_session = io_session ).
    ENDIF.
  ENDMETHOD.

  METHOD merge_submit_values.
    rt_values = is_submit-values.
    IF is_submit-variant IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lt_variant_values) = zcl_gg_host_variant=>load(
      iv_name   = is_submit-variant
      iv_report = CONV string( is_submit-program )
      iv_owner  = 'GG_BROWSER' ).
    LOOP AT lt_variant_values INTO DATA(ls_variant_value).
      DELETE rt_values WHERE name = ls_variant_value-name.
      INSERT ls_variant_value INTO TABLE rt_values.
    ENDLOOP.
  ENDMETHOD.

  METHOD start_or_resume.
    IF is_resume_navigation-kind IS INITIAL.
* What stood on the selection screen goes with it.
      zcl_gg_gui_runtime=>clear( ).
      io_session->set_processor( zif_gg_session_types_v1=>processor_list ).
      io_session->set_event( 'START-OF-SELECTION' ).
* What LOAD-OF-PROGRAM or INITIALIZATION wrote stands on a line of its own.
      io_session->zif_gg_session_v1~get_list( )->get_writer( )->new_line( ).
      io_report->start_of_selection(
        it_values  = ct_values
        io_session = io_session ).
    ELSE.
      resume_navigation(
        EXPORTING
          io_report        = io_report
          io_submit_report = io_submit_report
          io_session       = io_session
          is_navigation    = is_resume_navigation
          is_submit        = is_resume_submit
          it_input         = it_input
          iv_resume_subrc  = iv_resume_subrc
          iv_pai_done      = iv_pai_done
        CHANGING
          ct_values        = ct_values
          ct_states        = ct_states
          cv_ended         = cv_ended ).
    ENDIF.
  ENDMETHOD.

  METHOD start_or_stop.
    IF iv_stop_before_start = abap_true.
      cv_ended = abap_true.
      cv_selection_screen_active = abap_true.
    ELSE.
      start_or_resume(
        EXPORTING
          io_report            = io_report
          io_submit_report     = io_submit_report
          io_session           = io_session
          is_resume_navigation = is_resume_navigation
          is_resume_submit     = is_resume_submit
          it_input             = it_input
          iv_resume_subrc      = iv_resume_subrc
          iv_pai_done          = iv_pai_done
        CHANGING
          ct_values            = ct_values
          ct_states            = ct_states
          cv_ended             = cv_ended ).
    ENDIF.
  ENDMETHOD.

  METHOD has_interactive_selection.
    READ TABLE it_elements WITH KEY kind = 'TAB' TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      rv_found = abap_true.
      RETURN.
    ENDIF.
    LOOP AT it_elements INTO DATA(ls_candidate)
        WHERE screen = iv_screen.
      CASE ls_candidate-kind.
        WHEN 'PARAMETER' OR 'CHECKBOX' OR 'RADIOBUTTON' OR 'LISTBOX'
            OR 'SELECT_OPTION' OR 'PUSHBUTTON' OR 'TAB'.
          IF line_exists( it_states[ name = ls_candidate-name no_display = abap_true ] ).
            CONTINUE.
          ENDIF.
          rv_found = abap_true.
          RETURN.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD input_conversion_error.
    READ TABLE it_elements INTO DATA(ls_element)
      WITH KEY name = is_input-name.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    rv_text = conversion_error(
      iv_name      = is_input-name
      is_data_type = ls_element-data_type
      iv_value     = is_input-value ).
    LOOP AT is_input-ranges INTO DATA(ls_range).
      IF rv_text IS NOT INITIAL.
        RETURN.
      ENDIF.
      rv_text = conversion_error(
        iv_name      = is_input-name
        is_data_type = ls_element-data_type
        iv_value     = ls_range-low ).
      IF rv_text IS INITIAL.
        rv_text = conversion_error(
          iv_name      = is_input-name
          is_data_type = ls_element-data_type
          iv_value     = ls_range-high ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD conversion_error.
* An int8 parameter has the screen type I as well, so I is checked against
* the int8 range: a number an int8 holds is never rejected.
    CONSTANTS lc_int8_max TYPE p LENGTH 16 DECIMALS 0 VALUE '9223372036854775807'.
    CONSTANTS lc_int8_min TYPE p LENGTH 16 DECIMALS 0 VALUE '-9223372036854775808'.
    DATA lv_int TYPE i.
    DATA lv_integer TYPE p LENGTH 16 DECIMALS 0.
    DATA lv_float TYPE f.
    DATA lr_packed TYPE REF TO data.
    DATA lv_length TYPE i.
    FIELD-SYMBOLS <lv_packed> TYPE any.

    IF iv_value IS INITIAL.
      RETURN.
    ENDIF.
    TRY.
        CASE is_data_type-typ.
          WHEN 'I'.
* The program's own move decides what is a number, a trailing minus included.
            TRY.
                lv_int = iv_value.
                lv_integer = lv_int.
              CATCH cx_sy_conversion_overflow.
                lv_integer = iv_value.
            ENDTRY.
            IF lv_integer > lc_int8_max OR lv_integer < lc_int8_min.
              RAISE EXCEPTION TYPE cx_sy_conversion_overflow.
            ENDIF.
          WHEN 'F'.
            lv_float = iv_value.
          WHEN 'P'.
            lv_length = COND #( WHEN is_data_type-length > 0 THEN is_data_type-length ELSE 8 ).
            CREATE DATA lr_packed TYPE p LENGTH lv_length DECIMALS is_data_type-decimals.
            ASSIGN lr_packed->* TO <lv_packed>.
            <lv_packed> = iv_value.
          WHEN 'D'.
            IF is_valid_date( iv_value ) = abap_false.
              rv_text = |Enter date in the format 31.12.{ sy-datum(4) }|.
            ENDIF.
          WHEN 'T'.
            IF iv_value CN '0123456789' OR strlen( iv_value ) <> 6
                OR iv_value(2) > '24' OR iv_value+2(2) > '59' OR iv_value+4(2) > '59'.
              rv_text = `Enter time in the format 23:59:59`.
            ENDIF.
        ENDCASE.
      CATCH cx_sy_conversion_overflow.
        rv_text = |{ iv_name } is a numeric field and { iv_value } is out of its range.|.
      CATCH cx_sy_conversion_error.
        rv_text = |{ iv_name } is a numeric field and only accepts a number.|.
    ENDTRY.
  ENDMETHOD.

  METHOD is_valid_date.
    DATA lv_year TYPE i.
    DATA lv_month TYPE i.
    DATA lv_day TYPE i.
    DATA lv_days TYPE i.

    IF iv_value = '00000000'.
      rv_valid = abap_true.
      RETURN.
    ENDIF.
    IF strlen( iv_value ) <> 8 OR iv_value CN '0123456789'.
      RETURN.
    ENDIF.
    lv_year = iv_value(4).
    lv_month = iv_value+4(2).
    lv_day = iv_value+6(2).
    lv_days = SWITCH #( lv_month
      WHEN 4 OR 6 OR 9 OR 11 THEN 30
      WHEN 2 THEN COND #( WHEN lv_year MOD 4 = 0 AND ( lv_year MOD 100 <> 0 OR lv_year MOD 400 = 0 ) THEN 29 ELSE 28 )
      ELSE 31 ).
    rv_valid = xsdbool( lv_year > 0 AND lv_month BETWEEN 1 AND 12 AND lv_day BETWEEN 1 AND lv_days ).
  ENDMETHOD.

  METHOD validate_required.
    LOOP AT it_elements INTO DATA(ls_element)
        WHERE screen = iv_screen AND name IS NOT INITIAL.
      DATA(ls_state) = VALUE #( it_states[ name = ls_element-name ] OPTIONAL ).
      IF ls_state-obligatory = abap_false
          OR ls_state-visible = abap_false
          OR ls_state-enabled = abap_false
          OR ls_state-input = abap_false
          OR ls_state-no_display = abap_true.
        CONTINUE.
      ENDIF.
      DATA(ls_value) = VALUE #( it_values[ name = ls_element-name ] OPTIONAL ).
      DATA(lv_value) = COND string(
        WHEN ls_element-kind = 'SELECT_OPTION' THEN VALUE #( ls_value-ranges[ 1 ]-low OPTIONAL )
        ELSE ls_value-value ).
      IF lv_value IS INITIAL
          OR ( ( ls_element-data_type-typ = 'N' OR ls_element-data_type-typ = 'D' ) AND lv_value CO '0' ).
        io_session->zif_gg_session_v1~message( VALUE #(
          type  = zif_gg_session_types_v1=>message_type_error
          text  = |Make an entry in mandatory field "{ ls_element-text }"|
          field = ls_element-name ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

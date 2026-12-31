CLASS zcl_gg_host_runtime DEFINITION PUBLIC FINAL CREATE PUBLIC.

* Stateful, transport-neutral session facade for HTML clients. The existing
* zcl_gg_host=>run remains the deterministic single-request API; this class
* owns the server-side state needed between browser requests.

  PUBLIC SECTION.
    CLASS-METHODS start
      IMPORTING
        io_report                TYPE REF TO zif_gg_report_v1 OPTIONAL
        io_dynpro_program        TYPE REF TO zif_gg_dynpro_v1 OPTIONAL
        io_submit_report         TYPE REF TO zif_gg_report_v1 OPTIONAL
        iv_program               TYPE zif_gg_session_types_v1=>ty_program OPTIONAL
        iv_batch                 TYPE abap_bool DEFAULT abap_false
        iv_selection_screen_only TYPE abap_bool DEFAULT abap_false
* A report a user starts opens on its selection screen and waits for Execute,
* so this is on by default. SUBMIT arrives with its values already supplied and
* passes abap_false; it stops only when it asked for VIA SELECTION-SCREEN.
        iv_interactive           TYPE abap_bool DEFAULT abap_true
        it_input                 TYPE zif_gg_selection_screen_types=>ty_values OPTIONAL
* The session that started this program with CALL TRANSACTION or SUBMIT AND
* RETURN. It continues after that statement once this program ends.
        iv_caller                TYPE string OPTIONAL
* CALL TRANSACTION ... AND SKIP FIRST SCREEN: the first screen is processed
* with Enter as soon as its PBO has filled it.
        iv_skip_first_screen     TYPE abap_bool DEFAULT abap_false
        it_dynpro_start_values   TYPE zif_gg_dynpro_types_v1=>ty_values OPTIONAL
        iv_dynpro_start_ucomm    TYPE zif_gg_dynpro_types_v1=>ty_ucomm OPTIONAL
* The transaction code the program was started with, or the program name of
* one started without a transaction, as SUBMIT does; see transaction_of.
        iv_tcode                 TYPE string OPTIONAL
      RETURNING
        VALUE(rs_response)       TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS dispatch
      IMPORTING
        is_request         TYPE zif_gg_host_html_v1=>ty_request
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS close
      IMPORTING
        iv_session_id TYPE string.

    CLASS-METHODS close_current
      IMPORTING
        iv_session_id   TYPE string
        iv_page_id      TYPE string
      RETURNING
        VALUE(rv_error) TYPE string.

    CLASS-METHODS clear.

* Ends every program running in a GUI session of the preview shell, see
* zcl_gg_host_windows.
    CLASS-METHODS close_window
      IMPORTING
        iv_window TYPE string.

* What a running program is listed as in the session shell: the transaction
* it was started with, or its program name when SUBMIT or the workbench
* started it without one. A program started by CALL TRANSACTION or SUBMIT is
* listed while it runs, and its caller again once it returns. Initial for a
* program not running.
    CLASS-METHODS transaction_of
      IMPORTING
        iv_session_id   TYPE string
      RETURNING
        VALUE(rv_tcode) TYPE string.

* Whether the program of the session still runs.
    CLASS-METHODS is_running
      IMPORTING
        iv_session_id     TYPE string
      RETURNING
        VALUE(rv_running) TYPE abap_bool.

* The GUI session a running program belongs to; initial for one not running.
    CLASS-METHODS window_of
      IMPORTING
        iv_session_id    TYPE string
      RETURNING
        VALUE(rv_window) TYPE string.

* The page a running program shows now, as a repeated submission gets it;
* not valid for a program not running.
    CLASS-METHODS current_response
      IMPORTING
        iv_session_id      TYPE string
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* Whether a program runs in the GUI session; with no sessions in use, whether
* any runs.
    CLASS-METHODS runs_in_window
      IMPORTING
        iv_window      TYPE string
      RETURNING
        VALUE(rv_runs) TYPE abap_bool.

* The GUI state the running program left behind: its controls, ALV trees and
* screen attributes. A GUI session of the shell keeps its own copy.
    CLASS-METHODS save_gui_state
      RETURNING
        VALUE(rr_state) TYPE REF TO data.

* Puts a saved GUI state back; without one, the GUI starts empty.
    CLASS-METHODS restore_gui_state
      IMPORTING
        ir_state TYPE REF TO data OPTIONAL.

  PRIVATE SECTION.
* One CALL SCREEN of the running program: the screen that called, and where
* its PAI continues when the called sequence ends.
    TYPES: BEGIN OF ty_screen_call,
             screen         TYPE zif_gg_dynpro_types_v1=>ty_screen_number,
             continuation   TYPE string,
             modal_position TYPE zif_gg_session_types_v1=>ty_modal_position,
           END OF ty_screen_call.
    TYPES ty_screen_calls TYPE STANDARD TABLE OF ty_screen_call WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_session,
             session_id          TYPE string,
* The GUI session of the preview shell the program runs in.
             window              TYPE string,
             program             TYPE zif_gg_session_types_v1=>ty_program,
* See transaction_of.
             tcode               TYPE string,
             batch               TYPE abap_bool,
             report              TYPE REF TO zif_gg_report_v1,
             submit_report       TYPE REF TO zif_gg_report_v1,
             dynpro_program      TYPE REF TO zif_gg_dynpro_v1,
             resumable           TYPE REF TO zif_gg_resumable_v1,
             lifecycle           TYPE REF TO zif_gg_session_lifecycle_v1,
             pending_popup_ucomm TYPE zif_gg_dynpro_types_v1=>ty_ucomm,
             pending_help        TYPE zif_gg_dynpro_types_v1=>ty_field_name,
* The step a popup interrupted, and what the user answered in it so far.
             pending_request     TYPE zif_gg_host_html_v1=>ty_request,
* The function code of the last PAI, which Enter repeats to confirm a warning.
             last_ucomm          TYPE zif_gg_dynpro_types_v1=>ty_ucomm,
             popup_answers       TYPE zif_gg_compatibility_v1=>ty_popup_answers,
* The page of a report the popup stands over, and whether the step is the
* return from a called screen or program.
             popup_base          TYPE zcl_gg_host=>ty_result,
             popup_return        TYPE abap_bool,
             next_page           TYPE i,
             pending_navigation  TYPE zif_gg_host_html_v1=>ty_navigation,
             screen_calls        TYPE ty_screen_calls,
             pending_submit      TYPE zif_gg_session_types_v1=>ty_submit,
             last_result         TYPE zcl_gg_host=>ty_result,
             last_dynpro         TYPE zcl_gg_host_dynpro=>ty_result,
             results             TYPE STANDARD TABLE OF zcl_gg_host=>ty_result WITH DEFAULT KEY,
             pages               TYPE zif_gg_host_html_v1=>ty_pages,
             caller              TYPE string,
* The controls this program showed when it called another one, put back when
* that call returns.
             controls            TYPE REF TO data,
             trees               TYPE cl_alv_tree_base=>ty_instances,
* The report opened on its selection screen, which it shows again when a run
* ends without a list.
             selection_start     TYPE abap_bool,
* While a list of a dialog program is shown, the session it came from, a
* ty_session: the list is run like the list of a report.
             list_caller         TYPE REF TO data,
             list_events         TYPE REF TO zif_gg_list_processing_v1,
* What the program's globals held for its screens when the list came up.
             list_globals        TYPE zif_gg_dynpro_types_v1=>ty_values,
           END OF ty_session.
    TYPES ty_sessions TYPE STANDARD TABLE OF ty_session WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_gui_state,
             controls TYPE REF TO data,
             trees    TYPE cl_alv_tree_base=>ty_instances,
             dynpro   TYPE REF TO data,
           END OF ty_gui_state.

* A return from a called sequence ends its CALL SCREEN; a new CALL SCREEN
* starts one, called from the screen that was current.
    CLASS-METHODS track_screen_calls
      IMPORTING
        is_dynpro       TYPE zcl_gg_host_dynpro=>ty_result
        iv_caller       TYPE zif_gg_dynpro_types_v1=>ty_screen_number
        is_position     TYPE zif_gg_session_types_v1=>ty_modal_position
      CHANGING
        ct_screen_calls TYPE ty_screen_calls.

* The terminal text of a report run that ended with nothing to display.
    CONSTANTS c_program_ended TYPE string VALUE 'Program ended'.

    CLASS-DATA mt_sessions TYPE ty_sessions.
    CLASS-DATA mv_session_id TYPE i.

* A page kept back until the user has confirmed the messages of the step that
* led to it, under the page the step was started from.
    TYPES: BEGIN OF ty_held,
             session_id TYPE string,
             page_id    TYPE string,
             confirmed  TYPE abap_bool,
             shown      TYPE zif_gg_host_html_v1=>ty_response,
             next       TYPE zif_gg_host_html_v1=>ty_response,
           END OF ty_held.
    CLASS-DATA mt_held TYPE STANDARD TABLE OF ty_held WITH DEFAULT KEY.

    CLASS-METHODS dispatch_step
      IMPORTING
        is_request         TYPE zif_gg_host_html_v1=>ty_request
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS drop_message_dialogs
      IMPORTING
        iv_session_id TYPE string.

    CLASS-METHODS next_session_id
      RETURNING
        VALUE(rv_id) TYPE string.

    CLASS-METHODS response_for
      IMPORTING
        is_session         TYPE ty_session
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS invalid_response
      IMPORTING
        iv_error           TYPE string
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS action_error
      IMPORTING
        is_request      TYPE zif_gg_host_html_v1=>ty_request
        is_page         TYPE zif_gg_host_html_v1=>ty_page
      RETURNING
        VALUE(rv_error) TYPE string.

    CLASS-METHODS dispatch_dynpro
      IMPORTING
        is_request         TYPE zif_gg_host_html_v1=>ty_request
        is_session         TYPE ty_session
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS queue_control_event
      IMPORTING
        is_request TYPE zif_gg_host_html_v1=>ty_request.

    CLASS-METHODS dispatch_report
      IMPORTING
        is_request         TYPE zif_gg_host_html_v1=>ty_request
        is_session         TYPE ty_session
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* An interactive list event replays the program from its start; a new
* instance gives it the program's data as it was when the list was written.
* Only a transaction's class is created anew, as the runtime creates those
* without parameters anyway.
    CLASS-METHODS fresh_report
      IMPORTING
        io_report        TYPE REF TO zif_gg_report_v1
      RETURNING
        VALUE(ro_report) TYPE REF TO zif_gg_report_v1.

    CLASS-METHODS report_for_submit
      IMPORTING
        iv_program       TYPE zif_gg_session_types_v1=>ty_program
      RETURNING
        VALUE(ro_report) TYPE REF TO zif_gg_report_v1.

* Takes over a report run into the session. A CALL SCREEN to a screen the
* report provides opens that screen as the current dynpro; anything else
* becomes the current report page.
    CLASS-METHODS enter_report_result
      IMPORTING
        is_result  TYPE zcl_gg_host=>ty_result
        iv_page_id TYPE string
      CHANGING
        cs_session TYPE ty_session.

* Screen 0 ends the screen sequence a report started with CALL SCREEN. The
* report continues after its CALL SCREEN and runs to its end.
    CLASS-METHODS return_to_report
      IMPORTING
        is_session         TYPE ty_session
        iv_page_id         TYPE string
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* Takes over a dynpro step into the session: starts what the step called,
* returns a report's CALL SCREEN at screen 0, or keeps the new screen.
    CLASS-METHODS enter_dynpro_result
      IMPORTING
        is_dynpro          TYPE zcl_gg_host_dynpro=>ty_result
        iv_page_id         TYPE string
        is_session         TYPE ty_session
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* CALL TRANSACTION and SUBMIT AND RETURN start the target as a session of its
* own that returns to is_session when it ends; LEAVE TO TRANSACTION replaces
* is_session and everything that called it.
    CLASS-METHODS start_called
      IMPORTING
        is_navigation      TYPE zif_gg_host_html_v1=>ty_navigation
        is_submit          TYPE zif_gg_session_types_v1=>ty_submit OPTIONAL
        is_session         TYPE ty_session
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* Back on a list, and LEAVE SCREEN in an event of its controls: the list or
* the selection screen before it, or the end of the program.
    CLASS-METHODS back_in_report
      IMPORTING
        is_session         TYPE ty_session
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* Whether the selection screen is the one the report was started on, and not
* one it called.
    CLASS-METHODS is_own_selection
      IMPORTING
        is_session    TYPE ty_session
      RETURNING
        VALUE(rv_own) TYPE abap_bool.

* A screen that ends in list processing hands over to its list, and leaving the
* list goes on with the screen the list returns to, or with another one.
    CLASS-METHODS open_dialog_list
      IMPORTING
        is_session        TYPE ty_session
      RETURNING
        VALUE(rs_session) TYPE ty_session.

* The globals of a dialog program, as its screens take them.
    CLASS-METHODS dialog_globals
      IMPORTING
        is_session       TYPE ty_session
      RETURNING
        VALUE(rt_values) TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS leave_dialog_list
      IMPORTING
        is_session         TYPE ty_session
        iv_screen          TYPE string OPTIONAL
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* Whether an event left the list, with LEAVE LIST-PROCESSING or LEAVE SCREEN,
* and the page that comes then.
    CLASS-METHODS leaves_list
      IMPORTING
        is_session       TYPE ty_session
        is_result        TYPE zcl_gg_host=>ty_result
      RETURNING
        VALUE(rv_leaves) TYPE abap_bool.

    CLASS-METHODS leave_list
      IMPORTING
        is_session         TYPE ty_session
        is_result          TYPE zcl_gg_host=>ty_result
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* An event of a list goes on after the screen or the program it called.
    CLASS-METHODS return_to_list
      IMPORTING
        is_session         TYPE ty_session
        iv_page_id         TYPE string
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* Takes over what a run of the report ended with, and shows it.
    CLASS-METHODS show_report_result
      IMPORTING
        is_session         TYPE ty_session
        is_result          TYPE zcl_gg_host=>ty_result
        iv_page_id         TYPE string
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* A report that ends without a list, or leaves its list with LEAVE
* LIST-PROCESSING, shows its selection screen again with its messages.
    CLASS-METHODS back_to_selection
      IMPORTING
        is_session         TYPE ty_session
        it_values          TYPE zif_gg_selection_screen_types=>ty_values
        it_messages        TYPE zcl_gg_host_session=>ty_messages OPTIONAL
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* The values of the selection screen with those the browser posted.
    CLASS-METHODS convert_case
      IMPORTING
        is_result TYPE zcl_gg_host=>ty_result
      CHANGING
        cs_value  TYPE zif_gg_selection_screen_types=>ty_value.

    CLASS-METHODS report_input
      IMPORTING
        is_request      TYPE zif_gg_host_html_v1=>ty_request
        is_result       TYPE zcl_gg_host=>ty_result
      RETURNING
        VALUE(rt_input) TYPE zif_gg_selection_screen_types=>ty_values.

* A report asks with a popup: the page of the step's start stays, with the
* popup over it. The answer runs the step again from the start, in a new
* instance of the program when it started from the selection screen.
    CLASS-METHODS ask_in_report
      IMPORTING
        is_session         TYPE ty_session
        is_result          TYPE zcl_gg_host=>ty_result
        is_request         TYPE zif_gg_host_html_v1=>ty_request OPTIONAL
        iv_return          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS answer_in_report
      IMPORTING
        is_session         TYPE ty_session
        is_request         TYPE zif_gg_host_html_v1=>ty_request
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* The report of a SUBMIT EXPORTING LIST TO MEMORY the session waits for. It
* runs within the return to the caller.
    CLASS-METHODS memory_report
      IMPORTING
        is_session       TYPE ty_session
      RETURNING
        VALUE(ro_report) TYPE REF TO zif_gg_report_v1.

* Enter after a warning of the selection screen, with the entries as they
* were, confirms it: the function that was warned about runs again.
    CLASS-METHODS convert_dynpro_case
      IMPORTING
        is_dynpro TYPE zcl_gg_host_dynpro=>ty_result
      CHANGING
        ct_values TYPE zif_gg_dynpro_types_v1=>ty_values.

    CLASS-METHODS confirmed_ucomm
      IMPORTING
        is_request      TYPE zif_gg_host_html_v1=>ty_request
        is_session      TYPE ty_session
        it_input        TYPE zif_gg_selection_screen_types=>ty_values
        iv_ucomm        TYPE zif_gg_session_types_v1=>ty_ucomm
      RETURNING
        VALUE(rv_ucomm) TYPE zif_gg_session_types_v1=>ty_ucomm.

* Ends the program with a message of type A.
    CLASS-METHODS abort
      IMPORTING
        is_session         TYPE ty_session
        iv_text            TYPE string
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

* Whether the user left the fields of the screen as they were.
    CLASS-METHODS same_values
      IMPORTING
        it_new         TYPE zif_gg_dynpro_types_v1=>ty_values
        it_old         TYPE zif_gg_dynpro_types_v1=>ty_values
      RETURNING
        VALUE(rv_same) TYPE abap_bool.

* A program ends when it leaves its last screen or its report run is over.
* The session then returns to its caller, or is reported as ended.
    CLASS-METHODS respond
      IMPORTING
        is_session         TYPE ty_session
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS program_ended
      IMPORTING
        is_session      TYPE ty_session
      RETURNING
        VALUE(rv_ended) TYPE abap_bool.

* The run wrote no list lines and created no controls, so the page the host
* chose (an empty list, or one that only repeats the messages) shows nothing
* the status bar does not.
    CLASS-METHODS nothing_to_display
      IMPORTING
        is_result         TYPE zcl_gg_host=>ty_result
      RETURNING
        VALUE(rv_nothing) TYPE abap_bool.

* The run becomes the terminal "Program ended" result that respond ends the
* session on.
    CLASS-METHODS end_without_output
      IMPORTING
        iv_session_id TYPE string
        iv_page_id    TYPE string
      CHANGING
        cs_result     TYPE zcl_gg_host=>ty_result.

    CLASS-METHODS resume_caller
      IMPORTING
        iv_session_id      TYPE string
      RETURNING
        VALUE(rs_response) TYPE zif_gg_host_html_v1=>ty_response.

    CLASS-METHODS store
      IMPORTING
        is_session TYPE ty_session.
ENDCLASS.

CLASS zcl_gg_host_runtime IMPLEMENTATION.

  METHOD start.
    DATA ls_session TYPE ty_session.
    DATA lv_session_id TYPE string.
    DATA ls_result TYPE zcl_gg_host=>ty_result.
    DATA ls_dynpro TYPE zcl_gg_host_dynpro=>ty_result.
    DATA lo_resumable TYPE REF TO zif_gg_resumable_v1.
    DATA lo_lifecycle TYPE REF TO zif_gg_session_lifecycle_v1.

    " A new host session starts with a fresh browser control surface. The
    " control classes keep their snapshots statically, so leaving a prior
    " session in place would let old controls overlay the next page.
    zcl_gg_gui_runtime=>clear( ).
    cl_alv_tree_base=>clear_instances( ).
    zcl_gg_gui_runtime=>clear_external_html( ).
    lv_session_id = next_session_id( ).
    IF io_dynpro_program IS BOUND.
      TRY.
          lo_resumable ?= io_dynpro_program.
        CATCH cx_root.
          CLEAR lo_resumable.
      ENDTRY.
      ls_dynpro = zcl_gg_host_dynpro=>run(
        io_program    = io_dynpro_program
        io_resumable  = lo_resumable
        iv_submitted  = abap_false
        it_values     = it_dynpro_start_values
        iv_session_id = lv_session_id
        iv_page_id    = |{ lv_session_id }-1| ).
      IF ( iv_skip_first_screen = abap_true OR iv_dynpro_start_ucomm IS NOT INITIAL )
          AND ls_dynpro-page_kind = zif_gg_host_html_v1=>page_dynpro
          AND ls_dynpro-terminal_state = abap_false
          AND ls_dynpro-navigation-kind IS INITIAL
          AND ( iv_dynpro_start_ucomm IS NOT INITIAL
            OR zcl_gg_host_dynpro=>misses_required( ls_dynpro ) = abap_false ).
        ls_dynpro = zcl_gg_host_dynpro=>run(
          io_program    = io_dynpro_program
          iv_ucomm      = iv_dynpro_start_ucomm
          iv_submitted  = abap_true
          it_values     = ls_dynpro-values
          io_resumable  = lo_resumable
          iv_screen     = ls_dynpro-screen
          iv_session_id = lv_session_id
          iv_page_id    = |{ lv_session_id }-1| ).
      ENDIF.
    ELSEIF io_report IS BOUND.
      TRY.
          lo_resumable ?= io_report.
        CATCH cx_root.
          CLEAR lo_resumable.
      ENDTRY.
      IF iv_batch = abap_false.
        zcl_gg_host_compatibility=>begin_step( VALUE #( ) ).
      ENDIF.
      ls_result = zcl_gg_host=>run(
        io_report              = io_report
        io_submit_report       = io_submit_report
        iv_program             = iv_program
        iv_batch               = iv_batch
        it_input               = it_input
        iv_stop_before_start   = iv_selection_screen_only
        iv_present_selection   = xsdbool( iv_interactive = abap_true AND iv_skip_first_screen = abap_false )
        iv_session_id          = lv_session_id
        iv_page_id             = |{ lv_session_id }-1|
        iv_pause_at_navigation = abap_true ).
      zcl_gg_host_compatibility=>end_step( ).
* Without a selection screen and without output the report has finished on
* its first run, as after a return to it.
      IF ls_result-popup-kind IS INITIAL AND nothing_to_display( ls_result ) = abap_true.
        end_without_output(
          EXPORTING
            iv_session_id = lv_session_id
            iv_page_id    = |{ lv_session_id }-1|
          CHANGING
            cs_result     = ls_result ).
      ENDIF.
      TRY.
          lo_lifecycle ?= io_report.
        CATCH cx_root.
          CLEAR lo_lifecycle.
      ENDTRY.
    ELSE.
      rs_response = invalid_response( 'A report or dynpro program is required' ).
      RETURN.
    ENDIF.
    ls_session-session_id = lv_session_id.
    ls_session-window = zcl_gg_host_windows=>current( ).
    ls_session-program = iv_program.
    ls_session-tcode = to_upper( iv_tcode ).
    ls_session-batch = iv_batch.
    ls_session-report = io_report.
    ls_session-submit_report = io_submit_report.
    ls_session-resumable = lo_resumable.
    ls_session-lifecycle = lo_lifecycle.
    ls_session-next_page = 2.
    ls_session-caller = iv_caller.
    ls_session-selection_start = xsdbool( ls_result-page_kind = zif_gg_host_html_v1=>page_selection ).
    APPEND ls_session TO mt_sessions.
    IF io_dynpro_program IS BOUND.
      ls_session-dynpro_program = io_dynpro_program.
      store( ls_session ).
      rs_response = enter_dynpro_result(
        is_dynpro  = ls_dynpro
        iv_page_id = |{ lv_session_id }-1|
        is_session = ls_session ).
      RETURN.
    ENDIF.
    IF ls_result-popup-kind IS NOT INITIAL.
      rs_response = ask_in_report(
        is_session = ls_session
        is_result  = ls_result
        is_request = VALUE #( action = zif_gg_host_html_v1=>action_submit
                              ucomm  = 'ONLI' ) ).
      RETURN.
    ENDIF.
    rs_response = show_report_result(
      is_session = ls_session
      is_result  = ls_result
      iv_page_id = |{ lv_session_id }-1| ).
  ENDMETHOD.

  METHOD dispatch.
    DATA ls_held TYPE ty_held.
    DATA lv_html TYPE string.

    READ TABLE mt_held ASSIGNING FIELD-SYMBOL(<ls_held>)
      WITH KEY session_id = is_request-session_id
               page_id    = is_request-page_id.
    IF sy-subrc = 0 AND ( <ls_held>-confirmed = abap_false
        OR is_request-action = zif_gg_host_html_v1=>action_message
        AND NOT line_exists( mt_sessions[ session_id = is_request-session_id ] ) ).
      IF is_request-action = zif_gg_host_html_v1=>action_message.
        <ls_held>-confirmed = abap_true.
        rs_response = <ls_held>-next.
      ELSE.
        rs_response = <ls_held>-shown.
      ENDIF.
      RETURN.
    ENDIF.

    READ TABLE mt_sessions INTO DATA(ls_session) WITH KEY session_id = is_request-session_id.
    IF sy-subrc = 0.
      ls_held-shown = response_for( ls_session ).
    ENDIF.
    rs_response = dispatch_step( is_request ).

* An information or termination message waits for the user before the program
* goes on. The step has run to its end by now, so what waits is its page: the
* user first sees the message over the page it was sent from.
    lv_html = ls_held-shown-html.
    IF rs_response-valid = abap_false
        OR NOT line_exists( rs_response-messages[ dialog = abap_true ] )
        OR ls_held-shown-page_id <> is_request-page_id
        OR lv_html NS '</body></html>'
        OR lv_html CS '<script data-gg-once>'.
      RETURN.
    ENDIF.
    ls_held-session_id = is_request-session_id.
    ls_held-page_id = is_request-page_id.
    ls_held-shown-html = zcl_gg_workbench_utility=>hold_page(
      iv_html     = lv_html
      is_request  = is_request
      it_messages = rs_response-messages ).
    drop_message_dialogs( rs_response-session_id ).
    ls_held-next = rs_response.
    ls_held-next-html = zcl_gg_workbench_utility=>without_message_dialogs( rs_response-html ).
    LOOP AT ls_held-next-messages ASSIGNING FIELD-SYMBOL(<ls_message>).
      <ls_message>-dialog = abap_false.
    ENDLOOP.
    DELETE mt_held WHERE session_id = is_request-session_id.
    APPEND ls_held TO mt_held.
    rs_response = ls_held-shown.
  ENDMETHOD.

  METHOD drop_message_dialogs.
    READ TABLE mt_sessions ASSIGNING FIELD-SYMBOL(<ls_session>) WITH KEY session_id = iv_session_id.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF <ls_session>-dynpro_program IS BOUND.
      <ls_session>-last_dynpro-html = zcl_gg_workbench_utility=>without_message_dialogs( <ls_session>-last_dynpro-html ).
    ELSE.
      <ls_session>-last_result-html = zcl_gg_workbench_utility=>without_message_dialogs( <ls_session>-last_result-html ).
    ENDIF.
  ENDMETHOD.

  METHOD dispatch_step.
    DATA ls_session TYPE ty_session.
    DATA lv_current_page_id TYPE string.
    DATA ls_current_page TYPE zif_gg_host_html_v1=>ty_page.
    DATA lv_action_error TYPE string.

    READ TABLE mt_sessions INTO ls_session
      WITH KEY session_id = is_request-session_id.
    IF sy-subrc <> 0.
      rs_response = invalid_response( 'Unknown host session' ).
      RETURN.
    ENDIF.
    IF ls_session-dynpro_program IS BOUND.
      lv_current_page_id = ls_session-last_dynpro-page_id.
      ls_current_page = ls_session-last_dynpro-page.
    ELSE.
      lv_current_page_id = ls_session-last_result-page_id.
      ls_current_page = ls_session-last_result-page.
    ENDIF.
    IF is_request-page_id <> lv_current_page_id.
* A repeated submission gets the current page without running the program.
      rs_response = response_for( ls_session ).
      RETURN.
    ENDIF.
    IF ( ls_session-dynpro_program IS BOUND
        AND ls_session-last_dynpro-terminal_state = abap_true )
        OR ( ls_session-dynpro_program IS NOT BOUND
        AND ls_session-last_result-page_kind = zif_gg_host_html_v1=>page_terminal ).
      rs_response = invalid_response( 'Host session is terminal' ).
      RETURN.
    ENDIF.
    IF is_request-action IS INITIAL
        OR ( ls_session-dynpro_program IS BOUND
        AND is_request-action <> zif_gg_host_html_v1=>action_submit
         AND is_request-action <> zif_gg_host_html_v1=>action_command
         AND is_request-action <> zif_gg_host_html_v1=>action_tree_event
         AND is_request-action <> zif_gg_host_html_v1=>action_control_event
         AND is_request-action <> zif_gg_host_html_v1=>action_pf
        AND is_request-action <> zif_gg_host_html_v1=>action_tab
        AND is_request-action <> zif_gg_host_html_v1=>action_screen
        AND is_request-action <> zif_gg_host_html_v1=>action_back
        AND is_request-action <> zif_gg_host_html_v1=>action_help
        AND is_request-action <> zif_gg_host_html_v1=>action_value_help
        AND is_request-action <> zif_gg_host_html_v1=>action_popup
        AND is_request-action <> zif_gg_host_html_v1=>action_exit ).
      rs_response = invalid_response( 'Missing or unknown host action' ).
      RETURN.
    ENDIF.
    lv_action_error = action_error(
      is_request = is_request
      is_page    = ls_current_page ).
    IF lv_action_error IS NOT INITIAL.
      rs_response = invalid_response( lv_action_error ).
      RETURN.
    ENDIF.
    IF is_request-action = zif_gg_host_html_v1=>action_screen
        AND ( is_request-target IS INITIAL
          OR is_request-target CN '0123456789' ).
      rs_response = invalid_response( 'Invalid screen target' ).
      RETURN.
    ENDIF.
    IF is_request-action = zif_gg_host_html_v1=>action_line.
      IF is_request-row < 1
          OR is_request-row > lines( ls_session-last_result-render_lines ).
        rs_response = invalid_response( 'Invalid list row' ).
        RETURN.
      ENDIF.
      IF is_request-token IS INITIAL
          OR is_request-token <> ls_session-last_result-render_lines[ is_request-row ]-token.
        rs_response = invalid_response( 'Invalid list action token' ).
        RETURN.
      ENDIF.
    ENDIF.
    IF ls_session-dynpro_program IS BOUND.
      rs_response = dispatch_dynpro(
        is_request = is_request
        is_session = ls_session ).
      RETURN.
    ENDIF.
    IF is_request-action = zif_gg_host_html_v1=>action_popup.
      rs_response = answer_in_report(
        is_request = is_request
        is_session = ls_session ).
      RETURN.
    ENDIF.
    IF ls_session-popup_base IS NOT INITIAL.
      rs_response = invalid_response( 'The popup must be answered first' ).
      RETURN.
    ENDIF.
    CLEAR ls_session-popup_answers.
    rs_response = dispatch_report(
      is_request = is_request
      is_session = ls_session ).
  ENDMETHOD.

  METHOD ask_in_report.
    DATA ls_session TYPE ty_session.

    ls_session = is_session.
    ls_session-popup_base = is_result.
    IF iv_return = abap_false AND is_session-last_result-html IS NOT INITIAL.
      ls_session-popup_base = is_session-last_result.
    ELSE.
      CLEAR: ls_session-popup_base-navigation, ls_session-popup_base-popup, ls_session-popup_base-page-navigation.
    ENDIF.
    ls_session-popup_return = iv_return.
    ls_session-pending_request = is_request.
    ls_session-last_result = ls_session-popup_base.
    ls_session-last_result-html = zcl_gg_host_renderer=>with_popup(
      iv_html  = ls_session-popup_base-html
      is_popup = is_result-popup ).
    ls_session-last_result-page-html = ls_session-last_result-html.
    CLEAR: ls_session-last_result-messages, ls_session-last_result-page-messages.
    store( ls_session ).
    rs_response = response_for( ls_session ).
  ENDMETHOD.

  METHOD answer_in_report.
    DATA ls_session TYPE ty_session.

    IF is_session-popup_base IS INITIAL
        OR is_session-last_result-html NS |value="POPUP:{ zcl_gg_host_html=>escape_attribute( is_request-target ) }:|.
      rs_response = invalid_response( 'No popup is open' ).
      RETURN.
    ENDIF.
    ls_session = is_session.
    ls_session-last_result = is_session-popup_base.
    CLEAR ls_session-popup_base.
    APPEND VALUE #( action = |{ is_request-target }:{ is_request-value }|
                    values = is_request-dynpro_values ) TO ls_session-popup_answers.
    IF is_session-popup_return = abap_true.
      DATA(lv_page_id) = |{ ls_session-session_id }-{ ls_session-next_page }|.
      ls_session-next_page = ls_session-next_page + 1.
      rs_response = return_to_report(
        is_session = ls_session
        iv_page_id = lv_page_id ).
      RETURN.
    ENDIF.
    IF ls_session-last_result-page_kind = zif_gg_host_html_v1=>page_selection
        AND ls_session-pending_navigation-kind IS INITIAL
        OR ls_session-results IS INITIAL.
      ls_session-report = fresh_report( ls_session-report ).
      IF ls_session-resumable IS BOUND.
        ls_session-resumable ?= ls_session-report.
      ENDIF.
    ENDIF.
    rs_response = dispatch_report(
      is_request = is_session-pending_request
      is_session = ls_session ).
  ENDMETHOD.

  METHOD dispatch_dynpro.
    DATA ls_session TYPE ty_session.
    DATA ls_dynpro TYPE zcl_gg_host_dynpro=>ty_result.
    DATA lt_dynpro_values TYPE zif_gg_dynpro_types_v1=>ty_values.
    DATA lv_ucomm TYPE zif_gg_dynpro_types_v1=>ty_ucomm.
    DATA ls_pf_action TYPE zif_gg_session_types_v1=>ty_pf_action.
    DATA lv_page_id TYPE string.
    DATA lv_popup_action TYPE string.
    DATA lv_help_request TYPE zif_gg_dynpro_types_v1=>ty_field_name.
    DATA lv_resume_continuation TYPE string.
    DATA lv_list_back TYPE abap_bool.
    DATA lv_action_receipt TYPE string.
    DATA lv_return_screen TYPE zif_gg_dynpro_types_v1=>ty_screen_number.

    ls_session = is_session.
    lv_list_back = xsdbool(
      is_request-action = zif_gg_host_html_v1=>action_back
      AND ls_session-last_dynpro-page_kind = zif_gg_host_html_v1=>page_list ).
    lt_dynpro_values = is_request-dynpro_values.
    convert_dynpro_case(
      EXPORTING
        is_dynpro = ls_session-last_dynpro
      CHANGING
        ct_values = lt_dynpro_values ).
    IF lt_dynpro_values IS INITIAL.
      lt_dynpro_values = ls_session-last_dynpro-values.
    ENDIF.
    lv_ucomm = is_request-ucomm.
    IF is_request-action = zif_gg_host_html_v1=>action_pf.
      READ TABLE ls_session-last_dynpro-status-pf_actions INTO ls_pf_action
        WITH KEY number = is_request-pf_key.
      IF sy-subrc = 0.
        lv_ucomm = ls_pf_action-ucomm.
      ENDIF.
    ENDIF.
    IF is_request-action = zif_gg_host_html_v1=>action_popup.
* The answer replays the PAI that called the popup, with that PAI's function
* code; the popup kind is no function code of the program.
      lv_ucomm = is_request-target.
      lv_popup_action = |{ is_request-target }:{ is_request-value }|.
      IF is_request-target = 'INFORM'.
        lv_help_request = ls_session-pending_help.
      ENDIF.
      IF lv_help_request IS INITIAL
          AND ls_session-pending_popup_ucomm IS NOT INITIAL.
        lv_ucomm = ls_session-pending_popup_ucomm.
      ENDIF.
    ELSEIF is_request-action = zif_gg_host_html_v1=>action_help.
      ls_session-pending_help = is_request-target.
      CLEAR ls_session-pending_popup_ucomm.
    ELSEIF is_request-action <> zif_gg_host_html_v1=>action_value_help.
      ls_session-pending_popup_ucomm = lv_ucomm.
      ls_session-pending_request = is_request.
    ENDIF.
    IF is_request-action <> zif_gg_host_html_v1=>action_popup.
      IF zcl_gg_host_session=>confirm_warnings(
          iv_session_id = ls_session-session_id
          iv_enter      = xsdbool( is_request-action = zif_gg_host_html_v1=>action_submit
                                   AND lv_ucomm IS INITIAL
                                   AND same_values( it_new = lt_dynpro_values
                                                    it_old = ls_session-last_dynpro-values ) = abap_true ) ) = abap_true.
        lv_ucomm = ls_session-last_ucomm.
      ELSE.
        ls_session-last_ucomm = lv_ucomm.
      ENDIF.
    ENDIF.
* Only the Back action means BACK. A submit without a function code, Enter or
* scrolling a table control, runs PAI with an empty OK code.
    IF lv_ucomm IS INITIAL AND lv_list_back = abap_false
        AND is_request-action = zif_gg_host_html_v1=>action_back.
      lv_ucomm = 'BACK'.
    ENDIF.
    IF is_request-action <> zif_gg_host_html_v1=>action_exit
        AND is_request-action <> zif_gg_host_html_v1=>action_back
        AND is_request-action <> zif_gg_host_html_v1=>action_help
        AND is_request-action <> zif_gg_host_html_v1=>action_value_help
        AND is_request-action <> zif_gg_host_html_v1=>action_popup.
      lv_action_receipt = |Action { COND string( WHEN is_request-ucomm IS INITIAL THEN is_request-action ELSE is_request-ucomm ) } processed|.
    ENDIF.
* The innermost CALL SCREEN is where LEAVE TO SCREEN 0 returns to.
    IF lv_list_back = abap_false AND ls_session-screen_calls IS NOT INITIAL.
      DATA(ls_screen_call) = ls_session-screen_calls[ lines( ls_session-screen_calls ) ].
      lv_resume_continuation = ls_screen_call-continuation.
      lv_return_screen = ls_screen_call-screen.
    ENDIF.
    DATA(lv_popup_resume) = xsdbool( is_request-action = zif_gg_host_html_v1=>action_popup
      AND ls_session-last_dynpro-popup_continuation IS NOT INITIAL ).
    IF lv_popup_resume = abap_true.
      lv_resume_continuation = ls_session-last_dynpro-popup_continuation.
      CLEAR lv_help_request.
    ENDIF.
* Without a resume point the interrupted step runs again from its start, with
* the control event that began it, and its popups take their answers.
    DATA(ls_step) = is_request.
    IF is_request-action <> zif_gg_host_html_v1=>action_popup OR lv_popup_resume = abap_true.
      CLEAR ls_session-popup_answers.
    ELSEIF lv_help_request IS INITIAL AND ls_session-pending_request IS NOT INITIAL.
      ls_step = ls_session-pending_request.
      lt_dynpro_values = ls_session-last_dynpro-values.
    ENDIF.
    queue_control_event( ls_step ).
    lv_page_id = |{ ls_session-session_id }-{ ls_session-next_page }|.
    ls_dynpro = zcl_gg_host_dynpro=>run(
      io_program             = ls_session-dynpro_program
      iv_ucomm               = lv_ucomm
      iv_resume_first        = lv_popup_resume
      is_resume_context      = COND #( WHEN lv_popup_resume = abap_true THEN ls_session-last_dynpro-popup_context )
      iv_submitted           = xsdbool( lv_popup_resume = abap_false AND lv_list_back = abap_false
                                  AND is_request-action <> zif_gg_host_html_v1=>action_help
                                  AND is_request-action <> zif_gg_host_html_v1=>action_value_help
                                  AND NOT ( is_request-action = zif_gg_host_html_v1=>action_popup
                                            AND is_request-target = 'INFORM'
                                            AND lv_help_request IS NOT INITIAL ) )
      it_values              = lt_dynpro_values
      iv_field               = CONV zif_gg_dynpro_types_v1=>ty_field_name( ls_step-target )
      iv_row                 = ls_step-row
      iv_cursor_field        = COND #( WHEN is_request-cursor_field IS INITIAL
                                      THEN ls_session-last_dynpro-cursor-field
                                      ELSE is_request-cursor_field )
      iv_cursor_row          = COND #( WHEN is_request-cursor_field IS INITIAL
                                      THEN ls_session-last_dynpro-cursor-row
                                      ELSE 0 )
      iv_value_request       = CONV zif_gg_dynpro_types_v1=>ty_field_name(
                           COND string( WHEN is_request-action = zif_gg_host_html_v1=>action_value_help
                                        THEN is_request-target ELSE `` ) )
      iv_help_request        = COND #( WHEN is_request-action = zif_gg_host_html_v1=>action_help
                                 THEN is_request-target
                                 ELSE lv_help_request )
      iv_popup_action        = lv_popup_action
      it_popup_values        = is_request-dynpro_values
      it_popup_answers       = ls_session-popup_answers
      is_modal_position      = ls_session-last_dynpro-modal_position
      io_resumable           = ls_session-resumable
      iv_resume_continuation = lv_resume_continuation
      iv_return_screen       = lv_return_screen
      is_return_position     = ls_screen_call-modal_position
      iv_screen              = COND #( WHEN lv_list_back = abap_true
                                      THEN ls_session-last_dynpro-list_return_screen
                                      ELSE ls_session-last_dynpro-screen )
      iv_session_id          = ls_session-session_id
      iv_page_id             = lv_page_id
      iv_action_receipt      = lv_action_receipt
* PAI works on the screen as it was shown; back from list processing, the
* screen's PBO runs first.
      is_shown               = COND #( WHEN lv_list_back = abap_false
                                       AND ls_session-last_dynpro-page_kind = zif_gg_host_html_v1=>page_dynpro
                                       THEN zcl_gg_host_dynpro=>shown( ls_session-last_dynpro ) ) ).
    IF ls_dynpro-popup-kind IS INITIAL.
      CLEAR: ls_session-pending_popup_ucomm, ls_session-pending_help, ls_session-pending_request, ls_session-popup_answers.
    ELSEIF lv_popup_action IS NOT INITIAL AND lv_popup_resume = abap_false.
      APPEND VALUE #( action = lv_popup_action
                      values = is_request-dynpro_values ) TO ls_session-popup_answers.
    ENDIF.
    track_screen_calls(
      EXPORTING
        is_dynpro       = ls_dynpro
        iv_caller       = COND #( WHEN ls_dynpro-modal_returned = abap_true
                                 THEN lv_return_screen
                                 ELSE ls_session-last_dynpro-screen )
        is_position     = COND #( WHEN ls_dynpro-modal_returned = abap_true
                                 THEN ls_screen_call-modal_position
                                 ELSE ls_session-last_dynpro-modal_position )
      CHANGING
        ct_screen_calls = ls_session-screen_calls ).
    ls_session-next_page = ls_session-next_page + 1.
    rs_response = enter_dynpro_result(
      is_dynpro  = ls_dynpro
      iv_page_id = lv_page_id
      is_session = ls_session ).
  ENDMETHOD.

  METHOD same_values.
    rv_same = abap_true.
    LOOP AT it_new INTO DATA(ls_new).
      READ TABLE it_old INTO DATA(ls_old)
        WITH KEY container = ls_new-container
                 name = ls_new-name
                 row = ls_new-row.
      IF sy-subrc = 0 AND ls_old-value <> ls_new-value.
        rv_same = abap_false.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD track_screen_calls.
    IF is_dynpro-modal_returned = abap_true AND ct_screen_calls IS NOT INITIAL.
      DELETE ct_screen_calls INDEX lines( ct_screen_calls ).
    ENDIF.
    IF is_dynpro-navigation-kind = zcx_gg_control_flow=>kind_call_screen.
      APPEND VALUE #( screen         = iv_caller
                      continuation   = is_dynpro-navigation-continuation
                      modal_position = is_position ) TO ct_screen_calls.
    ENDIF.
  ENDMETHOD.

  METHOD enter_dynpro_result.
    DATA ls_session TYPE ty_session.

    ls_session = is_session.
    IF ls_session-report IS BOUND
        AND ls_session-pending_navigation-kind = zcx_gg_control_flow=>kind_call_screen
        AND is_dynpro-screen = '0000'
        AND is_dynpro-terminal_state = abap_false
        AND is_dynpro-page_kind = zif_gg_host_html_v1=>page_dynpro.
      rs_response = return_to_report(
        is_session = ls_session
        iv_page_id = iv_page_id ).
      RETURN.
    ENDIF.
* The step is kept even when it calls another program: its navigation holds
* the continuation the program resumes from when the call returns.
    ls_session-last_dynpro = is_dynpro.
    APPEND is_dynpro-page TO ls_session-pages.
    store( ls_session ).
    IF is_dynpro-navigation-kind = zcx_gg_control_flow=>kind_call_transaction
        OR is_dynpro-navigation-kind = zcx_gg_control_flow=>kind_leave_to_transaction
        OR is_dynpro-navigation-kind = zcx_gg_control_flow=>kind_submit_return.
      rs_response = start_called(
        is_navigation = is_dynpro-navigation
        is_submit     = is_dynpro-submit
        is_session    = ls_session ).
      RETURN.
    ENDIF.
    rs_response = respond( ls_session ).
  ENDMETHOD.

  METHOD start_called.
    DATA ls_transaction TYPE zcl_gg_transaction_registry=>ty_transaction.
    DATA lo_object TYPE REF TO object.
    DATA lo_report TYPE REF TO zif_gg_report_v1.
    DATA lo_dynpro TYPE REF TO zif_gg_dynpro_v1.
    DATA lv_caller TYPE string.
    DATA ls_ended TYPE ty_session.

    IF is_navigation-kind = zcx_gg_control_flow=>kind_submit_return
        OR is_navigation-kind = zcx_gg_control_flow=>kind_submit.
      lo_report = is_session-submit_report.
      IF lo_report IS NOT BOUND.
        lo_report = report_for_submit( CONV #( is_navigation-target ) ).
      ENDIF.
      IF lo_report IS NOT BOUND.
        rs_response = invalid_response( |Submitted report { is_navigation-target } is unknown or not executable.| ).
        RETURN.
      ENDIF.
      IF is_submit-variant IS NOT INITIAL
          AND zcl_gg_host_variant=>exists(
            iv_name   = is_submit-variant
            iv_report = CONV string( is_submit-program )
            iv_owner  = 'GG_BROWSER' ) = abap_false.
        rs_response = abort(
          is_session = is_session
          iv_text    = |Variant { is_submit-variant } of report { to_upper( is_submit-program ) } does not exist| ).
        RETURN.
      ENDIF.
* The list goes to the memory instead of the screen, so the submitted report
* runs within the return to the caller and shows nothing.
      IF is_navigation-kind = zcx_gg_control_flow=>kind_submit_return
          AND is_submit-list_to_memory = abap_true
          AND is_session-dynpro_program IS NOT BOUND.
        ls_ended = is_session.
        DATA(lv_page_id) = |{ ls_ended-session_id }-{ ls_ended-next_page }|.
        ls_ended-next_page = ls_ended-next_page + 1.
        rs_response = return_to_report(
          is_session = ls_ended
          iv_page_id = lv_page_id ).
        RETURN.
      ENDIF.
    ELSE.
      ls_transaction = zcl_gg_transaction_registry=>lookup( iv_tcode = is_navigation-target ).
      IF ls_transaction-tcode IS INITIAL.
        rs_response = invalid_response( |Transaction { is_navigation-target } does not exist or is not available in this runtime.| ).
        RETURN.
      ENDIF.
      CREATE OBJECT lo_object TYPE (ls_transaction-class_name).
      CASE ls_transaction-kind.
        WHEN zcl_gg_transaction_registry=>kind_report.
          lo_report ?= lo_object.
        WHEN zcl_gg_transaction_registry=>kind_dynpro.
          lo_dynpro ?= lo_object.
        WHEN OTHERS.
          rs_response = invalid_response( |Transaction { is_navigation-target } has an unsupported executable kind.| ).
          RETURN.
      ENDCASE.
    ENDIF.

    CASE is_navigation-kind.
      WHEN zcx_gg_control_flow=>kind_call_transaction
          OR zcx_gg_control_flow=>kind_submit_return.
        lv_caller = is_session-session_id.
        ls_ended = is_session.
        ls_ended-controls = zcl_gg_gui_runtime=>save_state( ).
        ls_ended-trees = cl_alv_tree_base=>save_instances( ).
        store( ls_ended ).
      WHEN zcx_gg_control_flow=>kind_submit.
* SUBMIT without AND RETURN replaces the submitting program, so the report
* returns to whatever called that program.
        lv_caller = is_session-caller.
        close( is_session-session_id ).
      WHEN OTHERS.
* LEAVE TO TRANSACTION ends every program in the call sequence.
        ls_ended = is_session.
        DO.
          lv_caller = ls_ended-caller.
          close( ls_ended-session_id ).
          READ TABLE mt_sessions INTO ls_ended WITH KEY session_id = lv_caller.
          IF lv_caller IS INITIAL OR sy-subrc <> 0.
            EXIT.
          ENDIF.
        ENDDO.
        CLEAR lv_caller.
    ENDCASE.

    IF lo_dynpro IS BOUND.
      rs_response = start(
        io_dynpro_program      = lo_dynpro
        iv_program             = CONV #( ls_transaction-class_name )
        iv_caller              = lv_caller
        iv_skip_first_screen   = is_navigation-skip_first_screen
        it_dynpro_start_values = is_navigation-initial_values
        iv_dynpro_start_ucomm  = is_navigation-initial_ucomm
        iv_tcode               = CONV #( ls_transaction-tcode ) ).
    ELSEIF is_navigation-kind = zcx_gg_control_flow=>kind_submit_return
        OR is_navigation-kind = zcx_gg_control_flow=>kind_submit.
* SUBMIT names a program, not a transaction.
      rs_response = start(
        io_report      = lo_report
        iv_program     = CONV #( is_navigation-target )
        it_input       = zcl_gg_host=>merge_submit_values( is_submit )
        iv_interactive = is_submit-via_selection_screen
        iv_caller      = lv_caller
        iv_tcode       = is_navigation-target ).
    ELSE.
      rs_response = start(
        io_report            = lo_report
        iv_program           = CONV #( ls_transaction-class_name )
        iv_caller            = lv_caller
        iv_skip_first_screen = is_navigation-skip_first_screen
        iv_tcode             = CONV #( ls_transaction-tcode ) ).
    ENDIF.
  ENDMETHOD.

  METHOD memory_report.
    IF is_session-pending_navigation-kind <> zcx_gg_control_flow=>kind_submit_return
        OR is_session-pending_submit-list_to_memory = abap_false.
      RETURN.
    ENDIF.
    ro_report = is_session-submit_report.
    IF ro_report IS NOT BOUND.
      ro_report = report_for_submit( is_session-pending_submit-program ).
    ENDIF.
  ENDMETHOD.

  METHOD confirmed_ucomm.
    rv_ucomm = iv_ucomm.
    IF is_request-action = zif_gg_host_html_v1=>action_popup
        OR is_session-last_result-page_kind <> zif_gg_host_html_v1=>page_selection.
      RETURN.
    ENDIF.
    DATA(lv_enter) = xsdbool( is_request-action = zif_gg_host_html_v1=>action_submit
                              AND is_request-ucomm IS INITIAL ).
    LOOP AT it_input INTO DATA(ls_new).
      READ TABLE is_session-last_result-values INTO DATA(ls_old) WITH KEY name = ls_new-name.
      IF sy-subrc = 0 AND ls_old <> ls_new.
        lv_enter = abap_false.
      ENDIF.
    ENDLOOP.
    IF zcl_gg_host_session=>confirm_warnings(
        iv_session_id = is_session-session_id
        iv_enter      = lv_enter ) = abap_true.
      rv_ucomm = is_session-last_ucomm.
    ENDIF.
  ENDMETHOD.

  METHOD abort.
    DATA ls_session TYPE ty_session.
    DATA ls_message TYPE zif_gg_session_types_v1=>ty_message.

    ls_session = is_session.
    ls_message = VALUE #( type   = zif_gg_session_types_v1=>message_type_abort
                          text   = iv_text
                          dialog = abap_true ).
    IF ls_session-dynpro_program IS BOUND.
      ls_session-last_dynpro-terminal_state = abap_true.
      APPEND ls_message TO ls_session-last_dynpro-messages.
    ELSE.
      APPEND ls_message TO ls_session-last_result-messages.
      end_without_output(
        EXPORTING
          iv_session_id = ls_session-session_id
          iv_page_id    = ls_session-last_result-page_id
        CHANGING
          cs_result     = ls_session-last_result ).
    ENDIF.
    store( ls_session ).
    rs_response = respond( ls_session ).
  ENDMETHOD.

  METHOD respond.
    IF program_ended( is_session ) = abap_false.
      rs_response = response_for( open_dialog_list( is_session ) ).
      RETURN.
    ENDIF.
    IF is_session-caller IS NOT INITIAL.
      close( is_session-session_id ).
      rs_response = resume_caller( is_session-caller ).
      RETURN.
    ENDIF.
    rs_response = response_for( is_session ).
    rs_response-ended = abap_true.
  ENDMETHOD.

  METHOD program_ended.
    IF is_session-dynpro_program IS BOUND.
      rv_ended = xsdbool(
        is_session-last_dynpro-terminal_state = abap_true
        OR ( is_session-report IS NOT BOUND
          AND is_session-last_dynpro-screen = '0000'
          AND is_session-last_dynpro-page_kind = zif_gg_host_html_v1=>page_dynpro ) ).
      RETURN.
    ENDIF.
    rv_ended = xsdbool(
      is_session-last_result-page_kind = zif_gg_host_html_v1=>page_terminal
      AND ( is_session-last_result-navigation-kind = zcx_gg_control_flow=>kind_leave_program
        OR is_session-last_result-terminal = c_program_ended ) ).
  ENDMETHOD.

  METHOD nothing_to_display.
* LEAVE LIST-PROCESSING leaves the list before it is shown.
    IF is_result-navigation-kind = zcx_gg_control_flow=>kind_leave_list.
      rv_nothing = abap_true.
      RETURN.
    ENDIF.
    rv_nothing = xsdbool(
      ( is_result-page_kind = zif_gg_host_html_v1=>page_list
        OR is_result-page_kind = zif_gg_host_html_v1=>page_message )
      AND is_result-lines IS INITIAL
      AND zcl_gg_gui_runtime=>has_content( ) = abap_false ).
  ENDMETHOD.

  METHOD end_without_output.
    CLEAR cs_result-navigation.
    cs_result-terminal = c_program_ended.
    cs_result-page_kind = zif_gg_host_html_v1=>page_terminal.
    cs_result-html = zcl_gg_host_renderer=>render_terminal(
      iv_session_id = iv_session_id
      iv_page_id    = iv_page_id
      iv_title      = 'Terminal'
      iv_text       = cs_result-terminal
      it_messages   = cs_result-messages ).
    cs_result-page-kind = cs_result-page_kind.
    cs_result-page-processor = zif_gg_session_types_v1=>processor_report.
    cs_result-page-title = 'Terminal'.
    cs_result-page-terminal = abap_true.
    cs_result-page-html = cs_result-html.
    CLEAR cs_result-page-actions.
  ENDMETHOD.

  METHOD resume_caller.
    DATA ls_caller TYPE ty_session.
    DATA lv_page_id TYPE string.
    DATA ls_dynpro TYPE zcl_gg_host_dynpro=>ty_result.

    READ TABLE mt_sessions INTO ls_caller
      WITH KEY session_id = iv_session_id.
    IF sy-subrc <> 0.
      rs_response = invalid_response( 'The calling program is no longer active' ).
      RETURN.
    ENDIF.
    lv_page_id = |{ ls_caller-session_id }-{ ls_caller-next_page }|.
    ls_caller-next_page = ls_caller-next_page + 1.
    zcl_gg_gui_runtime=>restore_state( ls_caller-controls ).
    cl_alv_tree_base=>restore_instances( ls_caller-trees ).
    CLEAR: ls_caller-controls, ls_caller-trees.
    store( ls_caller ).
    IF ls_caller-dynpro_program IS NOT BOUND.
      rs_response = return_to_report(
        is_session = ls_caller
        iv_page_id = lv_page_id ).
      RETURN.
    ENDIF.
    ls_dynpro = zcl_gg_host_dynpro=>run(
      io_program             = ls_caller-dynpro_program
      iv_submitted           = abap_false
      it_values              = COND #( WHEN ls_caller-resumable IS NOT BOUND THEN ls_caller-last_dynpro-values )
      io_resumable           = ls_caller-resumable
      iv_resume_continuation = ls_caller-last_dynpro-navigation-continuation
      iv_resume_first        = abap_true
      iv_screen              = ls_caller-last_dynpro-screen
      is_modal_position      = ls_caller-last_dynpro-modal_position
      iv_session_id          = ls_caller-session_id
      iv_page_id             = lv_page_id ).
    rs_response = enter_dynpro_result(
      is_dynpro  = ls_dynpro
      iv_page_id = lv_page_id
      is_session = ls_caller ).
  ENDMETHOD.

  METHOD store.
    READ TABLE mt_sessions WITH KEY session_id = is_session-session_id TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      MODIFY mt_sessions FROM is_session INDEX sy-tabix.
    ENDIF.
  ENDMETHOD.

  METHOD queue_control_event.
    cl_gui_cfw=>receive_frontend(
      event  = is_request-control_event
      values = is_request-control_values ).
    IF is_request-action = zif_gg_host_html_v1=>action_tree_event.
      cl_gui_cfw=>queue_browser_event(
        event     = is_request-tree_event
        node_key  = is_request-tree_node
        fieldname = is_request-tree_field
        value     = is_request-tree_value
        checked   = is_request-tree_checked ).
      IF is_request-tree_event = 'TREE_SELECT'
          OR is_request-tree_event = 'TREE_TOGGLE'.
        cl_alv_tree_base=>dispatch_browser_event(
          event     = is_request-tree_event
          node_key  = is_request-tree_node
          fieldname = is_request-tree_field
          value     = is_request-tree_value
          checked   = is_request-tree_checked ).
      ENDIF.
    ELSEIF is_request-action = zif_gg_host_html_v1=>action_command
        AND ( is_request-ucomm = '&REFRESH'
          OR is_request-ucomm = '&SUMC' ).
      cl_gui_cfw=>queue_browser_event(
        event = 'COMMAND'
        value = is_request-ucomm ).
    ENDIF.
  ENDMETHOD.

  METHOD back_in_report.
    DATA ls_session TYPE ty_session.

    ls_session = is_session.
    IF ls_session-list_caller IS BOUND AND lines( ls_session-results ) <= 1.
      rs_response = leave_dialog_list( ls_session ).
      RETURN.
    ENDIF.
* Back from the first screen of a report leaves the program, however often it
* came back with a message.
    IF lines( ls_session-results ) <= 1
        OR ( is_session-last_result-page_kind = zif_gg_host_html_v1=>page_selection
          AND is_own_selection( is_session ) = abap_true ).
      ls_session-last_result-page_kind = zif_gg_host_html_v1=>page_terminal.
      ls_session-last_result-navigation-kind = zcx_gg_control_flow=>kind_leave_program.
      store( ls_session ).
      rs_response = respond( ls_session ).
      RETURN.
    ENDIF.
    DELETE ls_session-results INDEX lines( ls_session-results ).
    ls_session-last_result = ls_session-results[ lines( ls_session-results ) ].
    IF ls_session-last_result-page_kind = zif_gg_host_html_v1=>page_selection.
      rs_response = back_to_selection(
        is_session = ls_session
        it_values  = is_session-last_result-values ).
      RETURN.
    ENDIF.
    CLEAR ls_session-pending_navigation.
    CLEAR ls_session-pending_submit.
    store( ls_session ).
    rs_response = response_for( ls_session ).
  ENDMETHOD.

  METHOD open_dialog_list.
    rs_session = is_session.
    IF is_session-dynpro_program IS NOT BOUND
        OR is_session-batch = abap_true
        OR is_session-last_dynpro-page_kind <> zif_gg_host_html_v1=>page_list
        OR is_session-last_dynpro-live_list IS NOT BOUND.
      RETURN.
    ENDIF.
    CREATE DATA rs_session-list_caller LIKE is_session.
    ASSIGN rs_session-list_caller->* TO FIELD-SYMBOL(<ls_caller>).
    <ls_caller> = is_session.
    rs_session-list_globals = dialog_globals( is_session ).
    CLEAR: rs_session-dynpro_program, rs_session-pending_navigation, rs_session-pending_submit,
           rs_session-pending_request, rs_session-popup_answers, rs_session-popup_base, rs_session-results.
    TRY.
        rs_session-list_events ?= is_session-dynpro_program.
      CATCH cx_sy_move_cast_error.
        CLEAR rs_session-list_events.
    ENDTRY.
    rs_session-last_result = zcl_gg_host=>run(
      io_report              = is_session-report
      io_list_processing     = rs_session-list_events
      iv_program             = is_session-program
      is_previous            = VALUE #( page_kind   = zif_gg_host_html_v1=>page_list
                                        live_list   = is_session-last_dynpro-live_list
                                        live_screen = NEW #( ) )
      it_messages            = is_session-last_dynpro-messages
      iv_session_id          = is_session-session_id
      iv_page_id             = is_session-last_dynpro-page_id
      iv_can_back            = abap_true
      iv_pause_at_navigation = abap_true ).
    rs_session-results = VALUE #( ( rs_session-last_result ) ).
    store( rs_session ).
  ENDMETHOD.

  METHOD dialog_globals.
    DATA(lo_session) = zcl_gg_host_session=>for_program(
      iv_session_id = is_session-session_id
      io_list       = is_session-last_dynpro-live_list
      iv_program    = is_session-program ).
    TRY.
        is_session-dynpro_program->initialization(
          EXPORTING
            io_session = lo_session
          CHANGING
            ct_values  = rt_values ).
      CATCH zcx_gg_control_flow.
        CLEAR rt_values.
    ENDTRY.
  ENDMETHOD.

  METHOD leave_dialog_list.
    DATA ls_session TYPE ty_session.

    ASSIGN is_session-list_caller->* TO FIELD-SYMBOL(<ls_caller>).
    ls_session = <ls_caller>.
    ls_session-next_page = is_session-next_page.
    ls_session-pages = is_session-pages.
* The events of the list may have changed globals the screen shows.
    LOOP AT dialog_globals( ls_session ) INTO DATA(ls_global).
      IF line_exists( is_session-list_globals[ table_line = ls_global ] ).
        CONTINUE.
      ENDIF.
      READ TABLE ls_session-last_dynpro-values ASSIGNING FIELD-SYMBOL(<ls_value>)
        WITH KEY container = ls_global-container
                 name = ls_global-name
                 row = ls_global-row.
      IF sy-subrc = 0.
        <ls_value>-value = ls_global-value.
      ENDIF.
    ENDLOOP.
    IF iv_screen IS NOT INITIAL.
      ls_session-last_dynpro-list_return_screen = iv_screen.
    ENDIF.
    store( ls_session ).
    rs_response = dispatch_dynpro(
      is_request = VALUE #( session_id = ls_session-session_id
                            page_id    = ls_session-last_dynpro-page_id
                            action     = zif_gg_host_html_v1=>action_back )
      is_session = ls_session ).
  ENDMETHOD.

  METHOD leaves_list.
    CASE is_result-navigation-kind.
      WHEN zcx_gg_control_flow=>kind_leave_list.
        rv_leaves = abap_true.
      WHEN zcx_gg_control_flow=>kind_leave_screen
          OR zcx_gg_control_flow=>kind_leave_to_screen.
        rv_leaves = xsdbool( lines( is_session-results ) > 0
          AND is_session-results[ lines( is_session-results ) ]-page_kind = zif_gg_host_html_v1=>page_list ).
    ENDCASE.
  ENDMETHOD.

  METHOD leave_list.
    CASE is_result-navigation-kind.
      WHEN zcx_gg_control_flow=>kind_leave_list.
        rs_response = COND #( WHEN is_session-list_caller IS BOUND
                              THEN leave_dialog_list( is_session )
                              ELSE back_to_selection(
                                is_session  = is_session
                                it_values   = is_result-values
                                it_messages = is_result-messages ) ).
      WHEN zcx_gg_control_flow=>kind_leave_to_screen.
        rs_response = COND #( WHEN is_session-list_caller IS BOUND
                              THEN leave_dialog_list( is_session = is_session
                                                      iv_screen  = is_result-navigation-target )
                              ELSE back_in_report( is_session ) ).
      WHEN OTHERS.
        rs_response = back_in_report( is_session ).
    ENDCASE.
  ENDMETHOD.

  METHOD return_to_list.
    DATA ls_session TYPE ty_session.
    DATA ls_base TYPE zcl_gg_host=>ty_result.

    ls_session = is_session.
    ls_base = is_session-last_result.
    ls_base-page_kind = zif_gg_host_html_v1=>page_list.
    IF ls_session-batch = abap_false.
      zcl_gg_host_compatibility=>begin_step( ls_session-popup_answers ).
    ENDIF.
    DATA(ls_result) = zcl_gg_host=>run(
      io_report              = ls_session-report
      io_submit_report       = memory_report( ls_session )
      io_list_processing     = ls_session-list_events
      iv_program             = ls_session-program
      iv_batch               = ls_session-batch
      it_input               = ls_base-values
      is_previous            = ls_base
      it_list_path           = ls_base-list_path
      is_resume_navigation   = ls_session-pending_navigation
      is_resume_submit       = ls_session-pending_submit
      iv_session_id          = ls_session-session_id
      iv_page_id             = iv_page_id
      iv_can_back            = abap_true
      iv_pause_at_navigation = abap_true ).
    zcl_gg_host_compatibility=>end_step( ).
    CLEAR: ls_session-popup_answers, ls_session-dynpro_program.
* The call is over: Back shows the list it came from.
    IF lines( ls_session-results ) > 0
        AND ls_session-results[ lines( ls_session-results ) ]-navigation-kind IS NOT INITIAL.
      DELETE ls_session-results INDEX lines( ls_session-results ).
    ENDIF.
    IF leaves_list( is_session = ls_session
                    is_result  = ls_result ) = abap_true.
      rs_response = leave_list( is_session = ls_session
                                is_result  = ls_result ).
      RETURN.
    ENDIF.
    rs_response = show_report_result(
      is_session = ls_session
      is_result  = ls_result
      iv_page_id = iv_page_id ).
  ENDMETHOD.

  METHOD show_report_result.
    DATA ls_session TYPE ty_session.

    ls_session = is_session.
    enter_report_result(
      EXPORTING
        is_result  = is_result
        iv_page_id = iv_page_id
      CHANGING
        cs_session = ls_session ).
    store( ls_session ).
    IF ls_session-dynpro_program IS NOT BOUND
        AND ( is_result-navigation-kind = zcx_gg_control_flow=>kind_call_transaction
          OR is_result-navigation-kind = zcx_gg_control_flow=>kind_leave_to_transaction
          OR is_result-navigation-kind = zcx_gg_control_flow=>kind_submit
          OR is_result-navigation-kind = zcx_gg_control_flow=>kind_submit_return ).
      rs_response = start_called(
        is_navigation = is_result-navigation
        is_submit     = is_result-submit
        is_session    = ls_session ).
      RETURN.
    ENDIF.
    rs_response = respond( ls_session ).
  ENDMETHOD.

  METHOD is_own_selection.
    rv_own = is_session-selection_start.
    LOOP AT is_session-results TRANSPORTING NO FIELDS
        WHERE navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen.
      rv_own = abap_false.
    ENDLOOP.
  ENDMETHOD.

  METHOD back_to_selection.
    DATA ls_session TYPE ty_session.
    DATA lv_page_id TYPE string.

    ls_session = is_session.
    DELETE ls_session-results WHERE page_kind = zif_gg_host_html_v1=>page_list.
    IF ls_session-results IS INITIAL.
      rs_response = back_in_report( ls_session ).
      RETURN.
    ENDIF.
    ls_session-last_result = ls_session-results[ lines( ls_session-results ) ].
* The program starts over, with what the user entered.
    IF is_own_selection( ls_session ) = abap_true.
      lv_page_id = |{ ls_session-session_id }-{ ls_session-next_page }|.
      ls_session-next_page = ls_session-next_page + 1.
      ls_session-report = fresh_report( ls_session-report ).
      IF ls_session-resumable IS BOUND.
        ls_session-resumable ?= ls_session-report.
      ENDIF.
      ls_session-last_result = zcl_gg_host=>run(
        io_report            = ls_session-report
        iv_program           = ls_session-program
        iv_batch             = ls_session-batch
        it_input             = it_values
        iv_stop_before_start = abap_true
        iv_present_selection = abap_true
        it_messages          = it_messages
        iv_session_id        = ls_session-session_id
        iv_page_id           = lv_page_id ).
      ls_session-results = VALUE #( ( ls_session-last_result ) ).
    ENDIF.
    CLEAR ls_session-pending_navigation.
    CLEAR ls_session-pending_submit.
    store( ls_session ).
    rs_response = response_for( ls_session ).
  ENDMETHOD.

  METHOD report_input.
    rt_input = is_result-values.
    LOOP AT is_request-values INTO DATA(ls_request_value).
* A field that is not ready for input is shown, but not read back.
      IF VALUE #( is_result-states[ name = ls_request_value-name ]-input DEFAULT abap_true ) = abap_false.
        CONTINUE.
      ENDIF.
      convert_case(
        EXPORTING
          is_result = is_result
        CHANGING
          cs_value  = ls_request_value ).
      DELETE rt_input WHERE name = ls_request_value-name.
      INSERT ls_request_value INTO TABLE rt_input.
    ENDLOOP.
* A browser posts only the selected button of a radio group. The group holds
* one selection, so the program sees the others cleared, the default too.
    LOOP AT is_request-values INTO ls_request_value WHERE value = 'X'.
      READ TABLE is_result-states INTO DATA(ls_radio)
        WITH KEY name = ls_request_value-name.
      IF sy-subrc <> 0 OR ls_radio-group1 IS INITIAL.
        CONTINUE.
      ENDIF.
      LOOP AT is_result-states INTO DATA(ls_sibling)
          WHERE group1 = ls_radio-group1 AND name <> ls_radio-name.
        DELETE rt_input WHERE name = ls_sibling-name.
        INSERT VALUE #( name = ls_sibling-name value = '' ) INTO TABLE rt_input.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD convert_case.
* Input reaches the program in upper case, unless the field is declared with
* LOWER CASE. Only typed text is converted.
    READ TABLE is_result-elements INTO DATA(ls_element) WITH KEY name = cs_value-name.
    IF sy-subrc <> 0
        OR ( ls_element-kind <> 'PARAMETER' AND ls_element-kind <> 'SELECT_OPTION' )
        OR ls_element-data_type-typ = 'I'
        OR ls_element-data_type-typ = 'P'
        OR ls_element-data_type-typ = 'F'
        OR ls_element-data_type-typ = 'N'
        OR ls_element-data_type-typ = 'D'
        OR ls_element-data_type-typ = 'T'.
      RETURN.
    ENDIF.
    IF VALUE #( is_result-states[ name = cs_value-name ]-lower_case OPTIONAL ) = abap_true.
      RETURN.
    ENDIF.
    cs_value-value = to_upper( cs_value-value ).
    LOOP AT cs_value-ranges ASSIGNING FIELD-SYMBOL(<ls_range>).
      <ls_range>-low = to_upper( <ls_range>-low ).
      <ls_range>-high = to_upper( <ls_range>-high ).
    ENDLOOP.
  ENDMETHOD.

  METHOD convert_dynpro_case.
* As on a selection screen: typed text reaches PAI in upper case, unless the
* field is one for upper and lower case. A field that is not ready for input
* keeps its value.
    LOOP AT ct_values ASSIGNING FIELD-SYMBOL(<ls_value>).
      LOOP AT is_dynpro-controls INTO DATA(ls_control)
          WHERE name = <ls_value>-name AND parent = <ls_value>-container AND uppercase = abap_true.
        DATA(lv_name) = COND #( WHEN ls_control-state_name IS INITIAL THEN ls_control-name ELSE ls_control-state_name ).
        IF VALUE #( is_dynpro-states[ container = <ls_value>-container
                                      name      = lv_name
                                      row       = <ls_value>-row ]-input DEFAULT abap_true ) = abap_true.
          <ls_value>-value = to_upper( <ls_value>-value ).
        ENDIF.
        EXIT.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD dispatch_report.
    DATA ls_session TYPE ty_session.
    DATA ls_result TYPE zcl_gg_host=>ty_result.
    DATA lv_index TYPE i.
    DATA lv_page_id TYPE string.
    DATA lv_ucomm TYPE zif_gg_session_types_v1=>ty_ucomm.
    DATA lv_selection_tab TYPE zif_gg_session_types_v1=>ty_ucomm.
    DATA lt_input TYPE zif_gg_selection_screen_types=>ty_values.
    DATA lv_action_receipt TYPE string.

    ls_session = is_session.
    READ TABLE ls_session-last_result-screen_snapshot-tabs INTO DATA(ls_selected_tab) WITH KEY selected = abap_true.
    IF sy-subrc = 0.
      lv_selection_tab = ls_selected_tab-ucomm.
    ENDIF.
    lt_input = report_input( is_request = is_request
                             is_result  = ls_session-last_result ).
    lv_ucomm = is_request-ucomm.
    IF is_request-dynamic_action IS NOT INITIAL.
      lv_ucomm = COND #( WHEN is_request-dynamic_action = 'RESET' THEN 'RESET' ELSE 'DLGWIN' ).
    ENDIF.
    IF lv_ucomm IS INITIAL.
      lv_ucomm = COND #( WHEN is_request-action = zif_gg_host_html_v1=>action_exit
                     THEN 'ECAN'
                     ELSE 'ONLI' ).
    ENDIF.
    IF is_request-action <> zif_gg_host_html_v1=>action_back
        AND is_request-action <> zif_gg_host_html_v1=>action_help
        AND is_request-action <> zif_gg_host_html_v1=>action_value_help
        AND is_request-action <> zif_gg_host_html_v1=>action_popup.
      lv_action_receipt = COND string(
        WHEN is_request-action = zif_gg_host_html_v1=>action_exit
        THEN 'Selection canceled'
        ELSE |Action { COND string( WHEN is_request-ucomm IS INITIAL THEN is_request-action ELSE is_request-ucomm ) } processed| ).
    ENDIF.
    lv_ucomm = confirmed_ucomm(
      is_request = is_request
      is_session = ls_session
      it_input   = lt_input
      iv_ucomm   = lv_ucomm ).
    ls_session-last_ucomm = lv_ucomm.
    lv_page_id = |{ ls_session-session_id }-{ ls_session-next_page }|.
    queue_control_event( is_request ).

* On a list, Back and Cancel go back one level and Exit leaves the
* program; the list processor runs them, not AT USER-COMMAND.
    DATA(lv_action) = is_request-action.
    IF lv_action = zif_gg_host_html_v1=>action_command
        AND ls_session-last_result-page_kind = zif_gg_host_html_v1=>page_list.
      CASE is_request-ucomm.
        WHEN zif_gg_session_types_v1=>command_back OR zif_gg_session_types_v1=>command_cancel.
          lv_action = zif_gg_host_html_v1=>action_back.
        WHEN zif_gg_session_types_v1=>command_exit.
          IF ls_session-list_caller IS BOUND.
            rs_response = leave_dialog_list( ls_session ).
            RETURN.
          ENDIF.
          ls_session-last_result-page_kind = zif_gg_host_html_v1=>page_terminal.
          ls_session-last_result-navigation-kind = zcx_gg_control_flow=>kind_leave_program.
          store( ls_session ).
          rs_response = respond( ls_session ).
          RETURN.
      ENDCASE.
    ENDIF.

    IF lv_action = zif_gg_host_html_v1=>action_back.
      rs_response = back_in_report( ls_session ).
      RETURN.
    ENDIF.

    IF ls_session-last_result-page_kind <> zif_gg_host_html_v1=>page_list
        AND ( is_request-action = zif_gg_host_html_v1=>action_line
        OR is_request-action = zif_gg_host_html_v1=>action_command
        OR is_request-action = zif_gg_host_html_v1=>action_pf ).
      ls_session-report = fresh_report( ls_session-report ).
    ENDIF.
    IF ls_session-batch = abap_false.
      zcl_gg_host_compatibility=>begin_step( ls_session-popup_answers ).
    ENDIF.
    CASE is_request-action.
      WHEN zif_gg_host_html_v1=>action_line.
        lv_index = is_request-row.
        ls_result = zcl_gg_host=>run(
          io_report              = ls_session-report
          io_list_processing     = ls_session-list_events
          io_submit_report       = ls_session-submit_report
          iv_program             = ls_session-program
          iv_batch               = ls_session-batch
          it_input               = lt_input
          iv_line_index          = lv_index
          it_list_path           = ls_session-last_result-list_path
          is_previous            = ls_session-last_result
          iv_list_cursor         = is_request-row
          iv_cursor_field        = CONV zif_gg_session_types_v1=>ty_name( is_request-cursor_field )
          iv_cursor_value        = is_request-cursor_value
          iv_cursor_column       = is_request-cursor_column
          iv_session_id          = ls_session-session_id
          iv_page_id             = lv_page_id
          iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
          iv_pause_at_navigation = abap_true
          iv_action_receipt      = lv_action_receipt ).
      WHEN zif_gg_host_html_v1=>action_command.
        ls_result = zcl_gg_host=>run(
          io_report              = ls_session-report
          io_list_processing     = ls_session-list_events
          io_submit_report       = ls_session-submit_report
          iv_program             = ls_session-program
          iv_batch               = ls_session-batch
          it_input               = lt_input
          iv_user_command        = CONV zif_gg_list_proc_types_v1=>ty_ucomm( is_request-ucomm )
          iv_cursor_column       = is_request-cursor_column
          iv_list_value          = is_request-value
          iv_list_target         = is_request-target
          is_list_find           = ls_session-last_result-list_outcome-find
          it_list_path           = ls_session-last_result-list_path
          is_previous            = ls_session-last_result
          iv_list_cursor         = is_request-row
          iv_session_id          = ls_session-session_id
          iv_page_id             = lv_page_id
          iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
          iv_pause_at_navigation = abap_true
          iv_action_receipt      = lv_action_receipt ).
      WHEN zif_gg_host_html_v1=>action_control_event
          OR zif_gg_host_html_v1=>action_tree_event.
* The event goes to its control on the live list. A program that is not
* showing a list has no control to take it.
        IF ls_session-last_result-page_kind <> zif_gg_host_html_v1=>page_list
            AND ls_session-last_result-page_kind <> zif_gg_host_html_v1=>page_selection.
          rs_response = invalid_response( 'Unknown host action' ).
          RETURN.
        ENDIF.
        DATA(lv_on_selection) = xsdbool( ls_session-last_result-page_kind = zif_gg_host_html_v1=>page_selection ).
        ls_result = zcl_gg_host=>run(
          io_report              = ls_session-report
          io_list_processing     = ls_session-list_events
          io_submit_report       = ls_session-submit_report
          is_resume_navigation   = ls_session-pending_navigation
          is_resume_submit       = ls_session-pending_submit
          iv_selection_screen    = COND #( WHEN ls_session-pending_navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen
                                           THEN ls_session-pending_navigation-target
                                           ELSE '1000' )
          iv_stop_before_start   = lv_on_selection
          is_selection           = ls_session-last_result
          iv_program             = ls_session-program
          iv_batch               = ls_session-batch
          it_input               = lt_input
          it_list_path           = ls_session-last_result-list_path
          is_previous            = ls_session-last_result
          iv_list_cursor         = is_request-row
          iv_session_id          = ls_session-session_id
          iv_page_id             = lv_page_id
          iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
          iv_pause_at_navigation = abap_true
          iv_action_receipt      = lv_action_receipt ).
      WHEN zif_gg_host_html_v1=>action_pf.
        ls_result = zcl_gg_host=>run(
          io_report              = ls_session-report
          io_list_processing     = ls_session-list_events
          iv_program             = ls_session-program
          iv_batch               = ls_session-batch
          it_input               = lt_input
          iv_pf_key              = is_request-pf_key
          iv_cursor_column       = is_request-cursor_column
          it_list_path           = ls_session-last_result-list_path
          is_previous            = ls_session-last_result
          iv_list_cursor         = is_request-row
          iv_session_id          = ls_session-session_id
          iv_page_id             = lv_page_id
          iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
          iv_pause_at_navigation = abap_true
          iv_action_receipt      = lv_action_receipt ).
      WHEN zif_gg_host_html_v1=>action_help.
        ls_result = zcl_gg_host=>run(
          io_report              = ls_session-report
          iv_program             = ls_session-program
          is_selection           = ls_session-last_result
          iv_batch               = ls_session-batch
          it_input               = lt_input
          iv_help_name           = CONV zif_gg_session_types_v1=>ty_name( is_request-target )
          iv_selection_screen    = COND #( WHEN ls_session-pending_navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen
                                           THEN ls_session-pending_navigation-target
                                           ELSE '1000' )
          is_resume_navigation   = ls_session-pending_navigation
          iv_session_id          = ls_session-session_id
          iv_page_id             = lv_page_id
          iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
          iv_stop_before_start   = xsdbool( is_request-direct_action = abap_false )
          iv_pause_at_navigation = abap_true
          iv_action_receipt      = lv_action_receipt ).
      WHEN zif_gg_host_html_v1=>action_value_help.
        ls_result = zcl_gg_host=>run(
          io_report              = ls_session-report
          iv_program             = ls_session-program
          is_selection           = ls_session-last_result
          iv_batch               = ls_session-batch
          it_input               = lt_input
          iv_value_request       = CONV zif_gg_session_types_v1=>ty_name( is_request-target )
          iv_selection_screen    = COND #( WHEN ls_session-pending_navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen
                                           THEN ls_session-pending_navigation-target
                                           ELSE '1000' )
          is_resume_navigation   = ls_session-pending_navigation
          iv_session_id          = ls_session-session_id
          iv_page_id             = lv_page_id
          iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
          iv_stop_before_start   = xsdbool( is_request-direct_action = abap_false )
          iv_pause_at_navigation = abap_true
          iv_action_receipt      = lv_action_receipt ).
      WHEN zif_gg_host_html_v1=>action_exit.
* Back, Exit and Cancel leave the selection screen. A called selection screen
* returns to its CALL SELECTION-SCREEN with sy-subrc 4; resuming there runs
* AT SELECTION-SCREEN ON EXIT-COMMAND.
        IF ls_session-pending_navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen.
          ls_result = zcl_gg_host=>run(
            io_report              = ls_session-report
            io_submit_report       = ls_session-submit_report
            iv_program             = ls_session-program
            is_selection           = ls_session-last_result
            iv_batch               = ls_session-batch
            it_input               = lt_input
            iv_ucomm               = 'ECAN'
            iv_selection_screen    = CONV #( ls_session-pending_navigation-target )
            is_resume_navigation   = ls_session-pending_navigation
            is_resume_submit       = ls_session-pending_submit
            iv_resume_subrc        = 4
            iv_session_id          = ls_session-session_id
            iv_page_id             = lv_page_id
            iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
            iv_pause_at_navigation = abap_true
            iv_action_receipt      = lv_action_receipt ).
        ELSE.
          ls_result = zcl_gg_host=>run(
            io_report            = ls_session-report
            iv_program           = ls_session-program
            is_selection         = ls_session-last_result
            iv_batch             = ls_session-batch
            it_input             = lt_input
            iv_exit_ucomm        = 'ECAN'
            iv_ucomm             = 'ECAN'
            is_resume_navigation = ls_session-pending_navigation
            is_resume_submit     = ls_session-pending_submit
            iv_resume_subrc      = 4
            iv_stop_before_start = abap_true
            iv_session_id        = ls_session-session_id
            iv_page_id           = lv_page_id
            iv_can_back          = xsdbool( lines( ls_session-results ) > 0 )
            iv_action_receipt    = lv_action_receipt ).
* Unless its exit handler went elsewhere, leaving the report's own selection
* screen ends the program.
          IF ls_result-navigation-kind IS INITIAL.
            ls_session-last_result-page_kind = zif_gg_host_html_v1=>page_terminal.
            ls_session-last_result-navigation-kind = zcx_gg_control_flow=>kind_leave_program.
* What the screen reported goes with it.
            ls_session-last_result-messages = ls_result-messages.
            store( ls_session ).
            rs_response = respond( ls_session ).
            RETURN.
          ENDIF.
        ENDIF.
      WHEN zif_gg_host_html_v1=>action_submit
          OR zif_gg_host_html_v1=>action_tab
          OR zif_gg_host_html_v1=>action_back.
        ls_result = zcl_gg_host=>run(
          io_report              = ls_session-report
          io_submit_report       = ls_session-submit_report
          iv_program             = ls_session-program
          is_selection           = ls_session-last_result
          iv_batch               = ls_session-batch
          it_input               = lt_input
          it_dynamic_input       = is_request-dynamic_values
          iv_dynamic_action      = is_request-dynamic_action
          iv_ucomm               = lv_ucomm
          iv_user_command        = COND #(
          WHEN is_request-ucomm IS NOT INITIAL
          THEN is_request-ucomm )
          iv_selection_screen    = COND #(
          WHEN ls_session-pending_navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen
          THEN ls_session-pending_navigation-target
          ELSE '1000' )
          iv_selection_tab       = lv_selection_tab
          is_resume_navigation   = ls_session-pending_navigation
          is_resume_submit       = ls_session-pending_submit
          iv_stop_before_start   = xsdbool( lv_ucomm <> 'ONLI' AND lv_ucomm <> 'ECAN' )
          iv_session_id          = ls_session-session_id
          iv_page_id             = lv_page_id
          iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
          iv_pause_at_navigation = abap_true
          iv_action_receipt      = lv_action_receipt ).
      WHEN zif_gg_host_html_v1=>action_screen.
        ls_result = zcl_gg_host=>run(
          io_report              = ls_session-report
          io_submit_report       = ls_session-submit_report
          iv_program             = ls_session-program
          is_selection           = ls_session-last_result
          iv_batch               = ls_session-batch
          it_input               = lt_input
          iv_ucomm               = lv_ucomm
          iv_selection_screen    = CONV zif_gg_selection_screen_types=>ty_screen_number( is_request-target )
          iv_session_id          = ls_session-session_id
          iv_page_id             = lv_page_id
          iv_can_back            = xsdbool( lines( ls_session-results ) > 0 )
          iv_pause_at_navigation = abap_true
          iv_action_receipt      = lv_action_receipt ).
      WHEN OTHERS.
        rs_response = invalid_response( 'Unknown host action' ).
        RETURN.
    ENDCASE.

    zcl_gg_host_compatibility=>end_step( ).
    IF ls_result-popup-kind IS NOT INITIAL.
      rs_response = ask_in_report(
        is_session = ls_session
        is_result  = ls_result
        is_request = is_request ).
      RETURN.
    ENDIF.
    IF leaves_list( is_session = ls_session
                    is_result  = ls_result ) = abap_true.
      rs_response = leave_list( is_session = ls_session
                                is_result  = ls_result ).
      RETURN.
    ENDIF.
    IF is_request-action = zif_gg_host_html_v1=>action_submit
        AND lv_ucomm = 'ONLI'
        AND ls_session-pending_navigation-kind IS INITIAL
        AND nothing_to_display( ls_result ) = abap_true.
      rs_response = back_to_selection(
        is_session  = ls_session
        it_values   = ls_result-values
        it_messages = ls_result-messages ).
      RETURN.
    ENDIF.
    ls_session-next_page = ls_session-next_page + 1.
* Any run of the report can reach CALL SCREEN, Execute on the selection
* screen included, so every run is taken over the same way as the first.
    rs_response = show_report_result(
      is_session = ls_session
      is_result  = ls_result
      iv_page_id = lv_page_id ).
  ENDMETHOD.

  METHOD close.
    READ TABLE mt_sessions INTO DATA(ls_session)
      WITH KEY session_id = iv_session_id.
    IF sy-subrc = 0 AND ls_session-lifecycle IS BOUND.
      ls_session-lifecycle->on_close( ).
    ENDIF.
    DELETE mt_sessions WHERE session_id = iv_session_id.
    DELETE mt_held WHERE session_id = iv_session_id.
    zcl_gg_host_session=>forget( iv_session_id ).
  ENDMETHOD.

  METHOD close_current.
    READ TABLE mt_sessions INTO DATA(ls_session)
      WITH KEY session_id = iv_session_id.
    IF sy-subrc <> 0.
      rv_error = 'Unknown host session'.
      RETURN.
    ENDIF.
    IF ls_session-dynpro_program IS BOUND.
      IF iv_page_id <> ls_session-last_dynpro-page_id.
        rv_error = 'Stale host page'.
        RETURN.
      ENDIF.
    ELSEIF iv_page_id <> ls_session-last_result-page_id.
      rv_error = 'Stale host page'.
      RETURN.
    ENDIF.
* Starting another transaction ends the whole call sequence, so the programs
* waiting for this one to return end with it.
    WHILE ls_session-session_id IS NOT INITIAL.
      DATA(lv_caller) = ls_session-caller.
      close( ls_session-session_id ).
      CLEAR ls_session.
      READ TABLE mt_sessions INTO ls_session WITH KEY session_id = lv_caller.
    ENDWHILE.
  ENDMETHOD.

  METHOD fresh_report.
    ro_report = io_report.
    DATA(lv_class_name) = cl_abap_classdescr=>get_class_name( io_report ).
    REPLACE FIRST OCCURRENCE OF '\CLASS=' IN lv_class_name WITH ''.
    TRY.
        CREATE OBJECT ro_report TYPE (lv_class_name).
      CATCH cx_sy_create_object_error.
        ro_report = io_report.
    ENDTRY.
  ENDMETHOD.

  METHOD report_for_submit.
    DATA lv_class_name TYPE string.

    lv_class_name = iv_program.
    lv_class_name = to_upper( lv_class_name ).
    REPLACE FIRST OCCURRENCE OF 'ZGG_' IN lv_class_name WITH 'ZCL_GG_'.
* Each name is a guess, so only a class that does not exist is skipped; a
* constructor that fails is an application crash.
    TRY.
        CREATE OBJECT ro_report TYPE (lv_class_name).
      CATCH cx_sy_create_object_error.
        CLEAR ro_report.
    ENDTRY.
    IF ro_report IS NOT BOUND.
      lv_class_name = iv_program.
      lv_class_name = to_upper( lv_class_name ).
      IF lv_class_name CP 'ZGG_GUI_*'.
        REPLACE FIRST OCCURRENCE OF 'ZGG_GUI_' IN lv_class_name WITH 'ZCL_CV_'.
      ELSE.
        REPLACE FIRST OCCURRENCE OF 'ZGG_' IN lv_class_name WITH 'ZCL_CV_'.
      ENDIF.
      TRY.
          CREATE OBJECT ro_report TYPE (lv_class_name).
        CATCH cx_sy_create_object_error.
          CLEAR ro_report.
      ENDTRY.
    ENDIF.
* Classes named any other way, such as a converted report whose default class
* name was taken, declare their program in the transaction metadata, or in the
* program metadata when no transaction starts them. This is the last resort so
* an existing name-derived match keeps precedence.
    IF ro_report IS NOT BOUND.
      lv_class_name = zcl_gg_transaction_registry=>lookup_program( iv_program )-class_name.
      IF lv_class_name IS INITIAL.
        lv_class_name = zcl_gg_program_registry=>lookup( CONV #( iv_program ) )-class_name.
      ENDIF.
      IF lv_class_name IS NOT INITIAL.
        CREATE OBJECT ro_report TYPE (lv_class_name).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD enter_report_result.
    DATA lo_screen_provider TYPE REF TO zif_gg_screen_provider_v1.
    DATA lo_context TYPE REF TO zif_gg_context_menu_v1.

    CLEAR cs_session-dynpro_program.
    CLEAR cs_session-pending_navigation.
    cs_session-last_result = is_result.
    IF is_result-navigation-kind = zcx_gg_control_flow=>kind_call_selection_screen
        OR is_result-navigation-kind = zcx_gg_control_flow=>kind_call_screen
        OR is_result-navigation-kind = zcx_gg_control_flow=>kind_submit_return
        OR is_result-navigation-kind = zcx_gg_control_flow=>kind_call_transaction.
      cs_session-pending_navigation = is_result-navigation.
    ENDIF.
    cs_session-pending_submit = is_result-submit.

    TRY.
        lo_screen_provider ?= cs_session-report.
      CATCH cx_root.
        CLEAR lo_screen_provider.
    ENDTRY.
    IF lo_screen_provider IS BOUND
        AND is_result-navigation-kind = zcx_gg_control_flow=>kind_call_screen.
      TRY.
          lo_context ?= cs_session-report.
        CATCH cx_root.
          CLEAR lo_context.
      ENDTRY.
      cs_session-dynpro_program = NEW zcl_gg_host_report_dynpro(
        io_provider  = lo_screen_provider
        io_resumable = cs_session-resumable
        io_context   = lo_context ).
      cs_session-last_dynpro = zcl_gg_host_dynpro=>run(
        io_program        = cs_session-dynpro_program
        io_resumable      = cs_session-resumable
        iv_submitted      = abap_false
        iv_screen         = CONV #( is_result-navigation-target )
        is_modal_position = is_result-navigation-modal_position
        iv_session_id     = cs_session-session_id
        iv_page_id        = iv_page_id ).
      APPEND cs_session-last_dynpro-page TO cs_session-pages.
      RETURN.
    ENDIF.

    IF is_result-navigation-kind = zcx_gg_control_flow=>kind_call_screen.
      RAISE EXCEPTION TYPE zcx_gg_runtime_error
        EXPORTING
          iv_error = zcx_gg_runtime_error=>dynpro_not_found
          iv_text  = |Screen { cs_session-program } { is_result-navigation-target } does not exist|.
    ENDIF.

* A list replaces the lists of its level and above: an event that wrote
* nothing keeps the level, and sy-lsind set lower replaces a lower one. Back
* then shows the level below.
    IF is_result-page_kind = zif_gg_host_html_v1=>page_list.
      WHILE lines( cs_session-results ) > 0
          AND cs_session-results[ lines( cs_session-results ) ]-page_kind = zif_gg_host_html_v1=>page_list
          AND cs_session-results[ lines( cs_session-results ) ]-list_level >= is_result-list_level.
        DELETE cs_session-results INDEX lines( cs_session-results ).
      ENDWHILE.
    ENDIF.
    APPEND is_result TO cs_session-results.
    APPEND is_result-page TO cs_session-pages.
  ENDMETHOD.

  METHOD return_to_report.
    DATA ls_session TYPE ty_session.
    DATA ls_result TYPE zcl_gg_host=>ty_result.

    ls_session = is_session.
    IF ls_session-last_result-live_list IS BOUND
        AND ls_session-last_result-live_list->is_suspended( ) = abap_true.
      rs_response = return_to_list(
        is_session = ls_session
        iv_page_id = iv_page_id ).
      RETURN.
    ENDIF.
    IF ls_session-batch = abap_false.
      zcl_gg_host_compatibility=>begin_step( ls_session-popup_answers ).
    ENDIF.
    ls_result = zcl_gg_host=>run(
      io_report              = ls_session-report
      io_submit_report       = memory_report( ls_session )
      iv_program             = ls_session-program
      iv_batch               = ls_session-batch
      it_input               = ls_session-last_result-values
      is_resume_navigation   = ls_session-pending_navigation
      is_resume_submit       = ls_session-pending_submit
      iv_session_id          = ls_session-session_id
      iv_page_id             = iv_page_id
      iv_pause_at_navigation = abap_true ).
    zcl_gg_host_compatibility=>end_step( ).
    IF ls_result-popup-kind IS NOT INITIAL.
      rs_response = ask_in_report(
        is_session = ls_session
        is_result  = ls_result
        iv_return  = abap_true ).
      RETURN.
    ENDIF.
    CLEAR ls_session-popup_answers.
* A report run that ends without list output leaves nothing to display. A
* report the user started on its selection screen shows that screen again;
* any other report has finished.
    IF nothing_to_display( ls_result ) = abap_true.
      IF ls_session-selection_start = abap_true.
        ls_result = zcl_gg_host=>run(
          io_report            = ls_session-report
          iv_program           = ls_session-program
          iv_batch             = ls_session-batch
          it_input             = ls_session-last_result-values
          iv_stop_before_start = abap_true
          iv_present_selection = abap_true
          it_messages          = ls_result-messages
          iv_session_id        = ls_session-session_id
          iv_page_id           = iv_page_id ).
      ELSE.
        end_without_output(
          EXPORTING
            iv_session_id = ls_session-session_id
            iv_page_id    = iv_page_id
          CHANGING
            cs_result     = ls_result ).
      ENDIF.
    ENDIF.
    CLEAR ls_session-results.
    rs_response = show_report_result(
      is_session = ls_session
      is_result  = ls_result
      iv_page_id = iv_page_id ).
  ENDMETHOD.

  METHOD clear.
    LOOP AT mt_sessions INTO DATA(ls_session).
      IF ls_session-lifecycle IS BOUND.
        ls_session-lifecycle->on_close( ).
      ENDIF.
    ENDLOOP.
    CLEAR mt_sessions.
    CLEAR mt_held.
    CLEAR mv_session_id.
    zcl_gg_host_compatibility=>clear_parameters( ).
  ENDMETHOD.

  METHOD save_gui_state.
    DATA lr_state TYPE REF TO ty_gui_state.

    CREATE DATA lr_state.
    lr_state->controls = zcl_gg_gui_runtime=>save_state( ).
    lr_state->trees = cl_alv_tree_base=>save_instances( ).
    lr_state->dynpro = zcl_gg_host_dynpro=>save_state( ).
    rr_state = lr_state.
  ENDMETHOD.

  METHOD restore_gui_state.
    DATA lr_none TYPE REF TO data.
    FIELD-SYMBOLS <ls_state> TYPE ty_gui_state.

    IF ir_state IS NOT BOUND.
      zcl_gg_gui_runtime=>clear( ).
      cl_alv_tree_base=>clear_instances( ).
      zcl_gg_host_dynpro=>restore_state( lr_none ).
      RETURN.
    ENDIF.
    ASSIGN ir_state->* TO <ls_state>.
    zcl_gg_gui_runtime=>restore_state( <ls_state>-controls ).
    cl_alv_tree_base=>restore_instances( <ls_state>-trees ).
    zcl_gg_host_dynpro=>restore_state( <ls_state>-dynpro ).
  ENDMETHOD.

  METHOD transaction_of.
    IF iv_session_id IS INITIAL.
      RETURN.
    ENDIF.
    READ TABLE mt_sessions INTO DATA(ls_session) WITH KEY session_id = iv_session_id.
    IF sy-subrc = 0.
      rv_tcode = ls_session-tcode.
    ENDIF.
  ENDMETHOD.

  METHOD is_running.
    rv_running = xsdbool( iv_session_id IS NOT INITIAL
                          AND line_exists( mt_sessions[ session_id = iv_session_id ] ) ).
  ENDMETHOD.

  METHOD window_of.
    IF iv_session_id IS INITIAL.
      RETURN.
    ENDIF.
    READ TABLE mt_sessions INTO DATA(ls_session) WITH KEY session_id = iv_session_id.
    IF sy-subrc = 0.
      rv_window = ls_session-window.
    ENDIF.
  ENDMETHOD.

  METHOD current_response.
    READ TABLE mt_sessions INTO DATA(ls_session)
      WITH KEY session_id = iv_session_id.
    IF sy-subrc = 0.
      rs_response = response_for( ls_session ).
    ENDIF.
  ENDMETHOD.

  METHOD runs_in_window.
    rv_runs = xsdbool( line_exists( mt_sessions[ window = iv_window ] ) ).
  ENDMETHOD.

  METHOD close_window.
    DATA lt_ids TYPE string_table.

    IF iv_window IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT mt_sessions INTO DATA(ls_session) WHERE window = iv_window.
      APPEND ls_session-session_id TO lt_ids.
    ENDLOOP.
    LOOP AT lt_ids INTO DATA(lv_id).
      close( lv_id ).
    ENDLOOP.
  ENDMETHOD.

  METHOD next_session_id.
    mv_session_id = mv_session_id + 1.
    rv_id = |HOST-{ mv_session_id }|.
  ENDMETHOD.

  METHOD response_for.
    rs_response-valid = abap_true.
    rs_response-session_id = is_session-session_id.
    IF is_session-dynpro_program IS BOUND.
      rs_response-page_id = is_session-last_dynpro-page_id.
      rs_response-page_kind = is_session-last_dynpro-page_kind.
      rs_response-html = is_session-last_dynpro-html.
      rs_response-messages = is_session-last_dynpro-messages.
      rs_response-compatibility-terminal = is_session-last_dynpro-terminal.
      rs_response-current_page = is_session-last_dynpro-page.
    ELSE.
      rs_response-page_id = is_session-last_result-page_id.
      rs_response-page_kind = is_session-last_result-page_kind.
      rs_response-html = is_session-last_result-html.
      rs_response-messages = is_session-last_result-messages.
      rs_response-compatibility-lines = is_session-last_result-lines.
      rs_response-compatibility-line_formats = is_session-last_result-line_formats.
      rs_response-compatibility-messages = is_session-last_result-messages.
      rs_response-compatibility-values = is_session-last_result-values.
      rs_response-compatibility-states = is_session-last_result-states.
      rs_response-compatibility-terminal = is_session-last_result-terminal.
      rs_response-current_page = is_session-last_result-page.
    ENDIF.
    rs_response-pages = is_session-pages.
  ENDMETHOD.

  METHOD invalid_response.
    rs_response-valid = abap_false.
    rs_response-error = iv_error.
  ENDMETHOD.

  METHOD action_error.
    DATA lv_ucomm TYPE zif_gg_session_types_v1=>ty_ucomm.
    DATA lv_control_action TYPE abap_bool.

    IF is_request-action = zif_gg_host_html_v1=>action_tree_event.
      IF is_request-tree_event IS INITIAL OR is_request-tree_node IS INITIAL.
        rv_error = 'Tree event is missing its event or node key'.
      ENDIF.
      RETURN.
    ENDIF.

* A control event must name a control submit button of the current page.
    IF is_request-action = zif_gg_host_html_v1=>action_control_event.
      DATA(lv_event_attribute) = zcl_gg_host_html=>escape_attribute( is_request-control_event ).
* A drop names a drop target and a drag source of the page.
      SPLIT is_request-control_event AT '|' INTO TABLE DATA(lt_event_parts).
      IF lines( lt_event_parts ) >= 5 AND lt_event_parts[ 2 ] = 'DROP'.
        IF is_page-html NS |data-gg-drop="{ zcl_gg_host_html=>escape_attribute( |{ lt_event_parts[ 1 ] }\|DROP\|{ lt_event_parts[ 3 ] }| ) }"|
            OR is_page-html NS |data-gg-drag="{ zcl_gg_host_html=>escape_attribute( |{ lt_event_parts[ 4 ] }\|{ lt_event_parts[ 5 ] }| ) }"|.
          rv_error = 'Drop is not offered by the current host page'.
        ENDIF.
        RETURN.
      ENDIF.
* The browser composes a tree event from the row it happened on: the page must
* show that tree and, unless the event is for the tree itself, that node.
      IF lines( lt_event_parts ) >= 3 AND strlen( lt_event_parts[ 2 ] ) > 5
          AND substring( val = lt_event_parts[ 2 ]
                         len = 5 ) = 'TREE_'
          AND is_page-html CS |data-gg-control-id="{ zcl_gg_host_html=>escape_attribute( lt_event_parts[ 1 ] ) }"|
          AND is_page-html CS |data-node-key="{ zcl_gg_host_html=>escape_attribute( lt_event_parts[ 3 ] ) }"|.
        RETURN.
      ENDIF.
* The button of a sapevent anchor sits in the document of an HTML viewer,
* which the page carries escaped once more.
      DATA(lv_nested_button) = zcl_gg_host_html=>escape_attribute(
        |name="gg_control_event" value="{ lv_event_attribute }"| ).
* A sapevent form of such a document posts its event in the url, and names it
* in a marker attribute next to that url.
      DATA(lv_nested_form) = zcl_gg_host_html=>escape_attribute( |data-gg-sapevent="{ lv_event_attribute }"| ).
      IF is_page-html NS |name="gg_control_event" value="{ lv_event_attribute }"|
          AND is_page-html NS lv_nested_button
          AND is_page-html NS lv_nested_form
          AND is_page-html NS |data-gg-dblclick-event="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-click-event="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-context-event="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-change-event="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-edit-event="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-delayed-event="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-ctrl-click-event="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-shift-click-event="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-scroll-previous="{ lv_event_attribute }"|
          AND is_page-html NS |data-gg-scroll-next="{ lv_event_attribute }"|.
* The keys a tree listens to, numbered as in CL_TREE_CONTROL_BASE.
        DO 8 TIMES.
          IF is_page-html CS |data-gg-key-{ sy-index }="{ lv_event_attribute }"|.
            RETURN.
          ENDIF.
        ENDDO.
        rv_error = 'Control event is not offered by the current host page'.
      ENDIF.
      RETURN.
    ENDIF.

    IF is_request-action = zif_gg_host_html_v1=>action_command.
      lv_ucomm = is_request-ucomm.
      lv_control_action = xsdbool(
        is_page-html CS |value="COMMAND:{ zcl_gg_host_html=>escape_attribute( CONV string( lv_ucomm ) ) }"| ).
      IF lv_ucomm IS INITIAL
          OR ( NOT line_exists( is_page-status-active_ucomm[ table_line = lv_ucomm ] )
            AND lv_control_action = abap_false )
          OR line_exists( is_page-status-excluded_ucomm[ table_line = lv_ucomm ] ).
        rv_error = 'Command is not active for the current host page'.
      ENDIF.
      RETURN.
    ENDIF.

    IF is_page-kind = zif_gg_host_html_v1=>page_list
        AND is_request-action = zif_gg_host_html_v1=>action_submit
        AND is_request-ucomm IS NOT INITIAL.
      lv_ucomm = is_request-ucomm.
      IF NOT line_exists( is_page-status-active_ucomm[ table_line = lv_ucomm ] )
          OR line_exists( is_page-status-excluded_ucomm[ table_line = lv_ucomm ] ).
        rv_error = 'Command is not active for the current host page'.
      ENDIF.
    ENDIF.

    IF is_request-action = zif_gg_host_html_v1=>action_pf
        AND ( is_request-pf_key < 1
          OR NOT line_exists( is_page-status-active_pf_keys[ table_line = is_request-pf_key ] ) ).
      rv_error = 'PF key is not active for the current host page'.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

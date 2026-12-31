CLASS zcl_gg_host_session DEFINITION PUBLIC FINAL CREATE PUBLIC.

* Execution scoped session for one report run. It is also the dialog and the
* navigation facade, because a host has nowhere else to put them and ABAP
* single inheritance would otherwise force a chain of wrappers.
*
* Operations this host cannot honour yet raise zcx_gg_control_flow with
* kind_unsupported and the ABAP statement they model, so an example that runs
* ahead of the host fails loudly instead of silently doing nothing.

  PUBLIC SECTION.
    INTERFACES zif_gg_session_v1.
    INTERFACES zif_gg_dialog_session_v1.
    INTERFACES zif_gg_navigation_v1.

    TYPES ty_messages TYPE STANDARD TABLE OF zif_gg_session_types_v1=>ty_message
      WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_memory_entry,
             id    TYPE string,
             name  TYPE string,
             value TYPE REF TO data,
           END OF ty_memory_entry.

* The session of a running program. An event handler keeps the session it was
* created with, so every request of the program works with the same one.
    CLASS-METHODS for_program
      IMPORTING
        iv_session_id     TYPE string
        io_list           TYPE REF TO zcl_gg_host_list
        iv_program        TYPE zif_gg_session_types_v1=>ty_program OPTIONAL
        iv_batch          TYPE abap_bool DEFAULT abap_false
        iv_processor      TYPE zif_gg_session_types_v1=>ty_processor DEFAULT zif_gg_session_types_v1=>processor_report
        it_request_values TYPE zif_gg_selection_screen_types=>ty_values OPTIONAL
      RETURNING
        VALUE(ro_session) TYPE REF TO zcl_gg_host_session.

    "! Enter after a warning confirms it: the PAI runs again with the warning
    "! passed over. Any other request drops what was confirmed before.
    CLASS-METHODS confirm_warnings
      IMPORTING
        iv_session_id       TYPE string
        iv_enter            TYPE abap_bool
      RETURNING
        VALUE(rv_confirmed) TYPE abap_bool.

    CLASS-METHODS forget
      IMPORTING
        iv_session_id TYPE string.

    METHODS constructor
      IMPORTING
        io_list           TYPE REF TO zcl_gg_host_list
        iv_program        TYPE zif_gg_session_types_v1=>ty_program OPTIONAL
        iv_batch          TYPE abap_bool DEFAULT abap_false
        iv_processor      TYPE zif_gg_session_types_v1=>ty_processor DEFAULT zif_gg_session_types_v1=>processor_report
        iv_screen         TYPE zif_gg_dynpro_types_v1=>ty_screen_number OPTIONAL
        it_request_values TYPE zif_gg_selection_screen_types=>ty_values OPTIONAL.

    METHODS set_processor
      IMPORTING
        iv_processor TYPE zif_gg_session_types_v1=>ty_processor
        iv_screen    TYPE zif_gg_dynpro_types_v1=>ty_screen_number OPTIONAL.

    METHODS set_event
      IMPORTING
        iv_event TYPE zif_gg_session_types_v1=>ty_event.

    "! The function code of the selection screen's PAI, sy-ucomm and
    "! sscrfields-ucomm in every AT SELECTION-SCREEN event.
    METHODS set_selection_ucomm
      IMPORTING
        iv_ucomm TYPE zif_gg_selection_screen_types=>ty_ucomm.

    METHODS get_messages
      RETURNING
        VALUE(rt_messages) TYPE ty_messages.

    "! The fields of the FIELD statement or CHAIN the PAI module being run
    "! belongs to; empty for a module of its own.
    METHODS set_field_context
      IMPORTING
        it_fields TYPE string_table.

    "! After an error or warning in PAI: whether one was sent, and the fields
    "! that stay ready for input. An empty table means none of them.
    METHODS get_error_fields
      EXPORTING
        ev_raised TYPE abap_bool
        et_fields TYPE string_table.

    METHODS is_dialog_suppressed
      RETURNING
        VALUE(rv_suppressed) TYPE abap_bool.

    METHODS get_selection_call
      RETURNING
        VALUE(rs_call) TYPE zif_gg_session_types_v1=>ty_selection_screen_call.

    METHODS get_screen_call
      RETURNING
        VALUE(rs_call) TYPE zif_gg_session_types_v1=>ty_screen_call.

    METHODS get_submit_call
      RETURNING
        VALUE(rs_call) TYPE zif_gg_session_types_v1=>ty_submit.

    METHODS get_transaction_call
      RETURNING
        VALUE(rs_call) TYPE zif_gg_session_types_v1=>ty_transaction_call.

    "! The title of the window as the user last saw it. A screen without SET
    "! TITLEBAR keeps it.
    METHODS set_window_title
      IMPORTING
        iv_title TYPE string.

    METHODS get_window_title
      RETURNING
        VALUE(rv_title) TYPE string.

    METHODS get_title
      RETURNING
        VALUE(rv_title) TYPE string.

    METHODS get_status
      RETURNING
        VALUE(rs_status) TYPE zif_gg_session_types_v1=>ty_gui_status.

    METHODS get_cursor
      RETURNING
        VALUE(rs_cursor) TYPE zif_gg_session_types_v1=>ty_dialog_cursor.

    METHODS get_continuation
      RETURNING
        VALUE(rs_continuation) TYPE zif_gg_session_types_v1=>ty_continuation.

    METHODS get_next_screen
      RETURNING
        VALUE(rv_screen) TYPE zif_gg_dynpro_types_v1=>ty_screen_number.

    METHODS set_list_from_memory
      IMPORTING
        it_lines        TYPE zif_gg_session_types_v1=>ty_memory_list
        it_render_lines TYPE zcl_gg_host_list=>ty_render_lines OPTIONAL.

    METHODS get_list_render_from_memory
      RETURNING
        VALUE(rt_lines) TYPE zcl_gg_host_list=>ty_render_lines.

    METHODS get_request_value
      IMPORTING
        iv_name         TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

  PRIVATE SECTION.
    CLASS-METHODS text_of
      IMPORTING
        ia_value       TYPE any
      RETURNING
        VALUE(rv_text) TYPE string.

    TYPES: BEGIN OF ty_running,
             session_id TYPE string,
             session    TYPE REF TO zcl_gg_host_session,
           END OF ty_running.
    CLASS-DATA mt_running TYPE STANDARD TABLE OF ty_running WITH DEFAULT KEY.
    DATA mo_list      TYPE REF TO zcl_gg_host_list.
    DATA mo_compatibility TYPE REF TO zif_gg_compatibility_v1.
    DATA mv_program   TYPE zif_gg_session_types_v1=>ty_program.

    CLASS-METHODS abap_program
      IMPORTING
        iv_program        TYPE csequence
      RETURNING
        VALUE(rv_program) TYPE zif_gg_session_types_v1=>ty_program.

    DATA mv_event     TYPE zif_gg_session_types_v1=>ty_event.
    DATA mv_selection_ucomm TYPE zif_gg_selection_screen_types=>ty_ucomm.
    DATA mv_batch     TYPE abap_bool.
    DATA mv_processor TYPE zif_gg_session_types_v1=>ty_processor.
    DATA mv_screen    TYPE zif_gg_dynpro_types_v1=>ty_screen_number.
    DATA mv_suppress  TYPE abap_bool.
    DATA mv_next_screen TYPE zif_gg_dynpro_types_v1=>ty_screen_number.
    DATA mv_title     TYPE string.
    DATA mv_window_title TYPE string.
    DATA ms_status    TYPE zif_gg_session_types_v1=>ty_gui_status.
    DATA ms_cursor    TYPE zif_gg_session_types_v1=>ty_dialog_cursor.
    DATA ms_selection_call TYPE zif_gg_session_types_v1=>ty_selection_screen_call.
    DATA ms_screen_call TYPE zif_gg_session_types_v1=>ty_screen_call.
    DATA ms_transaction_call TYPE zif_gg_session_types_v1=>ty_transaction_call.
    DATA ms_submit_call TYPE zif_gg_session_types_v1=>ty_submit.
    DATA ms_continuation TYPE zif_gg_session_types_v1=>ty_continuation.
    DATA mt_memory_lines TYPE zif_gg_session_types_v1=>ty_memory_list.
    DATA mt_memory_render_lines TYPE zcl_gg_host_list=>ty_render_lines.
    DATA mt_memory TYPE STANDARD TABLE OF ty_memory_entry WITH DEFAULT KEY.
    DATA mt_request_values TYPE zif_gg_selection_screen_types=>ty_values.
    DATA mt_messages  TYPE ty_messages.
    DATA mt_field_context TYPE string_table.
    DATA mt_error_fields TYPE string_table.
    DATA mv_error_raised TYPE abap_bool.
* The warning that stopped the last PAI, and those the user has confirmed.
    DATA ms_warning TYPE zif_gg_session_types_v1=>ty_message.
    DATA mt_confirmed TYPE ty_messages.

    METHODS is_pai
      RETURNING
        VALUE(rv_pai) TYPE abap_bool.

    METHODS renew.

    METHODS unsupported
      IMPORTING
        iv_operation TYPE string.

ENDCLASS.

CLASS zcl_gg_host_session IMPLEMENTATION.

  METHOD for_program.
    READ TABLE mt_running INTO DATA(ls_running) WITH KEY session_id = iv_session_id.
    IF sy-subrc = 0.
      ro_session = ls_running-session.
      ro_session->renew( ).
      ro_session->mo_list = io_list.
      ro_session->mv_program = abap_program( iv_program ).
      ro_session->mv_batch = iv_batch.
      ro_session->mv_processor = iv_processor.
      ro_session->mt_request_values = it_request_values.
      RETURN.
    ENDIF.
    ro_session = NEW #(
      io_list           = io_list
      iv_program        = iv_program
      iv_batch          = iv_batch
      iv_processor      = iv_processor
      it_request_values = it_request_values ).
    APPEND VALUE #( session_id = iv_session_id
                    session    = ro_session ) TO mt_running.
  ENDMETHOD.

  METHOD abap_program.
* The host runs a class; the program it was made from is what sy-repid holds.
    DATA ls_transaction TYPE zif_gg_transaction_v1=>ty_transaction.

    rv_program = iv_program.
    IF iv_program IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_class_name) = to_upper( iv_program ).
    TRY.
        CALL METHOD (lv_class_name)=>('ZIF_GG_TRANSACTION_V1~GET_TRANSACTION')
          RECEIVING
            rs_transaction = ls_transaction.
        IF ls_transaction-program IS NOT INITIAL.
          rv_program = ls_transaction-program.
        ENDIF.
      CATCH cx_root.
        rv_program = iv_program.
    ENDTRY.
  ENDMETHOD.

  METHOD forget.
    DELETE mt_running WHERE session_id = iv_session_id.
  ENDMETHOD.

  METHOD confirm_warnings.
    READ TABLE mt_running INTO DATA(ls_running) WITH KEY session_id = iv_session_id.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF iv_enter = abap_false OR ls_running-session->ms_warning IS INITIAL.
      CLEAR ls_running-session->mt_confirmed.
      RETURN.
    ENDIF.
    APPEND ls_running-session->ms_warning TO ls_running-session->mt_confirmed.
    rv_confirmed = abap_true.
  ENDMETHOD.

  METHOD is_pai.
    rv_pai = xsdbool( mv_event = 'PROCESS AFTER INPUT'
      OR mv_event CP 'AT SELECTION-SCREEN*'
      AND mv_event <> 'AT SELECTION-SCREEN OUTPUT'
      AND mv_event <> 'AT SELECTION-SCREEN ON VALUE-REQUEST'
      AND mv_event <> 'AT SELECTION-SCREEN ON HELP-REQUEST' ).
  ENDMETHOD.

  METHOD renew.
    mo_compatibility = NEW zcl_gg_host_compatibility( ).
    CLEAR: mv_event, mv_selection_ucomm, mv_screen, mv_suppress, mv_next_screen, mv_title, mv_window_title, ms_status, ms_cursor,
           ms_selection_call, ms_screen_call, ms_transaction_call, ms_submit_call, ms_continuation,
           mt_memory_lines, mt_memory_render_lines, mt_messages, mt_field_context, mt_error_fields, mv_error_raised,
           ms_warning.
  ENDMETHOD.

  METHOD constructor.
    mo_list    = io_list.
    mo_compatibility = NEW zcl_gg_host_compatibility( ).
    mv_program = abap_program( iv_program ).
    mv_batch   = iv_batch.
    mv_processor = iv_processor.
    mv_screen = iv_screen.
    mt_request_values = it_request_values.
  ENDMETHOD.

  METHOD set_processor.
    mv_processor = iv_processor.
    IF iv_screen IS NOT INITIAL.
      mv_screen = iv_screen.
    ENDIF.
  ENDMETHOD.

  METHOD set_event.
    mv_event = iv_event.
  ENDMETHOD.

  METHOD set_selection_ucomm.
    mv_selection_ucomm = iv_ucomm.
  ENDMETHOD.

  METHOD get_messages.
    rt_messages = mt_messages.
    APPEND LINES OF CAST zcl_gg_host_compatibility( mo_compatibility )->get_messages( ) TO rt_messages.
  ENDMETHOD.

  METHOD is_dialog_suppressed.
    rv_suppressed = mv_suppress.
  ENDMETHOD.

  METHOD get_selection_call.
    rs_call = ms_selection_call.
  ENDMETHOD.

  METHOD get_screen_call.
    rs_call = ms_screen_call.
  ENDMETHOD.

  METHOD get_submit_call.
    rs_call = ms_submit_call.
  ENDMETHOD.

  METHOD get_transaction_call.
    rs_call = ms_transaction_call.
  ENDMETHOD.

  METHOD set_window_title.
    mv_window_title = iv_title.
  ENDMETHOD.

  METHOD get_window_title.
    rv_title = mv_window_title.
  ENDMETHOD.

  METHOD get_title.
    rv_title = mv_title.
  ENDMETHOD.

  METHOD get_status.
    rs_status = ms_status.
  ENDMETHOD.

  METHOD get_cursor.
    rs_cursor = ms_cursor.
  ENDMETHOD.

  METHOD get_continuation.
    rs_continuation = ms_continuation.
  ENDMETHOD.

  METHOD get_next_screen.
    rv_screen = mv_next_screen.
  ENDMETHOD.

  METHOD set_list_from_memory.
    mt_memory_lines = it_lines.
    mt_memory_render_lines = it_render_lines.
  ENDMETHOD.

  METHOD get_list_render_from_memory.
    rt_lines = mt_memory_render_lines.
  ENDMETHOD.

  METHOD get_request_value.
    READ TABLE mt_request_values INTO DATA(ls_value)
      WITH KEY name = iv_name.
    IF sy-subrc = 0.
      rv_value = ls_value-value.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_session_v1~export_memory.
    FIELD-SYMBOLS <lv_value> TYPE any.
    DATA lr_value TYPE REF TO data.
    CREATE DATA lr_value LIKE iv_value.
    ASSIGN lr_value->* TO <lv_value>.
    <lv_value> = iv_value.
    DELETE mt_memory WHERE id = iv_id AND name = iv_name.
    INSERT VALUE #( id = iv_id name = iv_name value = lr_value ) INTO TABLE mt_memory.
  ENDMETHOD.

  METHOD zif_gg_session_v1~import_memory.
    FIELD-SYMBOLS <lv_value> TYPE any.
    CLEAR ev_found.
    READ TABLE mt_memory REFERENCE INTO DATA(lr_entry)
      WITH KEY id = iv_id name = iv_name.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ASSIGN lr_entry->value->* TO <lv_value>.
    IF sy-subrc = 0.
      cv_value = <lv_value>.
      ev_found = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_session_v1~free_memory.
    DELETE mt_memory WHERE id = iv_id.
  ENDMETHOD.

  METHOD unsupported.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_unsupported
      iv_operation = iv_operation.
  ENDMETHOD.

  METHOD set_field_context.
    mt_field_context = it_fields.
  ENDMETHOD.

  METHOD get_error_fields.
    ev_raised = mv_error_raised.
    et_fields = mt_error_fields.
  ENDMETHOD.

  METHOD zif_gg_session_v1~get_context.
    rs_context-processor       = mv_processor.
    rs_context-program-program = mv_program.
    rs_context-program-event   = mv_event.
    rs_context-program-batch   = mv_batch.
    rs_context-list            = mo_list->get_context( ).
    rs_context-selection-active = xsdbool(
      mv_processor = zif_gg_session_types_v1=>processor_selection ).
    rs_context-selection-screen = mv_screen.
    rs_context-selection-ucomm = mv_selection_ucomm.
    IF rs_context-selection-screen IS INITIAL.
      rs_context-selection-screen = '1000'.
    ENDIF.
    rs_context-dynpro-active = xsdbool(
      mv_processor = zif_gg_session_types_v1=>processor_dynpro ).
    rs_context-dynpro-program = mv_program.
    rs_context-dynpro-screen = mv_screen.
  ENDMETHOD.

  METHOD zif_gg_session_v1~get_dialog.
    ro_dialog = me.
  ENDMETHOD.

  METHOD zif_gg_session_v1~get_list.
    ro_list = mo_list.
  ENDMETHOD.

  METHOD zif_gg_session_v1~get_navigation.
    ro_navigation = me.
  ENDMETHOD.

  METHOD zif_gg_session_v1~get_compatibility.
    ro_compatibility = mo_compatibility.
  ENDMETHOD.

  METHOD zif_gg_session_v1~message.
    DATA ls_message LIKE is_message.
    DATA lv_text TYPE string.

    ls_message = is_message.
    IF ia_text IS SUPPLIED.
      ls_message-text = text_of( ia_text ).
    ENDIF.
    IF ls_message-id IS NOT INITIAL AND ls_message-number IS NOT INITIAL.
      MESSAGE ID ls_message-id TYPE ls_message-type NUMBER ls_message-number
        WITH ls_message-v1 ls_message-v2 ls_message-v3 ls_message-v4 INTO lv_text.
      IF lv_text IS NOT INITIAL.
        ls_message-text = lv_text.
      ENDIF.
    ENDIF.
    IF ls_message-type = zif_gg_session_types_v1=>message_type_warning
        AND line_exists( mt_confirmed[ type = ls_message-type text = ls_message-text field = ls_message-field ] ).
      RETURN.
    ENDIF.
    IF line_exists( mt_messages[ type = ls_message-type text = ls_message-text field = ls_message-field ] ).
      RETURN.
    ENDIF.
    IF ls_message-type = zif_gg_session_types_v1=>message_type_warning AND is_pai( ) = abap_true.
      ms_warning = ls_message.
    ENDIF.
    ls_message-dialog = xsdbool( ls_message-type = zif_gg_session_types_v1=>message_type_abort
      OR ls_message-type = zif_gg_session_types_v1=>message_type_info
      AND mv_event <> 'PROCESS BEFORE OUTPUT'
      AND mv_event <> 'AT SELECTION-SCREEN OUTPUT' ).
    IF ls_message-type <> zif_gg_session_types_v1=>message_type_info
        AND ls_message-type <> zif_gg_session_types_v1=>message_type_success
        AND mv_processor = zif_gg_session_types_v1=>processor_dynpro
        AND mv_event = 'PROCESS AFTER INPUT'.
* The fields of the FIELD statement or CHAIN stay ready for input.
* Put the field named by the message first so it receives the cursor.
      mv_error_raised = abap_true.
      mt_error_fields = mt_field_context.
      IF ls_message-field IS NOT INITIAL
          AND ( mt_error_fields IS INITIAL OR line_exists( mt_error_fields[ table_line = ls_message-field ] ) ).
        DELETE mt_error_fields WHERE table_line = ls_message-field.
        INSERT CONV string( ls_message-field ) INTO mt_error_fields INDEX 1.
      ENDIF.
      IF ls_message-field IS INITIAL.
        ls_message-field = VALUE #( mt_field_context[ 1 ] OPTIONAL ).
      ENDIF.
    ENDIF.
    APPEND ls_message TO mt_messages.
    IF ls_message-type = zif_gg_session_types_v1=>message_type_info
        OR ls_message-type = zif_gg_session_types_v1=>message_type_success.
      RETURN.
    ENDIF.
* A termination message ends the program after the message is shown; it
* does not go back to the screen like an error. SAP also ends the callers
* of a CALL TRANSACTION or SUBMIT AND RETURN chain and rolls back; here
* the program ends as on LEAVE PROGRAM.
    IF ls_message-type = zif_gg_session_types_v1=>message_type_abort.
      RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
        iv_kind      = zcx_gg_control_flow=>kind_leave_program
        iv_operation = ls_message-text.
    ENDIF.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_message
      iv_operation = ls_message-text.
  ENDMETHOD.

  METHOD text_of.
* MESSAGE oref TYPE ... shows the object's IF_MESSAGE text, MESSAGE text
* TYPE ... the text itself; the operand's type decides which one this is.
    DATA lv_kind TYPE c LENGTH 1.
    DATA lo_object TYPE REF TO object.
    DATA lo_message TYPE REF TO if_message.

    DESCRIBE FIELD ia_value TYPE lv_kind.
    IF lv_kind = cl_abap_typedescr=>typekind_oref.
      lo_object = ia_value.
      IF lo_object IS NOT BOUND.
        RETURN.
      ENDIF.
      TRY.
          lo_message ?= lo_object.
          rv_text = lo_message->get_text( ).
        CATCH cx_sy_move_cast_error.
          rv_text = cl_abap_typedescr=>describe_by_object_ref( lo_object )->get_relative_name( ).
      ENDTRY.
    ELSE.
      rv_text = ia_value.
    ENDIF.
  ENDMETHOD.

  METHOD zif_gg_session_v1~stop.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING iv_kind = zcx_gg_control_flow=>kind_stop.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~set_title.
    mv_title = iv_title.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~set_status.
    DATA(lv_error) = zcl_gg_host_status=>validate( is_status ).
    IF lv_error IS NOT INITIAL.
      RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
        iv_kind      = zcx_gg_control_flow=>kind_unsupported
        iv_operation = lv_error.
    ENDIF.
    ms_status = is_status.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~set_cursor.
    ms_cursor = is_cursor.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~suppress_dialog.
    mv_suppress = abap_true.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~set_next_screen.
    mv_next_screen = iv_screen.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~leave_screen.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_leave_screen
      iv_operation = 'LEAVE SCREEN'.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~leave_to_screen.
    mv_next_screen = iv_screen.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_leave_to_screen
      iv_operation = |LEAVE TO SCREEN { iv_screen }|.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~call_screen.
    ms_screen_call = is_call.
    ms_continuation = is_continuation.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_call_screen
      iv_operation = 'CALL SCREEN'.
  ENDMETHOD.

  METHOD zif_gg_dialog_session_v1~call_selection_screen.
    ms_selection_call = is_call.
    ms_continuation = is_continuation.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_call_selection_screen
      iv_operation = 'CALL SELECTION-SCREEN'.
  ENDMETHOD.

  METHOD zif_gg_navigation_v1~leave_program.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_leave_program
      iv_operation = 'LEAVE PROGRAM'.
  ENDMETHOD.

  METHOD zif_gg_navigation_v1~submit.
* The host starts the submitted report from the stored call.
    ms_submit_call = is_submit.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_submit
      iv_operation = |SUBMIT { is_submit-program }|.
  ENDMETHOD.

  METHOD zif_gg_navigation_v1~submit_and_return.
    ms_submit_call = is_submit.
    ms_continuation = is_continuation.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_submit_return
      iv_operation = |SUBMIT { is_submit-program } AND RETURN|.
  ENDMETHOD.

  METHOD zif_gg_navigation_v1~get_list_from_memory.
    rt_lines = mt_memory_lines.
  ENDMETHOD.

  METHOD zif_gg_navigation_v1~call_transaction.
    ms_transaction_call = is_call.
    ms_continuation = is_continuation.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_call_transaction
      iv_operation = |CALL TRANSACTION { is_call-tcode }|.
  ENDMETHOD.

  METHOD zif_gg_navigation_v1~leave_to_transaction.
* The host starts the target from the stored call, as for CALL TRANSACTION.
    ms_transaction_call = is_call.
    RAISE EXCEPTION TYPE zcx_gg_control_flow EXPORTING
      iv_kind      = zcx_gg_control_flow=>kind_leave_to_transaction
      iv_operation = |LEAVE TO TRANSACTION { is_call-tcode }|.
  ENDMETHOD.

ENDCLASS.

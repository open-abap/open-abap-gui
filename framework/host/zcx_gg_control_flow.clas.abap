CLASS zcx_gg_control_flow DEFINITION PUBLIC INHERITING FROM cx_no_check FINAL CREATE PUBLIC.

* Non-local control transfer. The session operations that do not return to the
* calling application callback raise this, and the host catches it at the
* callback boundary. Deriving from cx_no_check keeps the scaffold interfaces
* free of RAISING clauses, which the ABAP statements they model do not have
* either.

  PUBLIC SECTION.
    TYPES ty_kind TYPE string.

    CONSTANTS kind_stop          TYPE ty_kind VALUE 'STOP'.
    CONSTANTS kind_message       TYPE ty_kind VALUE 'MESSAGE'.
    CONSTANTS kind_leave_program TYPE ty_kind VALUE 'LEAVE_PROGRAM'.
    CONSTANTS kind_call_selection_screen TYPE ty_kind VALUE 'CALL_SELECTION_SCREEN'.
    CONSTANTS kind_call_screen TYPE ty_kind VALUE 'CALL_SCREEN'.
    CONSTANTS kind_submit TYPE ty_kind VALUE 'SUBMIT'.
    CONSTANTS kind_submit_return TYPE ty_kind VALUE 'SUBMIT_RETURN'.
    CONSTANTS kind_call_transaction TYPE ty_kind VALUE 'CALL_TRANSACTION'.
    CONSTANTS kind_leave_to_transaction TYPE ty_kind VALUE 'LEAVE_TO_TRANSACTION'.
    CONSTANTS kind_leave_screen TYPE ty_kind VALUE 'LEAVE_SCREEN'.
    CONSTANTS kind_leave_to_screen TYPE ty_kind VALUE 'LEAVE_TO_SCREEN'.
    CONSTANTS kind_leave_list TYPE ty_kind VALUE 'LEAVE_LIST'.
    CONSTANTS kind_popup         TYPE ty_kind VALUE 'POPUP'.
    CONSTANTS kind_unsupported   TYPE ty_kind VALUE 'UNSUPPORTED'.

    DATA mv_kind      TYPE ty_kind READ-ONLY.
    DATA mv_operation TYPE string READ-ONLY.
    DATA mv_continuation TYPE string READ-ONLY.

    METHODS constructor
      IMPORTING
        iv_kind      TYPE ty_kind
        iv_operation TYPE string OPTIONAL
        iv_continuation TYPE string OPTIONAL.

    CLASS-METHODS propagate
      IMPORTING
        ix_control_flow TYPE REF TO zcx_gg_control_flow.

ENDCLASS.

CLASS zcx_gg_control_flow IMPLEMENTATION.

  METHOD constructor.
    super->constructor( ).
    mv_kind      = iv_kind.
    mv_operation = iv_operation.
    mv_continuation = iv_continuation.
  ENDMETHOD.

  METHOD propagate.
*   Forward the same host transfer past an application's catch-all handler.
    RAISE EXCEPTION ix_control_flow.
  ENDMETHOD.

ENDCLASS.

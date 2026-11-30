CLASS ltcl_ex_39 DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS teardown.
    METHODS records_free_text_message FOR TESTING.
    METHODS runtime_ends_the_program FOR TESTING.

ENDCLASS.

CLASS ltcl_ex_39 IMPLEMENTATION.

  METHOD teardown.
    zcl_gg_host_runtime=>clear( ).
  ENDMETHOD.

  METHOD records_free_text_message.
    DATA(ls_result) = zcl_gg_host=>run( NEW zcl_gg_ex_039( ) ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( ls_result-messages )
      exp = 1 ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_result-messages[ 1 ]-type
      exp = zif_gg_session_types_v1=>message_type_info ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_result-messages[ 1 ]-text
      exp = 'free text' ).
  ENDMETHOD.

* Started as from the workbench, the report writes no list and has no
* selection screen, so after the message it has ended: the user goes back
* with the message, not to a page that only holds it.
  METHOD runtime_ends_the_program.
    DATA(ls_response) = zcl_gg_host_runtime=>start( io_report = NEW zcl_gg_ex_039( ) ).

    cl_abap_unit_assert=>assert_true( act = ls_response-valid ).
    cl_abap_unit_assert=>assert_true( act = ls_response-ended ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_response-messages[ lines( ls_response-messages ) ]-text
      exp = 'free text' ).
  ENDMETHOD.

ENDCLASS.

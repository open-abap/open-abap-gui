CLASS ltcl_ex_41 DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS teardown.
    METHODS terminal_message_stops FOR TESTING.
    METHODS runtime_ends_the_program FOR TESTING.

ENDCLASS.

CLASS ltcl_ex_41 IMPLEMENTATION.

  METHOD teardown.
    zcl_gg_host_runtime=>clear( ).
  ENDMETHOD.

  METHOD terminal_message_stops.
    DATA(ls_result) = zcl_gg_host=>run( NEW zcl_gg_ex_041( ) ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( ls_result-messages )
      exp = 1 ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_result-messages[ 1 ]-type
      exp = zif_gg_session_types_v1=>message_type_abort ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_result-messages[ 1 ]-text
      exp = 'giving up' ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( ls_result-lines )
      exp = 0 ).
  ENDMETHOD.

* Started as from the workbench, the termination message ends the program:
* the user goes back with the message, no selection screen to repeat it on.
  METHOD runtime_ends_the_program.
    DATA(ls_response) = zcl_gg_host_runtime=>start( io_report = NEW zcl_gg_ex_041( ) ).

    cl_abap_unit_assert=>assert_true( act = ls_response-valid ).
    cl_abap_unit_assert=>assert_true( act = ls_response-ended ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_response-messages[ lines( ls_response-messages ) ]-text
      exp = 'giving up' ).
  ENDMETHOD.

ENDCLASS.

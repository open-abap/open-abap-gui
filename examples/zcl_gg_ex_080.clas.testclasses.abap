CLASS ltcl_ex_80 DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS publishes_contract FOR TESTING.
    METHODS runs_every_validation_event FOR TESTING.
    METHODS field_error_stops FOR TESTING.

ENDCLASS.

CLASS ltcl_ex_80 IMPLEMENTATION.

  METHOD publishes_contract.
    DATA(ls_transaction) = zcl_gg_ex_080=>zif_gg_transaction_v1~get_transaction( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_transaction-tcode
      exp = 'ZGG_EX_080' ).
    cl_abap_unit_assert=>assert_not_initial( act = ls_transaction-description ).
  ENDMETHOD.

  METHOD runs_every_validation_event.
* The field events come first and AT SELECTION-SCREEN itself last.
    DATA(ls_result) = zcl_gg_host=>run(
      io_report = NEW zcl_gg_ex_080( )
      it_input  = VALUE #( ( name = 'P_FLD' value = 'good' )
                          ( name = 'P_REQ' value = 'ok' ) ) ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_result-lines[ 1 ]
      exp = `FIELD>RADIO>BLOCK>SCREEN` ).
  ENDMETHOD.

  METHOD field_error_stops.
    DATA(ls_result) = zcl_gg_host=>run(
      io_report = NEW zcl_gg_ex_080( )
      it_input  = VALUE #( ( name = 'P_FLD' value = 'BAD' )
                          ( name = 'P_REQ' value = 'ok' ) ) ).
    cl_abap_unit_assert=>assert_true( ls_result-selection_active ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_result-messages[ 1 ]-text
      exp = 'Field validation failed' ).
  ENDMETHOD.

ENDCLASS.

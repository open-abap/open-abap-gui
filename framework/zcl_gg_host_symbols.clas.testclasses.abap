CLASS ltcl_gg_host_symbols DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS draws_known_symbol FOR TESTING.
    METHODS leaves_unknown_symbol FOR TESTING.

ENDCLASS.

CLASS ltcl_gg_host_symbols IMPLEMENTATION.

  METHOD draws_known_symbol.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_gg_host_symbols=>render( zcl_gg_host_symbols=>name_of( `!` ) )
      exp = `<span class="gg-symbol" role="img" aria-label="plus box">&#x229E;</span>` ).
    cl_abap_unit_assert=>assert_equals(
      act = zcl_gg_host_symbols=>render( iv_name  = `SYM_PHONE`
                                         iv_label = `Call & "talk"` )
      exp = |<span class="gg-symbol" role="img" aria-label="{ zcl_gg_host_html=>escape_attribute( `Call & "talk"` ) }">&#x260E;</span>| ).
  ENDMETHOD.

  METHOD leaves_unknown_symbol.
    cl_abap_unit_assert=>assert_initial( zcl_gg_host_symbols=>name_of( `~` ) ).
    cl_abap_unit_assert=>assert_initial( zcl_gg_host_symbols=>render( `GV_FIELD` ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_gg_se11 DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS metadata FOR TESTING.
    METHODS displays_dictionary_table FOR TESTING.
    METHODS displays_data_element FOR TESTING.
    METHODS displays_table_type FOR TESTING.
    METHODS displays_structure FOR TESTING.
    METHODS reads_field_of_selected_radio FOR TESTING.
    METHODS disables_unsupported_kinds FOR TESTING.
    METHODS rejects_disabled_kind FOR TESTING.
    METHODS rejects_unknown_name FOR TESTING.
    METHODS rejects_other_kind FOR TESTING.
    METHODS rejects_contents_off_table FOR TESTING.
    METHODS offers_names_of_chosen_kind FOR TESTING.

    METHODS display
      IMPORTING
        iv_data_type     TYPE abap_bool DEFAULT abap_false
        iv_name          TYPE string
      RETURNING
        VALUE(rs_result) TYPE zcl_gg_host_dynpro=>ty_result.

ENDCLASS.

CLASS ltcl_gg_se11 IMPLEMENTATION.

  METHOD display.
    rs_result = zcl_gg_host_dynpro=>run(
      io_program = NEW zcl_gg_se11( )
      iv_ucomm   = 'DISPLAY'
      it_values  = COND #(
        WHEN iv_data_type = abap_true
        THEN VALUE #( ( name = 'R_DTYPE' value = 'X' ) ( name = 'P_DTYPE' value = iv_name ) )
        ELSE VALUE #( ( name = 'R_TABLE' value = 'X' ) ( name = 'P_TABLE' value = iv_name ) ) ) ).
  ENDMETHOD.

  METHOD metadata.
    DATA(ls_transaction) = zcl_gg_se11=>zif_gg_transaction_v1~get_transaction( ).
    cl_abap_unit_assert=>assert_equals( act = ls_transaction-tcode
                                        exp = 'SE11' ).
    cl_abap_unit_assert=>assert_equals(
      act = zcl_gg_transaction_registry=>lookup( iv_tcode = `Se11` )-class_name
      exp = 'ZCL_GG_SE11' ).
  ENDMETHOD.

  METHOD disables_unsupported_kinds.
    DATA(ls_result) = zcl_gg_host_dynpro=>run(
      io_program   = NEW zcl_gg_se11( )
      iv_submitted = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0100' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'R_TABLE' ]-value
                                        exp = 'X' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-states[ name = 'R_TABLE' ]-enabled
                                        exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-states[ name = 'P_DTYPE' ]-enabled
                                        exp = abap_true ).
    LOOP AT VALUE string_table( ( `R_VIEW` ) ( `P_VIEW` ) ( `R_TGROUP` ) ( `P_TGROUP` )
                                ( `R_DOMAIN` ) ( `P_DOMAIN` ) ( `R_SHLP` ) ( `P_SHLP` )
                                ( `R_ENQU` ) ( `P_ENQU` ) ) INTO DATA(lv_name).
      cl_abap_unit_assert=>assert_equals( act = ls_result-states[ name = lv_name ]-enabled
                                          exp = abap_false
                                          msg = lv_name ).
    ENDLOOP.
  ENDMETHOD.

  METHOD rejects_disabled_kind.
    DATA(ls_result) = zcl_gg_host_dynpro=>run(
      io_program = NEW zcl_gg_se11( )
      iv_ucomm   = 'DISPLAY'
      it_values  = VALUE #( ( name = 'R_DOMAIN' value = 'X' )
                            ( name = 'P_DOMAIN' value = 'ZGG_CARRID' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0100' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-messages[ 1 ]-text
                                        exp = 'Dictionary object type is not supported.' ).
  ENDMETHOD.

  METHOD displays_dictionary_table.
    DATA(ls_result) = display( iv_name = 'zsflight' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0200' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'O_TAB_NAME' ]-value
                                        exp = 'ZSFLIGHT' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_FIELDS' name = 'FIELD_NAME' row = 1 ]-value
                                        exp = 'CARRID' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_FIELDS' name = 'FIELD_KEY' row = 1 ]-value
                                        exp = 'X' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_FIELDS' name = 'FIELD_ELEMENT' row = 1 ]-value
                                        exp = 'ZGG_CARRID' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_FIELDS' name = 'FIELD_TEXT' row = 1 ]-value
                                        exp = 'Airline carrier ID' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_FIELDS' name = 'FIELD_TYPE' row = 4 ]-value
                                        exp = 'DEC' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_FIELDS' name = 'FIELD_DECIMALS' row = 4 ]-value
                                        exp = '2' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_FIELDS' name = 'FIELD_KEY' row = 4 ]-value
                                        exp = `` ).
  ENDMETHOD.

  METHOD displays_data_element.
    DATA(ls_result) = display( iv_data_type = abap_true
                               iv_name      = 'ZGG_CARRID' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0220' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'O_DTE_DESC' ]-value
                                        exp = 'Airline carrier ID' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'O_DTE_DOMAIN' ]-value
                                        exp = 'ZGG_CARRID' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'O_DTE_TYPE' ]-value
                                        exp = 'CHAR 3' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_DTE_FIXED' name = 'FIXED_VALUE' row = 2 ]-value
                                        exp = 'LH' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_DTE_FIXED' name = 'FIXED_TEXT' row = 2 ]-value
                                        exp = 'Lufthansa' ).
  ENDMETHOD.

  METHOD displays_table_type.
    DATA(ls_result) = display( iv_data_type = abap_true
                               iv_name      = 'FILETABLE' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0270' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'O_TTY_LINE' ]-value
                                        exp = 'FILE_TABLE' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'O_TTY_ACCESS' ]-value
                                        exp = 'Standard table' ).
  ENDMETHOD.

  METHOD displays_structure.
    DATA(ls_result) = display( iv_data_type = abap_true
                               iv_name      = 'FILE_TABLE' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0200' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'O_TAB_TYPE' ]-value
                                        exp = 'STRUCTURE' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ container = 'TC_FIELDS' name = 'FIELD_NAME' row = 1 ]-value
                                        exp = 'FILENAME' ).
  ENDMETHOD.

  METHOD reads_field_of_selected_radio.
    DATA(ls_result) = zcl_gg_host_dynpro=>run(
      io_program = NEW zcl_gg_se11( )
      iv_ucomm   = 'DISPLAY'
      it_values  = VALUE #( ( name = 'R_DTYPE' value = 'X' )
                            ( name = 'P_TABLE' value = 'ZSFLIGHT' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0100' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-messages[ 1 ]-text
                                        exp = 'Dictionary object is unknown or not permitted.' ).
  ENDMETHOD.

  METHOD rejects_unknown_name.
    DATA(ls_result) = display( iv_name = 'ZGG_NO_SUCH_TABLE' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0100' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-messages[ 1 ]-text
                                        exp = 'Dictionary object is unknown or not permitted.' ).
  ENDMETHOD.

  METHOD rejects_other_kind.
    DATA(ls_result) = display( iv_name = 'ZGG_CARRID' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-values[ name = 'R_TABLE' ]-value
                                        exp = 'X' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-screen
                                        exp = '0100' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-messages[ 1 ]-text
                                        exp = 'Dictionary object is unknown or not permitted.' ).
  ENDMETHOD.

  METHOD offers_names_of_chosen_kind.
    DATA(ls_result) = zcl_gg_host_dynpro=>run(
      io_program       = NEW zcl_gg_se11( )
      iv_submitted     = abap_false
      iv_value_request = 'P_DTYPE'
      it_values        = VALUE #( ( name = 'P_DTYPE' value = 'zgg_c*' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_result-help_values )
                                        exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-help_values[ 1 ]-value
                                        exp = 'ZGG_CARRID' ).

    ls_result = zcl_gg_host_dynpro=>run(
      io_program       = NEW zcl_gg_se11( )
      iv_submitted     = abap_false
      iv_value_request = 'P_TABLE'
      it_values        = VALUE #( ( name = 'P_TABLE' value = 'ZSFL' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-help_values[ 1 ]-value
                                        exp = 'ZSFLIGHT' ).
  ENDMETHOD.

  METHOD rejects_contents_off_table.
    DATA(ls_result) = zcl_gg_host_dynpro=>run(
      io_program = NEW zcl_gg_se11( )
      iv_screen  = '0220'
      iv_ucomm   = 'CONTENTS' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-messages[ 1 ]-text
                                        exp = 'Table contents are only available for tables.' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-navigation-target
                                        exp = `` ).
  ENDMETHOD.

ENDCLASS.

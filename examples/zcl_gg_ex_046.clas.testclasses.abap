CLASS ltcl_ex_46 DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS modifies_line_format FOR TESTING.
    METHODS leaves_first_row FOR TESTING.

ENDCLASS.

CLASS ltcl_ex_46 IMPLEMENTATION.

  METHOD modifies_line_format.
    DATA(ls_result) = zcl_gg_host=>run(
      io_report     = NEW zcl_gg_ex_046( )
      iv_line_index = 1 ).

    cl_abap_unit_assert=>assert_equals(
      act = ls_result-lines
      exp = VALUE zcl_gg_host_list=>ty_text_lines( ( `row one` ) ) ).
  ENDMETHOD.

  METHOD leaves_first_row.
* Line 1 is the page heading, which READ LINE finds and MODIFY LINE leaves.
    DATA(ls_result) = zcl_gg_host=>run(
      io_report     = NEW zcl_gg_ex_046( )
      iv_line_index = 1 ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-render_lines[ 1 ]-number
                                        exp = 3 ).
    cl_abap_unit_assert=>assert_false( ls_result-render_lines[ 1 ]-changed ).
  ENDMETHOD.

ENDCLASS.

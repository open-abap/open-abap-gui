CLASS cl_dd_table_element DEFINITION PUBLIC
  GLOBAL FRIENDS cl_dd_area cl_dd_table_area.
  PUBLIC SECTION.

    DATA table_of_columns TYPE sdydo_object_table.
    DATA row_count TYPE i.

    METHODS set_column_style
      IMPORTING
        col_no        TYPE i
        sap_style     TYPE any OPTIONAL
        sap_color     TYPE any OPTIONAL
        sap_fontsize  TYPE any OPTIONAL
        sap_fontstyle TYPE any OPTIONAL
        sap_emphasis  TYPE any OPTIONAL
        sap_align     TYPE any OPTIONAL
        sap_valign    TYPE any OPTIONAL
        sap_symbol    TYPE any OPTIONAL.

    METHODS set_row_style
      IMPORTING
        row_no        TYPE i
        sap_style     TYPE sdydo_attribute OPTIONAL
        sap_color     TYPE sdydo_attribute OPTIONAL
        sap_fontsize  TYPE sdydo_attribute OPTIONAL
        sap_fontstyle TYPE sdydo_attribute OPTIONAL
        sap_emphasis  TYPE sdydo_attribute OPTIONAL.

    METHODS add_column
      IMPORTING
        width       TYPE any OPTIONAL
        bg_color    TYPE any OPTIONAL
        heading     TYPE any OPTIONAL
        sap_style   TYPE any OPTIONAL
        style_class TYPE any OPTIONAL
      EXPORTING
        column      TYPE REF TO cl_dd_area.

    METHODS new_row
      IMPORTING
        sap_style     TYPE any OPTIONAL
        sap_color     TYPE any OPTIONAL
        sap_fontsize  TYPE any OPTIONAL
        sap_fontstyle TYPE any OPTIONAL
        sap_emphasis  TYPE any OPTIONAL.

    METHODS span_columns
      IMPORTING
        col_start_span TYPE REF TO cl_dd_area
        no_of_cols     TYPE i
      EXCEPTIONS
        span_failed.

    METHODS span_rows
      IMPORTING
        col_with_span TYPE REF TO cl_dd_area
        no_of_rows    TYPE i
      EXCEPTIONS
        span_failed.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_column,
             heading TYPE string,
             width   TYPE string,
             color   TYPE string,
             class   TYPE string,
             look    TYPE cl_dd_area=>ty_look,
             span    TYPE i,
             rows    TYPE i,
             blocked TYPE i,
           END OF ty_column.
    TYPES: BEGIN OF ty_cell,
             column  TYPE i,
             area    TYPE REF TO cl_dd_area,
             look    TYPE cl_dd_area=>ty_look,
             span    TYPE i,
             rows    TYPE i,
             heading TYPE abap_bool,
           END OF ty_cell.
    TYPES ty_cells TYPE STANDARD TABLE OF ty_cell WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_row,
             look  TYPE cl_dd_area=>ty_look,
             cells TYPE ty_cells,
           END OF ty_row.

    DATA mv_column_count TYPE i.
    DATA mv_with_heading TYPE abap_bool.
    DATA mv_transparent TYPE abap_bool.
    DATA mv_border TYPE string.
    DATA mv_width TYPE string.
    DATA mv_label TYPE string.
* A column has its look, and for the current row the span its cell will have;
* BLOCKED is how many rows a cell above still takes.
    DATA mt_columns TYPE STANDARD TABLE OF ty_column WITH DEFAULT KEY.
    DATA mt_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA ms_row TYPE ty_row.
    DATA mt_row_looks TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.

    METHODS ensure_columns
      IMPORTING
        iv_count TYPE i.

    METHODS set_span
      IMPORTING
        iv_column TYPE i
        iv_cols   TYPE i DEFAULT 1
        iv_rows   TYPE i DEFAULT 1.

    METHODS column_number
      IMPORTING
        io_column     TYPE REF TO cl_dd_area
      RETURNING
        VALUE(result) TYPE i.

* Adds a cell to the current row, in the next column that is free.
    METHODS add_cell
      IMPORTING
        is_part    TYPE cl_dd_area=>ty_part
        iv_heading TYPE abap_bool OPTIONAL.

* Makes the cells of the current row from what is in the columns.
    METHODS take_columns.

    METHODS close_row.

    METHODS render_html
      IMPORTING
        iv_in_form    TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS render_row
      IMPORTING
        is_row        TYPE ty_row
        iv_in_form    TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.

    METHODS all_rows
      RETURNING
        VALUE(result) LIKE mt_rows.

    METHODS collect_elements
      RETURNING
        VALUE(result) TYPE cl_dd_area=>ty_elements.

    CLASS-METHODS length
      IMPORTING
        value         TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS cl_dd_table_element IMPLEMENTATION.
  METHOD ensure_columns.
    WHILE lines( mt_columns ) < iv_count.
      APPEND VALUE #( ) TO mt_columns.
    ENDWHILE.
  ENDMETHOD.

  METHOD set_row_style.
    WHILE lines( mt_row_looks ) < row_no.
      APPEND VALUE #( ) TO mt_row_looks.
    ENDWHILE.
    mt_row_looks[ row_no ]-look = cl_dd_area=>look( style     = sap_style
                                                    color     = sap_color
                                                    fontsize  = sap_fontsize
                                                    fontstyle = sap_fontstyle
                                                    emphasis  = sap_emphasis ).
  ENDMETHOD.

  METHOD set_column_style.
    ensure_columns( col_no ).
    mt_columns[ col_no ]-look = cl_dd_area=>look( style     = sap_style
                                                  color     = sap_color
                                                  fontsize  = sap_fontsize
                                                  fontstyle = sap_fontstyle
                                                  emphasis  = sap_emphasis
                                                  align     = sap_align
                                                  valign    = sap_valign ).
  ENDMETHOD.

  METHOD add_column.
    column = NEW cl_dd_area( ).
    APPEND column TO table_of_columns.
    ensure_columns( lines( table_of_columns ) ).
    ASSIGN mt_columns[ lines( table_of_columns ) ] TO FIELD-SYMBOL(<ls_column>).
    <ls_column>-heading = heading.
    <ls_column>-width = width.
    <ls_column>-color = bg_color.
    <ls_column>-class = style_class.
    IF sap_style IS NOT INITIAL.
      <ls_column>-look-style = to_upper( condense( CONV string( sap_style ) ) ).
    ENDIF.
  ENDMETHOD.

  METHOD column_number.
    LOOP AT table_of_columns INTO DATA(lo_column).
      IF lo_column = io_column.
        result = sy-tabix.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD span_columns.
    IF column_number( col_start_span ) = 0.
      RAISE span_failed.
    ENDIF.
    set_span( iv_column = column_number( col_start_span )
              iv_cols   = no_of_cols ).
  ENDMETHOD.

  METHOD span_rows.
    IF column_number( col_with_span ) = 0.
      RAISE span_failed.
    ENDIF.
    set_span( iv_column = column_number( col_with_span )
              iv_rows   = no_of_rows ).
  ENDMETHOD.

  METHOD set_span.
    IF iv_column < 1.
      RETURN.
    ENDIF.
    ensure_columns( iv_column ).
    IF iv_cols > 1.
      mt_columns[ iv_column ]-span = iv_cols.
    ENDIF.
    IF iv_rows > 1.
      mt_columns[ iv_column ]-rows = iv_rows.
    ENDIF.
  ENDMETHOD.

  METHOD add_cell.
    DATA lv_column TYPE i.

* A row that is full, and the headings before the first text, end by themselves.
    DATA(lv_last) = lines( ms_row-cells ).
    IF lv_last > 0 AND ms_row-cells[ lv_last ]-heading <> iv_heading.
      close_row( ).
    ENDIF.
    ensure_columns( nmax( val1 = 1
                          val2 = mv_column_count ) ).
    DO 2 TIMES.
      lv_last = lines( ms_row-cells ).
      lv_column = 1.
      IF lv_last > 0.
        lv_column = ms_row-cells[ lv_last ]-column + nmax( val1 = 1
                                                           val2 = ms_row-cells[ lv_last ]-span ).
      ENDIF.
      WHILE lv_column <= lines( mt_columns ) AND mt_columns[ lv_column ]-blocked > 0.
        lv_column = lv_column + 1.
      ENDWHILE.
      IF lv_column <= lines( mt_columns ).
        EXIT.
      ENDIF.
      close_row( ).
      lv_column = 1.
    ENDDO.
    DATA(lo_area) = NEW cl_dd_area( ).
    lo_area->append_part( is_part ).
    APPEND VALUE #( column  = lv_column
                    area    = lo_area
                    look    = is_part-look
                    span    = mt_columns[ lv_column ]-span
                    rows    = mt_columns[ lv_column ]-rows
                    heading = iv_heading ) TO ms_row-cells.
  ENDMETHOD.

  METHOD take_columns.
    DATA ls_cell TYPE ty_cell.
    DATA lv_covered TYPE i.

    LOOP AT table_of_columns INTO DATA(lo_object).
      DATA(lv_column) = sy-tabix.
      DATA(lo_column) = CAST cl_dd_area( lo_object ).
      IF mt_columns[ lv_column ]-blocked > 0.
        CONTINUE.
      ENDIF.
      IF lv_covered > 0.
        lv_covered = lv_covered - 1.
        CONTINUE.
      ENDIF.
      CLEAR ls_cell.
      ls_cell-column = lv_column.
      ls_cell-span = mt_columns[ lv_column ]-span.
      ls_cell-rows = mt_columns[ lv_column ]-rows.
      ls_cell-area = NEW cl_dd_area( ).
      ls_cell-area->mt_parts = lo_column->mt_parts.
      lv_covered = nmax( val1 = 0
                         val2 = ls_cell-span - 1 ).
      APPEND ls_cell TO ms_row-cells.
    ENDLOOP.
  ENDMETHOD.

  METHOD close_row.
* What a program put into a column that a cell from above covers is part of
* that cell.
    LOOP AT table_of_columns INTO DATA(lo_object).
      DATA(lv_column) = sy-tabix.
      DATA(lo_column) = CAST cl_dd_area( lo_object ).
      IF mt_columns[ lv_column ]-blocked > 0.
        LOOP AT mt_rows INTO DATA(ls_row).
          READ TABLE ls_row-cells INTO DATA(ls_cell) WITH KEY column = lv_column.
          IF sy-subrc = 0.
            DATA(lo_above) = ls_cell-area.
          ENDIF.
        ENDLOOP.
        APPEND LINES OF lo_column->mt_parts TO lo_above->mt_parts.
      ENDIF.
    ENDLOOP.
    take_columns( ).
    LOOP AT mt_columns ASSIGNING FIELD-SYMBOL(<ls_column>).
      <ls_column>-blocked = COND #( WHEN <ls_column>-rows > 1 THEN <ls_column>-rows - 1
                                    ELSE nmax( val1 = 0
                                               val2 = <ls_column>-blocked - 1 ) ).
      CLEAR: <ls_column>-span, <ls_column>-rows.
    ENDLOOP.
    LOOP AT table_of_columns INTO lo_object.
      lo_column = CAST cl_dd_area( lo_object ).
      lo_column->clear_parts( ).
    ENDLOOP.
    IF ms_row-cells IS NOT INITIAL.
      APPEND ms_row TO mt_rows.
      row_count = lines( mt_rows ).
    ENDIF.
    CLEAR ms_row.
  ENDMETHOD.

  METHOD new_row.
    close_row( ).
    ms_row-look = cl_dd_area=>look( style     = sap_style
                                    color     = sap_color
                                    fontsize  = sap_fontsize
                                    fontstyle = sap_fontstyle
                                    emphasis  = sap_emphasis ).
  ENDMETHOD.

  METHOD all_rows.
* The current row counts as soon as something is in it.
    result = mt_rows.
    DATA(ls_saved) = ms_row.
    DATA(lv_filled) = xsdbool( ms_row-cells IS NOT INITIAL ).
    LOOP AT table_of_columns INTO DATA(lo_column).
      IF CAST cl_dd_area( lo_column )->mt_parts IS NOT INITIAL.
        lv_filled = abap_true.
      ENDIF.
    ENDLOOP.
    IF lv_filled = abap_true.
      take_columns( ).
      APPEND ms_row TO result.
    ENDIF.
    ms_row = ls_saved.
  ENDMETHOD.

  METHOD collect_elements.
    LOOP AT all_rows( ) INTO DATA(ls_row).
      LOOP AT ls_row-cells INTO DATA(ls_cell).
        APPEND LINES OF ls_cell-area->collect_elements( ) TO result.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD length.
    result = value.
    IF result IS NOT INITIAL AND result CO '0123456789'.
      result = result && `px`.
    ENDIF.
    result = zcl_gg_gui_runtime=>escape_html( result ).
  ENDMETHOD.

  METHOD render_html.
    DATA lv_columns TYPE string.
    DATA lv_heading TYPE string.
    DATA lv_number TYPE i.

    LOOP AT mt_columns INTO DATA(ls_column).
      lv_columns = lv_columns && |<col{ COND string( WHEN ls_column-width IS NOT INITIAL THEN | style="width:{ length( ls_column-width ) }"| ) }>|.
      lv_heading = lv_heading && |<th scope="col">{ zcl_gg_gui_runtime=>escape_html( ls_column-heading ) }</th>|.
    ENDLOOP.
    result = |<table class="gg-dd-table{ COND string( WHEN mv_border = '0' THEN ` gg-dd-borderless` ) }{ COND string( WHEN mv_transparent = abap_true THEN ` gg-dd-transparent` ) }"|
      && |{ COND string( WHEN mv_label IS NOT INITIAL THEN | aria-label="{ zcl_gg_gui_runtime=>escape_html( mv_label ) }"| ) }|
      && |{ COND string( WHEN mv_width IS NOT INITIAL THEN | style="width:{ length( mv_width ) }"| ) }><colgroup>{ lv_columns }</colgroup><tbody>|.
    IF mv_with_heading = abap_true AND table_of_columns IS NOT INITIAL.
      result = result && |<tr class="gg-dd-heading-row">{ lv_heading }</tr>|.
    ENDIF.
    LOOP AT all_rows( ) INTO DATA(ls_row).
      IF NOT line_exists( ls_row-cells[ heading = abap_true ] ).
        lv_number = lv_number + 1.
        IF line_exists( mt_row_looks[ lv_number ] ) AND mt_row_looks[ lv_number ]-look IS NOT INITIAL.
          ls_row-look = mt_row_looks[ lv_number ]-look.
        ENDIF.
      ENDIF.
      result = result && render_row( is_row     = ls_row
                                     iv_in_form = iv_in_form ).
    ENDLOOP.
    result = result && `</tbody></table>`.
  ENDMETHOD.

  METHOD render_row.
    DATA(lv_heading) = xsdbool( line_exists( is_row-cells[ heading = abap_true ] ) ).
    result = |<tr class="{ COND string( WHEN lv_heading = abap_true THEN `gg-dd-heading-row` ELSE `gg-dd-data-row` ) }"{ cl_dd_area=>look_html( is_row-look ) }>|.
    LOOP AT is_row-cells INTO DATA(ls_cell).
      DATA(ls_column) = VALUE #( mt_columns[ ls_cell-column ] OPTIONAL ).
      DATA(lv_spans) = COND string( WHEN ls_cell-span > 1 THEN | colspan="{ ls_cell-span }"| )
        && COND string( WHEN ls_cell-rows > 1 THEN | rowspan="{ ls_cell-rows }"| ).
      IF ls_cell-heading = abap_true.
        result = result && |<th scope="col"{ lv_spans }>{ ls_cell-area->render_html( iv_in_form ) }</th>|.
        CONTINUE.
      ENDIF.
* The look of the cell is the one of its column, unless its text has its own.
      IF ls_cell-look-color IS NOT INITIAL.
        ls_column-look-color = ls_cell-look-color.
      ENDIF.
      IF ls_column-color IS NOT INITIAL.
        lv_spans = lv_spans && | style="background-color:{ zcl_gg_gui_runtime=>escape_html( ls_column-color ) }"|.
      ENDIF.
      IF ls_column-class IS NOT INITIAL.
        lv_spans = lv_spans && | class="{ zcl_gg_gui_runtime=>escape_html( ls_column-class ) }"|.
      ENDIF.
      result = result && |<td{ lv_spans }{ cl_dd_area=>look_html( ls_column-look ) }>{ ls_cell-area->render_html( iv_in_form ) }</td>|.
    ENDLOOP.
    result = result && `</tr>`.
  ENDMETHOD.

ENDCLASS.

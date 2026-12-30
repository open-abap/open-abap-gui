CLASS cl_dd_table_area DEFINITION PUBLIC INHERITING FROM cl_dd_area
  GLOBAL FRIENDS cl_dd_area.
  PUBLIC SECTION.
* Fills a table cell by cell: every text, icon or link is the next cell.

    METHODS new_row
      IMPORTING
        sap_style     TYPE any OPTIONAL
        sap_color     TYPE any OPTIONAL
        sap_fontsize  TYPE any OPTIONAL
        sap_fontstyle TYPE any OPTIONAL
        sap_emphasis  TYPE any OPTIONAL.

    METHODS add_heading
      IMPORTING
        text TYPE clike.

* The next cell of the column COL_START_SPAN is as wide as NO_OF_COLS columns.
    METHODS span_columns
      IMPORTING
        col_start_span TYPE i
        no_of_cols     TYPE i.

* The next cell of the column is as high as NO_OF_ROWS rows.
    METHODS span_rows
      IMPORTING
        col_with_span TYPE i
        no_of_rows    TYPE i.

  PROTECTED SECTION.
    METHODS append_part REDEFINITION.

  PRIVATE SECTION.
    DATA mo_table TYPE REF TO cl_dd_table_element.
ENDCLASS.

CLASS cl_dd_table_area IMPLEMENTATION.
  METHOD append_part.
    mo_table->add_cell( is_part ).
  ENDMETHOD.

  METHOD add_heading.
    mo_table->add_cell( is_part    = VALUE #( html = escape_html( CONV string( text ) ) )
                        iv_heading = abap_true ).
  ENDMETHOD.

  METHOD new_row.
    mo_table->new_row( sap_style     = sap_style
                       sap_color     = sap_color
                       sap_fontsize  = sap_fontsize
                       sap_fontstyle = sap_fontstyle
                       sap_emphasis  = sap_emphasis ).
  ENDMETHOD.

  METHOD span_columns.
    mo_table->set_span( iv_column = col_start_span
                        iv_cols   = no_of_cols ).
  ENDMETHOD.

  METHOD span_rows.
    mo_table->set_span( iv_column = col_with_span
                        iv_rows   = no_of_rows ).
  ENDMETHOD.
ENDCLASS.

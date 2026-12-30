CLASS cl_salv_workbook DEFINITION PUBLIC.
* Writes the lines of a list as a file for a spreadsheet program. The first
* line holds the headings.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_cell,
             text   TYPE string,
             number TYPE abap_bool,
           END OF ty_cell.
    TYPES ty_cells TYPE STANDARD TABLE OF ty_cell WITH DEFAULT KEY.
    TYPES ty_lines TYPE STANDARD TABLE OF ty_cells WITH DEFAULT KEY.

* An Office Open XML workbook, a ZIP file.
    CLASS-METHODS xlsx
      IMPORTING
        it_lines      TYPE ty_lines
      RETURNING
        VALUE(result) TYPE xstring.

* An XML spreadsheet of Excel 2003.
    CLASS-METHODS excel_xml
      IMPORTING
        it_lines      TYPE ty_lines
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS utf8
      IMPORTING
        iv_text       TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

  PRIVATE SECTION.
    CONSTANTS c_declaration TYPE string VALUE `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>`.
    CONSTANTS c_formats TYPE string VALUE `http://schemas.openxmlformats.org/`.

    CLASS-METHODS sheet
      IMPORTING
        it_lines      TYPE ty_lines
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS xml_text
      IMPORTING
        iv_text       TYPE string
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS cl_salv_workbook IMPLEMENTATION.
  METHOD xlsx.
    DATA(lv_package) = c_formats && `package/2006/`.
    DATA(lv_office) = c_formats && `officeDocument/2006/`.
    DATA(lv_main) = c_formats && `spreadsheetml/2006/main`.
    DATA(lv_type) = `application/vnd.openxmlformats-officedocument.spreadsheetml.`.
    DATA(lo_zip) = NEW cl_abap_zip( ).
    lo_zip->add(
      name    = `[Content_Types].xml`
      content = utf8( |{ c_declaration }<Types xmlns="{ lv_package }content-types"><Default Extension="xml" ContentType="application/xml"/>|
        && `<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>`
        && |<Override PartName="/xl/workbook.xml" ContentType="{ lv_type }sheet.main+xml"/>|
        && |<Override PartName="/xl/styles.xml" ContentType="{ lv_type }styles+xml"/>|
        && |<Override PartName="/xl/worksheets/sheet1.xml" ContentType="{ lv_type }worksheet+xml"/></Types>| ) ).
    lo_zip->add(
      name    = `_rels/.rels`
      content = utf8( |{ c_declaration }<Relationships xmlns="{ lv_package }relationships">|
        && |<Relationship Id="rId1" Type="{ lv_office }relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>| ) ).
    lo_zip->add(
      name    = `xl/workbook.xml`
      content = utf8( |{ c_declaration }<workbook xmlns="{ lv_main }" xmlns:r="{ lv_office }relationships">|
        && `<sheets><sheet name="Sheet1" sheetId="1" r:id="rId1"/></sheets></workbook>` ) ).
    lo_zip->add(
      name    = `xl/_rels/workbook.xml.rels`
      content = utf8( |{ c_declaration }<Relationships xmlns="{ lv_package }relationships">|
        && |<Relationship Id="rId1" Type="{ lv_office }relationships/worksheet" Target="worksheets/sheet1.xml"/>|
        && |<Relationship Id="rId2" Type="{ lv_office }relationships/styles" Target="styles.xml"/></Relationships>| ) ).
* Style 1 is bold, for the headings.
    lo_zip->add(
      name    = `xl/styles.xml`
      content = utf8( |{ c_declaration }<styleSheet xmlns="{ lv_main }"><fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>|
        && `<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>`
        && `<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>`
        && `<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>`
        && `<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>`
        && `<cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>`
        && `<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs></styleSheet>` ) ).
    lo_zip->add(
      name    = `xl/worksheets/sheet1.xml`
      content = utf8( |{ c_declaration }<worksheet xmlns="{ lv_main }"><sheetData>{ sheet( it_lines ) }</sheetData></worksheet>| ) ).
    result = lo_zip->save( ).
  ENDMETHOD.

  METHOD sheet.
    LOOP AT it_lines INTO DATA(lt_cells).
      DATA(lv_style) = COND string( WHEN sy-tabix = 1 THEN ` s="1"` ).
      DATA(lv_row) = ``.
      LOOP AT lt_cells INTO DATA(ls_cell).
        lv_row = lv_row && COND string(
          WHEN ls_cell-number = abap_true
            THEN |<c{ lv_style }><v>{ condense( ls_cell-text ) }</v></c>|
          ELSE |<c{ lv_style } t="inlineStr"><is><t xml:space="preserve">{ xml_text( ls_cell-text ) }</t></is></c>| ).
      ENDLOOP.
      result = |{ result }<row>{ lv_row }</row>|.
    ENDLOOP.
  ENDMETHOD.

  METHOD excel_xml.
    DATA lv_rows TYPE string.

    LOOP AT it_lines INTO DATA(lt_cells).
      lv_rows = lv_rows && `<Row>`.
      LOOP AT lt_cells INTO DATA(ls_cell).
        lv_rows = lv_rows && COND string(
          WHEN ls_cell-number = abap_true
            THEN |<Cell><Data ss:Type="Number">{ condense( ls_cell-text ) }</Data></Cell>|
          ELSE |<Cell><Data ss:Type="String">{ xml_text( ls_cell-text ) }</Data></Cell>| ).
      ENDLOOP.
      lv_rows = lv_rows && `</Row>`.
    ENDLOOP.
    result = utf8( `<?xml version="1.0" encoding="UTF-8"?><?mso-application progid="Excel.Sheet"?>`
      && `<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">`
      && |<Worksheet ss:Name="Sheet1"><Table>{ lv_rows }</Table></Worksheet></Workbook>| ).
  ENDMETHOD.

  METHOD xml_text.
    result = escape( val    = iv_text
                     format = cl_abap_format=>e_xml_text ).
  ENDMETHOD.

  METHOD utf8.
    DATA(lo_converter) = cl_abap_conv_out_ce=>create( ).
    lo_converter->write( data = iv_text ).
    result = lo_converter->get_buffer( ).
  ENDMETHOD.
ENDCLASS.

CLASS cl_dd_area DEFINITION PUBLIC
  GLOBAL FRIENDS cl_dd_document cl_dd_form_area cl_dd_table_area cl_dd_table_element.
  PUBLIC SECTION.

    CONSTANTS col_background_level2 TYPE i VALUE 35.
    CONSTANTS col_textarea TYPE i VALUE 31.
    CONSTANTS col_tree_level1 TYPE i VALUE 60.
    CONSTANTS col_tree_level2 TYPE i VALUE 61.
    CONSTANTS col_tree_level3 TYPE i VALUE 62.
    CONSTANTS col_tree_level4 TYPE i VALUE 63.
    CONSTANTS cursor TYPE sdydo_attribute VALUE '<!%_CURSOR!>'.
    CONSTANTS emphasis TYPE sdydo_attribute VALUE 'EMPHASIS'.
    CONSTANTS heading TYPE sdydo_attribute VALUE 'HEADING'.
    CONSTANTS key TYPE sdydo_attribute VALUE 'KEY'.
    CONSTANTS large TYPE sdydo_attribute VALUE 'LARGE'.
    CONSTANTS list_background TYPE sdydo_attribute VALUE 'LIST_BACKGROUND'.
    CONSTANTS list_background_int TYPE sdydo_attribute VALUE 'LIST_BACKGROUND_INT'.
    CONSTANTS list_group TYPE sdydo_attribute VALUE 'LIST_GROUP'.
    CONSTANTS list_heading TYPE sdydo_attribute VALUE 'LIST_HEADING'.
    CONSTANTS list_heading_int TYPE sdydo_attribute VALUE 'LIST_HEADING_INT'.
    CONSTANTS list_heading_inv TYPE sdydo_attribute VALUE 'LIST_HEADING_INV'.
    CONSTANTS list_key TYPE sdydo_attribute VALUE 'LIST_KEY'.
    CONSTANTS list_negative TYPE sdydo_attribute VALUE 'LIST_NEGATIVE'.
    CONSTANTS list_negative_int TYPE sdydo_attribute VALUE 'LIST_NEGATIVE_INT'.
    CONSTANTS list_negative_inv TYPE sdydo_attribute VALUE 'LIST_NEGATIVE_INV'.
    CONSTANTS list_normal TYPE sdydo_attribute VALUE 'LIST_NORMAL'.
    CONSTANTS list_normal_int TYPE sdydo_attribute VALUE 'LIST_NORMAL_INT'.
    CONSTANTS list_positive TYPE sdydo_attribute VALUE 'LIST_POSITIVE'.
    CONSTANTS list_positive_int TYPE sdydo_attribute VALUE 'LIST_POSITIVE_INT'.
    CONSTANTS list_total_int TYPE sdydo_attribute VALUE 'LIST_TOTAL_INT'.
    CONSTANTS medium TYPE sdydo_attribute VALUE 'MEDIUM'.
    CONSTANTS sans_serif TYPE sdydo_attribute VALUE 'SANS_SERIF'.
    CONSTANTS serif TYPE sdydo_attribute VALUE 'SERIF'.
    CONSTANTS small TYPE sdydo_attribute VALUE 'SMALL'.
    CONSTANTS standard TYPE sdydo_attribute VALUE 'STANDARD'.
    CONSTANTS strong TYPE sdydo_attribute VALUE 'STRONG'.
    CONSTANTS success TYPE sdydo_attribute VALUE 'SUCCESS'.
    CONSTANTS table_heading TYPE sdydo_attribute VALUE 'TABLE_HEADING'.
    CONSTANTS warning TYPE sdydo_attribute VALUE 'WARNING'.
    CONSTANTS list_group_int TYPE sdydo_attribute VALUE 'LIST_GROUP_INT'.
    CONSTANTS extra_large TYPE sdydo_attribute VALUE 'EXTRA_LARGE'.
    CONSTANTS list_background_inv TYPE sdydo_attribute VALUE 'LIST_BACKGROUND_INV'.
    CONSTANTS list_group_inv TYPE sdydo_attribute VALUE 'LIST_GROUP_INV'.
    CONSTANTS list_key_int TYPE sdydo_attribute VALUE 'LIST_KEY_INT'.
    CONSTANTS list_key_inv TYPE sdydo_attribute VALUE 'LIST_KEY_INV'.
    CONSTANTS list_normal_inv TYPE sdydo_attribute VALUE 'LIST_NORMAL_INV'.
    CONSTANTS list_positive_inv TYPE sdydo_attribute VALUE 'LIST_POSITIVE_INV'.
    CONSTANTS list_total TYPE sdydo_attribute VALUE 'LIST_TOTAL'.
    CONSTANTS list_total_inv TYPE sdydo_attribute VALUE 'LIST_TOTAL_INV'.

    DATA html_table TYPE sdydo_html_table.
    CLASS-DATA act_gui_properties TYPE sdydo_act_gui_properties.

* Ends the line; REPEAT adds that many blank lines.
    METHODS new_line
      IMPORTING
        repeat TYPE i OPTIONAL.

    METHODS html_insert
      IMPORTING
        contents TYPE string
      CHANGING
        position TYPE i.

    METHODS add_table
      IMPORTING
        no_of_columns               TYPE i
        with_heading                TYPE sdydo_flag OPTIONAL
        cell_background_transparent TYPE sdydo_flag DEFAULT 'X'
        border                      TYPE sdydo_value DEFAULT '1'
        width                       TYPE sdydo_value OPTIONAL
        with_a11y_marks             TYPE sdydo_flag OPTIONAL
        a11y_label                  TYPE string OPTIONAL
      EXPORTING
        table                       TYPE REF TO cl_dd_table_element
        tablearea                   TYPE REF TO cl_dd_table_area
      EXCEPTIONS
        table_already_used.

    METHODS add_icon
      IMPORTING
        sap_icon         TYPE any
        sap_size         TYPE any OPTIONAL
        sap_style        TYPE any OPTIONAL
        sap_color        TYPE any OPTIONAL
        alternative_text TYPE string OPTIONAL
        tabindex         TYPE i OPTIONAL.

    METHODS add_picture
      IMPORTING
        picture_id       TYPE sdydo_key
        width            TYPE any OPTIONAL
        alternative_text TYPE string OPTIONAL
        tabindex         TYPE i OPTIONAL.

    METHODS underline.

* A link goes to its URL or to a position of the document; without either it
* raises its event CLICKED. DESTINATION_IN_DOC_POS names the position.
    METHODS add_link
      IMPORTING
        name                   TYPE sdydo_element_name OPTIONAL
        url                    TYPE clike OPTIONAL
        tooltip                TYPE string OPTIONAL
        text                   TYPE sdydo_text_element OPTIONAL
        destination_in_doc_set TYPE string OPTIONAL
        destination_in_doc_pos TYPE string OPTIONAL
        tabindex               TYPE i OPTIONAL
        hotkey                 TYPE sdydo_c1 OPTIONAL
      EXPORTING
        link                   TYPE REF TO cl_dd_link_element.

    METHODS add_form
      EXPORTING
        formarea         TYPE REF TO cl_dd_form_area
        main_url         TYPE string
        alv_offline_info TYPE string.

* Everything between START and END is in one line.
    METHODS line_with_layout
      IMPORTING
        start            TYPE abap_bool OPTIONAL
        end              TYPE abap_bool OPTIONAL
        no_leading_break TYPE abap_bool DEFAULT abap_false.

    METHODS no_linebreak
      IMPORTING
        start TYPE sdydo_flag OPTIONAL
        end   TYPE sdydo_flag OPTIONAL.

* WIDTH is in characters.
    METHODS add_gap
      IMPORTING
        width      TYPE i OPTIONAL
        width_like TYPE any OPTIONAL.

* The lines of TEXT_TABLE are continuous text, unless FIX_LINES is set.
    METHODS add_text
      IMPORTING
        text          TYPE sdydo_text_element OPTIONAL
        text_table    TYPE sdydo_text_table OPTIONAL
        fix_lines     TYPE sdydo_flag OPTIONAL
        sap_style     TYPE sdydo_attribute OPTIONAL
        sap_color     TYPE sdydo_attribute OPTIONAL
        sap_fontsize  TYPE sdydo_attribute OPTIONAL
        sap_fontstyle TYPE sdydo_attribute OPTIONAL
        sap_emphasis  TYPE sdydo_attribute OPTIONAL
        style_class   TYPE sdydo_attribute OPTIONAL
        a11y_tooltip  TYPE string OPTIONAL
      CHANGING
        document      TYPE REF TO cl_dd_document OPTIONAL.

    METHODS add_text_as_heading
      IMPORTING
        text          TYPE sdydo_text_element
        sap_color     TYPE sdydo_attribute OPTIONAL
        sap_fontstyle TYPE sdydo_attribute OPTIONAL
        heading_level TYPE i DEFAULT 3
        a11y_tooltip  TYPE string OPTIONAL
      CHANGING
        document      TYPE REF TO cl_dd_document OPTIONAL.

  PROTECTED SECTION.
* The attributes of a text, a row, a column or a cell.
    TYPES: BEGIN OF ty_look,
             style     TYPE string,
             color     TYPE string,
             fontsize  TYPE string,
             fontstyle TYPE string,
             emphasis  TYPE string,
             align     TYPE string,
             valign    TYPE string,
           END OF ty_look.
* The content in its order: either HTML or something with a content of its
* own. The HTML of those is made when the document is merged, so that changes
* after they were added still count.
    TYPES: BEGIN OF ty_part,
             html    TYPE string,
             area    TYPE REF TO cl_dd_area,
             table   TYPE REF TO cl_dd_table_element,
             element TYPE REF TO cl_dd_element,
             look    TYPE ty_look,
           END OF ty_part.
    TYPES ty_parts TYPE STANDARD TABLE OF ty_part WITH DEFAULT KEY.
    TYPES ty_elements TYPE STANDARD TABLE OF REF TO cl_dd_element WITH DEFAULT KEY.

    DATA mt_parts TYPE ty_parts.
* A split area: what is added after the split is left of the right area.
    DATA mo_right_area TYPE REF TO cl_dd_area.
    DATA mv_split_after TYPE i.
    DATA mv_split_percent TYPE i.

    METHODS append_part
      IMPORTING
        is_part TYPE ty_part.

    METHODS append_html
      IMPORTING
        iv_html TYPE string.

    METHODS clear_parts.

    METHODS render_html
      IMPORTING
        iv_in_form    TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    METHODS collect_elements
      RETURNING
        VALUE(result) TYPE ty_elements.

* The attributes in upper case, as data attributes the styles refer to.
    CLASS-METHODS look
      IMPORTING
        style         TYPE any OPTIONAL
        color         TYPE any OPTIONAL
        fontsize      TYPE any OPTIONAL
        fontstyle     TYPE any OPTIONAL
        emphasis      TYPE any OPTIONAL
        align         TYPE any OPTIONAL
        valign        TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_look.

    CLASS-METHODS look_html
      IMPORTING
        is_look       TYPE ty_look
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS attribute
      IMPORTING
        name          TYPE string
        value         TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS escape_html
      IMPORTING
        value         TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS render_icon_html
      IMPORTING
        sap_icon         TYPE any
        alternative_text TYPE string OPTIONAL
        size             TYPE string OPTIONAL
      RETURNING
        VALUE(result)    TYPE string.

ENDCLASS.

CLASS cl_dd_area IMPLEMENTATION.
  METHOD append_part.
    APPEND is_part TO mt_parts.
  ENDMETHOD.

  METHOD append_html.
    append_part( VALUE #( html = iv_html ) ).
  ENDMETHOD.

  METHOD clear_parts.
    CLEAR: mt_parts, mo_right_area, mv_split_after, mv_split_percent.
  ENDMETHOD.

  METHOD render_html.
    LOOP AT mt_parts INTO DATA(ls_part).
      IF mo_right_area IS BOUND AND sy-tabix = mv_split_after + 1.
        result = result && |<div class="gg-dd-split" style="grid-template-columns:minmax(0,{ mv_split_percent }fr) minmax(0,{ 100 - mv_split_percent }fr)"><div class="gg-dd-main">|.
      ENDIF.
      IF ls_part-area IS BOUND.
        result = result && ls_part-area->render_html( iv_in_form ).
      ELSEIF ls_part-table IS BOUND.
        result = result && ls_part-table->render_html( iv_in_form ).
      ELSEIF ls_part-element IS BOUND.
        result = result && ls_part-element->render_html( iv_in_form ).
      ELSE.
        result = result && ls_part-html.
      ENDIF.
    ENDLOOP.
    IF mo_right_area IS NOT BOUND.
      RETURN.
    ENDIF.
    IF lines( mt_parts ) <= mv_split_after.
      result = result && |<div class="gg-dd-split" style="grid-template-columns:minmax(0,{ mv_split_percent }fr) minmax(0,{ 100 - mv_split_percent }fr)"><div class="gg-dd-main">|.
    ENDIF.
    result = result && |</div><aside class="gg-dd-right-area">{ mo_right_area->render_html( iv_in_form ) }</aside></div>|.
  ENDMETHOD.

  METHOD collect_elements.
    LOOP AT mt_parts INTO DATA(ls_part).
      IF ls_part-area IS BOUND.
        APPEND LINES OF ls_part-area->collect_elements( ) TO result.
      ELSEIF ls_part-table IS BOUND.
        APPEND LINES OF ls_part-table->collect_elements( ) TO result.
      ELSEIF ls_part-element IS BOUND.
        APPEND ls_part-element TO result.
      ENDIF.
    ENDLOOP.
    IF mo_right_area IS BOUND.
      APPEND LINES OF mo_right_area->collect_elements( ) TO result.
    ENDIF.
  ENDMETHOD.

  METHOD new_line.
    DATA lv_html TYPE string.

    DO 1 + nmax( val1 = 0
                 val2 = repeat ) TIMES.
      lv_html = lv_html && `<br>`.
    ENDDO.
    append_html( lv_html ).
  ENDMETHOD.

  METHOD add_table.
    table = NEW cl_dd_table_element( ).
    table->mv_column_count = no_of_columns.
    table->mv_with_heading = xsdbool( with_heading IS NOT INITIAL ).
    table->mv_transparent = xsdbool( cell_background_transparent IS NOT INITIAL ).
    table->mv_border = condense( CONV string( border ) ).
    table->mv_width = condense( CONV string( width ) ).
    table->mv_label = a11y_label.
    tablearea = NEW cl_dd_table_area( ).
    tablearea->mo_table = table.
    append_part( VALUE #( table = table ) ).
  ENDMETHOD.

  METHOD add_gap.
* A character is about five pixels wide.
    DATA(lv_width) = COND i( WHEN width IS SUPPLIED THEN width * 5 ELSE strlen( CONV string( width_like ) ) * 7 ).
    append_html( |<span class="gg-dd-gap" style="display:inline-block;width:{ lv_width }px" aria-hidden="true"></span>| ).
  ENDMETHOD.

  METHOD line_with_layout.
    IF start = abap_true.
      append_html( COND string( WHEN no_leading_break = abap_false THEN `<br>` ) && `<div class="gg-dd-layout">` ).
    ENDIF.
    IF end = abap_true.
      append_html( `</div>` ).
    ENDIF.
  ENDMETHOD.

  METHOD no_linebreak.
    IF start = abap_true.
      append_html( `<span class="gg-dd-nobreak">` ).
    ENDIF.
    IF end = abap_true.
      append_html( `</span>` ).
    ENDIF.
  ENDMETHOD.

  METHOD add_form.
    formarea = NEW cl_dd_form_area( ).
    CLEAR main_url.
    alv_offline_info = 'Dynamic document form controls are handled in the browser session.'.
    append_part( VALUE #( area = formarea ) ).
  ENDMETHOD.

  METHOD add_link.
    link = NEW cl_dd_link_element( ).
    link->name = name.
    link->url = url.
    link->text = text.
    link->tooltip = tooltip.
    link->target = destination_in_doc_set.
    link->position = destination_in_doc_pos.
    link->tabindex = tabindex.
    link->hotkey = hotkey.
    append_part( VALUE #( element = link ) ).
  ENDMETHOD.

  METHOD underline.
    append_html( `<hr class="gg-dd-underline" aria-hidden="true">` ).
  ENDMETHOD.

  METHOD add_icon.
    append_part( VALUE #( html = render_icon_html( sap_icon         = sap_icon
                                                   alternative_text = alternative_text
                                                   size             = CONV #( sap_size ) )
                          look = look( style = sap_style
                                       color = sap_color ) ) ).
  ENDMETHOD.

  METHOD add_picture.
* Pictures of the web repository are not here; the alternative text stands in.
    DATA(lv_attributes) = COND string( WHEN picture_id CA '/:' THEN attribute( name  = `src`
                                                                               value = picture_id ) )
      && attribute( name  = `width`
                    value = width )
      && attribute( name  = `tabindex`
                    value = tabindex ).
    append_html( |<img class="gg-dd-picture"{ lv_attributes } alt="{ escape_html( alternative_text ) }">| ).
  ENDMETHOD.

  METHOD html_insert.
    append_html( contents ).
    position = strlen( render_html( ) ).
  ENDMETHOD.

  METHOD add_text.
* DOCUMENT needs no action: the document takes the texts of its areas when it
* is displayed.
    DATA lv_text TYPE string.

    IF text_table IS SUPPLIED.
      LOOP AT text_table INTO DATA(lv_line).
        IF fix_lines IS NOT INITIAL AND sy-tabix > 1.
          lv_text = lv_text && `<br>`.
        ENDIF.
        lv_text = lv_text && escape_html( CONV string( lv_line ) ).
      ENDLOOP.
    ELSE.
      lv_text = escape_html( CONV string( text ) ).
    ENDIF.
    DATA(ls_look) = look( style     = sap_style
                          color     = sap_color
                          fontsize  = sap_fontsize
                          fontstyle = sap_fontstyle
                          emphasis  = sap_emphasis ).
    DATA(lv_attributes) = look_html( ls_look ) && attribute( name  = `title`
                                                             value = a11y_tooltip ).
    DATA(lv_class) = condense( |gg-dd-text { escape_html( CONV string( style_class ) ) }| ).
    append_part( VALUE #( html = |<span class="{ lv_class }"{ lv_attributes }>{ lv_text }</span>|
                          look = ls_look ) ).
  ENDMETHOD.

  METHOD add_text_as_heading.
    DATA(lv_level) = COND i( WHEN heading_level BETWEEN 1 AND 6 THEN heading_level ELSE 3 ).
    DATA(lv_attributes) = look_html( look( color     = sap_color
                                           fontstyle = sap_fontstyle ) )
      && attribute( name  = `title`
                    value = a11y_tooltip ).
    append_html( |<h{ lv_level } class="gg-dd-heading"{ lv_attributes }>{ escape_html( CONV string( text ) ) }</h{ lv_level }>| ).
  ENDMETHOD.

  METHOD escape_html.
    result = zcl_gg_gui_runtime=>escape_html( value ).
  ENDMETHOD.

  METHOD attribute.
    DATA(lv_value) = condense( CONV string( value ) ).
    IF lv_value IS NOT INITIAL AND lv_value <> '0'.
      result = | { name }="{ escape_html( lv_value ) }"|.
    ENDIF.
  ENDMETHOD.

  METHOD look.
    result-style = to_upper( condense( CONV string( style ) ) ).
    result-color = to_upper( condense( CONV string( color ) ) ).
    result-fontsize = to_upper( condense( CONV string( fontsize ) ) ).
    result-fontstyle = to_upper( condense( CONV string( fontstyle ) ) ).
    result-emphasis = to_upper( condense( CONV string( emphasis ) ) ).
    result-align = to_upper( condense( CONV string( align ) ) ).
    result-valign = to_upper( condense( CONV string( valign ) ) ).
  ENDMETHOD.

  METHOD look_html.
    result = attribute( name  = `data-gg-style`
                        value = is_look-style )
      && attribute( name  = `data-gg-color`
                    value = is_look-color )
      && attribute( name  = `data-gg-fontsize`
                    value = is_look-fontsize )
      && attribute( name  = `data-gg-fontstyle`
                    value = is_look-fontstyle )
      && attribute( name  = `data-gg-emphasis`
                    value = is_look-emphasis )
      && attribute( name  = `data-gg-align`
                    value = is_look-align )
      && attribute( name  = `data-gg-valign`
                    value = is_look-valign ).
  ENDMETHOD.

  METHOD render_icon_html.
    DATA(lv_name) = condense( CONV string( sap_icon ) ).
    DATA(lv_label) = alternative_text.
    IF lv_label IS INITIAL.
      lv_label = zcl_gg_host_icons=>resolve( lv_name )-label.
    ENDIF.
    IF lv_label IS INITIAL.
      lv_label = lv_name.
    ENDIF.
    DATA(lv_size) = attribute( name  = `data-gg-size`
                               value = to_upper( size ) ).
    result = |<span class="gg-dd-icon" role="img" aria-label="{ escape_html( lv_label ) }" title="{ escape_html( lv_label ) }" data-icon="{ escape_html( lv_name ) }"{ lv_size }>|
      && |{ zcl_gg_host_icons=>icon( iv_name = lv_name ) }</span>|.
  ENDMETHOD.

ENDCLASS.

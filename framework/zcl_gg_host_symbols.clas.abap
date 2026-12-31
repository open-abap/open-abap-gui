CLASS zcl_gg_host_symbols DEFINITION PUBLIC FINAL CREATE PUBLIC.
* The symbols of WRITE ... AS SYMBOL. A program writes a character; type group
* SYM names the characters, and each name has a glyph of the browser's font.

  PUBLIC SECTION.
    "! The name of a symbol by its character, initial when unknown. Of the
    "! characters only the one an SAP system was seen to draw is listed.
    CLASS-METHODS name_of
      IMPORTING
        iv_code        TYPE string
      RETURNING
        VALUE(rv_name) TYPE string.

    "! The symbol as HTML, initial when the name has no glyph.
    CLASS-METHODS render
      IMPORTING
        iv_name        TYPE string
        iv_label       TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

  PRIVATE SECTION.
    CLASS-METHODS code_point
      IMPORTING
        iv_name         TYPE string
      RETURNING
        VALUE(rv_point) TYPE string.
ENDCLASS.

CLASS zcl_gg_host_symbols IMPLEMENTATION.

  METHOD name_of.
    rv_name = SWITCH #( iv_code WHEN `!` THEN `SYM_PLUS_BOX` ).
  ENDMETHOD.

  METHOD render.
    DATA(lv_point) = code_point( iv_name ).
    IF lv_point IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_label) = iv_label.
    IF lv_label IS INITIAL.
      lv_label = to_lower( substring( val = iv_name
                                      off = 4 ) ).
      REPLACE ALL OCCURRENCES OF '_' IN lv_label WITH ` `.
    ENDIF.
    rv_html = |<span class="gg-symbol" role="img" aria-label="{ zcl_gg_host_html=>escape_attribute( lv_label ) }">&#x{ lv_point };</span>|.
  ENDMETHOD.

  METHOD code_point.
    rv_point = SWITCH #( iv_name
      WHEN `SYM_PLUS_BOX` THEN `229E`
      WHEN `SYM_MINUS_BOX` THEN `229F`
      WHEN `SYM_PLUS_CIRCLE` THEN `2295`
      WHEN `SYM_MINUS_CIRCLE` THEN `2296`
      WHEN `SYM_SQUARE` THEN `25A1`
      WHEN `SYM_FILLED_SQUARE` THEN `25A0`
      WHEN `SYM_HALF_FILLED_SQUARE` THEN `25E7`
      WHEN `SYM_CIRCLE` THEN `25CB`
      WHEN `SYM_FILLED_CIRCLE` THEN `25CF`
      WHEN `SYM_HALF_FILLED_CIRCLE` THEN `25D0`
      WHEN `SYM_DIAMOND` THEN `25C7`
      WHEN `SYM_FILLED_DIAMOND` THEN `25C6`
      WHEN `SYM_BOLD_X` THEN `2716`
      WHEN `SYM_BOLD_MINUS` THEN `2796`
      WHEN `SYM_BOLD_PLUS` THEN `271A`
      WHEN `SYM_NOTE` THEN `266A`
      WHEN `SYM_LEFT_TRIANGLE` THEN `25C0`
      WHEN `SYM_RIGHT_TRIANGLE` THEN `25B6`
      WHEN `SYM_UP_TRIANGLE` THEN `25B2`
      WHEN `SYM_DOWN_TRIANGLE` THEN `25BC`
      WHEN `SYM_LEFT_HAND` THEN `261C`
      WHEN `SYM_RIGHT_HAND` THEN `261E`
      WHEN `SYM_LEFT_ARROW` THEN `2190`
      WHEN `SYM_RIGHT_ARROW` THEN `2192`
      WHEN `SYM_UP_ARROW` THEN `2191`
      WHEN `SYM_DOWN_ARROW` THEN `2193`
      WHEN `SYM_CHECK_MARK` THEN `2713`
      WHEN `SYM_PENCIL` THEN `270E`
      WHEN `SYM_PHONE` THEN `260E`
      WHEN `SYM_ASTERISK` THEN `2731` ).
  ENDMETHOD.

ENDCLASS.

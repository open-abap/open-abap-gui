INTERFACE zif_gg_list_writer_v1 PUBLIC.

* Command sink for classic list output. Calls are processed in order, like
* their WRITE, FORMAT and list-layout statement counterparts.

  METHODS write_field
    IMPORTING
      is_field TYPE zif_gg_list_proc_types_v1=>ty_write_field.

  METHODS format_value
    IMPORTING
      iv_value       TYPE any
      iv_date_mask   TYPE string DEFAULT 'USER'
    RETURNING
      VALUE(rv_text) TYPE string.

  METHODS write_checkbox
    IMPORTING
      is_checkbox TYPE zif_gg_list_proc_types_v1=>ty_write_checkbox.

  METHODS write_icon
    IMPORTING
      is_icon TYPE zif_gg_list_proc_types_v1=>ty_write_icon.

  METHODS write_symbol
    IMPORTING
      is_symbol TYPE zif_gg_list_proc_types_v1=>ty_write_symbol.

  "! HIDE after anything but the WRITE it belongs to: stores the fields for the
  "! current line of the list.
  METHODS hide
    IMPORTING
      it_fields TYPE zif_gg_list_proc_types_v1=>ty_hidden_fields.

  METHODS new_line.

  METHODS skip
    IMPORTING
      iv_lines TYPE i DEFAULT 1.

  METHODS uline
    IMPORTING
      is_uline TYPE zif_gg_list_proc_types_v1=>ty_uline.

  METHODS set_position
    IMPORTING
      iv_position TYPE i.

  METHODS reserve
    IMPORTING
      iv_lines TYPE i.

  METHODS set_blank_lines
    IMPORTING
      iv_enabled TYPE abap_bool.

  METHODS new_page
    IMPORTING
      is_new_page TYPE zif_gg_list_proc_types_v1=>ty_new_page.

  METHODS scroll_to_first_page.

  METHODS scroll_to_last_page.

  METHODS set_format
    IMPORTING
      is_format TYPE zif_gg_list_proc_types_v1=>ty_format.

  METHODS reset_format.

  METHODS get_format
    RETURNING
      VALUE(rs_format) TYPE zif_gg_list_proc_types_v1=>ty_format.

ENDINTERFACE.

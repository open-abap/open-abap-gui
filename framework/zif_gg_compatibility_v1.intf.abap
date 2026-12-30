INTERFACE zif_gg_compatibility_v1 PUBLIC.

* Typed compatibility boundary for classic GUI function modules. The
* converter maps only the finite, known families below. Unknown function
* modules remain conversion diagnostics instead of being dispatched by name.

  TYPES ty_answer TYPE c LENGTH 1.

  TYPES: BEGIN OF ty_popup_confirm_request,
           titlebar              TYPE string,
           text_question         TYPE string,
           text_button_1         TYPE string,
           icon_button_1         TYPE string,
           text_button_2         TYPE string,
           icon_button_2         TYPE string,
           default_button        TYPE ty_answer,
           display_cancel_button TYPE abap_bool,
           start_column          TYPE i,
           start_row             TYPE i,
         END OF ty_popup_confirm_request.

  TYPES: BEGIN OF ty_popup_inform_request,
           title TYPE string,
           text1 TYPE string,
           text2 TYPE string,
           text3 TYPE string,
           text4 TYPE string,
         END OF ty_popup_inform_request.

  TYPES: BEGIN OF ty_popup_help_value,
           key  TYPE string,
           text TYPE string,
         END OF ty_popup_help_value.
  TYPES ty_popup_help_values TYPE STANDARD TABLE OF ty_popup_help_value WITH DEFAULT KEY.

  TYPES: BEGIN OF ty_popup_field,
           name        TYPE string,
           text        TYPE string,
           value       TYPE string,
           help_values TYPE ty_popup_help_values,
         END OF ty_popup_field.
  TYPES ty_popup_fields TYPE STANDARD TABLE OF ty_popup_field WITH DEFAULT KEY.

  TYPES: BEGIN OF ty_popup_button,
           value      TYPE string,
           text       TYPE string,
           is_default TYPE abap_bool,
         END OF ty_popup_button.
  TYPES ty_popup_buttons TYPE STANDARD TABLE OF ty_popup_button WITH DEFAULT KEY.

  TYPES: BEGIN OF ty_popup,
           kind         TYPE string,
           title        TYPE string,
           text_lines   TYPE STANDARD TABLE OF string WITH DEFAULT KEY,
           fields       TYPE ty_popup_fields,
           table_values TYPE STANDARD TABLE OF string WITH DEFAULT KEY,
           buttons      TYPE ty_popup_buttons,
           start_column TYPE i,
           start_row    TYPE i,
         END OF ty_popup.

  TYPES: BEGIN OF ty_popup_values_request,
           title          TYPE string,
           no_value_check TYPE abap_bool,
           start_column   TYPE i,
           start_row      TYPE i,
         END OF ty_popup_values_request.

  TYPES: BEGIN OF ty_popup_table_request,
           title        TYPE string,
           start_column TYPE i,
           start_row    TYPE i,
           end_column   TYPE i,
           end_row      TYPE i,
         END OF ty_popup_table_request.

  TYPES: BEGIN OF ty_month_request,
           actual_month TYPE string,
           language     TYPE string,
           start_column TYPE i,
           start_row    TYPE i,
         END OF ty_month_request.

  TYPES: BEGIN OF ty_f4_request,
           retfield    TYPE string,
           dynpprog    TYPE string,
           dynpnr      TYPE string,
           dynprofield TYPE string,
           value_org   TYPE string,
         END OF ty_f4_request.

  TYPES: BEGIN OF ty_alv_request,
           callback_program       TYPE string,
           callback_pf_status_set TYPE string,
           callback_user_command  TYPE string,
           callback_top_of_page   TYPE string,
           callback_html_top      TYPE string,
           callback_html_end      TYPE string,
           grid_title             TYPE string,
           tabname_header         TYPE string,
           tabname_item           TYPE string,
           list_type              TYPE i,
           title                  TYPE string,
           save                   TYPE string,
         END OF ty_alv_request.

  TYPES: BEGIN OF ty_dynamic_selection_request,
           kind         TYPE string,
           selection_id TYPE string,
           title        TYPE string,
           as_window    TYPE abap_bool,
           start_row    TYPE i,
           start_column TYPE i,
           tree_visible TYPE abap_bool,
         END OF ty_dynamic_selection_request.

  TYPES: BEGIN OF ty_dynamic_selection_field,
           table_name TYPE string,
           name       TYPE string,
           text       TYPE string,
           active     TYPE abap_bool,
           sign       TYPE string,
           option     TYPE string,
           low        TYPE string,
           high       TYPE string,
         END OF ty_dynamic_selection_field.
  TYPES ty_dynamic_selection_fields TYPE STANDARD TABLE OF ty_dynamic_selection_field WITH EMPTY KEY.

  TYPES: BEGIN OF ty_dynamic_selection,
           open          TYPE abap_bool,
           as_window     TYPE abap_bool,
           selection_id  TYPE string,
           title         TYPE string,
           active_fields TYPE i,
           fields        TYPE ty_dynamic_selection_fields,
         END OF ty_dynamic_selection.

  TYPES: BEGIN OF ty_variant_request,
           report  TYPE string,
           variant TYPE string,
           title   TYPE string,
         END OF ty_variant_request.
* A default key, as a program's TABLE OF rsparams has, so the program's
* table is passed as is.
  TYPES ty_variant_parameters TYPE STANDARD TABLE OF rsparams WITH DEFAULT KEY.

  TYPES: BEGIN OF ty_frontend_url_request,
           type     TYPE string,
           subtype  TYPE string,
           size     TYPE i,
           lifetime TYPE string,
         END OF ty_frontend_url_request.

  METHODS popup_to_confirm
    IMPORTING is_request       TYPE ty_popup_confirm_request
    RETURNING VALUE(rv_answer) TYPE ty_answer.

  METHODS popup_to_inform
    IMPORTING is_request TYPE ty_popup_inform_request.

* The results are generic, like the function modules' parameters, so a
* program's variable of any type takes them: popup_get_values sets a
* ty_answer, popup_with_table_display the number of the chosen line.
  METHODS popup_get_values
    IMPORTING is_request    TYPE ty_popup_values_request
    EXPORTING ev_returncode TYPE any
    CHANGING  ct_fields     TYPE STANDARD TABLE.

  METHODS popup_with_table_display
    IMPORTING is_request TYPE ty_popup_table_request
    EXPORTING ev_choice  TYPE any
    CHANGING  ct_values  TYPE STANDARD TABLE.

  METHODS popup_to_select_month
    IMPORTING is_request        TYPE ty_month_request
    CHANGING  cv_return_code    TYPE any OPTIONAL
              cv_selected_month TYPE any OPTIONAL.

  METHODS f4_table_value_request
    IMPORTING is_request    TYPE ty_f4_request
    CHANGING  ct_value_tab  TYPE STANDARD TABLE
              ct_return_tab TYPE STANDARD TABLE OPTIONAL.

* What the user answered to one popup.
  TYPES: BEGIN OF ty_popup_answer,
           action TYPE string,
           values TYPE zif_gg_dynpro_types_v1=>ty_values,
         END OF ty_popup_answer.
  TYPES ty_popup_answers TYPE STANDARD TABLE OF ty_popup_answer WITH EMPTY KEY.

* A step that calls several popups runs again after each answer; the earlier
* answers go to the popups before the one just answered.
  METHODS set_popup_request
    IMPORTING iv_action  TYPE string
              it_values  TYPE zif_gg_dynpro_types_v1=>ty_values
              it_earlier TYPE ty_popup_answers OPTIONAL.

  METHODS get_popup
    RETURNING VALUE(rs_popup) TYPE ty_popup.

  METHODS get_value_help_values
    RETURNING VALUE(rt_values) TYPE zif_gg_dynpro_types_v1=>ty_values.

  METHODS clear_value_help_values.

  METHODS set_selection_list_values
    IMPORTING iv_id     TYPE string
              it_values TYPE vrm_values.

  METHODS refresh_selection_list_values.

  METHODS alv_fieldcatalog_merge
    IMPORTING is_request  TYPE ty_alv_request
    CHANGING  ct_fieldcat TYPE STANDARD TABLE OPTIONAL.

* The SLIS and the LVC description of the list are alternatives.
  METHODS alv_display
    IMPORTING is_request      TYPE ty_alv_request
              is_layout       TYPE slis_layout_alv OPTIONAL
              it_fieldcat     TYPE slis_t_fieldcat_alv OPTIONAL
              it_sort         TYPE slis_t_sortinfo_alv OPTIONAL
              is_layout_lvc   TYPE lvc_s_layo OPTIONAL
              it_fieldcat_lvc TYPE lvc_t_fcat OPTIONAL
              it_sort_lvc     TYPE lvc_t_sort OPTIONAL
              it_excluding    TYPE slis_t_extab OPTIONAL
              is_variant      TYPE disvariant OPTIONAL
              it_events       TYPE slis_t_event OPTIONAL
              io_callback     TYPE REF TO zif_gg_alv_callback_v1 OPTIONAL
              io_session      TYPE REF TO zif_gg_session_v1 OPTIONAL
    CHANGING  ct_outtab       TYPE STANDARD TABLE OPTIONAL.

  METHODS alv_display_hierseq
    IMPORTING is_request TYPE ty_alv_request
    CHANGING  ct_header  TYPE STANDARD TABLE
              ct_item    TYPE STANDARD TABLE.

  METHODS alv_block_init
    IMPORTING is_request TYPE ty_alv_request.

  METHODS alv_block_append
    IMPORTING is_request TYPE ty_alv_request
    CHANGING  ct_outtab  TYPE STANDARD TABLE OPTIONAL.

  METHODS alv_block_display
    IMPORTING is_request TYPE ty_alv_request.

  METHODS alv_popup_to_select
    IMPORTING is_request  TYPE ty_alv_request
    CHANGING  ct_outtab   TYPE STANDARD TABLE OPTIONAL
              cs_selfield TYPE any OPTIONAL
              cv_exit     TYPE any OPTIONAL.

  METHODS alv_events_get
    IMPORTING is_request TYPE ty_alv_request
    CHANGING  ct_events  TYPE STANDARD TABLE OPTIONAL.

* The function modules for ALV layouts. iv_not_found is sy-subrc of their
* exception NOT_FOUND.
  METHODS alv_variant_f4
    IMPORTING is_variant   TYPE disvariant OPTIONAL
              iv_not_found TYPE i DEFAULT 1
    CHANGING  cs_variant   TYPE disvariant OPTIONAL
              cv_exit      TYPE any OPTIONAL.

  METHODS alv_variant_default_get
    IMPORTING iv_not_found TYPE i DEFAULT 1
    CHANGING  cs_variant   TYPE disvariant OPTIONAL.

  METHODS alv_variant_existence
    IMPORTING iv_not_found TYPE i DEFAULT 1
    CHANGING  cs_variant   TYPE disvariant OPTIONAL.

* RPY_TRANSACTION_READ. ct_tcodes has the structure TSTC. iv_not_found is
* sy-subrc of the exception NOT_FOUND.
  METHODS transaction_read
    IMPORTING iv_transaction TYPE string
              iv_not_found   TYPE i OPTIONAL
    CHANGING  ct_tcodes      TYPE STANDARD TABLE OPTIONAL.

  METHODS alv_commentary_write
    IMPORTING it_list_commentary TYPE STANDARD TABLE OPTIONAL.

  METHODS select_options_restrict
    IMPORTING is_restriction TYPE sscr_restrict.

  METHODS free_selections_init
    IMPORTING is_request      TYPE ty_dynamic_selection_request
    CHANGING  cv_selection_id TYPE any
              ct_field_ranges TYPE any
              ct_tables       TYPE STANDARD TABLE
              ct_fields       TYPE STANDARD TABLE.

  METHODS free_selections_dialog
    IMPORTING is_request       TYPE ty_dynamic_selection_request
    CHANGING  ct_where_clauses TYPE any
              cs_expressions   TYPE any
              ct_field_ranges  TYPE any
              cv_active_fields TYPE any
              ct_fields        TYPE STANDARD TABLE.

  METHODS free_selections_range_to_where
    IMPORTING it_field_ranges  TYPE any
    CHANGING  ct_where_clauses TYPE any.

  METHODS set_dynamic_selection_request
    IMPORTING
      iv_action TYPE string OPTIONAL
      it_values TYPE zif_gg_selection_screen_types=>ty_values OPTIONAL.

  METHODS get_dynamic_selection
    RETURNING VALUE(rs_selection) TYPE ty_dynamic_selection.

  METHODS set_selection_context
    IMPORTING
      iv_report TYPE string
      it_values TYPE zif_gg_selection_screen_types=>ty_values
      it_states TYPE zif_gg_selection_screen_types=>ty_states OPTIONAL
      iv_screen TYPE zif_gg_selection_screen_types=>ty_screen_number DEFAULT '1000'.

* Any standard table of rsparams, whatever its key: DEFAULT KEY, EMPTY KEY or
* a declared one, as SUBMIT ... WITH SELECTION-TABLE takes it.
  METHODS selection_table_to_values
    IMPORTING
      it_selection     TYPE STANDARD TABLE
    RETURNING
      VALUE(rt_values) TYPE zif_gg_selection_screen_types=>ty_values.

  METHODS variant_refresh
    IMPORTING is_request   TYPE ty_variant_request
    CHANGING  ct_selection TYPE ty_variant_parameters.

  METHODS variant_catalog
    IMPORTING is_request        TYPE ty_variant_request
    RETURNING VALUE(rv_variant) TYPE string.

  METHODS variant_contents
    IMPORTING is_request  TYPE ty_variant_request
    CHANGING  ct_contents TYPE ty_variant_parameters.

  METHODS variant_create
    IMPORTING is_request  TYPE ty_variant_request
    CHANGING  ct_contents TYPE ty_variant_parameters
              ct_text     TYPE STANDARD TABLE.

  METHODS variant_change
    IMPORTING is_request  TYPE ty_variant_request
    CHANGING  ct_contents TYPE ty_variant_parameters
              ct_text     TYPE STANDARD TABLE.

  METHODS variant_delete
    IMPORTING is_request TYPE ty_variant_request.

  METHODS xstring_to_binary
    IMPORTING iv_buffer        TYPE xstring
    CHANGING  cv_output_length TYPE any
              ct_binary        TYPE STANDARD TABLE.

  METHODS create_url
    IMPORTING is_request TYPE ty_frontend_url_request
    CHANGING  cv_url     TYPE any
              ct_data    TYPE STANDARD TABLE.

  METHODS publish_url
    IMPORTING iv_object     TYPE string
              iv_lifetime   TYPE string
    RETURNING VALUE(rv_url) TYPE string.

  METHODS set_parameter
    IMPORTING iv_id    TYPE string
              iv_value TYPE string.

  METHODS get_parameter
    IMPORTING iv_id           TYPE string
    RETURNING VALUE(rv_value) TYPE string.

  METHODS authority_check
    IMPORTING iv_object            TYPE string
              iv_id                TYPE string
              iv_value             TYPE string
    RETURNING VALUE(rv_authorized) TYPE abap_bool.

  METHODS supports
    IMPORTING iv_family           TYPE string
    RETURNING VALUE(rv_supported) TYPE abap_bool.

ENDINTERFACE.

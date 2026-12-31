INTERFACE zif_gg_host_html_v1 PUBLIC.

* Transport-neutral vocabulary for pages emitted by the scaffold host. The
* browser or HTTP adapter may carry these values, but does not define them.

  CONSTANTS page_selection TYPE string VALUE 'SELECTION'.
  CONSTANTS page_list      TYPE string VALUE 'LIST'.
  CONSTANTS page_dynpro    TYPE string VALUE 'DYNPRO'.
  CONSTANTS page_message   TYPE string VALUE 'MESSAGE'.
  CONSTANTS page_navigation TYPE string VALUE 'NAVIGATION'.
  CONSTANTS page_terminal  TYPE string VALUE 'TERMINAL'.
  CONSTANTS page_error     TYPE string VALUE 'ERROR'.

  CONSTANTS action_submit       TYPE string VALUE 'SUBMIT'.
  CONSTANTS action_exit         TYPE string VALUE 'EXIT'.
  CONSTANTS action_line         TYPE string VALUE 'LINE'.
  CONSTANTS action_command      TYPE string VALUE 'COMMAND'.
  CONSTANTS action_pf           TYPE string VALUE 'PF'.
  CONSTANTS action_help         TYPE string VALUE 'HELP'.
  CONSTANTS action_value_help   TYPE string VALUE 'VALUE_HELP'.
  CONSTANTS action_popup        TYPE string VALUE 'POPUP'.
* The user confirmed the message dialogs that stood in front of the next page.
  CONSTANTS action_message      TYPE string VALUE 'MESSAGE'.
  CONSTANTS action_screen       TYPE string VALUE 'SCREEN'.
  CONSTANTS action_tab          TYPE string VALUE 'TAB'.
  CONSTANTS action_back         TYPE string VALUE 'BACK'.
  CONSTANTS action_tree_event   TYPE string VALUE 'TREE_EVENT'.
  CONSTANTS action_control_event TYPE string VALUE 'CONTROL_EVENT'.

  TYPES: BEGIN OF ty_action,
           kind   TYPE string,
           ucomm  TYPE string,
           target TYPE string,
           row    TYPE i,
           token  TYPE string,
         END OF ty_action.
  TYPES ty_actions TYPE STANDARD TABLE OF ty_action WITH DEFAULT KEY.
  TYPES ty_messages TYPE STANDARD TABLE OF zif_gg_session_types_v1=>ty_message
    WITH DEFAULT KEY.

  TYPES: BEGIN OF ty_navigation,
           kind              TYPE string,
           target            TYPE string,
           continuation      TYPE string,
           modal             TYPE abap_bool,
           modal_position    TYPE zif_gg_session_types_v1=>ty_modal_position,
           skip_first_screen TYPE abap_bool,
           initial_values    TYPE zif_gg_dynpro_types_v1=>ty_values,
           initial_ucomm     TYPE zif_gg_dynpro_types_v1=>ty_ucomm,
         END OF ty_navigation.

  TYPES: BEGIN OF ty_renderer_context,
           program             TYPE zif_gg_session_types_v1=>ty_program,
           processor           TYPE zif_gg_session_types_v1=>ty_processor,
           screen              TYPE zif_gg_dynpro_types_v1=>ty_screen_number,
           list_level          TYPE i,
           locale              TYPE string,
           date_format         TYPE string,
           decimal_separator   TYPE c LENGTH 1,
           thousands_separator TYPE c LENGTH 1,
           csp_nonce           TYPE string,
         END OF ty_renderer_context.

  TYPES: BEGIN OF ty_compatibility,
           lines        TYPE STANDARD TABLE OF string WITH DEFAULT KEY,
           line_formats TYPE STANDARD TABLE OF zif_gg_list_proc_types_v1=>ty_format WITH DEFAULT KEY,
           messages     TYPE ty_messages,
           values       TYPE zif_gg_selection_screen_types=>ty_values,
           states       TYPE zif_gg_selection_screen_types=>ty_states,
           terminal     TYPE string,
         END OF ty_compatibility.

  TYPES: BEGIN OF ty_page,
           session_id TYPE string,
           page_id    TYPE string,
           kind       TYPE string,
           processor  TYPE zif_gg_session_types_v1=>ty_processor,
           screen     TYPE zif_gg_dynpro_types_v1=>ty_screen_number,
           list_level TYPE i,
           title      TYPE string,
           status     TYPE zif_gg_session_types_v1=>ty_gui_status,
           terminal   TYPE abap_bool,
           navigation TYPE ty_navigation,
           messages   TYPE ty_messages,
           html       TYPE string,
           actions    TYPE ty_actions,
         END OF ty_page.
  TYPES ty_pages TYPE STANDARD TABLE OF ty_page WITH DEFAULT KEY.

* Fields a control's HTML posts on every round trip (the selection, edited
* cells), named gg-ctl:<control id>:<key>.
  TYPES: BEGIN OF ty_control_value,
           name  TYPE string,
           value TYPE string,
         END OF ty_control_value.
  TYPES ty_control_values TYPE STANDARD TABLE OF ty_control_value WITH DEFAULT KEY.

  TYPES: BEGIN OF ty_request,
           session_id     TYPE string,
           page_id        TYPE string,
           action         TYPE string,
           direct_action  TYPE abap_bool,
           ucomm          TYPE string,
           target         TYPE string,
           value          TYPE string,
           row            TYPE i,
           pf_key         TYPE i,
           token          TYPE string,
           cursor_field   TYPE string,
           cursor_value   TYPE string,
* Where the cursor is in the line of a list, 0 for its first field.
           cursor_column  TYPE i,
           tree_event     TYPE string,
           tree_node      TYPE string,
           tree_field     TYPE string,
           tree_value     TYPE string,
           tree_checked   TYPE abap_bool,
           values         TYPE zif_gg_selection_screen_types=>ty_values,
           dynamic_action TYPE string,
           dynamic_values TYPE zif_gg_selection_screen_types=>ty_values,
           dynpro_values  TYPE zif_gg_dynpro_types_v1=>ty_values,
           control_event  TYPE string,
           control_values TYPE ty_control_values,
         END OF ty_request.

* ended: the program a user started has finished, and no calling program is
* waiting for it, so the client returns to where the user started it from.
  TYPES: BEGIN OF ty_response,
           valid         TYPE abap_bool,
           error         TYPE string,
           ended         TYPE abap_bool,
           session_id    TYPE string,
           page_id       TYPE string,
           page_kind     TYPE string,
           html          TYPE string,
           messages      TYPE ty_messages,
           compatibility TYPE ty_compatibility,
           current_page  TYPE ty_page,
           pages         TYPE ty_pages,
         END OF ty_response.

ENDINTERFACE.

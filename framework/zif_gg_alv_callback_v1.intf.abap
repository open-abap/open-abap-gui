INTERFACE zif_gg_alv_callback_v1 PUBLIC.

* The FORM routines a program names when it shows a list with REUSE_ALV_*:
* I_CALLBACK_USER_COMMAND and the others, or IT_EVENTS. The host calls them by
* name; a name the program does not know is ignored, as PERFORM ... IF FOUND.

  "! FORM ... USING ucomm TYPE sy-ucomm selfield TYPE slis_selfield.
  METHODS user_command
    IMPORTING
      iv_form     TYPE csequence
      io_session  TYPE REF TO zif_gg_session_v1
    CHANGING
      cv_ucomm    TYPE sy-ucomm
      cs_selfield TYPE slis_selfield.

  "! FORM ... USING extab TYPE slis_t_extab. The status it sets is the list's.
  METHODS set_pf_status
    IMPORTING
      iv_form    TYPE csequence
      io_session TYPE REF TO zif_gg_session_v1
    CHANGING
      ct_extab   TYPE slis_t_extab.

  "! FORM ... without parameters: TOP_OF_PAGE, TOP_OF_LIST, END_OF_LIST.
  METHODS write_text
    IMPORTING
      iv_form    TYPE csequence
      io_session TYPE REF TO zif_gg_session_v1.

  "! FORM ... USING document TYPE REF TO cl_dd_document.
  METHODS write_document
    IMPORTING
      iv_form     TYPE csequence
      io_session  TYPE REF TO zif_gg_session_v1
      io_document TYPE REF TO cl_dd_document.

ENDINTERFACE.

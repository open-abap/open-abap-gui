CLASS zcl_gg_host_files DEFINITION PUBLIC FINAL CREATE PUBLIC.
* The files of a frontend, as far as a browser can offer them: a browser shows
* no directories of the computer, so each shell has a small directory tree of
* its own. A program can create, copy, list and read its temporary files there;
* the tree ends with the shell.
  PUBLIC SECTION.
    CONSTANTS c_temp TYPE string VALUE `/browser/session-owned`.
    CONSTANTS c_desktop TYPE string VALUE `/browser/session-owned/Desktop`.
    CONSTANTS c_work TYPE string VALUE `/browser/session-owned/SapWorkDir`.

    TYPES: BEGIN OF ty_entry,
             key       TYPE string,
             parent    TYPE string,
             name      TYPE string,
             directory TYPE abap_bool,
             content   TYPE xstring,
             date      TYPE d,
             time      TYPE t,
           END OF ty_entry.
    TYPES ty_entries TYPE STANDARD TABLE OF ty_entry WITH DEFAULT KEY.

    CLASS-METHODS of_shell
      IMPORTING
        iv_shell        TYPE string
      RETURNING
        VALUE(ro_files) TYPE REF TO zcl_gg_host_files.

    CLASS-METHODS drop
      IMPORTING
        iv_shell TYPE string.

    CLASS-METHODS clear.

    METHODS constructor.

* Whether the path leads into the tree; any other path is one of the computer.
    METHODS owns
      IMPORTING
        iv_path        TYPE string
      RETURNING
        VALUE(rv_owns) TYPE abap_bool.

    METHODS find
      IMPORTING
        iv_path         TYPE string
      RETURNING
        VALUE(rs_entry) TYPE ty_entry.

    METHODS exists
      IMPORTING
        iv_path          TYPE string
        iv_directory     TYPE abap_bool
      RETURNING
        VALUE(rv_exists) TYPE abap_bool.

* Keeps a file when its directory is in the tree and there is room for it.
    METHODS write
      IMPORTING
        iv_path        TYPE string
        iv_content     TYPE xstring
        iv_append      TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(rv_done) TYPE abap_bool.

    METHODS create_directory
      IMPORTING
        iv_path TYPE string.

    METHODS remove
      IMPORTING
        iv_path TYPE string.

* What is directly in a directory, by name.
    METHODS list
      IMPORTING
        iv_path           TYPE string
      RETURNING
        VALUE(rt_entries) TYPE ty_entries.

    METHODS get_current
      RETURNING
        VALUE(rv_path) TYPE string.

    METHODS set_current
      IMPORTING
        iv_path TYPE string.

  PRIVATE SECTION.
    CONSTANTS c_room TYPE i VALUE 50000000.

    TYPES: BEGIN OF ty_shell,
             shell TYPE string,
             files TYPE REF TO zcl_gg_host_files,
           END OF ty_shell.
    CLASS-DATA gt_shells TYPE STANDARD TABLE OF ty_shell WITH DEFAULT KEY.
    DATA mt_entries TYPE ty_entries.
    DATA mv_current TYPE string.

* The path from the root with / between its parts. As on Windows, a backslash
* separates as well, and upper and lower case are the same.
    METHODS absolute
      IMPORTING
        iv_path        TYPE string
      RETURNING
        VALUE(rv_path) TYPE string.

    METHODS put
      IMPORTING
        iv_path      TYPE string
        iv_directory TYPE abap_bool
        iv_content   TYPE xstring OPTIONAL.
ENDCLASS.

CLASS zcl_gg_host_files IMPLEMENTATION.

  METHOD of_shell.
    READ TABLE gt_shells INTO DATA(ls_shell) WITH KEY shell = iv_shell.
    IF sy-subrc <> 0.
      ls_shell = VALUE #( shell = iv_shell
                          files = NEW #( ) ).
      APPEND ls_shell TO gt_shells.
    ENDIF.
    ro_files = ls_shell-files.
  ENDMETHOD.

  METHOD drop.
    DELETE gt_shells WHERE shell = iv_shell.
  ENDMETHOD.

  METHOD clear.
    CLEAR gt_shells.
  ENDMETHOD.

  METHOD constructor.
    mv_current = c_work.
    put( iv_path      = c_temp
         iv_directory = abap_true ).
    put( iv_path      = c_desktop
         iv_directory = abap_true ).
    put( iv_path      = c_work
         iv_directory = abap_true ).
  ENDMETHOD.

  METHOD absolute.
    DATA lt_parts TYPE string_table.
    DATA lt_path TYPE string_table.

    rv_path = replace( val  = iv_path
                       sub  = `\`
                       with = `/`
                       occ  = 0 ).
    IF rv_path NP '/*' AND rv_path NS ':'.
      rv_path = |{ mv_current }/{ rv_path }|.
    ENDIF.
    SPLIT rv_path AT '/' INTO TABLE lt_parts.
    LOOP AT lt_parts INTO DATA(lv_part).
      CASE lv_part.
        WHEN `` OR `.`.
          CONTINUE.
        WHEN `..`.
          IF lt_path IS NOT INITIAL.
            DELETE lt_path INDEX lines( lt_path ).
          ENDIF.
        WHEN OTHERS.
          APPEND lv_part TO lt_path.
      ENDCASE.
    ENDLOOP.
    rv_path = |/{ concat_lines_of( table = lt_path
                                   sep   = `/` ) }|.
  ENDMETHOD.

  METHOD owns.
* A name alone can be anything, unless it is that of a file in the current
* directory.
    DATA(lv_path) = replace( val  = to_upper( iv_path )
                             sub  = `\`
                             with = `/`
                             occ  = 0 ).
    rv_owns = xsdbool( lv_path CP |{ to_upper( c_temp ) }/*| OR find( iv_path )-key IS NOT INITIAL ).
  ENDMETHOD.

  METHOD find.
    DATA(lv_key) = to_upper( absolute( iv_path ) ).
    rs_entry = VALUE #( mt_entries[ key = lv_key ] OPTIONAL ).
  ENDMETHOD.

  METHOD exists.
    DATA(ls_entry) = find( iv_path ).
    rv_exists = xsdbool( iv_path IS NOT INITIAL AND ls_entry-key IS NOT INITIAL AND ls_entry-directory = iv_directory ).
  ENDMETHOD.

  METHOD put.
    DATA(lv_path) = absolute( iv_path ).
    DATA(lv_name) = substring_after( val = lv_path
                                     sub = `/`
                                     occ = -1 ).
    DATA(lv_key) = to_upper( lv_path ).
    READ TABLE mt_entries ASSIGNING FIELD-SYMBOL(<ls_entry>) WITH KEY key = lv_key.
    IF sy-subrc <> 0.
      APPEND VALUE #( key    = lv_key
                      parent = substring( val = lv_key
                                          len = strlen( lv_key ) - strlen( lv_name ) - 1 )
                      name   = lv_name ) TO mt_entries ASSIGNING <ls_entry>.
    ENDIF.
    <ls_entry>-directory = iv_directory.
    <ls_entry>-content = iv_content.
    <ls_entry>-date = sy-datum.
    <ls_entry>-time = sy-uzeit.
  ENDMETHOD.

  METHOD write.
    DATA lv_used TYPE i.

    DATA(lv_content) = iv_content.
    DATA(ls_old) = find( iv_path ).
    IF iv_append = abap_true.
      CONCATENATE ls_old-content iv_content INTO lv_content IN BYTE MODE.
    ENDIF.
    LOOP AT mt_entries INTO DATA(ls_entry) WHERE key <> ls_old-key.
      lv_used = lv_used + xstrlen( ls_entry-content ).
    ENDLOOP.
    IF ls_old-directory = abap_true
        OR exists( iv_path      = |{ iv_path }/..|
                   iv_directory = abap_true ) = abap_false
        OR lv_used + xstrlen( lv_content ) > c_room.
      RETURN.
    ENDIF.
    put( iv_path      = iv_path
         iv_directory = abap_false
         iv_content   = lv_content ).
    rv_done = abap_true.
  ENDMETHOD.

  METHOD create_directory.
    put( iv_path      = iv_path
         iv_directory = abap_true ).
  ENDMETHOD.

  METHOD remove.
    DATA(lv_key) = to_upper( absolute( iv_path ) ).
    DELETE mt_entries WHERE key = lv_key.
  ENDMETHOD.

  METHOD list.
    DATA(lv_key) = to_upper( absolute( iv_path ) ).
    LOOP AT mt_entries INTO DATA(ls_entry) WHERE parent = lv_key.
      APPEND ls_entry TO rt_entries.
    ENDLOOP.
    SORT rt_entries BY key.
  ENDMETHOD.

  METHOD get_current.
    rv_path = mv_current.
  ENDMETHOD.

  METHOD set_current.
    mv_current = absolute( iv_path ).
  ENDMETHOD.

ENDCLASS.

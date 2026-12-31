CLASS zcl_gg_workbench_utility DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS render_styles
      RETURNING
        VALUE(rv_html) TYPE string.

* The standard toolbar is disabled unless the running program activates a
* command through its CUA status. Back returns to the workbench unless the
* running program explicitly activates BACK through its CUA status.
* Programs supply plain title text; this renderer exclusively owns its markup
* and presentation.
    CLASS-METHODS render_top
      IMPORTING
        iv_runtime      TYPE abap_bool DEFAULT abap_false
        iv_title        TYPE string DEFAULT `Workbench`
        iv_error        TYPE string OPTIONAL
        iv_session_id   TYPE string OPTIONAL
        iv_page_id      TYPE string OPTIONAL
        is_status       TYPE zif_gg_session_types_v1=>ty_gui_status OPTIONAL
        iv_content_form TYPE string OPTIONAL
        iv_execute_form TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html)  TYPE string.

* A selection screen's Execute (ONLI, F8), as the F8 icon. It submits the
* selection form by its id, so the entered values travel with it.
    CLASS-METHODS render_execute_button
      IMPORTING
        iv_form        TYPE string
      RETURNING
        VALUE(rv_html) TYPE string.

* A message in the status bar carries its ABAP type: E, A and X are errors, W a
* warning, S a success and I an information. Each type owns a colour, and the
* two urgent types are announced assertively. is_message is the message as the
* program sent it; double-clicking the bar shows its technical information.
* it_messages are all the messages of the page: those that open a dialog box
* do so one after the other.
    CLASS-METHODS render_bottom
      IMPORTING
        iv_message     TYPE string OPTIONAL
        iv_type        TYPE zif_gg_session_types_v1=>ty_message_type DEFAULT zif_gg_session_types_v1=>message_type_error
        is_message     TYPE zif_gg_session_types_v1=>ty_message OPTIONAL
        it_messages    TYPE zif_gg_host_html_v1=>ty_messages OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

* A page as it was, with the status bar showing another message.
    CLASS-METHODS with_status_message
      IMPORTING
        iv_html        TYPE string
        iv_message     TYPE string
        iv_type        TYPE zif_gg_session_types_v1=>ty_message_type DEFAULT zif_gg_session_types_v1=>message_type_error
      RETURNING
        VALUE(rv_html) TYPE string.

* The id of the status bar message, which a field the message is about
* refers to with aria-describedby.
    CONSTANTS status_message_id TYPE string VALUE 'wb-status-message'.
* The id of the dialog with the technical information of the status bar message.
    CONSTANTS message_details_id TYPE string VALUE 'wb-message-details'.
* The dialogs of the messages stand between these marks at the end of a page.
    CONSTANTS c_dialogs_begin TYPE string VALUE '<!--gg-message-dialogs-->'.
    CONSTANTS c_dialogs_end TYPE string VALUE '<!--/gg-message-dialogs-->'.

* A page that does not show its messages in dialogs again.
    CLASS-METHODS without_message_dialogs
      IMPORTING
        iv_html        TYPE string
      RETURNING
        VALUE(rv_html) TYPE string.

* The page the user acted on, with what was entered, below the dialogs of the
* messages the step sent. Confirming the last one asks for the next page.
    CLASS-METHODS hold_page
      IMPORTING
        iv_html        TYPE string
        is_request     TYPE zif_gg_host_html_v1=>ty_request
        it_messages    TYPE zif_gg_host_html_v1=>ty_messages
      RETURNING
        VALUE(rv_html) TYPE string.

  PRIVATE SECTION.
    CONSTANTS c_statusbar_open TYPE string VALUE '<footer class="wb-statusbar">'.
    CONSTANTS c_status_context TYPE string VALUE '<div class="wb-status-context">'.
    CONSTANTS c_statusbar_close TYPE string VALUE '</footer>'.
    CONSTANTS c_details_close TYPE string VALUE '</dl></div></div>'.

    CLASS-METHODS status_feedback
      IMPORTING
        iv_message       TYPE string
        iv_type          TYPE zif_gg_session_types_v1=>ty_message_type
        iv_details_attrs TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html)   TYPE string.

    CONSTANTS form_workbench TYPE string VALUE 'wb-command-workbench'.
    CONSTANTS form_dispatch  TYPE string VALUE 'wb-command-dispatch'.
    CONSTANTS form_transaction TYPE string VALUE 'wb-command-transaction'.
    CONSTANTS system_status_id TYPE string VALUE 'wb-system-status'.
    CONSTANTS help_url TYPE string VALUE 'https://open-abap.org'.

* System > Create Session and End Session, in a host that shows several GUI
* sessions; they send /o and /i.
    CLASS-METHODS render_session_actions
      RETURNING
        VALUE(rv_html) TYPE string.

* System > Status: the session's client, user and language, the system and
* the host.
    CLASS-METHODS render_system_status
      IMPORTING
        is_status      TYPE zif_gg_session_types_v1=>ty_gui_status
      RETURNING
        VALUE(rv_html) TYPE string.

    TYPES: BEGIN OF ty_status_row,
             label TYPE string,
             value TYPE string,
           END OF ty_status_row.
    TYPES ty_status_rows TYPE STANDARD TABLE OF ty_status_row WITH DEFAULT KEY.

* One titled group of the System: Status dialog.
    CLASS-METHODS status_group
      IMPORTING
        iv_id          TYPE string
        iv_title       TYPE string
        it_rows        TYPE ty_status_rows
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS message_icon
      IMPORTING
        iv_type        TYPE zif_gg_session_types_v1=>ty_message_type
      RETURNING
        VALUE(rv_icon) TYPE string.

    CLASS-METHODS status_attrs
      IMPORTING
        iv_type         TYPE zif_gg_session_types_v1=>ty_message_type
      RETURNING
        VALUE(rv_attrs) TYPE string.

* iv_continue is put next to the dialogs: the form the last one submits when
* it is confirmed, see hold_page.
    CLASS-METHODS render_message_dialogs
      IMPORTING
        it_messages    TYPE zif_gg_host_html_v1=>ty_messages
        iv_continue    TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_message_details
      IMPORTING
        is_message     TYPE zif_gg_session_types_v1=>ty_message
      RETURNING
        VALUE(rv_html) TYPE string.

* separator marks the group boundary rendered in front of a command.
* shortcut is the browser key that presses the button, in aria-keyshortcuts
* syntax; shortcut_text is how the tooltip spells it.
    TYPES: BEGIN OF ty_command,
             ucomm         TYPE zif_gg_session_types_v1=>ty_ucomm,
             label         TYPE string,
             icon          TYPE string,
             modifier      TYPE string,
             separator     TYPE abap_bool,
             key           TYPE i,
             shortcut      TYPE string,
             shortcut_text TYPE string,
           END OF ty_command.
    TYPES ty_commands TYPE STANDARD TABLE OF ty_command WITH DEFAULT KEY.

    CONSTANTS form_list TYPE string VALUE `gg-list-form`.

    CLASS-METHODS standard_commands
      RETURNING
        VALUE(rt_commands) TYPE ty_commands.

    CLASS-METHODS render_commandbar
      IMPORTING
        iv_runtime      TYPE abap_bool
        iv_error        TYPE string
        iv_session_id   TYPE string
        iv_page_id      TYPE string
        is_status       TYPE zif_gg_session_types_v1=>ty_gui_status
        iv_content_form TYPE string DEFAULT form_dispatch
        iv_select_form  TYPE string OPTIONAL
      RETURNING
        VALUE(rv_html)  TYPE string.

    CLASS-METHODS render_iconbar
      IMPORTING
        iv_runtime      TYPE abap_bool
        iv_content_form TYPE string
        iv_execute_form TYPE string
        it_entries      TYPE zif_gg_session_types_v1=>ty_icon_bar
        is_status       TYPE zif_gg_session_types_v1=>ty_gui_status
      RETURNING
        VALUE(rv_html)  TYPE string.

* What a button posts to run a function: the command goes to the program, or an
* event with the page's own fields to the control that offers the function.
    CLASS-METHODS command_attributes
      IMPORTING
        iv_ucomm       TYPE zif_gg_session_types_v1=>ty_ucomm
        iv_form        TYPE string
        is_status      TYPE zif_gg_session_types_v1=>ty_gui_status
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS render_application_menus
      IMPORTING
        iv_runtime      TYPE abap_bool
        iv_content_form TYPE string
        is_status       TYPE zif_gg_session_types_v1=>ty_gui_status
      RETURNING
        VALUE(rv_html)  TYPE string.

    CLASS-METHODS render_pf_keys
      IMPORTING
        iv_runtime     TYPE abap_bool
        is_status      TYPE zif_gg_session_types_v1=>ty_gui_status
      RETURNING
        VALUE(rv_html) TYPE string.

    CLASS-METHODS is_command_enabled
      IMPORTING
        iv_ucomm          TYPE zif_gg_session_types_v1=>ty_ucomm
        iv_runtime        TYPE abap_bool
        is_status         TYPE zif_gg_session_types_v1=>ty_gui_status
      RETURNING
        VALUE(rv_enabled) TYPE abap_bool.


    CLASS-METHODS textedit_script
      RETURNING
        VALUE(rv_html) TYPE string.
ENDCLASS.

CLASS zcl_gg_workbench_utility IMPLEMENTATION.

  METHOD render_styles.
    rv_html = ':root{--gg-work-area:#d5e6f3;--gg-work-surface:#fff;--gg-panel:#e3eff8;--gg-border-dark:#5b7790;--gg-border:#8daac4;--gg-input:#fff;--gg-action:#fff3a3;--gg-row:26px;--gg-content-font:system-ui,Segoe UI,'
              && 'Tahoma,Arial,sans-serif;--gg-mono-font:ui-monospace,SFMono-Regular,Consolas,monospace;color-scheme:light}' &&
      'html,body{margin:0;height:100%;min-height:100%;overflow:hidden;font-family:var(--gg-content-font);font-size:13px;line-height:1.25;color:#1d2d3e;background:var(--gg-work-area)}' &&
      '.wb-shell{height:100vh;min-height:0;display:flex;flex-direction:column;overflow:hidden;background:var(--gg-work-area)}' &&
      '.wb-menubar,.wb-commandbar,.wb-appbar,.wb-toolbar,.wb-statusbar{flex:0 0 auto}' &&
      '.wb-menubar{height:32px;display:flex;align-items:center;gap:8px;padding:0 14px;background:linear-gradient(#fff,#e7eef7);border-bottom:1px solid var(--gg-border-dark);box-sizing:border-box}' &&
      '.wb-brand{font-weight:700;font-size:14px;color:#174a80;margin-right:12px;letter-spacing:-.2px}' &&
      '.wb-menu-items{display:flex;align-self:stretch;align-items:center;gap:2px}' &&
      '.wb-menu{border:0;border-radius:3px;background:transparent;height:30px;padding:0 10px;color:#163e6b;font:inherit;cursor:pointer;text-decoration:none;display:flex;align-items:center}' &&
      '.wb-menu:hover,.wb-menu:focus{background:#d7e5f4;color:#092f5b;outline:0}' &&
      '.wb-menu-dropdown{position:relative;display:flex;align-items:center;align-self:stretch}' &&
      '.wb-menu-dropdown>.wb-menu{appearance:none}' &&
      '.wb-menu-popup{position:absolute;z-index:1200;top:30px;left:0;min-width:190px;padding:3px;background:#fff;border:1px solid #7594b2;box-shadow:0 4px 14px rgba(18,52,84,.28)}' &&
      '.wb-menu-popup[hidden]{display:none}' &&
      '.wb-menu-popup ul{margin:0;padding:0;list-style:none}' &&
      '.wb-menu-action{display:block;width:100%;min-height:26px;padding:3px 12px;border:0;background:transparent;color:#123b64;text-align:left;font:inherit;cursor:pointer}' &&
* Keyboard focus shows like the pointer; the entry the menu focuses when the
* pointer opens it stays plain, so only the hovered entry is marked.
      '.wb-menu-action:hover,.wb-menu-action:focus-visible{background:#d9e8f7}.wb-menu-action:focus{outline:0}' &&
      '.wb-menu-action:disabled{background:#eee;color:#808080;cursor:default}' &&
      '.wb-menu-action:has(>kbd){display:flex;justify-content:space-between;gap:28px;white-space:nowrap}.wb-menu-action>kbd{font:inherit}' &&
      '.wb-submenu{position:relative}.wb-submenu>.wb-menu-popup{display:none;top:-4px;left:100%}.wb-submenu:hover>.wb-menu-popup,.wb-submenu:focus-within>.wb-menu-popup{display:block}' &&
      '.wb-submenu>.wb-menu-action::after{content:"\25B8";float:right}' &&
      '.wb-menu-separator{display:block;height:1px;margin:3px 4px;background:#b4c8db}' &&
      '.wb-commandbar{height:38px;display:flex;align-items:center;gap:2px;padding:0 0 0 18px;background:linear-gradient(#f7faff,#e4edf7);border-bottom:1px solid var(--gg-border-dark);box-sizing:border-box}' &&
      '.wb-command-input{width:190px;height:28px;padding:3px 9px;border:1px solid var(--gg-border-dark);border-radius:2px;background:var(--gg-action);box-sizing:border-box;color:#1d2d3e;font:inherit;'
      && 'box-shadow:inset 0 1px 2px #d6e0eb}' &&
      '.wb-command-input:focus{outline:2px solid #8db5df;outline-offset:0}' &&
      '.wb-command-error{color:#a32121;font-weight:600;margin-left:12px;max-width:48vw}' &&
      '.wb-command-button{height:30px;min-width:28px;padding:0 5px;border:1px solid transparent;border-radius:3px;background:transparent;color:#15589a;font-weight:600;cursor:pointer}' &&
      '.wb-command-button:hover,.wb-command-button:focus{border-color:#86a9cc;background:#d9e8f7;outline:0}' &&
      '.wb-command-button:not(:disabled):active,.wb-toolbar-button:not(:disabled):active{transform:translateY(1px);border-color:#5e8fbd;background:#c7dced;box-shadow:inset 0 1px 3px rgba(29,63,96,.28)}' &&
      '.wb-command-button:disabled,.wb-command-button:disabled:hover,.wb-command-button:disabled:active{transform:none;border-color:transparent;background:transparent;box-shadow:none;color:#a8afb6;cursor:default}' &&
      '.wb-command-button--back{color:#3b9348}' &&
      '.wb-command-button--exit{color:#e2a100}' &&
      '.wb-command-button--cancel{color:#d63b3b}' &&
      '.wb-command-button--page{color:#15589a}' &&
      '.wb-command-separator{height:24px;border-left:1px solid #b8c9dc;margin:0 4px}' &&
      '.wb-icon-sprite{position:absolute;width:0;height:0;overflow:hidden}' &&
      '.wb-icon{display:inline-block;width:16px;height:16px;flex:0 0 auto;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}' &&
      '.wb-command-button .wb-icon{width:17px;height:17px}' &&
      '.wb-toolbar-button .wb-icon{width:17px;height:17px}' &&
      '.wb-appbar{margin:0;padding:7px 18px;background:linear-gradient(#c9d9e9,#b2c7dc);border:0;border-bottom:1px solid var(--gg-border-dark);border-radius:0;color:#132d4b;display:flex;align-items:center;'
      && 'box-sizing:border-box}' &&
      '.wb-app-title{margin:0;font-size:16px;font-weight:600;letter-spacing:-.2px}' &&
      '.wb-toolbar{margin:0;padding:4px 14px;display:flex;gap:5px;background:#dce8f3;border:0;border-bottom:1px solid var(--gg-border-dark);border-radius:0}' &&
      '.wb-toolbar-separator{height:24px;border-left:1px solid #b8c9dc;margin:0 4px}' &&
      '.wb-toolbar-button{height:26px;min-width:32px;padding:0 7px;display:inline-flex;align-items:center;justify-content:center;gap:4px;border:1px solid var(--gg-border);border-radius:2px;'
      && 'background:linear-gradient(#fff,#e8f0f8);color:#15589a;font-weight:600;cursor:pointer}' &&
      '.wb-toolbar-button:hover,.wb-toolbar-button:focus{background:#fff;border-color:#5e8fbd;outline:0}' &&
      '.wb-toolbar-button--execute{color:#3b9348}' &&
      'button:focus-visible,input:focus-visible,select:focus-visible,textarea:focus-visible,a:focus-visible,[tabindex="0"]:focus-visible{outline:2px solid #2668a3;outline-offset:2px}' &&
      '.wb-runtime-content{flex:1 1 auto;min-height:0;margin:8px 16px 0;padding:14px 18px;box-sizing:border-box;overflow:auto;background:var(--gg-work-surface);border:1px solid var(--gg-border-dark);border-radius:2px;'
      && 'box-shadow:0 1px 4px rgba(34,67,102,.12)}' &&
      '.wb-runtime-content--dynpro{margin:6px 16px 0;padding:0;background:var(--gg-work-area);border:1px solid var(--gg-border-dark);border-radius:2px;box-shadow:0 1px 4px rgba(34,67,102,.18)}' &&
      '.wb-runtime-content--dynpro main{height:100%;overflow:scroll}' &&
      '.wb-runtime-content main{height:100%;max-width:100%;overflow:auto;box-sizing:border-box}' &&
* The bar keeps one height whether or not it carries a message, so a message
* never reflows the page. On a narrow screen, where the page scrolls as a
* whole, the bar is fixed to the bottom of the window and the shell keeps its
* room free. Its padding is horizontal only; the fixed height
* leaves the message room to sit inside it.
      '.wb-statusbar{position:relative;height:26px;box-sizing:border-box;display:flex;align-items:center;gap:18px;margin:6px 16px 8px;padding:0 10px;color:#60758b;background:#dce8f3;'
      && 'border:1px solid var(--gg-border-dark);border-radius:2px;font-size:11px}' &&
* The message gives way to the system, client and user, never the other way
* round: it shrinks and ellipsizes, the context keeps its width.
      '.wb-status-feedback{flex:0 1 auto;min-width:0;min-height:1em;color:#315a7f;font-weight:600}' &&
* A message is a strip at the left of the bar: an edge and an icon in the
* colour of its type (--wb-status-accent), a tint behind dark text, and a fade at its end into the
* bar's blue. An empty feedback slot keeps the status bar quiet.
* Block flow rather than flex, so an overlong message ellipsizes instead of
* being cut mid-word. The full text stays in the DOM for the alert reader and
* in the title for the pointer; the right padding keeps it clear of the fade.
      '.wb-status-feedback:not(:empty){--wb-status-accent:#315a7f;--wb-status-tint:#f1f7fd;align-self:stretch;display:block;max-width:100%;margin-left:-10px;padding:0 36px 0 9px;box-sizing:border-box;font-size:12px;'
      && 'line-height:24px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;color:#1d2d3e;border-left:3px solid var(--wb-status-accent);background:linear-gradient(90deg,var(--wb-status-tint) 0,'
      && 'var(--wb-status-tint) calc(100% - 32px),rgba(220,232,243,0) 100%);animation:wb-status-pop .26s ease-out both}' &&
      '.wb-status-feedback>.wb-icon{width:14px;height:14px;margin:-2px 6px 0 0;color:var(--wb-status-accent)}' &&
* A message the bar cuts short can be focused, by keyboard or click, and then
* opens above the bar in full; it leaves the bar's flow, so nothing reflows.
      '.wb-status-feedback--clipped{cursor:pointer}' &&
      '.wb-status-feedback--clipped:focus{position:absolute;left:10px;right:10px;bottom:calc(100% + 4px);z-index:1300;max-width:none;margin:0;padding:6px 12px 6px 9px;line-height:1.35;white-space:normal;'
      && 'overflow:visible;background:var(--wb-status-tint);border:1px solid var(--wb-status-accent);border-left-width:3px;border-radius:2px;outline:0;box-shadow:0 4px 14px rgba(18,52,84,.28);animation:none}' &&
      '.wb-status-error:not(:empty){--wb-status-accent:#bb0000;--wb-status-tint:#ffebeb}' &&
      '.wb-status-warning:not(:empty){--wb-status-accent:#e9730c;--wb-status-tint:#fef7f1}' &&
      '.wb-status-success:not(:empty){--wb-status-accent:#107e3e;--wb-status-tint:#f1fdf6}' &&
      '.wb-status-info:not(:empty){--wb-status-accent:#0a6ed1;--wb-status-tint:#f5faff}' &&
      '@keyframes wb-status-pop{0%{opacity:0;transform:translateX(-6px)}100%{opacity:1;transform:none}}' &&
      '@media(prefers-reduced-motion:reduce){.wb-status-feedback:not(:empty){animation:none}}' &&
* A dialog, the technical information of the message or the system status,
* opens above everything, the clipped message included.
      '.wb-dialog{position:fixed;inset:0;z-index:1400;display:flex;align-items:center;justify-content:center;padding:24px;box-sizing:border-box;background:rgba(19,45,72,.48)}' &&
      '.wb-dialog[hidden]{display:none}' &&
      '.wb-dialog-panel{width:min(460px,100%);max-height:calc(100vh - 48px);overflow:auto;background:#f8fbfe;border:1px solid #7594b2;border-radius:5px;box-shadow:0 18px 48px rgba(18,52,84,.34);color:#1d2d3e;'
      && 'font-size:13px}' &&
      '.wb-dialog-header{display:flex;align-items:center;justify-content:space-between;gap:16px;padding:12px 14px;background:linear-gradient(#f8fbfe,#e2edf7);border-bottom:1px solid #b4c8db}' &&
      '.wb-dialog-header h2{margin:0;color:#174a80;font-size:16px;font-weight:650;line-height:1.25}' &&
      '.wb-dialog-close{display:inline-flex;align-items:center;justify-content:center;width:28px;height:28px;padding:0;border:1px solid transparent;border-radius:3px;background:transparent;color:#315a7f;'
      && 'cursor:pointer}' &&
      '.wb-dialog-close:hover,.wb-dialog-close:focus{border-color:#86a9cc;background:#d9e8f7;color:#123b64;outline:0}' &&
      '.wb-dialog-close .wb-icon{width:17px;height:17px}' &&
      '.wb-dialog-text{display:flex;align-items:center;gap:10px;margin:0;padding:16px 14px;overflow-wrap:anywhere}.wb-dialog-text .wb-icon{flex:0 0 auto;width:20px;height:20px}' &&
      '.wb-dialog-actions{display:flex;justify-content:flex-end;padding:10px 14px;background:#eef5fb;border-top:1px solid #b4c8db}' &&
      '.wb-dialog-actions button{min-width:72px;height:26px;padding:2px 12px;border:1px solid #a68e37;border-radius:2px;background:linear-gradient(#fffbd2,#ffe98f);color:#2b2a13;font:inherit;cursor:pointer}' &&
      '.wb-dialog dl{display:grid;grid-template-columns:max-content minmax(0,1fr);gap:6px 16px;margin:0;padding:12px 14px 14px}' &&
      '.wb-dialog dt{color:#315a7f}' &&
      '.wb-dialog dd{margin:0;min-height:1.2em;font-family:Consolas,"Courier New",monospace;overflow-wrap:anywhere}' &&
* The system status groups its values in titled frames, each value in an
* output field.
      '.wb-system-status{width:min(520px,100%)}' &&
      '.wb-system-status section{margin:10px 14px;border:1px solid #b4c8db;border-radius:3px;background:var(--gg-panel)}' &&
      '.wb-system-status section:last-child{margin-bottom:14px}' &&
      '.wb-system-status h3{margin:0;padding:4px 10px;color:#174a80;font-size:13px;font-weight:600;background:linear-gradient(#f8fbfe,#e2edf7);border-bottom:1px solid #b4c8db}' &&
      '.wb-system-status dl{grid-template-columns:130px minmax(0,1fr);align-items:center;padding:8px 10px}' &&
      '.wb-system-status dd{justify-self:start;min-width:12ch;padding:2px 6px;background:#fff;border:1px solid var(--gg-border);border-radius:2px}' &&
      '.wb-status-context{flex:0 0 auto;margin-left:auto;display:flex;align-items:center;gap:18px;white-space:nowrap}' &&
      '.wb-sr-only{position:absolute;width:1px;height:1px;padding:0;margin:-1px;overflow:hidden;clip:rect(0,0,0,0);white-space:nowrap;border:0}' &&
      '.wb-skip-link:focus{position:fixed;left:8px;top:8px;z-index:2000;width:auto;height:auto;padding:6px 10px;margin:0;overflow:visible;clip:auto;white-space:normal;background:var(--gg-action);color:#132d4b;'
      && 'border:1px solid var(--gg-border-dark);box-shadow:0 2px 6px rgba(34,67,102,.24)}' &&
      '@media(max-width:760px){.wb-runtime-content,.wb-statusbar{margin-left:10px;margin-right:10px}.wb-command-input{width:130px}}' &&
      '@media(max-width:760px){html,body{height:auto;min-height:100%;overflow:auto}.wb-shell{height:auto;min-height:100vh;overflow:visible}.wb-menubar{height:auto;min-height:32px;white-space:nowrap}'
      && '.wb-commandbar{height:auto;min-height:38px;flex-wrap:wrap;align-content:center;padding:4px 10px}.wb-command-input{flex:1 1 140px;width:auto;min-width:0}.wb-command-error{order:4;flex-basis:100%;max-width:100%;'
      && 'margin:0}.wb-appbar{padding:6px 10px}.wb-toolbar{overflow-x:auto;white-space:nowrap;padding:4px 10px}.wb-runtime-content{margin:6px 10px 0;padding:10px;overflow:auto}.wb-runtime-content--dynpro{margin:6px 10px'
      && ' 0;padding:0;overflow:auto}.wb-shell{padding-bottom:40px;box-sizing:border-box}.wb-statusbar{position:fixed;left:10px;right:10px;bottom:8px;z-index:5;gap:8px;margin:0;padding:0 8px}'
      && '.wb-status-feedback:not(:empty){margin-left:-8px}.wb-status-context{gap:8px}}'.
  ENDMETHOD.

  METHOD render_top.
* The app bar carries the title and nothing else. The CUA status name enables
* or disables commands and shows only in System > Status.
    DATA lv_title TYPE string.
    DATA lv_content_form TYPE string.

    lv_title = COND #( WHEN iv_title IS INITIAL THEN `Workbench` ELSE iv_title ).
    lv_content_form = COND #( WHEN iv_content_form IS INITIAL THEN form_dispatch ELSE iv_content_form ).
* The main menu holds the menus of the CUA status, as List and Edit of the
* standard list status, followed by what the shell itself can do: System
* shows the status of the session, Help opens the open-abap documentation in
* a new tab.
    rv_html = '<nav class="wb-menubar" role="menubar" aria-label="Main menu" data-toolbar-scope="shell-menu"><span class="wb-brand">open-abap</span><div class="wb-menu-items">' &&
      render_application_menus(
        iv_runtime      = iv_runtime
        iv_content_form = lv_content_form
        is_status       = is_status ) &&
      '<div class="wb-menu-dropdown"><button class="wb-menu" type="button" role="menuitem" aria-haspopup="menu" aria-expanded="false" aria-controls="wb-system-menu" data-system-menu>System</button>' &&
      '<div class="wb-menu-popup" id="wb-system-menu" role="menu" aria-label="System" hidden>' &&
      render_session_actions( ) &&
      |<button class="wb-menu-action" type="button" role="menuitem" aria-haspopup="dialog" aria-controls="{ system_status_id }" data-system-status-open>Status...</button></div></div>| &&
      |<a class="wb-menu" role="menuitem" href="{ help_url }" target="_blank" rel="noopener noreferrer">Help</a></div></nav>| &&
      render_system_status( is_status ).
    rv_html = rv_html && render_commandbar(
      iv_runtime      = iv_runtime
      iv_error        = iv_error
      iv_session_id   = iv_session_id
      iv_page_id      = iv_page_id
      is_status       = is_status
      iv_content_form = lv_content_form
      iv_select_form  = iv_execute_form ).
    rv_html = rv_html && |<header class="wb-appbar"><h1 id="wb-page-title" class="wb-app-title">| &&
      zcl_gg_host_html=>escape_text( lv_title ) &&
      |</h1></header>| &&
      render_iconbar(
        iv_runtime      = iv_runtime
        iv_content_form = lv_content_form
        iv_execute_form = iv_execute_form
        it_entries      = is_status-icon_bar
        is_status       = is_status ) &&
      render_pf_keys(
        iv_runtime = iv_runtime
        is_status  = is_status ).
  ENDMETHOD.

  METHOD command_attributes.
    READ TABLE is_status-controls INTO DATA(ls_control) WITH KEY ucomm = iv_ucomm.
    IF sy-subrc <> 0.
      rv_html = | form="{ iv_form }" formnovalidate name="gg_action" value="COMMAND:{ zcl_gg_host_html=>escape_attribute( CONV string( iv_ucomm ) ) }"|.
      RETURN.
    ENDIF.
    rv_html = | form="{ form_list }" formnovalidate name="gg_control_event" value="{ zcl_gg_host_html=>escape_attribute( ls_control-event ) }"|
      && COND string( WHEN ls_control-command IS NOT INITIAL THEN | data-gg-alv-command="{ zcl_gg_host_html=>escape_attribute( ls_control-command ) }"| ).
  ENDMETHOD.

  METHOD render_application_menus.
    DATA lv_items TYPE string.
    DATA lv_state TYPE string.
    DATA lv_command TYPE string.
    DATA lv_enabled TYPE abap_bool.
    DATA lv_submenu TYPE string.
    DATA lv_key TYPE string.

    LOOP AT is_status-menus INTO DATA(ls_menu).
      CLEAR lv_items.
      LOOP AT ls_menu-items INTO DATA(ls_item).
        IF ls_item-separator = abap_true.
          lv_items = lv_items && COND string( WHEN lv_submenu IS NOT INITIAL THEN `</ul></div></li>` ) && '<li class="wb-menu-separator" role="separator"></li>'.
          CLEAR lv_submenu.
          CONTINUE.
        ENDIF.
        lv_enabled = is_command_enabled(
          iv_ucomm   = ls_item-ucomm
          iv_runtime = iv_runtime
          is_status  = is_status ).
        IF ls_item-disabled = abap_true.
          CLEAR lv_enabled.
        ENDIF.
        lv_state = COND string( WHEN lv_enabled = abap_true THEN '' ELSE ' disabled' ).
        lv_command = COND string(
          WHEN iv_runtime = abap_true AND lv_enabled = abap_true
          THEN command_attributes( iv_ucomm  = ls_item-ucomm
                                   iv_form   = iv_content_form
                                   is_status = is_status ) ).
        IF ls_item-submenu <> lv_submenu.
          lv_items = lv_items && COND string( WHEN lv_submenu IS NOT INITIAL THEN `</ul></div></li>` ).
          IF ls_item-submenu IS NOT INITIAL.
            lv_items = lv_items && |<li role="none" class="wb-submenu"><button class="wb-menu-action" type="button" role="menuitem" aria-haspopup="menu">{ zcl_gg_host_html=>escape_text( ls_item-submenu ) }</button>|
              && |<div class="wb-menu-popup" role="menu" aria-label="{ zcl_gg_host_html=>escape_attribute( ls_item-submenu ) }"><ul role="none">|.
          ENDIF.
          lv_submenu = ls_item-submenu.
        ENDIF.
        DATA(lv_shown) = replace( val  = ls_item-key
                                  sub  = `Control`
                                  with = `Ctrl` ).
        lv_key = COND #( WHEN ls_item-key IS NOT INITIAL
          THEN | aria-keyshortcuts="{ ls_item-key }"><span>{ zcl_gg_host_html=>escape_text( ls_item-text ) }</span><kbd aria-hidden="true">{ lv_shown }</kbd>|
          ELSE |>{ zcl_gg_host_html=>escape_text( ls_item-text ) }| ).
        lv_items = lv_items &&
          |<li role="none"><button class="wb-menu-action" type="submit"{ lv_command } aria-label="{ zcl_gg_host_html=>escape_attribute( ls_item-text ) }"{ lv_state }{ lv_key }|
          && |</button></li>|.
      ENDLOOP.
      IF lv_submenu IS NOT INITIAL.
        lv_items = lv_items && `</ul></div></li>`.
        CLEAR lv_submenu.
      ENDIF.
      rv_html = rv_html &&
        |<details class="wb-menu-dropdown" data-menu-code="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_menu-code ) ) }"><summary class="wb-menu" role="menuitem">|
        && |{ zcl_gg_host_html=>escape_text( ls_menu-text ) }</summary><div class="wb-menu-popup" role="menu"><ul role="none">{ lv_items }</ul></div></details>|.
    ENDLOOP.
    IF is_status-menus IS INITIAL.
      RETURN.
    ENDIF.
* One menu is open at a time: opening one closes the others, and while one is
* open, pointing at another opens that one instead. A click elsewhere or
* Escape closes it; Escape does not reach the shell as Cancel.
    rv_html = rv_html && '<script>(function(){var menus=Array.prototype.slice.call(document.querySelectorAll("details.wb-menu-dropdown"));' &&
      'var opened=function(){return menus.filter(function(m){return m.open;})[0];};' &&
      'menus.forEach(function(m){m.addEventListener("toggle",function(){if(m.open){menus.forEach(function(o){if(o!==m){o.open=false;}});}});' &&
      'm.querySelector("summary").addEventListener("mouseenter",function(){var o=opened();if(o&&o!==m){m.open=true;}});});' &&
      'document.addEventListener("click",function(event){var o=opened();if(o&&!o.contains(event.target)){o.open=false;}});' &&
      'window.addEventListener("keydown",function(event){var o=opened();if(!o||event.key!=="Escape"){return;}' &&
      'event.preventDefault();event.stopPropagation();o.open=false;o.querySelector("summary").focus();},true);' &&
* The keys of the entries work with the menus closed. A dialog box in front has
* its own keys, and a key of the standard toolbar is run by that.
      'window.addEventListener("keydown",function(event){if(event.altKey||event.metaKey||document.querySelector(".gg-dialog-modal:not([hidden]),.gg-alv-layout-dialog")){return;}' &&
      'var name=event.key.length===1?event.key.toUpperCase():event.key;var key=(event.ctrlKey?"Control+":"")+(event.shiftKey?"Shift+":"")+name;' &&
      'if(name.length===1&&!event.ctrlKey){return;}var entry=Array.prototype.filter.call(document.querySelectorAll(".wb-menu-action[name=gg_control_event][aria-keyshortcuts]"),' &&
      'function(b){return b.getAttribute("aria-keyshortcuts")===key&&!b.disabled;})[0];if(entry){event.preventDefault();event.stopImmediatePropagation();entry.click();}},true);}());</script>'.
  ENDMETHOD.

  METHOD render_pf_keys.
    DATA lv_map TYPE string.
    DATA lv_keys TYPE string.

    LOOP AT is_status-pf_actions INTO DATA(ls_pf_action).
      IF lv_map IS NOT INITIAL.
        lv_map = lv_map && ';'.
      ENDIF.
* A key whose function a control runs presses this button.
      IF ls_pf_action-number <= 24 AND line_exists( is_status-controls[ ucomm = ls_pf_action-ucomm ] ).
        DATA(lv_command) = command_attributes( iv_ucomm  = ls_pf_action-ucomm
                                               iv_form   = form_list
                                               is_status = is_status ).
        lv_keys = lv_keys && |<button hidden tabindex="-1" data-gg-pf="{ ls_pf_action-number }"{ lv_command }></button>|.
      ENDIF.
      lv_map = lv_map && |{ ls_pf_action-number }:{ zcl_gg_host_html=>escape_attribute( CONV string( ls_pf_action-ucomm ) ) }|.
    ENDLOOP.
    IF lv_map IS INITIAL OR iv_runtime = abap_false.
      RETURN.
    ENDIF.
    rv_html = lv_keys && '<span hidden data-pf-map="'
              && lv_map
              && '"></span><script>(function(){var node=document.querySelector("[data-pf-map]");if(!node){return;}var map={};(node.getAttribute("data-pf-map")||"").split(";").forEach(function(item){var pair=item.split("'
              && ':");if(pair.length===2){map[pair[0]]=pair[1];}});document.addEventListener("keydown",function(event){var match=/^F([1-9]|1[0-9]|2[0-4])$/.exec(event.key||"");if(!match){return;}'
              && 'var number=Number(match[1]);if(event.shiftKey&&number<=12){number=number+12;}var key=String(number);'
              && 'var own=document.querySelector("[data-gg-pf=\""+key+"\"]");if(own){event.preventDefault();event.stopImmediatePropagation();own.click();return;}'
              && 'var ucomm=map[key];if(!ucomm){return;}var field=document.activeElement;if(key==="1"&&field&&field.closest&&field.closest(".gg-dynpro-field,.gg-field")){return;}'
              && 'var form=document.getElementById("gg-dynpro-form");if(!form){return;}var action=form.querySelector("input[name=action]");if(action){action.value="PF";}var keyField=document["cr"+"eateElement"]("input")'
              && ';keyField.type="hidden";keyField.name="pf_key";keyField.value=key;form.appendChild(keyField);var ucommField=document["cr"+"eateElement"]("input");ucommField.type="hidden";ucommField.name="ucomm";'
              && 'ucommField.value=ucomm;form.appendChild(ucommField);event.preventDefault();form.submit();},true);}());</script>'.
  ENDMETHOD.

  METHOD render_execute_button.
    rv_html = |<button class="wb-toolbar-button wb-toolbar-button--execute" type="submit" form="{ zcl_gg_host_html=>escape_attribute( iv_form ) }" formnovalidate name="gg_ucomm" value="ONLI" data-key="F8" |
              && |aria-keyshortcuts="F8" aria-label="Execute" title="Execute (F8)" data-ucomm="ONLI">| &&
      zcl_gg_host_icons=>icon( iv_name = 'execute' ) &&
      '</button>'.
  ENDMETHOD.

  METHOD render_iconbar.
    DATA lv_buttons  TYPE string.
    DATA lv_label    TYPE string.
    DATA lv_type     TYPE string.
    DATA lv_command  TYPE string.
    DATA lv_state    TYPE string.
    DATA lv_enabled  TYPE abap_bool.

    IF it_entries IS INITIAL AND iv_execute_form IS INITIAL.
      RETURN.
    ENDIF.

* A selection screen's Execute leads the icon bar.
    IF iv_execute_form IS NOT INITIAL.
      lv_buttons = render_execute_button( iv_execute_form ).
    ENDIF.

    LOOP AT it_entries INTO DATA(ls_icon).
* A function the status excludes is not shown in the application
* toolbar; the menus show it inactive.
      IF iv_runtime = abap_true
          AND line_exists( is_status-excluded_ucomm[ table_line = ls_icon-ucomm ] ).
        CONTINUE.
      ENDIF.
      IF ls_icon-separator = abap_true.
        lv_buttons = lv_buttons && '<span class="wb-toolbar-separator" aria-hidden="true"></span>'.
      ENDIF.
      lv_label = COND #( WHEN ls_icon-label IS INITIAL THEN ls_icon-ucomm ELSE ls_icon-label ).
      lv_enabled = abap_true.
      IF iv_runtime = abap_true AND ls_icon-ucomm IS NOT INITIAL.
        lv_enabled = is_command_enabled(
          iv_ucomm   = ls_icon-ucomm
          iv_runtime = iv_runtime
          is_status  = is_status ).
      ENDIF.
      lv_state = COND #( WHEN lv_enabled = abap_true THEN `` ELSE ` disabled` ).
      lv_type = COND #( WHEN iv_runtime = abap_true AND ls_icon-ucomm IS NOT INITIAL THEN `submit` ELSE `button` ).
      CLEAR lv_command.
      IF iv_runtime = abap_true AND lv_enabled = abap_true AND ls_icon-ucomm IS NOT INITIAL.
* The function keys of a selection screen travel with its fields.
        lv_command = COND #( WHEN iv_execute_form IS NOT INITIAL
          THEN | form="{ iv_execute_form }" formnovalidate name="gg_ucomm" value="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_icon-ucomm ) ) }"|
          ELSE command_attributes( iv_ucomm  = ls_icon-ucomm
                                   iv_form   = iv_content_form
                                   is_status = is_status ) ).
      ENDIF.
      lv_buttons = lv_buttons &&
        |<button class="wb-toolbar-button" type="{ lv_type }"{ lv_command } aria-label="{ zcl_gg_host_html=>escape_attribute( lv_label ) }" title="{ zcl_gg_host_html=>escape_attribute( lv_label ) }" |
        && |data-ucomm="{ zcl_gg_host_html=>escape_attribute( CONV string( ls_icon-ucomm ) ) }"{ lv_state }>| &&
        COND string( WHEN ls_icon-icon IS NOT INITIAL THEN zcl_gg_host_icons=>icon( iv_name = ls_icon-icon ) ) &&
        |<span class="wb-toolbar-label">{ zcl_gg_host_html=>escape_text( lv_label ) }</span>| &&
        '</button>'.
    ENDLOOP.

    rv_html = '<div class="wb-toolbar wb-app-toolbar" role="toolbar" aria-label="Application GUI status" data-toolbar-scope="application-status">' &&
      lv_buttons && '</div>'.
  ENDMETHOD.

  METHOD standard_commands.
    rt_commands = VALUE #(
* Save is F11, as in the GUI, and Ctrl+S, as in other programs.
      ( ucomm         = zif_gg_session_types_v1=>command_save
        key           = 11
        label         = `Save`
        icon          = `device-floppy`
        modifier      = ` wb-command-button--save`
        shortcut      = `Control+S F11`
        shortcut_text = `Ctrl+S, F11` )
* Back, Exit and Cancel are F3, Shift+F3 and F12, as in the GUI; Escape
* cancels too. F12 opens the browser's developer tools only while Cancel is
* inactive.
      ( ucomm         = zif_gg_session_types_v1=>command_back
        key           = 3
        label         = `Back`
        icon          = `arrow-back-up`
        modifier      = ` wb-command-button--back`
        separator     = abap_true
        shortcut      = `F3`
        shortcut_text = `F3` )
      ( ucomm         = zif_gg_session_types_v1=>command_exit
        key           = 15
        label         = `Exit`
        icon          = `logout`
        modifier      = ` wb-command-button--exit`
        shortcut      = `Shift+F3`
        shortcut_text = `Shift+F3` )
      ( ucomm         = zif_gg_session_types_v1=>command_cancel
        key           = 12
        label         = `Cancel`
        icon          = `circle-x`
        modifier      = ` wb-command-button--cancel`
        shortcut      = `F12 Escape`
        shortcut_text = `F12, Esc` )
      ( ucomm         = zif_gg_session_types_v1=>command_print
        key           = 86
        label         = `Print`
        icon          = `printer`
        modifier      = ` wb-command-button--print`
        separator     = abap_true
        shortcut      = `Control+P`
        shortcut_text = `Ctrl+P` )
      ( ucomm = zif_gg_session_types_v1=>command_find
        key   = 71
        label = `Find`
        icon  = `search` )
      ( ucomm = zif_gg_session_types_v1=>command_find_next
        key   = 84
        label = `Find next`
        icon  = `search-plus` )
      ( ucomm     = zif_gg_session_types_v1=>command_first_page
        key       = 21
        label     = `First page`
        icon      = `arrow-bar-to-up`
        modifier  = ` wb-command-button--page`
        separator = abap_true )
      ( ucomm    = zif_gg_session_types_v1=>command_previous_page
        key      = 22
        label    = `Previous page`
        icon     = `file-arrow-up`
        modifier = ` wb-command-button--page` )
      ( ucomm    = zif_gg_session_types_v1=>command_next_page
        key      = 23
        label    = `Next page`
        icon     = `file-arrow-down`
        modifier = ` wb-command-button--page` )
      ( ucomm    = zif_gg_session_types_v1=>command_last_page
        key      = 24
        label    = `Last page`
        icon     = `arrow-bar-to-down`
        modifier = ` wb-command-button--page` ) ).
  ENDMETHOD.

  METHOD is_command_enabled.
* Back remains available as the shell escape hatch; render_commandbar routes it
* into the program only when the program activates BACK in its CUA status.
    IF iv_ucomm = zif_gg_session_types_v1=>command_back.
      rv_enabled = iv_runtime.
      RETURN.
    ENDIF.
    IF iv_runtime = abap_false
        OR line_exists( is_status-excluded_ucomm[ table_line = iv_ucomm ] ).
      RETURN.
    ENDIF.
    rv_enabled = xsdbool( line_exists( is_status-active_ucomm[ table_line = iv_ucomm ] ) ).
  ENDMETHOD.

  METHOD render_commandbar.
    DATA lt_commands TYPE ty_commands.
    DATA lv_buttons  TYPE string.
    DATA lv_forms    TYPE string.
    DATA lv_label    TYPE string.
    DATA lv_command  TYPE string.
    DATA lv_state    TYPE string.
    DATA lv_enabled  TYPE abap_bool.
    DATA lv_dispatch TYPE abap_bool.
    DATA lv_program_back TYPE abap_bool.
    DATA lv_selection_command TYPE string.
    DATA lv_ucomm    TYPE zif_gg_session_types_v1=>ty_ucomm.

    lv_dispatch = iv_runtime.
* Each button of the system toolbar is a function key; it sends
* the function code the status assigns to that key.
    lv_ucomm = COND #( WHEN is_status-pf_actions IS INITIAL
                       THEN zif_gg_session_types_v1=>command_back
                       ELSE VALUE #( is_status-pf_actions[ number = 3 ]-ucomm OPTIONAL ) ).
    lv_program_back = xsdbool(
      iv_runtime = abap_true
      AND line_exists( is_status-active_ucomm[ table_line = lv_ucomm ] )
      AND NOT line_exists( is_status-excluded_ucomm[ table_line = lv_ucomm ] ) ).
    lt_commands = standard_commands( ).
    LOOP AT lt_commands INTO DATA(ls_command).
      IF ls_command-separator = abap_true.
        lv_buttons = lv_buttons && '<span class="wb-command-separator" aria-hidden="true"></span>'.
      ENDIF.
* A status without function keys, like the standard list status, uses the
* standard codes; one with keys leaves the keys it does not assign inactive.
      lv_ucomm = COND #( WHEN is_status-pf_actions IS INITIAL
                         THEN ls_command-ucomm
                         ELSE VALUE #( is_status-pf_actions[ number = ls_command-key ]-ucomm OPTIONAL ) ).
      lv_enabled = is_command_enabled( iv_ucomm   = COND #( WHEN ls_command-ucomm = zif_gg_session_types_v1=>command_back
                                                            THEN ls_command-ucomm
                                                            ELSE lv_ucomm )
                                       iv_runtime = iv_runtime
                                       is_status  = is_status ).
* A selection screen's own functions are always active and submit its form:
* Save saves the entries as a variant (SPOS); Back, Exit and Cancel run
* AT SELECTION-SCREEN ON EXIT-COMMAND and leave the screen.
      CLEAR lv_selection_command.
      IF iv_select_form IS NOT INITIAL.
        lv_selection_command = SWITCH #( ls_command-ucomm
          WHEN zif_gg_session_types_v1=>command_save
            THEN |name="gg_ucomm" value="{ zif_gg_session_types_v1=>command_save_variant }"|
          WHEN zif_gg_session_types_v1=>command_back
            OR zif_gg_session_types_v1=>command_exit
            OR zif_gg_session_types_v1=>command_cancel
            THEN |name="gg_action" value="{ zif_gg_host_html_v1=>action_exit }"| ).
      ENDIF.
      IF lv_selection_command IS NOT INITIAL.
        lv_enabled = abap_true.
      ENDIF.
      lv_state = COND #( WHEN lv_enabled = abap_true THEN `` ELSE ` disabled` ).
      CLEAR lv_command.
      IF lv_selection_command IS NOT INITIAL.
        lv_label = ls_command-label.
        lv_command = | form="{ zcl_gg_host_html=>escape_attribute( iv_select_form ) }" formnovalidate { lv_selection_command }|.
      ELSEIF ls_command-ucomm = zif_gg_session_types_v1=>command_back.
        lv_label = COND #( WHEN lv_program_back = abap_true THEN `Back` WHEN iv_runtime = abap_true THEN `Return to workbench` ELSE ls_command-label ).
        IF lv_enabled = abap_true.
          IF lv_program_back = abap_true.
            lv_command = command_attributes( iv_ucomm  = lv_ucomm
                                             iv_form   = iv_content_form
                                             is_status = is_status ).
            lv_dispatch = abap_true.
          ELSE.
            lv_command = | form="{ form_workbench }"|.
          ENDIF.
        ENDIF.
      ELSE.
        lv_label = ls_command-label.
        IF lv_enabled = abap_true.
          lv_command = command_attributes( iv_ucomm  = lv_ucomm
                                           iv_form   = iv_content_form
                                           is_status = is_status ).
          lv_dispatch = abap_true.
        ENDIF.
      ENDIF.
      lv_buttons = lv_buttons &&
        |<button class="wb-command-button{ ls_command-modifier }" type="submit"{ lv_command } aria-label="{ zcl_gg_host_html=>escape_attribute( lv_label ) }" |
        && |title="{ zcl_gg_host_html=>escape_attribute( COND string( WHEN ls_command-shortcut_text IS INITIAL THEN ls_command-label
                                                                      ELSE |{ ls_command-label } ({ ls_command-shortcut_text })| ) ) }"|
        && |{ COND string( WHEN ls_command-shortcut IS NOT INITIAL THEN | aria-keyshortcuts="{ ls_command-shortcut }"| ) }{ lv_state }>| &&
        zcl_gg_host_icons=>icon( iv_name = ls_command-icon ) &&
        '</button>'.
    ENDLOOP.

* Create Session follows the page functions, on every page and always active.
* Like System > Create Session it submits the command field's form, the path
* /o takes.
    lv_buttons = lv_buttons && '<span class="wb-command-separator" aria-hidden="true"></span>' &&
      |<button class="wb-command-button wb-command-button--session" type="submit" form="{ form_transaction }" name="session" value="open" formnovalidate formtarget="_blank" |
      && |aria-label="Create Session" title="Create Session (/o)">| &&
      zcl_gg_host_icons=>icon( iv_name = `new-session` ) &&
      '</button>'.

    IF iv_runtime = abap_true OR iv_session_id IS NOT INITIAL OR iv_page_id IS NOT INITIAL.
      lv_forms = |<form id="{ form_workbench }" method="get" action="{ zcl_gg_host_html=>url( `/` ) }" hidden></form>|.
      IF lv_dispatch = abap_true.
        lv_forms = lv_forms &&
          |<form id="{ form_dispatch }" method="post" action="{ zcl_gg_host_html=>url( `/dispatch` ) }" hidden>| &&
          |<input type="hidden" name="session_id" value="{ zcl_gg_host_html=>escape_attribute( iv_session_id ) }">| &&
          |<input type="hidden" name="page_id" value="{ zcl_gg_host_html=>escape_attribute( iv_page_id ) }"></form>|.
      ENDIF.
    ENDIF.

    rv_html = '<section class="wb-commandbar" role="region" aria-label="Standard command toolbar" data-toolbar-scope="standard-command"><form id="' &&
      form_transaction && '" method="post" action="' && zcl_gg_host_html=>url( `/transaction` ) && '">' &&
      '<label class="wb-sr-only" for="ToolbarOkCode">Command</label>' &&
*     The command field is never pre-filled. A command is consumed when it is
*     submitted, so a rejected one is not echoed back for accidental resend.
*     The workbench menu has no fields of its own, so the cursor starts in the
*     command field; a running program places the cursor itself.
      |<input class="wb-command-input" id="ToolbarOkCode" name="command" type="text" placeholder="Command" autocomplete="off" value=""{
        COND string( WHEN iv_runtime = abap_false THEN ` autofocus` ) }>|.
    IF iv_session_id IS NOT INITIAL OR iv_page_id IS NOT INITIAL.
      rv_html = rv_html &&
        |<input type="hidden" name="session_id" value="{ zcl_gg_host_html=>escape_attribute( iv_session_id ) }"><input type="hidden" name="page_id" value="{ zcl_gg_host_html=>escape_attribute( iv_page_id ) }">|.
    ENDIF.
    rv_html = rv_html && '</form>' &&
      COND string( WHEN iv_error IS INITIAL THEN `` ELSE |<div id="wb-command-error" class="wb-command-error" role="alert" aria-live="assertive">{ zcl_gg_host_html=>escape_text( iv_error ) }</div>| ) &&
      lv_buttons && lv_forms && '</section>'.
  ENDMETHOD.

  METHOD status_attrs.
    CASE iv_type.
      WHEN zif_gg_session_types_v1=>message_type_warning.
        rv_attrs = ` class="wb-status-feedback wb-status-warning" role="alert" aria-live="assertive"`.
      WHEN zif_gg_session_types_v1=>message_type_success.
        rv_attrs = ` class="wb-status-feedback wb-status-success" role="status" aria-live="polite"`.
      WHEN zif_gg_session_types_v1=>message_type_info.
        rv_attrs = ` class="wb-status-feedback wb-status-info" role="status" aria-live="polite"`.
      WHEN OTHERS.
        rv_attrs = ` class="wb-status-feedback wb-status-error" role="alert" aria-live="assertive"`.
    ENDCASE.
  ENDMETHOD.

  METHOD render_message_details.
    DATA lv_rows TYPE string.

    lv_rows = |<dt>Message type</dt><dd>{ zcl_gg_host_html=>escape_text( CONV string( is_message-type ) ) }</dd>|.
    IF is_message-display_like IS NOT INITIAL.
      lv_rows = lv_rows && |<dt>Displayed like</dt><dd>{ zcl_gg_host_html=>escape_text( CONV string( is_message-display_like ) ) }</dd>|.
    ENDIF.
* A free text message has no message class, so it has nothing to show beyond
* its type.
    IF is_message-id IS NOT INITIAL.
      lv_rows = lv_rows &&
        |<dt>Message class</dt><dd>{ zcl_gg_host_html=>escape_text( condense( is_message-id ) ) }</dd>| &&
        |<dt>Message number</dt><dd>{ zcl_gg_host_html=>escape_text( CONV string( is_message-number ) ) }</dd>| &&
        |<dt>Variable 1</dt><dd>{ zcl_gg_host_html=>escape_text( CONV string( is_message-v1 ) ) }</dd>| &&
        |<dt>Variable 2</dt><dd>{ zcl_gg_host_html=>escape_text( CONV string( is_message-v2 ) ) }</dd>| &&
        |<dt>Variable 3</dt><dd>{ zcl_gg_host_html=>escape_text( CONV string( is_message-v3 ) ) }</dd>| &&
        |<dt>Variable 4</dt><dd>{ zcl_gg_host_html=>escape_text( CONV string( is_message-v4 ) ) }</dd>|.
    ENDIF.
    IF is_message-field IS NOT INITIAL.
      lv_rows = lv_rows && |<dt>Field</dt><dd>{ zcl_gg_host_html=>escape_text( condense( is_message-field ) ) }</dd>|.
    ENDIF.
    rv_html = |<div id="{ message_details_id }" class="wb-dialog" role="dialog" aria-modal="true" aria-labelledby="wb-message-details-title" hidden>| &&
      |<div class="wb-dialog-panel"><header class="wb-dialog-header"><h2 id="wb-message-details-title">Technical information</h2>| &&
      |<button class="wb-dialog-close" type="button" data-message-details-close aria-label="Close technical information">{ zcl_gg_host_icons=>icon( iv_name = 'circle-x' ) }</button></header>| &&
      |<dl>{ lv_rows }| && c_details_close.
  ENDMETHOD.

  METHOD status_group.
    DATA lv_rows TYPE string.

    LOOP AT it_rows INTO DATA(ls_row).
      lv_rows = lv_rows && |<dt>{ zcl_gg_host_html=>escape_text( ls_row-label ) }</dt><dd>{ zcl_gg_host_html=>escape_text( ls_row-value ) }</dd>|.
    ENDLOOP.
    rv_html = |<section aria-labelledby="{ system_status_id }-{ iv_id }"><h3 id="{ system_status_id }-{ iv_id }">| &&
      |{ zcl_gg_host_html=>escape_text( iv_title ) }</h3><dl>{ lv_rows }</dl></section>|.
  ENDMETHOD.

  METHOD render_session_actions.
    IF zcl_gg_host_windows=>enabled( ) = abap_false.
      RETURN.
    ENDIF.
* The entries submit the command field's form, so they take the same path as
* /o and /i typed into it. In a browser tab the new session opens in a new
* tab; the preview's shell opens it in a frame of its own.
    rv_html = |<button class="wb-menu-action" type="submit" role="menuitem" form="{ form_transaction }" name="session" value="open" formnovalidate formtarget="_blank" data-session-action>Create Session</button>| &&
      |<button class="wb-menu-action" type="submit" role="menuitem" form="{ form_transaction }" name="session" value="end" formnovalidate data-session-action{
        COND string( WHEN zcl_gg_host_windows=>count( ) <= 1 THEN ` disabled` ) }>End Session</button>| &&
      '<span class="wb-menu-separator" role="separator"></span>'.
  ENDMETHOD.

  METHOD render_system_status.
    DATA lt_system TYPE ty_status_rows.
    DATA lv_database TYPE string.

    lt_system = VALUE #(
      ( label = `System ID` value = sy-sysid )
      ( label = `Release`   value = sy-saprl ) ).
    IF is_status-status IS NOT INITIAL.
      APPEND VALUE #( label = `GUI status` value = is_status-status ) TO lt_system.
    ENDIF.
    IF sy-dbsys IS NOT INITIAL.
      lv_database = status_group(
        iv_id    = `database`
        iv_title = `Database data`
        it_rows  = VALUE #( ( label = `Database system` value = sy-dbsys ) ) ).
    ENDIF.

    rv_html = |<div id="{ system_status_id }" class="wb-dialog" role="dialog" aria-modal="true" aria-labelledby="{ system_status_id }-title" hidden>| &&
      |<div class="wb-dialog-panel wb-system-status"><header class="wb-dialog-header"><h2 id="{ system_status_id }-title">System: Status</h2>| &&
      |<button class="wb-dialog-close" type="button" data-system-status-close aria-label="Close system status">{ zcl_gg_host_icons=>icon( iv_name = 'circle-x' ) }</button></header>| &&
* Dates and times read DD.MM.YYYY and HH:MM:SS.
      status_group(
        iv_id    = `usage`
        iv_title = `Usage data`
        it_rows  = VALUE #(
          ( label = `Client`      value = sy-mandt )
          ( label = `User`        value = sy-uname )
          ( label = `Language`    value = sy-langu )
          ( label = `System date` value = |{ sy-datum+6(2) }.{ sy-datum+4(2) }.{ sy-datum(4) }| )
          ( label = `System time` value = |{ sy-uzeit(2) }:{ sy-uzeit+2(2) }:{ sy-uzeit+4(2) }| )
          ( label = `Time zone`   value = sy-zonlo ) ) ) &&
      status_group(
        iv_id    = `system`
        iv_title = `System data`
        it_rows  = lt_system ) &&
      status_group(
        iv_id    = `host`
        iv_title = `Host data`
        it_rows  = VALUE #( ( label = `Server name` value = sy-host ) ) ) &&
      lv_database && `</div></div>`.

* The System menu opens on click and closes on a click elsewhere or Escape.
* While the dialog is open it keeps the keyboard, as the message details do:
* Escape closes it before the shell would read Escape as Cancel.
    rv_html = rv_html
              && '<script>(function(){var toggle=document.querySelector("[data-system-menu]");var menu=document.getElementById("wb-system-menu");var open=document.querySelector("[data-system-status-open]");'
              && 'var dialog=document.getElementById("'
              && system_status_id
              && '");if(!toggle||!menu||!open||!dialog){return;}var close=dialog.querySelector("[data-system-status-close]");' &&
      'var setMenu=function(show){menu.hidden=!show;toggle.setAttribute("aria-expanded",String(show));};' &&
      'toggle.addEventListener("click",function(){setMenu(menu.hidden);if(!menu.hidden){(menu.querySelector(".wb-menu-action:not(:disabled)")||open).focus();}});' &&
      'menu.addEventListener("click",function(event){if(event.target.closest("[data-session-action]")){setMenu(false);}});' &&
      'document.addEventListener("click",function(event){if(!menu.hidden&&!toggle.parentNode.contains(event.target)){setMenu(false);}});' &&
      'var hide=function(){if(dialog.hidden){return;}dialog.hidden=true;toggle.focus();};' &&
      'open.addEventListener("click",function(){setMenu(false);dialog.hidden=false;close.focus();});close.addEventListener("click",hide);dialog.addEventListener("click",function(event){if(event.target===dialog){hide();}'
      && '});' &&
      'window.addEventListener("keydown",function(event){if(!menu.hidden&&event.key==="Escape"){event.preventDefault();event.stopPropagation();setMenu(false);toggle.focus();return;}if(dialog.hidden){return;}'
      && 'event.stopPropagation();if(event.key==="Escape"){event.preventDefault();hide();}else if(event.key==="Tab"){event.preventDefault();close.focus();}},true);}());</script>'.
  ENDMETHOD.

  METHOD with_status_message.
    DATA lt_footers TYPE match_result_tab.
    DATA lv_from TYPE i.
    DATA lv_to TYPE i.
    DATA lv_end TYPE i.
    DATA lv_rest TYPE i.

    rv_html = iv_html.
* The page's own status bar is the last one: a program's output comes before it.
    FIND ALL OCCURRENCES OF c_statusbar_open IN iv_html RESULTS lt_footers.
    IF lt_footers IS INITIAL.
      RETURN.
    ENDIF.
    lv_from = lt_footers[ lines( lt_footers ) ]-offset + strlen( c_statusbar_open ).
    FIND FIRST OCCURRENCE OF c_status_context IN SECTION OFFSET lv_from OF iv_html MATCH OFFSET lv_to.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    FIND FIRST OCCURRENCE OF c_statusbar_close IN SECTION OFFSET lv_to OF iv_html MATCH OFFSET lv_end.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lv_end = lv_end + strlen( c_statusbar_close ).
* The technical information of the old message goes with it; the new one has
* none.
    lv_rest = lv_end.
    IF substring( val = iv_html
                  off = lv_end ) CP |<div id="{ message_details_id }"*|.
      FIND FIRST OCCURRENCE OF c_details_close IN SECTION OFFSET lv_end OF iv_html MATCH OFFSET lv_rest.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      lv_rest = lv_rest + strlen( c_details_close ).
    ENDIF.
    rv_html = substring( val = iv_html
                         len = lv_from )
              && status_feedback( iv_message = iv_message
                                  iv_type    = iv_type )
              && substring( val = iv_html
                            off = lv_to
                            len = lv_end - lv_to )
              && substring( val = iv_html
                            off = lv_rest ).
  ENDMETHOD.

  METHOD status_feedback.
    DATA lv_icon TYPE string.

    IF iv_message IS INITIAL.
      rv_html = |<span id="{ status_message_id }" class="wb-status-feedback" aria-live="polite"></span>|.
      RETURN.
    ENDIF.
* The icon takes the colour of the message type; the title carries the full
* text when the bar has to cut it short.
    lv_icon = message_icon( iv_type ).
    rv_html = |<span id="{ status_message_id }"{ status_attrs( iv_type ) } title="{ zcl_gg_host_html=>escape_attribute( iv_message ) }"{ iv_details_attrs }>| &&
      zcl_gg_host_icons=>icon( lv_icon ) &&
      |<span class="wb-status-text">{ zcl_gg_host_html=>escape_text( iv_text = iv_message ) }</span></span>|.
  ENDMETHOD.

  METHOD message_icon.
    rv_icon = SWITCH #( iv_type
      WHEN zif_gg_session_types_v1=>message_type_success THEN `circle-check`
      WHEN zif_gg_session_types_v1=>message_type_info THEN `info-circle`
      WHEN zif_gg_session_types_v1=>message_type_warning THEN `alert-triangle`
      ELSE `alert-octagon` ).
  ENDMETHOD.

  METHOD render_bottom.
    DATA lv_feedback TYPE string.
    DATA lv_details TYPE string.
    DATA lv_details_attrs TYPE string.

    IF iv_message IS NOT INITIAL AND is_message IS NOT INITIAL.
      lv_details = render_message_details( is_message ).
      lv_details_attrs = | aria-haspopup="dialog" aria-controls="{ message_details_id }"|.
    ENDIF.

    lv_feedback = status_feedback( iv_message       = iv_message
                                   iv_type          = iv_type
                                   iv_details_attrs = lv_details_attrs ).
    rv_html = c_statusbar_open
              && lv_feedback
              && c_status_context && '<span>System:&nbsp;' &&
      zcl_gg_host_html=>escape_text( CONV string( sy-sysid ) ) &&
      '</span><span>Client:&nbsp;' &&
      zcl_gg_host_html=>escape_text( CONV string( sy-mandt ) ) &&
      '</span><span>User:&nbsp;' &&
      zcl_gg_host_html=>escape_text( CONV string( sy-uname ) ) &&
      '</span></div></footer>'
              && lv_details
* Date and time fields go back to their internal form on submit, in the
* capture phase on the window: before the session shell, which listens there
* too and builds the request from the form, and before the browser sends it.
              && '</div><script>(function(){var feedback=document.querySelector(".wb-status-feedback");var statusTypes={E:"wb-status-error",A:"wb-status-error",X:"wb-status-error",W:"wb-status-warning",'
              && 'S:"wb-status-success",I:"wb-status-info"};function announce(text,type){feedback.textContent=text;feedback.classList.remove("wb-status-error","wb-status-warning","wb-status-success","wb-status-info");'
              && 'if(statusTypes[type]){feedback.classList.add(statusTypes[type]);}var urgent=type==="E"||type==="A"||type==="X"||type==="W";feedback.setAttribute("role",urgent?"alert":"status");'
              && 'feedback.setAttribute("aria-live",urgent?"assertive":"polite");feedback.style.animation="none";void feedback.offsetWidth;feedback.style.animation="";}var normalizeAbapFields=function(form){form.querySe'
              && 'lectorAll("[data-abap-type]").forEach(function(field){var type=field.getAttribute("data-abap-type");var value=field.value.trim();var match;if(type==="D"){match=value.match(/^(\\d{2})[.\\/-](\\d{2}'
              && ')[.\\/-](\\d{4})$/);if(match){field.value=match[3]+match[2]+match[1];}}else if(type==="T"){match=value.match(/^(\\d{2})[:.](\\d{2})[:.](\\d{2})$/);if(match){field.value=match[1]+match[2]+match[3];}}});'
              && '};window.addEventListener("submit",function(event){var form=event.target;if(form&&form.tagName==="FORM"){normalizeAbapFields(form);}},true);'
              && 'document.querySelectorAll(".wb-command-button,'
              && '.wb-toolbar-button").forEach(function(button){button.addEventListener("click",function(){if(button.disabled){return;}announce((button.getAttribute("title")||button.getAttribute("aria-label")||"Command"'
              && ')+" pressed");});});document.addEventListener("keydown",function(event){if(event.defaultPrevented||(event.key!=="F3"&&event.code!=="F3")){return;}'
              && 'var back=document.querySelector(event.shiftKey?".wb-command-button--exit:not(:disabled)":".wb-command-button--back:not(:disabled)");'
              && 'if(!back){return;}event.preventDefault();back.click();});document.addEventListener("keydown",function(event){if(event.key!=="F4"&&event.code!=="F4"){return;}var field=document.activeElement;'
              && 'if(!field){return;}var group=field.closest(".gg-dynpro-field,.gg-field,.gg-range");if(!group){return;}var help=group.querySelector(".gg-help-button:not(:disabled)");if(!help){return;}'
              && 'event.preventDefault();help.click();});}());</script></body></html>'.
    REPLACE ALL OCCURRENCES OF 'document.querySelectorAll(".wb-command-button,.wb-toolbar-button").forEach(function(button){button.addEventListener("click",function(){if(button.disabled){return;}'
                               && 'announce((button.getAttribute("title")||button.getAttribute("aria-label")||"Command")+" pressed");});});' IN rv_html WITH ''.
    REPLACE ALL OCCURRENCES OF 'announce((button.getAttribute("title")||button.getAttribute("aria-label")||"Command")+" pressed");' IN rv_html WITH ''.
* Value help: a picked row fills the field it names. A select-option's help
* names the option, whose field on the page is its -LOW field.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>document.addEventListener("input",function(event){'
      && 'var field=event.target;if(!field.matches||!field.matches("[data-paired-radio]")||!field.form){return;}var name=field.getAttribute("data-paired-radio");'
      && 'var radio=Array.from(field.form.querySelectorAll("input[type=radio]:not(:disabled)")).find(function(input){return input.value===name;});'
      && 'if(radio){radio.checked=true;}});</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var modal=document.querySelector(".gg-value-help-modal");if(!modal){return;}var fieldFor=function(name){if(!name){return null;}'
                                                                 && 'var fields=document.querySelectorAll("input:not([type=hidden]),select,textarea");for(var i=0;i<fields.length;i++){'
                                                                 && 'if(fields[i].getAttribute("data-abap-name")===name||fields[i].getAttribute("name")===name){return fields[i];}}'
                                                                 && 'return /-LOW$/.test(name)?null:fieldFor(name+"-LOW")||fieldFor(name+"-1-LOW");};'
                                                                 && 'var dismiss=function(field){modal.hidden=true;modal.setAttribute("aria-hidden","true");if(field){field.focus();}};'
                                                                 && 'var close=modal.querySelector("[data-value-help-close]");if(close){close.focus();close.addEventListener("click",'
                                                                 && 'function(event){event.preventDefault();dismiss(fieldFor(modal.getAttribute("data-help-field")));});}modal.addEventListener("click",'
                                                                 && 'function(event){if(event.target===modal){dismiss(fieldFor(modal.getAttribute("data-help-field")));}});'
                                                                 && 'var rows=Array.from(modal.querySelectorAll(".gg-value-help li"));var selected=null;'
                                                                 && 'var select=function(row){if(selected){selected.setAttribute("aria-selected","false");}selected=row;'
                                                                 && 'if(row){row.setAttribute("aria-selected","true");}};'
                                                                 && 'var pick=function(row){if(!row){return;}'
                                                                 && 'var field=fieldFor(row.getAttribute("data-name")||modal.getAttribute("data-help-field"));if(!field){return;}var picked=row.getAttribute("data-value");'
                                                                 && 'field.value=picked===null?row.textContent.trim():picked;field.dispatchEvent(new Event("input",{bubbles:true}));field.dispatchEvent(new Event("change",'
                                                                 && '{bubbles:true}));dismiss(field);};'
                                                                 && 'var visibleRows=function(){return rows.filter(function(row){return !row.hidden;});};'
                                                                 && 'rows.forEach(function(row){row.addEventListener("focus",function(){select(row);});row.addEventListener("click",function(){row.focus();});'
                                                                 && 'row.addEventListener("dblclick",function(){pick(row);});row.addEventListener("keydown",function(event){'
                                                                 && 'if(event.key==="Enter"||event.key===" "){event.preventDefault();pick(row);return;}'
                                                                 && 'if(event.key==="ArrowDown"||event.key==="ArrowUp"){'
                                                                 && 'event.preventDefault();var visible=visibleRows();var next=visible[visible.indexOf(row)+(event.key==="ArrowDown"?1:-1)];'
                                                                 && 'if(next){next.focus();}}});});'
                                                                 && 'var button=modal.querySelector("[data-value-help-select]");button.addEventListener("click",function(){pick(selected);});'
                                                                 && 'var filter=modal.querySelector("[data-value-help-filter]");if(!filter){if(rows.length){rows[0].focus();}return;}'
                                                                 && 'var refresh=function(){var term=filter.value.trim().toUpperCase();rows.forEach(function(row){row.hidden='
                                                                 && '!(row.getAttribute("data-value")+" "+row.textContent).toUpperCase().includes(term);});'
                                                                 && 'var first=visibleRows()[0];if(!selected||selected.hidden){select(first||null);}button.disabled=!first;'
                                                                 && 'modal.querySelector("[data-value-help-empty]").hidden=!!first;};'
                                                                 && 'var field=fieldFor(modal.getAttribute("data-help-field"));filter.value=field?field.value:"";'
                                                                 && 'filter.addEventListener("input",refresh);filter.addEventListener("keydown",function(event){'
                                                                 && 'if(event.key==="ArrowDown"&&selected){event.preventDefault();selected.focus();}'
                                                                 && 'if(event.key==="Enter"){event.preventDefault();pick(selected);}});refresh();filter.focus();filter.select();'
                                                                 && '}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var modalFor=function(name){var modals=document.querySelectorAll("[data-range-editor-modal]");for(var i=0;i<modals.length;'
                                                                 && 'i++){if(modals[i].getAttribute("data-range-editor-modal")===name){return modals[i];}}return null;};var listFor=function(name){var lists=document.query'
                                                                 && 'SelectorAll("[data-range-list]");for(var i=0;i<lists.length;i++){if(lists[i].getAttribute("data-range-list")===name){return lists[i];}}return null;};'
                                                                 && 'var rowField=function(row,suffix){var fields=row.querySelectorAll("[name]");for(var i=0;i<fields.length;i++){var name=fields[i].getAttribute("name")||'
                                                                 && '"";if(name.slice(-suffix.length-1)==="-"+suffix){return fields[i];}}return null;};var editorRows=function(modal){return Array.prototype.slice.call(mod'
                                                                 && 'al.querySelectorAll(".gg-range-editor-row"));};var renameEditorRow=function(row,name,index){row.setAttribute("data-editor-index",String(index));'
                                                                 && 'var fields=row.querySelectorAll("[name]");for(var i=0;i<fields.length;i++){var suffix=(fields[i].getAttribute("name")||"").split("-").pop();'
                                                                 && 'fields[i].name="gg_editor_"+name+"-"+index+"-"+suffix;}};var addEditorRow=function(modal,name){var rows=editorRows(modal);'
                                                                 && 'var copy=rows[0].cloneNode(true);renameEditorRow(copy,name,rows.length+1);var low=rowField(copy,"LOW");var high=rowField(copy,"HIGH");'
                                                                 && 'if(low){low.value="";}if(high){high.value="";}var sign=rowField(copy,"SIGN");var option=rowField(copy,"OPTION");if(sign){sign.value="I";}'
                                                                 && 'if(option){option.value="EQ";}modal.querySelector(".gg-range-editor-list").appendChild(copy);};var syncEditor=function(modal,'
                                                                 && 'name){var main=listFor(name);if(!main){return;}var mainRows=Array.prototype.slice.call(main.querySelectorAll(".gg-range-row"));'
                                                                 && 'var rows=editorRows(modal);while(rows.length<mainRows.length){addEditorRow(modal,name);rows=editorRows(modal);}while(rows.length>'
                                                                 && 'mainRows.length&&rows.length>1){rows.pop().remove();rows=editorRows(modal);}for(var i=0;i<mainRows.length;i++){var source=mainRows[i];'
                                                                 && 'var target=rows[i];var low=rowField(source,"LOW");var high=rowField(source,"HIGH");var targetLow=rowField(target,"LOW");'
                                                                 && 'var targetHigh=rowField(target,"HIGH");var sign=rowField(source,"SIGN");var option=rowField(source,"OPTION");if(targetLow){targetLow.value=low?low.val'
                                                                 && 'ue:"";}if(targetHigh){targetHigh.value=high?high.value:"";}if(rowField(target,"SIGN")){rowField(target,"SIGN").value=sign?sign.value:"I";}'
                                                                 && 'if(rowField(target,"OPTION")){rowField(target,"OPTION").value=option?option.value:"EQ";}}};var renameMainRow=function(row,name,index,'
                                                                 && 'total){var base=name+(total===1&&index===1?"":"-"+index);var fields=row.querySelectorAll("[name]");for(var i=0;i<fields.length;'
                                                                 && 'i++){var suffix=(fields[i].getAttribute("name")||"").split("-").pop();fields[i].name=base+"-"+suffix;if(fields[i].id){fields[i].id=fields[i].name;}}};'
                                                                 && 'var closeEditor=function(modal,focus){modal.hidden=true;modal.setAttribute("aria-hidden","true");if(focus){focus.focus();}};'
                                                                 && 'var applyEditor=function(modal,name){var main=listFor(name);if(!main){return;}var rows=editorRows(modal);var selected=[];for(var i=0;i<rows.length;'
                                                                 && 'i++){var low=rowField(rows[i],"LOW");var high=rowField(rows[i],"HIGH");if((low&&low.value!=="")||(high&&high.value!=="")){selected.push(rows[i]);}}'
                                                                 && 'if(!selected.length){selected=[rows[0]];}var template=main.querySelector(".gg-range-row");if(!template){return;}template=template.cloneNode(true);'
                                                                 && 'main.innerHTML="";for(var j=0;j<selected.length;j++){var row=template.cloneNode(true);renameMainRow(row,name,j+1,selected.length);'
                                                                 && 'var sourceLow=rowField(selected[j],"LOW");var sourceHigh=rowField(selected[j],"HIGH");var targetLow=rowField(row,"LOW");var targetHigh=rowField(row,'
                                                                 && '"HIGH");var sourceSign=rowField(selected[j],"SIGN");var sourceOption=rowField(selected[j],"OPTION");var targetSign=rowField(row,"SIGN");'
                                                                 && 'var targetOption=rowField(row,"OPTION");if(targetLow){targetLow.value=sourceLow?sourceLow.value:"";}if(targetHigh){targetHigh.value=sourceHigh?sourceH'
                                                                 && 'igh.value:"";}if(targetSign){targetSign.value=sourceSign?sourceSign.value:"I";}if(targetOption){targetOption.value=sourceOption?sourceOption.value:"EQ'
                                                                 && '";}main.appendChild(row);}var focus=rowField(main.querySelector(".gg-range-row"),"LOW");closeEditor(modal,focus);};'
                                                                 && 'var openEditor=function(button){var name=button.getAttribute("data-range-editor-open");var modal=modalFor(name);if(!modal){return;}syncEditor(modal,'
                                                                 && 'name);modal.hidden=false;modal.removeAttribute("aria-hidden");var first=modal.querySelector("input,select");if(first){first.focus();}};'
                                                                 && 'document.querySelectorAll("[data-range-editor-open]").forEach(function(button){button.addEventListener("click",function(){openEditor(button);});});'
                                                                 && 'document.querySelectorAll("[data-range-editor-modal]").forEach(function(modal){var name=modal.getAttribute("data-range-editor-modal");'
                                                                 && 'var closeButtons=modal.querySelectorAll("[data-range-editor-close],[data-range-editor-cancel]");for(var i=0;i<closeButtons.length;'
                                                                 && 'i++){closeButtons[i].addEventListener("click",function(){closeEditor(modal);});}var add=modal.querySelector("[data-range-editor-add]");'
                                                                 && 'if(add){add.addEventListener("click",function(){addEditorRow(modal,name);});}var apply=modal.querySelector("[data-range-editor-apply]");'
                                                                 && 'if(apply){apply.addEventListener("click",function(){applyEditor(modal,name);});}modal.addEventListener("click",'
                                                                 && 'function(event){if(event.target===modal){closeEditor(modal);}});modal.addEventListener("click",function(event){var remove=event.target.closest?event.t'
                                                                 && 'arget.closest("[data-range-editor-remove]"):null;if(!remove){return;}var rows=editorRows(modal);if(rows.length>'
                                                                 && '1){remove.closest(".gg-range-editor-row").remove();}else{var row=rows[0];var low=rowField(row,"LOW");var high=rowField(row,"HIGH");'
                                                                 && 'if(low){low.value="";}if(high){high.value="";}}});});document.addEventListener("keydown",function(event){if(event.key!=="Escape"){return;}'
                                                                 && 'var modals=document.querySelectorAll("[data-range-editor-modal]");for(var i=0;i<modals.length;i++){if(!modals[i].hidden){closeEditor(modals[i]);'
                                                                 && 'event.preventDefault();return;}}});}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var visible=function(element){return element&&!element.disabled&&element.offsetParent!==null;};'
                                                                 && 'var formFor=function(field){return field&&field.closest("form")||document.querySelector(".gg-page--dynpro form,.gg-page--selection form,'
                                                                 && '.gg-page--list form");};var fieldName=function(field){return field&&field.getAttribute("data-abap-name")||field&&field.getAttribute("name");};'
                                                                 && 'var post=function(field,name,value){var form=formFor(field);if(!form){return false;}var button=document["cr"+"eateElement"]("button");'
                                                                 && 'button.type="submit";button.name=name;button.value=value;button.formNoValidate=true;button.hidden=true;form.appendChild(button);button.click();'
                                                                 && 'return true;};var click=function(selector){var button=document.querySelector(selector);if(!visible(button)){return false;}button.click();return true;}'
                                                                 && ';var execute=function(){return click("button[data-key=\"F8\"]:not(:disabled),button[name=\"gg_ucomm\"][value=\"ONLI\"]:not(:disabled)");};'
                                                                 && 'var move=function(field,direction){var root=field&&field.closest("[role=\"tree\"],.gg-alv,[data-table-control]");if(!root){return false;}'
                                                                 && 'var items=Array.prototype.slice.call(root.querySelectorAll("[role=\"treeitem\"],[role=\"row\"],[tabindex=\"0\"],button,input,'
                                                                 && 'select")).filter(visible);var current=field.closest("[role=\"treeitem\"],[role=\"row\"]")||field;var index=items.indexOf(current);'
                                                                 && 'if(index<0){index=items.indexOf(field);}if(index<0){return false;}var target=items[index+direction];if(!target){return false;}'
                                                                 && 'if(!target.hasAttribute("tabindex")){target.setAttribute("tabindex","0");}target.focus();return true;};document.addEventListener("keydown",'
                                                                 && 'function(event){var field=document.activeElement;if(event.key==="F1"||event.code==="F1"){var name=fieldName(field);'
                                                                 && 'if(name&&field.matches("input:not([type=hidden]),select,textarea")&&post(field,"gg_action","HELP:"+name)){event.preventDefault();return;}}'
                                                                 && 'if(event.key==="F8"||event.code==="F8"){if(execute()){event.preventDefault();return;}}'
                                                                 && 'if(!event.defaultPrevented&&!event.shiftKey&&!event.altKey&&(event.ctrlKey&&(event.key==="s"||event.key==="S")||!event.ctrlKey&&event.key==="F11")){'
                                                                 && 'if(click(".wb-command-button--save:not(:disabled)")){event.preventDefault();return;}}'
                                                                 && 'if(!event.defaultPrevented&&!event.shiftKey&&!event.altKey&&event.ctrlKey&&(event.key==="p"||event.key==="P")){'
                                                                 && 'if(click(".wb-command-button--print:not(:disabled)")){event.preventDefault();return;}}if(event.altKey&&event.key==="F4"){if(click(".wb-command-button-'
                                                                 && '-exit:not(:disabled)")||click("button[name=\"gg_action\"][value=\"EXIT\"]:not(:disabled)")){event.preventDefault();return;}}'
                                                                 && 'var box=Array.from(document.querySelectorAll(".gg-dialog-modal:not([hidden]),.gg-alv-layout-dialog")).pop();if(box){'
      && 'if(event.key==="Escape"||event.key==="F12"){box.querySelector(".gg-dialog-close").click();event.preventDefault();return;}'
      && 'var go=box.querySelector("[aria-label=Continue]");if(go&&event.key==="Enter"&&field&&!field.matches("input,button,select,textarea")){'
      && 'go.click();event.preventDefault();return;}'
      && 'if(event.key==="Enter"&&box.contains(field)&&field.matches("input")&&box.matches(".gg-alv-layout-dialog")){var first=box.querySelector("footer button");'
      && 'if(first){first.click();event.preventDefault();return;}}}'
      && 'if(event.key==="Escape"||event.key==="F12"&&!event.shiftKey&&!event.defaultPrevented){'
                                                                 && 'var modal=document.querySelector(".gg-value-help-modal:not([hidden])");if(modal){var close=modal.querySelector("[data-value-h'
                                                                 && 'elp-close]");if(close){close.click();event.preventDefault();return;}}if(document.querySelector("[data-range-editor-modal]:not([hidden])")){return;}'
                                                                 && 'if(click(".wb-command-button--cancel:not(:disabled)")||click("button[name=\"gg_ac'
                                                                 && 'tion\"][value=\"EXIT\"]:not(:disabled)")){event.preventDefault();return;}}if(event.key==="Enter"&&field&&field.matches("input[type=text],'
                                                                 && 'input[type=password],input[type=date],input[type=time]")){var form=formFor(field);if(form){if(form.requestSubmit){form.requestSubmit();}'
                                                                 && 'else{var submit=form.querySelector("button[type=\"submit\"]:not(:disabled)");if(submit){submit.click();}}event.preventDefault();return;}}'
* Enter with the focus on no field or button sends the screen, too: it confirms
* a warning on a screen that has no input field.
                                                                 && 'if(event.key==="Enter"&&(!field||field===document.body)&&!document.querySelector("[role=dialog]:not([hidden]),[role=alertdialog]")){'
                                                                 && 'var screen=document.getElementById("gg-dynpro-form");if(screen&&screen.requestSubmit){screen.requestSubmit();event.preventDefault();return;}}'
                                                                 && 'if(event.key==="ArrowDown"||event.key==="ArrowUp"){if(move(field,event.key==="ArrowDown"?1:-1)){event.preventDefault();}}},true);'
                                                                 && 'document.addEventListener("keydown",function(event){var modal=document.querySelector(".gg-value-help-modal:not([hidden])");'
                                                                 && 'if(!modal||event.key!=="Tab"){return;}var focusables=Array.prototype.slice.call(modal.querySelectorAll("button,input,select,textarea,'
                                                                 && '[tabindex=\"0\"]")).filter(visible);if(!focusables.length){return;}var index=focusables.indexOf(document.activeElement);'
                                                                 && 'var next=focusables[(index+(event.shiftKey?-1:1)+focusables.length)%focusables.length];next.focus();event.preventDefault();},true);}());</script>'
                                                                 && '</body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var message=document.getElementById("wb-status-message");if(!message){return;}var fit=function(){if(document.activeElement===message)'
                                                                 && '{return;}message.classList.remove("wb-status-feedback--clipped");var clipped=message.textContent!==""&&message.scrollWidth>message.clientWidth;'
                                                                 && 'message.classList.toggle("wb-status-feedback--clipped",clipped);if(clipped){message.tabIndex=0;}else{message.removeAttribute("tabindex");}};fit();'
                                                                 && 'window.addEventListener("resize",fit);message.addEventListener("blur",fit);}());</script></body></html>'.
* Double-clicking the status bar message opens its technical information. While
* the dialog is open it keeps the keyboard: Escape closes it, before the shell
* would read Escape as Cancel, and no shell shortcut reaches the page behind it.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var message=document.getElementById("wb-status-message");var details=document.getElementById("wb-message-details");'
                                                                 && 'if(!message||!details){return;}var close=details.querySelector("[data-message-details-close]");var returnFocus=null;' &&
      'var hide=function(){if(details.hidden){return;}details.hidden=true;if(returnFocus&&returnFocus.focus){returnFocus.focus();}returnFocus=null;};' &&
      'var show=function(){var selection=window.getSelection&&window.getSelection();if(selection){selection.removeAllRanges();}returnFocus=document.activeElement;details.hidden=false;close.focus();};' &&
      'message.addEventListener("dblclick",function(event){event.preventDefault();show();});close.addEventListener("click",hide);details.addEventListener("click",function(event){if(event.target===details){hide();}});' &&
      'window.addEventListener("keydown",function(event){if(details.hidden){return;}event.stopPropagation();if(event.key==="Escape"){event.preventDefault();hide();}else if(event.key==="Tab"){event.preventDefault();'
      && 'close.focus();}},true);}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>document.addEventListener("click",function(e){var b=e.target.closest&&e.target.closest("[data-hierseq-toggle]");if(!b){return;}'
                                                                 && 'var row=b.closest("tr"),expanded=b.getAttribute("aria-expanded")!=="true";b.setAttribute("aria-expanded",String(expanded));'
                                                                 && 'for(var next=row.nextElementSibling;next&&next.getAttribute("data-level")==="2";next=next.nextElementSibling){next.hidden=!expanded;}});</script>'
                                                                 && '</body></html>'.
    REPLACE ALL OCCURRENCES OF 'var feedback=document.querySelector(".wb-status-feedback");' IN rv_html WITH 'var hostForm=document.querySelector(".gg-page--selection form");if(hostForm){hostForm.id="gg-host-form";}'
                                                                                                             && 'var feedback=document.querySelector(".wb-status-feedback");'.
    REPLACE ALL OCCURRENCES OF 'document.createElement("button")' IN rv_html WITH 'document["cr"+"eateElement"]("button")'.
    REPLACE ALL OCCURRENCES OF '\\d' IN rv_html WITH '\d'.
    REPLACE ALL OCCURRENCES OF '\\/' IN rv_html WITH '\/'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var deduplicate=function(){var lists=document.querySelectorAll("[data-range-list]");for(var i=0;i<lists.length;'
                                                                 && 'i++){var rows=lists[i].querySelectorAll(".gg-range-row");for(var j=1;j<rows.length;j++){var button=rows[j].querySelector("[data-range-editor-open]");'
                                                                 && 'if(button){button.remove();}}}};var buttons=document.querySelectorAll("[data-range-editor-apply]");for(var k=0;k<buttons.length;'
      && 'k++){buttons[k].addEventListener("click",function(){deduplicate();});}}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){document.querySelectorAll("[data-selection-ucomm]").forEach(function(field){field.addEventListener("change",'
      && 'function(){var ucomm=field.getAttribute("data-selection-ucomm"),form=field.closest("form");if(!ucomm||!form){return;}'
      && 'var button=document["cr"+"eateElement"]("button");button.type="submit";button.name="gg_ucomm";button.value=ucomm;button.formNoValidate=true;'
      && 'button.hidden=true;form.appendChild(button);button.click();});});}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var trees=document.querySelectorAll(".gg-alv-tree table[role=\"tree\"]");var rows=function(t){return Array.prototype.slice.call(t.que'
      && 'rySelectorAll("tbody tr[role=\"treeitem\"]"));};var emit=function(n,r,x){var d={controlId:r&&r.closest("table").getAttribute("data-gg-control-id")||""'
      && ',nodeKey:r&&r.getAttribute("data-node-key")||""};for(var k in x){d[k]=x[k];}document.dispatchEvent(new CustomEvent(n,{detail:d,bubbles:true}));};'
      && 'var update=function(t){var open=[];rows(t).forEach(function(r){var l=parseInt(r.getAttribute("aria-level")||"1",10),v=l===1||open[l-1]===true;'
      && 'r.hidden=!v;open[l]=v&&r.getAttribute("aria-expanded")==="true";open.length=l+1;});};var field=function(x){var c=x.closest?x.closest("td[data-fieldname]"):null;'
      && 'return c?c.getAttribute("data-fieldname"):"";};var select=function(t,r,a,c){if(r.getAttribute("data-tree-selection'
      && '")!=="multiple"||!a){t.querySelectorAll("tr[aria-selected=\"true\"]").forEach(function(x){x.setAttribute("aria-selected","false");'
      && 'x.removeAttribute("aria-current");});}r.setAttribute("aria-selected","true");r.setAttribute("aria-current","true");emit("gg-alv-tree-select",r,'
      && '{fieldname:c||"",selectedKeys:rows(t).filter(function(x){return x.getAttribute("aria-selected")==="true";}).map(function(x){return x.getAttribute("data-node-key");})}'
      && ');};trees.forEach(function(t){update(t);t.addEventListener("click",function(e){if(e.button!==0){return;}var x=e.target,'
      && 'r=x.closest?x.closest("tr[role=\"treeitem\"]"):null,a=x.closest?x.closest("[data-tree-action]"):null;if(!r){return;}'
      && 'if(a&&a.getAttribute("data-tree-action")==="toggle"){var ex=r.getAttribute("aria-expanded")!=="true";r.setAttribute("aria-expanded",'
      && 'ex?"true":"false");var b=a;b.setAttribute("aria-label",(ex?"Collapse ":"Expand ")+(r.querySelector(".gg-tree-node-label")||{}).textContent||"");'
      && 'update(t);emit("gg-alv-tree-toggle",r,{expanded:ex});e.preventDefault();return;}if(a&&a.getAttribute("data-tree-action")==="link"){emit("gg-alv-tree-l'
      && 'ink-click",r,{fieldname:a.getAttribute("data-item-name")||""});e.preventDefault();return;}if(a&&a.getAttribute("data-tree-action")==="button"){emit("g'
      && 'g-alv-tree-item-button",r,{fieldname:a.getAttribute("data-item-name")||""});e.preventDefault();return;}select(t,r,e.ctrlKey||e.metaKey,field(x));});'
      && 't.addEventListener("dblclick",function(e){var x=e.target,r=x.closest?x.closest("tr[role=\"treeitem\"]"):null,f=field(x);'
      && 'if(r){emit(f&&t.getAttribute("data-item-selection")==="true"?"gg-alv-tree-item-double-click":"gg-alv-tree-node-double-click",r,'
      && '{fieldname:f});}});t.addEventListener("change",function(e){var x=e.target,'
      && 'r=x.closest?x.closest("tr[role=\"treeitem\"]"):null;if(r&&x.matches("input[type=\"checkbox\"]")){emit("gg-alv-tree-checkbox-change",r,'
      && '{fieldname:x.getAttribute("aria-label")||"",checked:x.checked});}});t.addEventListener("keydown",function(e){var r=e.target.closest?e.target.closest("'
      && 'tr[role=\"treeitem\"]"):null,v=rows(t).filter(function(x){return !x.hidden;}),i=v.indexOf(r),z;if(!r){return;}if(e.key==="ArrowRight"){if(r.getAttribu'
      && 'te("data-has-children")==="true"&&r.getAttribute("aria-expanded")==="false"){r.querySelector("[data-tree-action=\"toggle\"]").click();}else{z=v[i+1];'
      && 'if(z){z.focus();}}e.preventDefault();}else if(e.key==="ArrowLeft"){if(r.getAttribute("aria-expanded")==="true"){r.querySelector("[data-tree-action=\"t'
      && 'oggle\"]").click();}else{z=v[i-1];if(z){z.focus();}}e.preventDefault();}else if(e.key==="ArrowDown"||e.key==="ArrowUp"){z=v[i+(e.key==="ArrowDown"?1:-'
      && '1)];if(z){z.focus();}e.preventDefault();}else if(e.key==="Home"||e.key==="End"){z=v[e.key==="Home"?0:v.length-1];if(z){z.focus();}e.preventDefault();}'
      && 'else if(e.key==="Enter"){emit("gg-alv-tree-node-double-click",r,{});e.preventDefault();}else if(e.key===" "){select(t,r,e.ctrlKey||e.metaKey);'
      && 'e.preventDefault();}});});}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var emit=function(name,row,extra){var detail={controlId:row&&row.closest("table").getAttribute("data-gg-control-id")||"",'
      && 'nodeKey:row&&row.getAttribute("data-node-key")||""};for(var key in extra){detail[key]=extra[key];}document.dispatchEvent(new CustomEvent(name,'
      && '{detail:detail,bubbles:true}));};document.querySelectorAll(".gg-alv-tree table[role=\"tree\"]").forEach(function(tree){tree.querySelectorAll("tbody tr'
      && '[role=\"treeitem\"]").forEach(function(row){row.draggable=true;});tree.addEventListener("contextmenu",function(event){var row=event.target.closest?eve'
                                                                 && 'nt.target.closest("tr[role=\"treeitem\"]"):null;if(row){var cell=event.target.closest("td[data-fieldname]");'
                                                                 && 'emit("gg-alv-tree-context-menu",row,{fieldname:cell?cell.getAttribute("data-fieldname"):""'
                                                                 && '});}});tree.addEventListener("dragstart",function(event){var row=event.target.closest?event.target.closest("tr[role=\"treeitem\"]"):null;'
                                                                 && 'if(!row){return;}if(event.dataTransfer){event.dataTransfer.effectAllowed="move";event.dataTransfer.setData("text/plain",'
                                                                 && 'row.getAttribute("data-node-key")||"");}emit("gg-alv-tree-drag-start",row,{});});tree.addEventListener("dragover",'
                                                                 && 'function(event){if(event.target.closest&&event.target.closest("tr[role=\"treeitem\"]")){event.preventDefault();}});tree.addEventListener("drop",'
                                                                 && 'function(event){var row=event.target.closest?event.target.closest("tr[role=\"treeitem\"]"):null;if(!row){return;}event.preventDefault();'
                                                                 && 'emit("gg-alv-tree-drop",row,{sourceNodeKey:event.dataTransfer?event.dataTransfer.getData("text/plain")||"":""});});});}());</script></body></html>'.
    REPLACE ALL OCCURRENCES OF 'tree.addEventListener("contextmenu",function(event){var row=' IN rv_html WITH 'tree.addEventListener("contextmenu",function(event){event.preventDefault();event.stopPropagation();var row='.
* A context menu opens where the user asked for it: the page remembers the
* place over the round trip. Copying a text needs no round trip.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html
      WITH '<script>(function(){var key="gg-context-place",at=null;try{at=JSON.parse(sessionStorage.getItem(key));sessionStorage.removeItem(key);}catch(e){at=null;}'
      && 'var m=at&&document.querySelector(".gg-context-popup>.gg-menu");if(m){m.style.position="fixed";m.style.left="0px";m.style.top="0px";'
      && 'var r=m.getBoundingClientRect();m.style.left=Math.max(0,Math.min(at.x,innerWidth-r.width-4))+"px";m.style.top=Math.max(0,Math.min(at.y,innerHeight-r.height-4))+"px";}'
      && 'window.addEventListener("contextmenu",function(e){var t=e.target.closest&&e.target.closest("[data-gg-context-event]");'
      && 'if(t){try{sessionStorage.setItem(key,JSON.stringify({x:e.clientX,y:e.clientY}));}catch(x){}}},true);'
      && 'window.addEventListener("click",function(e){var b=e.target.closest&&e.target.closest("[data-gg-copy]");if(!b){return;}e.preventDefault();e.stopImmediatePropagation();'
      && 'var text=b.getAttribute("data-gg-copy"),p=b.closest(".gg-context-popup");if(navigator.clipboard){navigator.clipboard.writeText(text).catch(function(){});}if(p){p.remove();}},true);'
      && '}());</script></body></html>'.
* The frozen columns of a grid, and its row marks, stay in place when the
* others scroll.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html
      WITH '<script>(function(){document.querySelectorAll(".gg-alv-grid-area>table").forEach(function(t){var h=t.querySelector("th[data-gg-frozen]")||t.querySelector("th.gg-alv-selector");'
      && 'if(!h){return;}var z=t.getBoundingClientRect().left,edge=h.getBoundingClientRect().right-z+0.5,list=[];Array.from(t.rows).forEach(function(r){Array.from(r.cells).forEach(function(c){'
      && 'var b=c.getBoundingClientRect();if(b.right-z<=edge){list.push([c,b.left-z,h.hasAttribute("data-gg-frozen")&&b.right-z>edge-1]);}});});'
      && 'list.forEach(function(x){x[0].classList.add("gg-frozen");x[0].style.left=x[1]+"px";if(x[2]){x[0].classList.add("gg-frozen-edge");}});});}());</script></body></html>'.
* A program that sets the focus to a control moves it into the control, unless
* a field with an error has it.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html
      WITH '<script>(function(){var c=document.querySelector(".gg-focus-now");if(!c||document.querySelector("[aria-invalid=true][autofocus]")){return;}'
      && 'var all="input:not([type=hidden]):not(:disabled),select:not(:disabled),textarea:not(:disabled),button:not(:disabled),[tabindex],a[href],iframe";'
      && 'var e=c.querySelector("textarea:not(:disabled),td.gg-state-current,td.gg-grid-cell[data-fieldname],[role=treeitem]")||c.querySelector(all)||c;'
      && 'if(e.tabIndex<0){e.tabIndex=-1;}e.focus();}());</script></body></html>'.
* The calendar opens at its focus date and keeps its place over a round trip.
* At either end it goes on to the months beyond. Shift extends an interval.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html
      WITH '<script>(function(){document.querySelectorAll(".gg-calendar-week-scroll").forEach(function(s,n){var key="gg-calendar-"+n+"-"+s.getAttribute("data-first"),left=null;'
      && 'try{left=sessionStorage.getItem(key);sessionStorage.removeItem(key);}catch(e){}var d=s.querySelector(".gg-calendar-focus");'
      && 'if(left!==null){s.scrollLeft=Number(left);}else if(d){s.scrollLeft=d.getBoundingClientRect().left-s.getBoundingClientRect().left-s.clientWidth/2;}'
      && 'var f=s.closest("form"),busy=false,post=function(value,keep){if(!f||busy){return;}busy=!keep;var b=document["cr"+"eateElement"]("button");b.type="submit";b.name="gg_control_event";b.value=value;'
      && 'b.hidden=true;b.formNoValidate=true;f.appendChild(b);b.click();};if(f){f.addEventListener("submit",function(){try{if(!busy){sessionStorage.setItem(key,s.scrollLeft);}}catch(e){}});}'
      && 's.addEventListener("wheel",function(e){var by=Math.abs(e.deltaX)>Math.abs(e.deltaY)?e.deltaX:e.deltaY,end=s.scrollWidth-s.clientWidth;e.preventDefault();'
      && 'if(by>0&&s.scrollLeft>=end-1){post(s.getAttribute("data-gg-scroll-next"));}else if(by<0&&s.scrollLeft<=1){post(s.getAttribute("data-gg-scroll-previous"));}else{s.scrollLeft+=by;}},'
      && '{passive:false});s.addEventListener("click",function(e){var b=e.target.closest("[data-gg-shift-click-event]");if(b&&e.shiftKey){e.preventDefault();post(b.getAttribute("data-gg-shift-click-event"),true);}});'
      && '});}());</script></body></html>'.
* An open menu closes when the user clicks elsewhere or presses Escape.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html
      WITH '<script>(function(){var close=function(target){document.querySelectorAll(".gg-toolbar-dropdown[open]").forEach(function(d){if(!target||!d.contains(target)){d.open=false;}});'
      && 'document.querySelectorAll(".gg-context-popup").forEach(function(p){if(!target||!p.contains(target)){p.remove();}});};'
      && 'document.addEventListener("pointerdown",function(e){close(e.target);});document.addEventListener("keydown",function(e){if(e.key==="Escape"){close(null);}});}());</script></body></html>'.
* A drag source (data-gg-drag) dropped on a drop target (data-gg-drop) with a
* flavor in common posts the DROP event of the target.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var common=function(t,types){var f=(t.getAttribute("data-gg-drop-flavors")||"").split(",");for(var i=0;i<f.length;'
                                                                 && 'i++){if(types.indexOf("application/x-gg-flavor-"+f[i].toLowerCase())>=0){return f[i];}}return "";};document.addEventListener("dragstart",'
                                                                 && 'function(e){var s=e.target.closest&&e.target.closest("[data-gg-drag]");if(!s){return;}e.dataTransfer.setData("application/x-gg-drag",'
                                                                 && 's.getAttribute("data-gg-drag"));(s.getAttribute("data-gg-flavors")||"").split(",").forEach(function(f){e.dataTransfer.setData("application/x-gg-flavor'
                                                                 && '-"+f.toLowerCase(),f);});e.dataTransfer.effectAllowed=s.getAttribute("data-gg-effect")||"copyMove";});document.addEventListener("dragover",'
                                                                 && 'function(e){var t=e.target.closest&&e.target.closest("[data-gg-drop]");if(t&&common(t,Array.prototype.slice.call(e.dataTransfer.types))){e.preventDefa'
                                                                 && 'ult();e.dataTransfer.dropEffect=e.dataTransfer.effectAllowed==="copy"?"copy":e.dataTransfer.effectAllowed==="move"?"move":e.ctrlKey?"copy":"move";}});'
                                                                 && 'document.addEventListener("drop",function(e){var t=e.target.closest&&e.target.closest("[data-gg-drop]");if(!t){return;}var flavor=common(t,'
                                                                 && 'Array.prototype.slice.call(e.dataTransfer.types)),source=e.dataTransfer.getData("application/x-gg-drag"),form=t.closest("form");'
                                                                 && 'if(!flavor||!source||!form){return;}e.preventDefault();var b=document["cr"+"eateElement"]("button");b.type="submit";b.name="gg_control_event";'
                                                                 && 'b.value=t.getAttribute("data-gg-drop")+"|"+source+"|"+flavor;b.hidden=true;b.formNoValidate=true;form.appendChild(b);b.click();});}());</script>'
                                                                 && '</body></html>'.
* A control element with data-gg-click-event or data-gg-dblclick-event posts
* that control event, such as the events of a tree node or grid cell; an input
* with data-gg-change-event posts it when its value changes.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var timer=null;var post=function(element,value){var form=element.closest("form");if(!form||!value){return;}'
                                                                 && 'var button=document["cr"+"eateElement"]("button");button.type="submit";button.name="gg_control_event";button.value=value;button.hidden=true;'
                                                                 && 'button.formNoValidate=true;form.appendChild(button);button.click();};var find=function(event,name){return event.target.closest?event.target.closest("['
                                                                 && '"+name+"]"):null;};document.addEventListener("click",function(event){var element=find(event,"data-gg-click-event");if(!element){return;}'
                                                                 && 'event.preventDefault();clearTimeout(timer);var value=element.getAttribute("data-gg-click-event"),extended=event.shiftKey?"data-gg-shift-click-event":'
                                                                 && '"data-gg-ctrl-click-event";if((event.ctrlKey||event.metaKey||event.shiftKey)&&element.hasAttribute(extended)){post(element,element.getAttribute('
                                                                 && 'extended));return;}if(element.hasAttribute("data-gg-dblclick-event")){ti'
                                                                 && 'mer=setTimeout(function(){post(element,value);},300);}else{post(element,value);}});document.addEventListener("dblclick",'
                                                                 && 'function(event){var element=find(event,"data-gg-dblclick-event");if(!element){return;}clearTimeout(timer);post(element,'
                                                                 && 'element.getAttribute("data-gg-dblclick-event"));});document.addEventListener("keydown",function(event){if(event.key!=="Enter"){return;}'
                                                                 && 'var element=find(event,"data-gg-click-event");if(!element){return;}event.preventDefault();post(element,element.getAttribute("data-gg-dblclick-event")|'
                                                                 && '|element.getAttribute("data-gg-click-event"));});document.addEventListener("change",function(event){'
                                                                 && 'var element=find(event,"data-gg-change-event");if(element){post(element,element.getAttribute("data-gg-change-event"));}});}());'
                                                                 && '</script></body></html>'.
* In the page of an HTML viewer no script runs, so this page listens there: a
* key or a new selection in the form of a dynamic document presses the hidden
* button of the event, and the field that asked for it gets the focus. A link
* to a position scrolls there: the frame would load the outer page instead.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var bind=function(frame){var d=null;try{d=frame.contentDocument;}catch(e){return;}'
      && 'if(!d||d.ggBound||!d.querySelector("[data-gg-for],[data-gg-focus],a[href^=\"#\"]")){return;}d.ggBound=true;var press=function(e,name){var t=e.target;if(!t.hasAttribute||!t.hasAttribute(name)){return;}'
      && 'var b=d.querySelector("[data-gg-for=\""+t.getAttribute(name)+"\"]");if(b){e.preventDefault();b.click();}};d.addEventListener("keydown",function(e){'
      && 'if(e.key==="Enter"){press(e,"data-gg-enter");}else if(e.key==="F1"){press(e,"data-gg-f1");}});d.addEventListener("change",function(e){press(e,"data-gg-select");});'
      && 'd.addEventListener("click",function(e){var a=e.target.closest?e.target.closest("a[href^=\"#\"]"):null;if(!a){return;}e.preventDefault();var n=decodeURIComponent(a.getAttribute("href").slice(1)),'
      && 't=d.getElementById(n)||d.getElementsByName(n)[0];if(t){t.scrollIntoView();}});'
      && 'var f=d.querySelector("[data-gg-focus]");if(f){f.focus();}};document.querySelectorAll("iframe").forEach(function(f){f.addEventListener("load",function(){bind(f);});bind(f);});}());'
      && '</script></body></html>'.
* Dragging the bar of a splitter, or moving it with the arrow keys, resizes the
* two panes next to it; the sizes travel with the next request.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var resize=function(sash,delta){var grid=sash.parentNode,axis=sash.getAttribute("data-gg-sash"),'
      && 'prop=axis==="column"?"gridTemplateColumns":"gridTemplateRows",field=Array.from(grid.children).filter(function(c){return c.getAttribute("data-gg-sash-sizes")===axis;})[0],'
      && 'tracks=getComputedStyle(grid)[prop].split(" ").map(parseFloat),at=Number(sash.getAttribute("data-gg-sash-index"))*2-1,both=tracks[at-1]+tracks[at+1];'
      && 'tracks[at-1]=Math.max(0,Math.min(both,tracks[at-1]+delta));tracks[at+1]=both-tracks[at-1];var panes=tracks.filter(function(t,i){return i%2===0;}),'
      && 'total=panes.reduce(function(a,b){return a+b;},0)||1,relative=field.getAttribute("data-gg-sash-mode")==="1",left=100;'
      && 'field.value=panes.map(function(p,i){if(!relative){return Math.round(p);}var s=i===panes.length-1?left:Math.min(left,Math.round(p*100/total));left-=s;return s;}).join(",");'
      && 'grid.style[prop]=tracks.map(function(t,i){return i%2?t+"px":relative||i===tracks.length-1?"minmax(0,"+t+"fr)":t+"px";}).join(" ");};'
      && 'document.addEventListener("pointerdown",function(e){var s=e.target.closest&&e.target.closest("[data-gg-sash]");if(!s||e.button!==0){return;}e.preventDefault();s.focus();'
      && 's.setPointerCapture(e.pointerId);s.classList.add("gg-splitter-sash--active");var column=s.getAttribute("data-gg-sash")==="column",at=column?e.clientX:e.clientY;'
      && 'var move=function(m){var to=column?m.clientX:m.clientY;resize(s,to-at);at=to;};var stop=function(){s.classList.remove("gg-splitter-sash--active");'
      && 's.removeEventListener("pointermove",move);s.removeEventListener("pointerup",stop);s.removeEventListener("pointercancel",stop);};'
      && 's.addEventListener("pointermove",move);s.addEventListener("pointerup",stop);s.addEventListener("pointercancel",stop);});'
      && 'document.addEventListener("keydown",function(e){var s=e.target.closest&&e.target.closest("[data-gg-sash]");if(!s){return;}'
      && 'var keys=s.getAttribute("data-gg-sash")==="column"?["ArrowLeft","ArrowRight"]:["ArrowUp","ArrowDown"],i=keys.indexOf(e.key);if(i<0){return;}'
      && 'e.preventDefault();resize(s,i?16:-16);});}());</script></body></html>'.
* The keyboard in an ALV grid: the arrows, Tab, Home, End and the page keys move
* the current cell, F2 is a double click, and Enter stays in the grid. The page
* sends the edit and delayed events the program registered.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var grids=Array.from(document.querySelectorAll(".gg-alv")).filter(function(g){return g.querySelector("[data-gg-current-cell]");});'
      && 'if(!grids.length){return;}var busy=false;var post=function(g,name){var f=g.closest("form");if(!f||busy){return;}'
      && 'busy=true;var b=document["cr"+"eateElement"]("button");'
      && 'b.type="submit";b.name="gg_control_event";b.value=g.getAttribute(name);b.hidden=true;b.formNoValidate=true;f.appendChild(b);b.click();};'
      && 'var key=function(g){return g.querySelector("[data-gg-current-cell]").name;};var rows=function(g){return Array.from(g.querySelectorAll("tr[data-row-index]")).filter(function(r){'
      && 'return r.getClientRects().length;});};var cells=function(r){return Array.from(r.querySelectorAll("td.gg-grid-cell[data-fieldname]"));};'
      && 'var entry=function(c){return c.querySelector("input:not([type=hidden]):not(:disabled),select:not(:disabled),button:not(:disabled)");};'
      && 'var focus=function(c){var e=entry(c);if(e){e.focus();if(e.select){e.select();}}else{c.tabIndex=-1;c.focus();}};'
      && 'var state=function(g){return {cell:g.querySelector("[data-gg-current-cell]").value,rows:Array.from(g.querySelectorAll("[data-gg-row-mark]:not(:disabled)")).map(function(i){return i.value;}).join()};};'
      && 'var watch=function(g){var on=g.getAttribute("data-gg-delayed-on");if(!on){return;}var was=g.ggState,now=state(g);clearTimeout(g.ggTimer);["cell","rows"].forEach(function(k){'
      && 'var m=new RegExp(k+"([0-9]+)").exec(on);if(m&&was[k]!==now[k]){g.ggTimer=setTimeout(function(){post(g,"data-gg-delayed-event");},Number(m[1])||1000);}});};'
      && 'var go=function(g,c){var r=c.closest("tr"),i=g.querySelector("[data-gg-current-cell]");i.value=r.getAttribute("data-row-index")+":"+c.getAttribute("data-fieldname");'
      && 'g.querySelectorAll(".gg-state-current").forEach(function(d){d.classList.remove("gg-state-current");});c.classList.add("gg-state-current");'
      && 'c.scrollIntoView({block:"nearest",inline:"nearest"});focus(c);watch(g);};'
      && 'grids.forEach(function(g){g.ggState=state(g);var c=g.querySelector("td.gg-state-current")||g.querySelector("td.gg-grid-cell[data-fieldname]");if(c&&!entry(c)){c.tabIndex=0;}'
      && 'var was=null;try{was=sessionStorage.getItem("gg-grid-focus");}catch(e){}if(was&&was===key(g)&&g.querySelector("td.gg-state-current")){focus(g.querySelector("td.gg-state-current"));}});'
      && 'try{sessionStorage.removeItem("gg-grid-focus");}catch(e){}'
      && 'document.addEventListener("submit",function(){var a=document.activeElement,c=a&&a.closest&&a.closest(".gg-alv td.gg-grid-cell");'
      && 'if(c){try{sessionStorage.setItem("gg-grid-focus",key(c.closest(".gg-alv")));}catch(e){}}},true);'
      && 'document.addEventListener("click",function(e){var g=e.target.closest&&e.target.closest(".gg-alv");if(!g||grids.indexOf(g)<0){return;}setTimeout(function(){watch(g);},0);'
      && 'var c=e.target.closest("td.gg-grid-cell[data-fieldname]");if(c&&!e.target.closest("input,select,button,a")){c.tabIndex=-1;c.focus({preventScroll:true});}});'
      && 'document.addEventListener("focusin",function(e){var c=e.target.closest&&e.target.closest(".gg-alv td.gg-grid-cell[data-fieldname]"),g=c&&c.closest(".gg-alv");'
      && 'if(!g||grids.indexOf(g)<0||c.classList.contains("gg-state-current")||!c.closest("tr[data-row-index]")||!e.target.matches("input,select")){return;}'
      && 'g.querySelectorAll(".gg-state-current").forEach(function(d){d.classList.remove("gg-state-current");});c.classList.add("gg-state-current");'
      && 'g.querySelector("[data-gg-current-cell]").value=c.closest("tr").getAttribute("data-row-index")+":"+c.getAttribute("data-fieldname");watch(g);});'
      && 'document.addEventListener("change",function(e){var c=e.target.closest&&e.target.closest(".gg-alv td.gg-grid-cell"),g=c&&c.closest("[data-gg-edit-on]");'
      && 'if(g&&g.getAttribute("data-gg-edit-on").indexOf("modified")>=0){setTimeout(function(){post(g,"data-gg-edit-event");},0);}});'
      && 'window.addEventListener("keydown",function(e){var t=e.target,c=t&&t.closest&&t.closest(".gg-alv tr[data-row-index]>td.gg-grid-cell[data-fieldname]"),g=c&&c.closest(".gg-alv");'
      && 'if(!g||grids.indexOf(g)<0||e.altKey||e.ctrlKey||e.metaKey){return;}var field=t.matches("input[type=text]"),list=t.matches("select"),done=function(){e.preventDefault();e.stopImmediatePropagation();};'
      && 'if(e.key==="Enter"){if(t.matches("button,a")){return;}done();var on=g.getAttribute("data-gg-edit-on")||"";if(on.indexOf("enter")>=0){post(g,"data-gg-edit-event");}return;}'
      && 'if(e.key==="F2"&&!e.shiftKey){done();c.dispatchEvent(new MouseEvent("dblclick",{bubbles:true}));return;}if(list&&/^Arrow(Up|Down)$/.test(e.key)||e.shiftKey&&e.key!=="Tab"){return;}'
      && 'var all=rows(g),r=c.closest("tr"),y=all.indexOf(r),line=cells(r),x=line.indexOf(c),to=null;var page=Math.max(1,Math.floor((g.querySelector(".gg-alv-grid-area").clientHeight||200)/r.offsetHeight)-2);'
      && 'var atStart=!field||t.selectionStart===0&&(t.selectionEnd===0||t.selectionEnd===t.value.length),atEnd=!field||t.selectionEnd===t.value.length&&(t.selectionStart===t.value.length||t.selectionStart===0);'
      && 'switch(e.key){case"ArrowDown":y++;break;case"ArrowUp":y--;break;case"PageDown":y=Math.min(all.length-1,y+page);break;case"PageUp":y=Math.max(0,y-page);break;'
      && 'case"ArrowRight":if(!atEnd){return;}x++;break;case"ArrowLeft":if(!atStart){return;}x--;break;case"Home":if(field){return;}x=0;break;case"End":if(field){return;}x=line.length-1;break;'
      && 'case"Tab":x+=e.shiftKey?-1:1;if(x<0){y--;x=line.length-1;}else if(x>=line.length){y++;x=0;}break;default:return;}'
      && 'to=all[y]&&cells(all[y])[x];if(!to){if(e.key!=="Tab"){done();}return;}done();go(g,to);},true);}());</script></body></html>'.
* The bar of a docked container works the same way: it changes the size of the
* container, and the screen gets the rest.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var resize=function(sash,delta){var dock=sash.previousElementSibling,page=sash.closest(".gg-page--docked"),'
      && 'side=sash.getAttribute("data-gg-dock-sash"),column=side==="left"||side==="right",size=column?dock.offsetWidth:dock.offsetHeight,room=column?page.clientWidth:page.clientHeight;'
      && 'size=Math.max(0,Math.min(room-16,size+(side==="left"||side==="top"?delta:-delta)));page.style.setProperty(sash.getAttribute("data-gg-dock-size"),size+"px");'
      && 'dock.querySelector("input[name$=\":extension\"]").value=Math.round(size);window.dispatchEvent(new Event("resize"));};'
      && 'document.querySelectorAll(".gg-dock").forEach(function(d){if(d.getAttribute("data-payload").indexOf("ratio=0;")<0){var c=/left|right/.test(d.getAttribute("data-dock-side"));'
      && 'd.querySelector("input[name$=\":extension\"]").value="="+Math.round(c?d.offsetWidth:d.offsetHeight);}});'
      && 'document.addEventListener("pointerdown",function(e){var s=e.target.closest&&e.target.closest("[data-gg-dock-sash]");if(!s||e.button!==0){return;}e.preventDefault();s.focus();'
      && 's.setPointerCapture(e.pointerId);s.classList.add("gg-splitter-sash--active");var column=s.getAttribute("aria-orientation")==="vertical",at=column?e.clientX:e.clientY;'
      && 'var move=function(m){var to=column?m.clientX:m.clientY;resize(s,to-at);at=to;};var stop=function(){s.classList.remove("gg-splitter-sash--active");'
      && 's.removeEventListener("pointermove",move);s.removeEventListener("pointerup",stop);s.removeEventListener("pointercancel",stop);};'
      && 's.addEventListener("pointermove",move);s.addEventListener("pointerup",stop);s.addEventListener("pointercancel",stop);});'
      && 'document.addEventListener("keydown",function(e){var s=e.target.closest&&e.target.closest("[data-gg-dock-sash]");if(!s){return;}'
      && 'var keys=s.getAttribute("aria-orientation")==="vertical"?["ArrowLeft","ArrowRight"]:["ArrowUp","ArrowDown"],i=keys.indexOf(e.key);if(i<0){return;}'
      && 'e.preventDefault();resize(s,i?16:-16);});}());</script></body></html>'.
* A window moves with its title bar and is resized at its corner; the place it
* ends up in travels with the next request.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var keep=function(w){var f=w.querySelector("[data-gg-window]");if(f&&w.offsetWidth){'
      && 'f.value=[w.offsetLeft,w.offsetTop,w.offsetWidth,w.offsetHeight].map(Math.round).join(",");}};document.addEventListener("pointerdown",function(e){'
      && 'var t=e.target.closest&&e.target.closest(".gg-dialog-title"),w=t&&t.closest(".gg-dialog-modeless");if(!w||e.button!==0||e.target.closest("button")||!t.querySelector("[data-gg-window]")){return;}'
      && 'e.preventDefault();t.setPointerCapture(e.pointerId);var x=e.clientX-w.offsetLeft,y=e.clientY-w.offsetTop;var move=function(m){w.style.left=Math.max(0,m.clientX-x)+"px";'
      && 'w.style.top=Math.max(0,m.clientY-y)+"px";keep(w);};var stop=function(){t.removeEventListener("pointermove",move);t.removeEventListener("pointerup",stop);'
      && 't.removeEventListener("pointercancel",stop);};t.addEventListener("pointermove",move);t.addEventListener("pointerup",stop);t.addEventListener("pointercancel",stop);});'
      && 'if(window.ResizeObserver){document.querySelectorAll(".gg-dialog-modeless").forEach(function(w){var first=true;new ResizeObserver(function(){if(first){first=false;return;}keep(w);}).observe(w);});}'
      && '}());</script></body></html>'.
* The keys a tree control listens to go to the node or item with the focus, or
* else to the selected node. The page also reports which node is at the top,
* and scrolls to where the program or the previous page left the tree.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var trees=document.querySelectorAll(".gg-tree-control");if(!trees.length){return;}'
      && 'var post=function(element,value){var form=element.closest("form");if(!form){return;}var button=document["cr"+"eateElement"]("button");'
      && 'button.type="submit";button.name="gg_control_event";button.value=value;button.hidden=true;button.formNoValidate=true;form.appendChild(button);'
      && 'button.click();};var code=function(e){var plain={F1:1,Delete:2,Insert:3,F4:4,Enter:5},cut={x:6,c:7,v:8};if(e.altKey||e.shiftKey){return 0;}'
      && 'return(e.ctrlKey||e.metaKey?cut[(e.key||"").toLowerCase()]:plain[e.key])||0;};window.addEventListener("keydown",function(e){var key=code(e),'
      && 'tree=key&&e.target.closest&&e.target.closest(".gg-tree-control");if(!tree||e.target.closest(".gg-context-popup")){return;}'
      && 'var name="data-gg-key-"+key,element=e.target.closest("["+name+"]")||tree.querySelector(".gg-state-selected["+name+"],.gg-state-selected ["+name+"]");'
      && 'if(!element){return;}e.preventDefault();e.stopImmediatePropagation();post(element,element.getAttribute(name));},true);'
      && 'var rows=function(tree){return Array.from(tree.querySelectorAll("[data-node-key]")).filter(function(r){return r.offsetHeight>0;});};'
      && 'var byKey=function(tree,key){return rows(tree).filter(function(r){return r.getAttribute("data-node-key")===key;})[0];};'
      && 'var head=function(tree){var h=tree.querySelector("thead,.gg-tree-header");return h?h.offsetHeight:0;};'
      && 'var offset=function(tree,row){return row.getBoundingClientRect().top-tree.getBoundingClientRect().top-head(tree);};'
      && 'trees.forEach(function(tree){var top=byKey(tree,tree.getAttribute("data-gg-top-node")),shown=byKey(tree,tree.getAttribute("data-gg-ensure-visible")),'
      && 'command=Number(tree.getAttribute("data-gg-scroll-command")),page=tree.clientHeight-head(tree),first=rows(tree)[0],line=first?first.offsetHeight:20;'
      && 'if(top){tree.scrollTop+=offset(tree,top);}if(shown){var y=offset(tree,shown);if(y<0){tree.scrollTop+=y;}else if(y+shown.offsetHeight>page){'
      && 'tree.scrollTop+=y+shown.offsetHeight-page;}}if(command){tree.scrollTop=[0,tree.scrollTop-line,tree.scrollTop+line,tree.scrollTop-page,'
      && 'tree.scrollTop+page,0,tree.scrollHeight][command]||0;}});window.addEventListener("submit",function(){trees.forEach(function(tree){'
      && 'var field=tree.querySelector("input[type=hidden]"),row=rows(tree).filter(function(r){return offset(tree,r)>=-r.offsetHeight/2;})[0];'
      && 'if(field&&row){field.value=row.getAttribute("data-node-key");}});},true);}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){if(!document.querySelector(".gg-alv-tree table[role=\"tree\"]")){return;}var post=function(name,'
                                                                 && 'detail){if(window.__ggDisableTreeTransport){return;}var form=document.querySelector(".gg-page--dynpro form,.gg-page--selection form,'
                                                                 && '.gg-page--list form");if(!form){return;}var add=function(field,value){var input=document["cr"+"eateElement"]("input");input.type="hidden";'
                                                                 && 'input.name=field;input.value=value===undefined||value===null?"":String(value);form.appendChild(input);};var value=name==="TREE_SELECT"?(detail.selecte'
                                                                 && 'dKeys||[]).join(","):detail.expanded===undefined?detail.value||detail.sourceNodeKey||"":detail.expanded?"true":"false";'
                                                                 && 'var button=document["cr"+"eateElement"]("button");button.type="submit";button.name="gg_control_event";button.value=detail.controlId+"|"+name+"|"+(deta'
                                                                 && 'il.nodeKey||"")+"|"+(detail.fieldname||"")+"|"+value+"|"+(detail.checked?"X":"");button.formNoValidate=true;button.hidden=true;'
                                                                 && 'form.appendChild(button);button.click();};var names={"gg-alv-tree-toggle":"TREE_TOGGLE","gg-alv-tree-select":"TREE_SELECT",'
                                                                 && '"gg-alv-tree-link-click":"TREE_LINK","gg-alv-tree-item-double-click":"TREE_ITEM_DOUBLE","gg-alv-tree-node-double-click":"TREE_NODE_DOUBLE",'
                                                                 && '"gg-alv-tree-checkbox-change":"TREE_CHECKBOX","gg-alv-tree-context-menu":"TREE_CONTEXT","gg-alv-tree-drag-start":"TREE_DRAG_START",'
                                                                 && '"gg-alv-tree-drop":"TREE_DROP","gg-alv-tree-item-button":"TREE_ITEM_BUTTON"};Object.keys(names).forEach(function(name){document.addEventListener(name,'
                                                                 && 'function(event){post(names[name],event.detail||{});});});}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var copy=function(text){if(navigator.clipboard&&navigator.clipboard.writeText){return navigator.clipboard.writeText(text);}'
                                                                 && 'var t=document["cr"+"eateElement"]("textarea");t.value=text;document.body.appendChild(t);t.select();var ok=document.execCommand("copy");t.remove();'
                                                                 && 'return ok?Promise.resolve():Promise.reject(new Error("Clipboard unavailable"));};document.addEventListener("click",'
                                                                 && 'function(e){var b=e.target.closest&&e.target.closest("[data-gg-clipboard],[data-gg-clipboard-read]");if(!b){return;}'
                                                                 && 'if(b.hasAttribute("data-gg-clipboard-read")){(navigator.clipboard&&navigator.clipboard.readText?navigator.clipboard.readText():Promise.reject(new Erro'
                                                                 && 'r("Clipboard unavailable"))).then(function(text){document.querySelector("[name=gg-popup-CONTENT]").value=text;}'
                                                                 && ').catch(function(){document.querySelector("[name=gg-popup-CONTENT]").focus();});}else{var bytes=Uint8Array.from(atob(b.getAttribute("data-gg-clipboard'
                                                                 && '")),function(c){return c.charCodeAt(0);});copy(new TextDecoder().decode(bytes)).then(function(){b.textContent="Copied";}'
                                                                 && ').catch(function(){b.textContent="Copy failed; retry";});}});window.addEventListener("submit",function(e){var d=e.target.querySelector("[data-list-dia'
                                                                 && 'log=SAVE]"),format=d&&d.querySelector("[name=value]:checked");if(!format||format.value!=="CLIPBOARD"){return;}e.preventDefault();'
                                                                 && 'e.stopImmediatePropagation();var text=Array.from(document.querySelectorAll(".gg-list-line")).map(function(r){return r.textContent;}).join("\r\n");'
                                                                 && 'copy(text).then(function(){d.remove();}).catch(function(){var status=d.querySelector("[role=alert]");if(!status){status=document["cr"+"eateElement"]("'
                                                                 && 'p");status.setAttribute("role","alert");d.appendChild(status);}status.textContent="Clipboard unavailable. Choose another format.";});},true);}());'
                                                                 && '</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>document.addEventListener("click",function(e){var a=e.target.closest&&e.target.closest("[data-gg-select-all]");if(a){'
                                                                 && 'var l=Array.from(a.closest("table").querySelectorAll("[data-gg-row-select]")),z=l.some(function(x){return x.getAttribute("aria-pressed")!=="true";});'
                                                                 && 'l.forEach(function(x){if((x.getAttribute("aria-pressed")==="true")!==z){x.click();}});return;}'
                                                                 && 'var b=e.target.closest&&e.target.closest("[data-gg-row-select]");if(!b){return;}'
                                                                 && 'var r=b.closest("tr"),i=b.parentNode.querySelector("input[type=hidden]"),selected=b.getAttribute("aria-pressed")!=="true";'
                                                                 && 'b.setAttribute("aria-pressed",String(selected));i.disabled=!selected;r.setAttribute("aria-selected",String(selected));'
                                                                 && 'r.classList.toggle("gg-state-selected",selected);});</script></body></html>'.
* A grid opens where it was scrolled to and posts that position; a program can
* have the text of the current cell marked.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>'
      && '(function(){var areas=Array.from(document.querySelectorAll(".gg-alv>.gg-alv-grid-area"));if(!areas.length){return;}'
      && 'var find=function(a){return a.parentNode.querySelector("[data-gg-grid-scroll]");},head=function(a){var h=a.querySelector("thead");return h?h.offsetHeight:0;},'
      && 'rows=function(a){return Array.from(a.querySelectorAll("tr[data-row-index]"));},cols=function(a){return Array.from(a.querySelectorAll("th[data-fieldname]"));};'
      && 'areas.forEach(function(a){var f=find(a);if(!f){return;}var p=f.value.split(":"),top=a.getBoundingClientRect(),'
      && 'r=rows(a).filter(function(x){return x.getAttribute("data-row-index")===p[0];})[0],c=cols(a).filter(function(x){return x.getAttribute("data-fieldname")===p[1];})[0];'
      && 'if(r){a.scrollTop+=r.getBoundingClientRect().top-top.top-a.clientTop-head(a);}if(c){a.scrollLeft+=c.getBoundingClientRect().left-top.left-a.clientLeft;}'
      && 'var hit=f.hasAttribute("data-reveal")&&a.querySelector(".gg-state-current");if(hit){var y=hit.getBoundingClientRect(),z=a.getBoundingClientRect();'
      && 'if(y.top<z.top+head(a)||y.bottom>z.bottom-18){a.scrollTop+=y.top-z.top-head(a)-1;}if(y.left<z.left||y.right>z.right){a.scrollLeft+=y.left-z.left-8;}}'
      && 'var t=a.querySelector("[data-gg-select-text]");if(t){var i=t.querySelector("input:not([type=hidden])");if(i){i.focus();i.select();}else{'
      && 'var s=window.getSelection(),g=document["cr"+"eateRange"]();g.selectNodeContents(t);s.removeAllRanges();s.addRange(g);}}});'
      && 'window.addEventListener("submit",function(){areas.forEach(function(a){var f=find(a);if(!f){return;}var b=a.getBoundingClientRect(),'
      && 'r=a.scrollTop>0&&rows(a).filter(function(x){return x.getBoundingClientRect().bottom>b.top+a.clientTop+head(a)+2;})[0],'
      && 'c=a.scrollLeft>0&&cols(a).filter(function(x){return x.getBoundingClientRect().right>b.left+a.clientLeft+2;})[0];'
      && 'f.value=(r?r.getAttribute("data-row-index"):"0")+":"+(c?c.getAttribute("data-fieldname"):"");});},true);}());</script></body></html>'.
* Dragging a column header moves the column, key columns among themselves;
* dragging the edge of a header changes the width, and a double click on it
* fits the width to the values. The grid gets it with the next request.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var drag=null,skip=false,sel=".gg-alv th[data-gg-column-select]",'
      && 'mark=function(){document.querySelectorAll(".gg-col-before,.gg-col-after").forEach(function(h){h.classList.remove("gg-col-before","gg-col-after");});},'
      && 'head=function(e){return e.target.closest?e.target.closest(sel):null;},edge=function(h,e){var r=h.getBoundingClientRect();if(r.right-e.clientX<5){return h;}'
      && 'var p=h.previousElementSibling;return e.clientX-r.left<4&&p&&p.matches(sel)?p:null;},'
      && 'cells=function(h){var row=h.parentNode,n=row.cells.length;return Array.from(h.closest("table").rows).filter(function(r){return r.cells.length===n;});},'
      && 'put=function(h,key,value){var g=h.closest(".gg-alv"),c=g.querySelector("[data-gg-current-cell]");if(!c){return;}var name=c.name.replace(/current$/,key),'
      && 'i=Array.from(g.querySelectorAll("input[type=hidden]")).find(function(x){return x.name===name;});if(!i){i=c.cloneNode();i.removeAttribute("data-gg-current-cell");'
      && 'i.name=name;c.after(i);}i.value=value;},'
      && 'size=function(h,w){var at=h.cellIndex;cells(h).forEach(function(r){var s=r.cells[at].style;s.maxWidth=w?w+"px":"";if(r.cells[at]===h){s.width=s.minWidth=w?w+"px":"";}});};'
      && 'document.addEventListener("pointermove",function(e){if(!drag){var h=head(e);'
      && 'if(h){h.classList.toggle("gg-col-edge",!!edge(h,e));}return;}var d=e.clientX-drag.x;'
      && 'if(drag.size){drag.width=Math.max(16,Math.round(drag.start+d));size(drag.th,drag.width);return;}if(Math.abs(d)>5){drag.moved=true;}if(!drag.moved){return;}mark();'
      && 'var t=document.elementFromPoint(e.clientX,e.clientY);t=t&&t.closest?t.closest(sel):null;drag.to=null;'
      && 'if(!t||t===drag.th||'
      && 't.parentNode!==drag.th.parentNode||t.classList.contains("gg-grid-key")!==drag.th.classList.contains("gg-grid-key")){return;}'
      && 'var r=t.getBoundingClientRect();drag.to=t;drag.after=e.clientX>r.left+r.width/2;t.classList.add(drag.after?"gg-col-after":"gg-col-before");});'
      && 'document.addEventListener("pointerdown",function(e){skip=false;var h=head(e);if(!h||e.button!==0||!h.closest(".gg-alv").querySelector("[data-gg-current-cell]")){return;}var s=edge(h,e);'
      && 'drag={size:!!s,th:s||h,x:e.clientX,start:(s||h).getBoundingClientRect().width};e.preventDefault();});'
      && 'document.addEventListener("pointerup",function(){var d=drag;drag=null;mark();if(!d){return;}if(d.size){skip=true;if(d.width){put(d.th,"width:"+d.th.getAttribute("data-fieldname"),d.width);}return;}'
      && 'if(!d.moved){return;}skip=true;if(!d.to){return;}var a=d.th.cellIndex,b=d.to.cellIndex,row=d.th.parentNode;cells(d.th).forEach(function(r){'
      && 'var x=r.cells[a],y=r.cells[b];if(d.after){y.after(x);}else{y.before(x);}});'
      && 'put(d.th,"order",Array.from(row.querySelectorAll("th[data-fieldname]")).map(function(h){return h.getAttribute("data-fieldname");}).join(","));});'
      && 'window.addEventListener("click",function(e){if(skip&&head(e)){e.stopImmediatePropagation();}skip=false;},true);'
      && 'window.addEventListener("dblclick",function(e){var h=head(e),s=h&&edge(h,e);if(s){'
      && 'e.stopImmediatePropagation();size(s,0);put(s,"width:"+s.getAttribute("data-fieldname"),0);}},true);}());</script></body></html>'.
* A click on a column header marks the column (with Ctrl in addition to the
* others); a click on a cell makes it the current cell.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>document.addEventListener("click",function(e){'
                                                                 && 'var c=e.target.closest&&e.target.closest(".gg-alv [data-gg-column-select],.gg-alv-tree [data-gg-column-select],.gg-alv td.gg-grid-cell");'
                                                                 && 'if(!c){return;}var t=c.closest("table"),g=c.closest(".gg-alv,.gg-alv-tree");'
                                                                 && 'if(c.tagName==="TH"){var on=!(e.ctrlKey&&c.getAttribute("aria-selected")==="true");'
                                                                 && 't.querySelectorAll("[data-gg-column-select]").forEach(function(h){var s=h===c?on:(e.ctrlKey&&h.getAttribute("aria-selected")==="true");'
                                                                 && 'h.setAttribute("aria-selected",String(s));h.querySelector("input[type=hidden]").disabled=!s;'
                                                                 && 't.querySelectorAll("tbody td").forEach(function(d){if(d.getAttribute("data-fieldname")===h.getAttribute("data-fieldname")){d.classList.toggle('
                                                                 && '"gg-state-selected",s);}});});return;}var r=c.closest("tr"),i=g.querySelector("[data-gg-current-cell]"),f=c.getAttribute("data-fieldname");'
                                                                 && 'if(!i||!f||!r.hasAttribute("data-row-index")){return;}i.value=r.getAttribute("data-row-index")+":"+f;'
                                                                 && 't.querySelectorAll(".gg-state-current").forEach(function(d){d.classList.remove("gg-state-current");});c.classList.add("gg-state-current");'
                                                                 && 'var m=r.getAttribute("data-gg-row-click");if(m){var k=m==="multiple"&&e.ctrlKey;t.querySelectorAll("tr[data-gg-row-click]").forEach(function(x){'
                                                                 && 'var w=x.getAttribute("aria-selected")==="true",s=x===r?!(k&&w):k&&w;'
                                                                 && 'var n=Array.from(g.querySelectorAll("[data-gg-row-mark]")).find(function(q){return q.value===x.getAttribute("data-row-index");});if(n){n.disabled=!s;}'
                                                                 && 'x.setAttribute("aria-selected",String(s));x.classList.toggle("gg-state-selected",s);});}},true);'
                                                                 && '</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){document.addEventListener("keydown",function(e){if(!document.querySelector(".gg-page--list")||e.defaultPrevented){return;}var c="",'
                                                                 && 'k=(e.key||"").toLowerCase();if(e.ctrlKey&&k==="f"){c="%SC";}else if(e.ctrlKey&&k==="g"){c="%SC+";}else if(e.ctrlKey&&k==="p"){c="PRI";}'
                                                                 && 'else if(e.key==="F21"||e.shiftKey&&e.key==="F9"){c="P--";}else if(e.key==="F22"||e.shiftKey&&e.key==="F10"){c="P-";}'
                                                                 && 'else if(e.key==="F23"||e.shiftKey&&e.key==="F11"){c="P+";}else if(e.key==="F24"||e.shiftKey&&e.key==="F12"){c="P++";}'
                                                                 && 'if(c){var buttons=document.querySelectorAll("button[value]");for(var i=0;i<buttons.length;i++){if(buttons[i].value==="COMMAND:"+c&&!buttons[i].disable'
                                                                 && 'd){e.preventDefault();buttons[i].click();return;}}}});document.addEventListener("focusin",function(e){var r=e.target.closest&&e.target.closest(".gg-li'
                                                                 && 'st-line"),i=document.querySelector("[data-list-cursor]");if(r&&i){i.value=r.getAttribute("data-line-index");}});document.addEventListener("click",'
                                                                 && 'function(e){var b=e.target.closest&&e.target.closest("[data-list-hit]");if(b){document.querySelectorAll(".gg-list-line").forEach(function(r){if(r.getA'
                                                                 && 'ttribute("data-line-index")===b.getAttribute("data-list-hit")){r.scrollIntoView({block:"center"});r.tabIndex=0;r.focus();}});}});}());</script></body>'
                                                                 && '</html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var post=function(t,v){var f=t.closest("form");if(!f){return;}var b=document["cr"+"eateElement"]("button");b.name="gg_control_event";'
                                                                 && 'b.value=v;b.type="submit";b.formNoValidate=true;b.hidden=true;f.appendChild(b);b.click();};document.addEventListener("contextmenu",'
                                                                 && 'function(e){var t=e.target.closest&&e.target.closest("[data-gg-context-event]");if(t){e.preventDefault();post(t,'
                                                                 && 't.getAttribute("data-gg-context-event"));}});document.addEventListener("keydown",function(e){if(e.key==="F4"){var t=e.target.closest&&e.target.closest'
                                                                 && '("td[data-f4]");var b=t&&t.querySelector(".gg-help-button");if(b){e.preventDefault();b.click();}}});document.addEventListener("click",'
                                                                 && 'function(e){var p=e.target.closest&&e.target.closest(".gg-toolbar-dropdown button,.gg-toolbar-split>button"),'
                                                                 && 'm=p&&/[|]FUNCTION[|]&PRINT_(BACK|PREV)(_ALL)?$/.exec(p.value);'
                                                                 && 'if(m){e.preventDefault();var o=p.closest("details");if(o){o.open=false;}'
                                                                 && 'document.body.classList.toggle("gg-print-all",Boolean(m[2]));window.print();return;}'
                                                                 && 'var b=e.target.closest&&e.target.closest("[data-gg-alv-command]");if(!b){return;}e.preventDefault();'
                                                                 && 'var c=b.getAttribute("data-gg-alv-command"),table=(b.closest(".gg-alv")||document.querySelector(".gg-external .gg-alv")).querySelector("table");'
                                                                 && 'if(c==="&PRINT"){window.print();return;}'
                                                                 && 'var save=function(text,type,name){var url=URL.createObjectURL(new Blob([text],{type:type})),a=document["cr"+"eateElement"]("a");a.href=url;'
                                                                 && 'a.download=name;a.click();setTimeout(function(){URL.revokeObjectURL(url);},1000);};'
                                                                 && 'var rows=Array.from(table.rows).map(function(r){return Array.from(r.cells).filter(function(c){return c.hasAttribute("data-fieldname");}'
                                                                 && ').map(function(c){var i=c.querySelector("input:not([type=hidden]),select");'
                                                                 && 'return i?i.value:c.textContent.trim();});});var esc=function(v){return'
                                                                 && ' v.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");};'
                                                                 && 'if(c==="&XML"){save("<table>"+rows.map(function(r){return "<row>"+r.map(function(c){return "<cell>"+esc(c)+"</cell>";}).join("")+"</row>";}'
                                                                 && ').join("")+"</table>","application/xml","table.xml");}'
                                                                 && 'else if(c==="&XXL"){save("<?xml version=\"1.0\"?><?mso-application progid=\"Excel.Sheet\"?>'
                                                                 && '<Workbook xmlns=\"urn:schemas-microsoft-com:office:spreadsheet\" '
                                                                 && 'xmlns:ss=\"urn:schemas-microsoft-com:office:spreadsheet\">'
                                                                 && '<Worksheet ss:Name=\"Sheet1\"><Table>"+rows.map(function(r){return "<Row>"+r.map(function(c){'
                                                                 && 'return "<Cell><Data ss:Type=\"String\">"+esc(c)+"</Data></Cell>";}).join("")+"</Row>";}).join("")+"</Table></Worksheet></Workbook>",'
                                                                 && '"application/xml","export.xml");}'
* The mail is a draft with the list in it, which the mail program opens.
                                                                 && 'else if(c==="&SEND"){var title=document.querySelector(".wb-app-title");save("X-Unsent: 1\r\nSubject: "+(title?title.textContent.trim():"")'
                                                                 && '+"\r\nMIME-Version: 1.0\r\nContent-Type: text/html; charset=utf-8\r\n\r\n<table border=\"1\">"+rows.map(function(r){return "<tr>"+r.map(function(c){'
                                                                 && 'return "<td>"+esc(c)+"</td>";}).join("")+"</tr>";}).join("")+"</table>","message/rfc822","list.eml");}'
                                                                 && 'else if(c==="&HTML"){save("<!DOCTYPE html><html><head>'
                                                                 && '<meta charset=\"utf-8\"></head><body><table border=\"1\">"+rows.map(function(r,i){var t=i?"td":"th";'
                                                                 && 'return "<tr>"+r.map(function(c){return "<"+t+">"+esc(c)'
                                                                 && '+"</"+t+">";}).join("")+"</tr>";}).join("")+"</table></bo"+"dy></ht"+"ml>","text/html","export.htm");}'
                                                                 && 'else{save(rows.map(function(r){return r.map(function'
                                                                 && '(c){return String.fromCharCode(34)+c.replace(/"/g,String.fromCharCode(34,'
                                                                 && '34))+String.fromCharCode(34);}).join(",");}).join("\r\n"),"text/csv","table.csv");}'
                                                                 && '},true);}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH '<script>(function(){var picked=null;var announce=function(text){var n=document.querySelector(".wb-status-feedback");if(n){n.textContent=text;}};'
                                                                 && 'document.addEventListener("keydown",function(e){var t=e.target.closest&&e.target.closest("[data-gg-drag],[data-gg-drop]");if(!t){return;}'
                                                                 && 'if(e.ctrlKey&&e.key===" "&&t.hasAttribute("data-gg-drag")){e.preventDefault();picked=t;announce("Item picked up. Focus a drop target and press Enter;'
                                                                 && ' Escape cancels.");}else if(e.key==="Escape"&&picked){picked=null;e.preventDefault();e.stopImmediatePropagation();announce("Drag cancelled");}'
                                                                 && 'else if(e.key==="Enter"&&picked&&t.hasAttribute("data-gg-drop")){var source=(picked.getAttribute("data-gg-flavors")||"").split(","),'
                                                                 && 'targets=(t.getAttribute("data-gg-drop-flavors")||"").split(","),flavor=source.find(function(f){return targets.includes(f);});'
                                                                 && 'if(!flavor){announce("This target does not accept the item");return;}var f=t.closest("form"),b=document["cr"+"eateElement"]("button");if(!f){return;}'
                                                                 && 'b.type="submit";b.name="gg_control_event";b.value=t.getAttribute("data-gg-drop")+"|"+picked.getAttribute("data-gg-drag")+"|"+flavor;b.hidden=true;'
                                                                 && 'b.formNoValidate=true;f.appendChild(b);picked=null;e.preventDefault();e.stopImmediatePropagation();b.click();}},true);}());</script></body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH textedit_script( ) && '</body></html>'.
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html WITH render_message_dialogs( it_messages ) && '</body></html>'.
  ENDMETHOD.

  METHOD render_message_dialogs.
    DATA lv_title TYPE string.
    DATA lv_button TYPE string.
    DATA lv_icon TYPE string.
    DATA lv_type TYPE zif_gg_session_types_v1=>ty_message_type.

    LOOP AT it_messages INTO DATA(ls_message) WHERE dialog = abap_true.
      IF ls_message-type = zif_gg_session_types_v1=>message_type_abort.
        lv_title = `Cancel`.
        lv_button = `Exit`.
      ELSE.
        lv_title = `Information`.
        lv_button = `OK`.
      ENDIF.
      lv_type = COND #( WHEN ls_message-display_like IS INITIAL THEN ls_message-type ELSE ls_message-display_like ).
      lv_icon = message_icon( lv_type ).
      rv_html = rv_html && |<div class="wb-dialog" role="alertdialog" aria-modal="true" aria-label="{ lv_title }" data-info-message{
                             COND string( WHEN rv_html IS INITIAL THEN `` ELSE ` style="display:none"` ) }>|
                        && |<div class="wb-dialog-panel"><header class="wb-dialog-header"><h2>{ lv_title }</h2></header><p class="wb-dialog-text">{ zcl_gg_host_icons=>icon( lv_icon ) }|
                        && |<span>{ zcl_gg_host_html=>escape_text( ls_message-text ) }</span></p><footer class="wb-dialog-actions"><button type="button" data-info-close>{ lv_button }</button></footer></div></div>|.
    ENDLOOP.
    IF rv_html IS INITIAL.
      RETURN.
    ENDIF.
    rv_html = c_dialogs_begin && rv_html && iv_continue
              && '<script>(function(){var previous=document.activeElement;var top=function(){return document.querySelector("[data-info-message]");};'
              && 'var show=function(){var d=top();if(d){d.style.display="";d.querySelector("button").focus();}else if(previous){previous.focus();}};'
              && 'var go=document.getElementById("gg-message-form");var close=function(){var d=top();if(go&&document.querySelectorAll("[data-info-message]").length===1){'
              && 'd.querySelector("button").disabled=true;go.requestSubmit();return;}d.remove();show();};document.querySelectorAll("[data-info-close]").forEach(function(b){b.addEventListener("click",close);});'
              && 'show();window.addEventListener("keydown",function(e){var d=top();if(!d){return;}'
              && 'if(e.key==="Enter"||e.key==="Escape"){e.preventDefault();e.stopImmediatePropagation();close();}'
              && 'else if(e.key==="Tab"){e.preventDefault();e.stopImmediatePropagation();d.querySelector("button").focus();}},true);}());</script>'
              && c_dialogs_end.
  ENDMETHOD.

  METHOD without_message_dialogs.
    rv_html = iv_html.
    FIND FIRST OCCURRENCE OF c_dialogs_begin IN iv_html MATCH OFFSET DATA(lv_from).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    FIND FIRST OCCURRENCE OF c_dialogs_end IN iv_html MATCH OFFSET DATA(lv_to).
    IF sy-subrc <> 0 OR lv_to < lv_from.
      RETURN.
    ENDIF.
    rv_html = substring( val = iv_html
                         len = lv_from )
              && substring( val = iv_html
                            off = lv_to + strlen( c_dialogs_end ) ).
  ENDMETHOD.

  METHOD hold_page.
    DATA lv_form TYPE string.

    lv_form = |<form id="gg-message-form" method="post" action="{ zcl_gg_host_html=>url( `/dispatch` ) }" hidden>|
              && |<input type="hidden" name="session_id" value="{ zcl_gg_host_html=>escape_attribute( is_request-session_id ) }">|
              && |<input type="hidden" name="page_id" value="{ zcl_gg_host_html=>escape_attribute( is_request-page_id ) }">|
              && |<input type="hidden" name="action" value="{ zif_gg_host_html_v1=>action_message }">|.
* The page is the one from before the step, so it gets what the user entered.
    LOOP AT is_request-dynpro_values INTO DATA(ls_value).
      DATA(lv_name) = COND string(
        WHEN ls_value-container IS INITIAL THEN ls_value-name
        ELSE |gg-cell-{ ls_value-container }-{ ls_value-name }-{ ls_value-row }| ).
      lv_form = lv_form && |<span data-gg-entered="{ zcl_gg_host_html=>escape_attribute( lv_name ) }" data-gg-value="{ zcl_gg_host_html=>escape_attribute( ls_value-value ) }"></span>|.
    ENDLOOP.
    lv_form = lv_form && '</form><script>(function(){document.querySelectorAll("[data-gg-entered]").forEach(function(e){'
              && 'var n=e.getAttribute("data-gg-entered"),v=e.getAttribute("data-gg-value");'
              && 'document.querySelectorAll("input,select").forEach(function(f){if((f.getAttribute("data-abap-name")||f.name)!==n||f.type==="hidden"||f.hasAttribute("data-abap-type")){return;}'
              && 'if(f.type==="checkbox"||f.type==="radio"){f.checked=v==="X";}else{f.value=v;}});});'
              && 'var s=document.querySelector(".wb-status-feedback");if(s){s.textContent="";}}());</script>'.
    rv_html = without_message_dialogs( iv_html ).
    REPLACE FIRST OCCURRENCE OF '</body></html>' IN rv_html
      WITH render_message_dialogs( it_messages = it_messages
                                   iv_continue = lv_form ) && '</body></html>'.
  ENDMETHOD.

  METHOD textedit_script.
* The text editor works in the browser, as it does in SAP GUI: its tools, the
* protected lines and the status bar need no round trip.
    rv_html = `<script>`
      && '(function(){'
      && 'var make=function(n){return document["cr"+"eateElement"](n);};'
      && 'var post=function(t,v){var f=t.closest("form");if(!f){return;}var b=make("button");b.name="gg_control_event";b.value=v;b.type="submit";b.formNoValidate=true;b.hidden=true;f.appendChild(b);b.click();};'
      && 'document.querySelectorAll(".gg-textedit-shell").forEach(function(s){'
      && 'var t=s.querySelector("textarea");if(!t){return;}'
      && 'var part=function(n){return s.querySelector("[data-text-part="+n+"]");},tool=function(n){return s.querySelector("[data-text-tool="+n+"]");};'
      && 'var posted=part("selection"),marks=part("marks"),layer=part("layer"),position=part("position"),shown=part("lines"),dialog=part("find"),file=part("file");'
      && 'var body=t.parentNode,flags=marks.value.split(""),old=t.value,term="",undo=0,redo=0,readonly=t.readOnly||t.disabled;'
      && 'var field=function(n){return dialog.querySelector("[data-text-find="+n+"]");};'
      && 'var height=function(){return parseFloat(getComputedStyle(t).lineHeight)||16;};'
      && 'var place=function(o){var h=t.value.slice(0,o).split("\n");return {line:h.length,pos:h[h.length-1].length+1};};'
      && 'var offset=function(line,pos){var l=t.value.split("\n"),o=0;for(var i=0;i<line-1&&i<l.length;i++){o+=l[i].length+1;}return Math.min(o+pos-1,t.value.length);};'
      && 'var locked=function(from,to){var a=place(from).line,b=place(to);if(to>from&&b.pos===1){b.line--;}for(var i=a;i<=b.line;i++){if((flags[i-1]||0)&1){return true;}}return false;};'
      && 'var enable=function(n,on){var b=tool(n);if(b){b.disabled=!on;}};'
      && 'var colored=function(){return body.classList.contains("gg-textedit-colored");};'
      && 'var paint=function(){if(!colored()){return;}var c=t.getAttribute("data-comments");layer.textContent="";'
      && 't.value.split("\n").forEach(function(text,i){var row=make("div"),f=flags[i]||0;row.textContent=text||"\u200b";'
      && 'if(f&2||c&&text.slice(0,c.length)===c){row.className="gg-textedit-highlight";}if(f&4){row.className+=" gg-textedit-breakpoint";}layer.appendChild(row);});'
      && 'layer.style.width=t.clientWidth+"px";layer.scrollTop=t.scrollTop;layer.scrollLeft=t.scrollLeft;};'
      && 'var update=function(){var a=place(t.selectionStart),b=place(t.selectionEnd),count=t.value.split("\n").length,h=height(),any=t.selectionStart!==t.selectionEnd;'
      && 'var first=Math.min(count,Math.floor(t.scrollTop/h+0.5)+1),last=Math.max(first,Math.min(count,Math.floor((t.scrollTop+t.clientHeight-8)/h)));'
      && 'posted.value=[a.line,a.pos,b.line,b.pos,first,last].join(",");marks.value=flags.join("");'
      && 'if(position){position.textContent="Li "+a.line+", Co "+a.pos+(any?" - Li "+b.line+", Co "+b.pos:"");shown.textContent="Ln "+first+" - Ln "+last+" of "+count+" lines";}'
      && 'var free=!readonly&&!locked(t.selectionStart,t.selectionEnd);'
      && 'enable("cut",any&&free);enable("copy",any);enable("paste",free);enable("undo",undo>0);enable("redo",redo>0);enable("find",t.value!=="");enable("next",term!=="");'
      && 'enable("load",!readonly&&!flags.some(function(f){return f&1;}));enable("save",true);};'
      && 'var reveal=function(){var h=height(),top=(place(t.selectionStart).line-1)*h;if(top<t.scrollTop||top+h>t.scrollTop+t.clientHeight){t.scrollTop=Math.max(0,top-t.clientHeight/3);}};'
      && 'var insert=function(text){if(readonly||locked(t.selectionStart,t.selectionEnd)){return false;}t.focus();if(!document.execCommand(text===""?"delete":"insertText",false,text)){t.setRangeText(text,t.sele'
      && 'ctionStart,t.selectionEnd,"end");'
      && 't.dispatchEvent(new Event("input",{bubbles:true}));}return true;};'
      && 'var search=function(from){var v=field("term").value||term;if(!v){return null;}term=v;var p=v.replace(/[.*+?^${}()|[\]\\]/g,"\\$&");if(field("word").checked){p="(?<![A-Za-z0-9_])"+p+"(?![A-Za-z0-9_])";'
      && '}'
      && 'var r=new RegExp(p,field("case").checked?"g":"gi");r.lastIndex=from;return r.exec(t.value);};'
      && 'var next=function(from){var m=search(from);field("message").textContent=m?"":"The text was not found";if(m){t.setSelectionRange(m.index,m.index+m[0].length);reveal();}update();return m;};'
      && 'var ask=function(){var chosen=t.value.slice(t.selectionStart,t.selectionEnd);dialog.hidden=false;field("message").textContent="";'
      && 'if(chosen&&chosen.indexOf("\n")<0){field("term").value=chosen;}field("term").focus();field("term").select();};'
      && 'var close=function(){dialog.hidden=true;t.focus();};'
      && 'var download=function(name){var u=URL.createObjectURL(new Blob([t.value.replace(/\n/g,"\r\n")],{type:"text/plain"})),a=make("a");a.href=u;a.download=name;a.click();setTimeout(function(){URL.revokeObje'
      && 'ctURL(u);},1000);};'
      && 'var run={cut:function(){t.focus();document.execCommand("cut");},copy:function(){t.focus();document.execCommand("copy");},'
      && 'paste:function(){t.focus();navigator.clipboard.readText().then(function(x){insert(x.replace(/\r\n/g,"\n"));},function(){});},'
      && 'undo:function(){t.focus();document.execCommand("undo");},redo:function(){t.focus();document.execCommand("redo");},'
      && 'find:ask,next:function(){if(!next(t.selectionEnd)){ask();field("message").textContent="The text was not found";}else{t.focus();}},'
      && 'load:function(){file.value="";file.click();},save:function(){download("text.txt");}};'
      && 'var act={next:function(){next(t.selectionEnd);},cancel:close,'
      && 'replace:function(){var m=search(t.selectionStart);if(m&&m.index===t.selectionStart&&m[0].length===t.selectionEnd-t.selectionStart){insert(field("with").value);}next(t.selectionEnd);},'
      && 'all:function(){var n=0,m=search(0);while(m){t.setSelectionRange(m.index,m.index+m[0].length);var end=m.index+m[0].length;if(insert(field("with").value)){n++;end=t.selectionEnd;}m=search(end);}'
      && 'field("message").textContent=n+" replaced";update();}};'
      && 's.addEventListener("click",function(e){var b=e.target.closest("[data-text-tool],[data-text-action]");if(!b){return;}e.preventDefault();var n=b.getAttribute("data-text-tool");if(n){run[n]();}else{act[b'
      && '.getAttribute("data-text-action")]();if(!dialog.hidden){b.focus();}}update();});'
      && 's.addEventListener("mousedown",function(e){if(e.target.closest("[data-text-tool]")){e.preventDefault();}});'
      && 'if(file){file.addEventListener("change",function(){var r=new FileReader();r.onload=function(){t.setSelectionRange(0,t.value.length);insert(String(r.result).replace(/\r\n/g,"\n"));t.setSelectionRange(0'
      && ',0);update();};if(file.files[0]){r.readAsText(file.files[0]);}});}'
      && 'window.addEventListener("keydown",function(e){if(e.target===t&&(e.key==="F1"||e.key==="F4")&&!e.altKey&&!e.ctrlKey){var v=t.getAttribute("data-gg-key-"+e.key.slice(1));if(v){e.preventDefault();e.stopI'
      && 'mmediatePropagation();post(t,v);}}'
      && 'else if(dialog.contains(e.target)&&(e.key==="Enter"&&e.target.type==="text"||e.key==="Escape")){e.preventDefault();e.stopImmediatePropagation();if(e.key==="Enter"){act.next();}else{close();}}},true);'
      && 't.addEventListener("beforeinput",function(e){if(/^history/.test(e.inputType)){return;}var a=t.selectionStart,b=t.selectionEnd;'
      && 'if(a===b&&/Backward$/.test(e.inputType)){a=Math.max(0,a-1);}else if(a===b&&/Forward$/.test(e.inputType)){b=Math.min(t.value.length,b+1);if(place(b).pos===1){b=Math.min(t.value.length,b+1);}}'
      && 'if(locked(a,b)){e.preventDefault();}});'.
    rv_html = rv_html
      && 't.addEventListener("input",function(e){if(e.inputType==="historyUndo"){undo=Math.max(0,undo-1);redo++;}else if(e.inputType==="historyRedo"){redo=Math.max(0,redo-1);undo++;}else{undo++;redo=0;}'
      && 'var a=old.split("\n"),b=t.value.split("\n"),p=0,q=0;while(p<a.length&&p<b.length&&a[p]===b[p]){p++;}while(q<a.length-p&&q<b.length-p&&a[a.length-1-q]===b[b.length-1-q]){q++;}'
      && 'var changed=flags.slice(p,a.length-q),fresh=[];for(var i=p;i<b.length-q;i++){fresh.push(changed[i-p]||"0");}flags=flags.slice(0,p).concat(fresh,flags.slice(a.length-q));old=t.value;paint();update();})'
      && ';'
      && 't.addEventListener("keydown",function(e){var c=e.ctrlKey||e.metaKey,k=e.key.toLowerCase();'
      && 'if(c&&k==="f"){e.preventDefault();ask();}else if(c&&k==="g"){e.preventDefault();run.next();}'
      && 'else if(e.key==="Enter"&&!c&&t.hasAttribute("data-auto-indent")&&!readonly){var a=place(t.selectionStart),line=t.value.split("\n")[a.line-1].slice(0,a.pos-1);e.preventDefault();insert("\n"+/^ */.exec('
      && 'line)[0]);}});'
      && 't.addEventListener("scroll",function(){layer.scrollTop=t.scrollTop;layer.scrollLeft=t.scrollLeft;update();});'
      && '["select","keyup","mouseup","focus"].forEach(function(n){t.addEventListener(n,update);});'
      && 'document.addEventListener("selectionchange",function(){if(document.activeElement===t){update();}});'
      && 'var start=t.getAttribute("data-selection").split(",").map(Number);t.setSelectionRange(offset(start[0],start[1]),offset(start[2],start[3]));'
      && 't.scrollTop=(Number(t.getAttribute("data-first-line"))-1)*height();if(t.hasAttribute("data-reveal")){reveal();}'
      && 'paint();update();new ResizeObserver(function(){paint();update();}).observe(t);if(t.hasAttribute("data-save-as")){download(t.getAttribute("data-save-as"));}'
      && '});}());'
      && `</script>`.
  ENDMETHOD.

ENDCLASS.

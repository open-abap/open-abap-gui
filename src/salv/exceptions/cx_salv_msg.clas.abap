CLASS cx_salv_msg DEFINITION PUBLIC INHERITING FROM cx_salv_error.
  PUBLIC SECTION.
    DATA msgid TYPE symsgid READ-ONLY.
    DATA msgno TYPE symsgno READ-ONLY.
    DATA msgty TYPE symsgty READ-ONLY.
    DATA msgv1 TYPE symsgv READ-ONLY.
    DATA msgv2 TYPE symsgv READ-ONLY.
    DATA msgv3 TYPE symsgv READ-ONLY.
    DATA msgv4 TYPE symsgv READ-ONLY.

    METHODS constructor
      IMPORTING
        textid   LIKE textid OPTIONAL
        previous LIKE previous OPTIONAL
        msgid    TYPE symsgid OPTIONAL
        msgno    TYPE symsgno OPTIONAL
        msgty    TYPE symsgty OPTIONAL
        msgv1    TYPE symsgv OPTIONAL
        msgv2    TYPE symsgv OPTIONAL
        msgv3    TYPE symsgv OPTIONAL
        msgv4    TYPE symsgv OPTIONAL.

    METHODS if_alv_message~get_message REDEFINITION.
ENDCLASS.

CLASS cx_salv_msg IMPLEMENTATION.

  METHOD constructor.
    super->constructor(
      textid   = textid
      previous = previous ).
    me->msgid = msgid.
    me->msgno = msgno.
    me->msgty = msgty.
    me->msgv1 = msgv1.
    me->msgv2 = msgv2.
    me->msgv3 = msgv3.
    me->msgv4 = msgv4.
  ENDMETHOD.

  METHOD if_alv_message~get_message.
    r_s_msg-msgid = msgid.
    r_s_msg-msgno = msgno.
    r_s_msg-msgty = msgty.
    r_s_msg-msgv1 = msgv1.
    r_s_msg-msgv2 = msgv2.
    r_s_msg-msgv3 = msgv3.
    r_s_msg-msgv4 = msgv4.
  ENDMETHOD.

ENDCLASS.

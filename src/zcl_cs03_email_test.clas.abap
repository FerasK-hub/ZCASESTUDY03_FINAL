CLASS zcl_cs03_email_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_email_test IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Eigene Testadresse eintragen. Absender optional, wenn das System
    " einen nutzbaren Standardabsender bereitstellt.
    CONSTANTS lc_recipient TYPE string VALUE 'math3275@gmail.com'.
    CONSTANTS lc_sender    TYPE string VALUE ''.

    IF lc_recipient IS INITIAL.
      out->write( 'Bitte eine eigene Testadresse in LC_RECIPIENT eintragen.' ).
      RETURN.
    ENDIF.

    TRY.
        DATA(lo_mail) = cl_bcs_mail_message=>create_instance( ).

        IF lc_sender IS NOT INITIAL.
          lo_mail->set_sender( CONV #( lc_sender ) ).
        ENDIF.

        lo_mail->add_recipient( CONV #( lc_recipient ) ).
        lo_mail->set_subject( 'Team 03 - E-Mail-Versandtest' ).
        lo_mail->set_main( cl_bcs_mail_textpart=>create_text_html(
          '<h2>Customer Hub - Team 03</h2>' &&
          '<p>Dies ist die Testmail aus unserer ABAP-Cloud-Fallstudie.</p>' ) ).

        lo_mail->send( IMPORTING et_status = DATA(lt_status) ).
        out->write( 'Versandaufruf abgeschlossen. Empfängerstatus:' ).
        out->write( lt_status ).
      CATCH cx_bcs_mail INTO DATA(lx_mail).
        out->write( |E-Mail-Fehler: { lx_mail->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


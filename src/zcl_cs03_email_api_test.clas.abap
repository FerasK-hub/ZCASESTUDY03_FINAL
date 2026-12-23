CLASS zcl_cs03_email_api_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_email_api_test IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    TRY.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url(
          'https://api.resend.com/emails' ).
        DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination(
          lo_destination ).

        lo_client->get_http_request( )->set_header_field(
          i_name = 'Accept' i_value = 'application/json' ).

        " GET ohne API-Key: nur Erreichbarkeit testen, keine E-Mail senden.
        DATA(lo_response) = lo_client->execute( if_web_http_client=>get ).
        DATA(ls_status) = lo_response->get_status( ).
        DATA(lv_body) = lo_response->get_text( ).
        lo_client->close( ).

        out->write( |HTTP-Status: { ls_status-code }| ).
        out->write( lv_body ).

        IF ls_status-code = 401 OR ls_status-code = 403.
          out->write( 'Authentifizierungsantwort erhalten. JSON-Antwort pruefen.' ).
        ELSE.
          out->write( 'Verbindungsstatus anhand der Antwort pruefen.' ).
        ENDIF.
      CATCH cx_root INTO DATA(lx_error).
        out->write( |HTTP-Fehler: { lx_error->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


CLASS zcl_cs03_email_send_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_email_send_test IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_api_key   TYPE string VALUE ''.
    DATA lv_recipient TYPE string VALUE 'math3275@gmail.com'.
    DATA lv_sender    TYPE string VALUE 'Team 03 <onboarding@resend.dev>'.

    " Externen Breakpoint auf die folgende IF-Zeile setzen.
    " Im Debugger den API-Key eingeben.
    " Bei verifizierter eigener Domain ggf. LV_SENDER anpassen.
    IF lv_api_key IS INITIAL OR lv_recipient IS INITIAL.
      out->write( 'Bitte API-Key und Empfaenger im Debugger eingeben.' ).
      RETURN.
    ENDIF.

    TRY.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url(
          'https://api.resend.com/emails' ).
        DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination(
          lo_destination ).
        DATA(lo_request) = lo_client->get_http_request( ).

        lo_request->set_header_field(
          i_name = 'Authorization' i_value = |Bearer { lv_api_key }| ).
        CLEAR lv_api_key.
        lo_request->set_header_field(
          i_name = 'Content-Type' i_value = 'application/json' ).
        lo_request->set_header_field(
          i_name = 'Accept' i_value = 'application/json' ).

        DATA(lv_json) = '{"from":"' && escape( val = lv_sender
          format = cl_abap_format=>e_json_string ) && '",' &&
          '"to":["' && escape( val = lv_recipient
                               format = cl_abap_format=>e_json_string ) && '"],' &&
          '"subject":"SAP Customer Hub - Team 03",' &&
          '"text":"Dies ist unsere erste Testmail aus SAP ABAP Cloud."}'.

        lo_request->set_text( lv_json ).
        DATA(lo_response) = lo_client->execute( if_web_http_client=>post ).
        DATA(ls_status) = lo_response->get_status( ).
        DATA(lv_body) = lo_response->get_text( ).
        lo_client->close( ).

        out->write( |HTTP-Status: { ls_status-code }| ).
        out->write( lv_body ).
        IF ls_status-code >= 200 AND ls_status-code < 300.
          out->write( 'Resend hat den Versandauftrag angenommen. Postfach pruefen.' ).
        ENDIF.
      CATCH cx_root INTO DATA(lx_error).
        out->write( |HTTP-Fehler: { lx_error->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


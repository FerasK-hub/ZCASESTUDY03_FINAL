CLASS zcl_cs03_email_pdf_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_email_pdf_test IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    CONSTANTS lc_customerid TYPE zcs03_customers-customerid VALUE '000423'.
    CONSTANTS lc_orderid TYPE zcs03_custorders-orderid VALUE '000001'.

    DATA lv_api_key TYPE string value ''.
    DATA lv_recipient TYPE string VALUE 'math3275@gmail.com'.
    DATA lv_sender TYPE string VALUE 'Team 03 <onboarding@resend.dev>'.

    " Externen Breakpoint auf diese IF-Zeile setzen und API-Key eingeben.
    IF lv_api_key IS INITIAL OR lv_recipient IS INITIAL.
      out->write( 'Bitte API-Key im Debugger eingeben.' ).
      RETURN.
    ENDIF.

    TRY.
        " Gespeicherte Musterrechnung inklusive vorhandener Kundenberechtigung lesen.
        DATA(lv_pdf) = zcl_cs03_order_pdf=>create_for_order(
          iv_customerid = lc_customerid
          iv_orderid    = lc_orderid ).
        IF lv_pdf IS INITIAL.
          out->write( 'Keine gespeicherte Rechnung vorhanden oder keine Leseberechtigung.' ).
          RETURN.
        ENDIF.

        DATA(lv_base64) = xco_cp=>xstring( lv_pdf
          )->as_string( xco_cp_binary=>text_encoding->base64 )->value.
        DATA(lv_filename) = |Musterrechnung_{ lc_customerid }_{ lc_orderid }.pdf|.

        DATA(lv_json) = '{"from":"' && escape( val = lv_sender
          format = cl_abap_format=>e_json_string ) && '",' &&
          '"to":["' && escape( val = lv_recipient
            format = cl_abap_format=>e_json_string ) && '"],' &&
          '"subject":"SAP Customer Hub - Musterrechnung Team 03",' &&
          '"text":"Guten Tag, im Anhang finden Sie unsere Musterrechnung zu Schulungszwecken.",' &&
          '"attachments":[{"filename":"' && lv_filename &&
          '","content":"' && lv_base64 && '"}]}'.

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
        lo_request->set_text( lv_json ).

        DATA(lo_response) = lo_client->execute( if_web_http_client=>post ).
        DATA(ls_status) = lo_response->get_status( ).
        DATA(lv_body) = lo_response->get_text( ).
        lo_client->close( ).

        out->write( |HTTP-Status: { ls_status-code }| ).
        out->write( lv_body ).
        IF ls_status-code >= 200 AND ls_status-code < 300.
          out->write( |Versandauftrag angenommen: { lv_filename } ({ xstrlen( lv_pdf ) } Bytes).| ).
          out->write( 'Bitte Postfach und PDF-Anhang pruefen.' ).
        ENDIF.
      CATCH cx_root INTO DATA(lx_error).
        out->write( |Fehler: { lx_error->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


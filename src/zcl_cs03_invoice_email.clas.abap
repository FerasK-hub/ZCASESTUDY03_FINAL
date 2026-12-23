CLASS zcl_cs03_invoice_email DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_result,
             ok      TYPE abap_bool,
             message TYPE string,
           END OF ty_result.

    CLASS-METHODS send_for_customer
      IMPORTING iv_customerid TYPE zcs03_customers-customerid
      RETURNING VALUE(rs_result) TYPE ty_result.
ENDCLASS.

CLASS zcl_cs03_invoice_email IMPLEMENTATION.
  METHOD send_for_customer.
    " Ausschliesslich fuer den Schulungstest. Vor dem Export Key entfernen.
    CONSTANTS lc_api_key TYPE string VALUE ''. "API INPUT
    CONSTANTS lc_recipient TYPE string VALUE ''. "EMAIL INPUT
    CONSTANTS lc_sender TYPE string VALUE 'Team 03 <onboarding@resend.dev>'.
    CONSTANTS lc_test_user TYPE c LENGTH 12 VALUE 'CB9980000039'.

    IF sy-uname <> lc_test_user.
      rs_result-message = 'Der Versand an die Testadresse ist nur fuer den Testbenutzer freigegeben.'.
      RETURN.
    ENDIF.

    IF lc_api_key IS INITIAL.
      rs_result-message = 'Der Resend-Testschluessel ist noch nicht gepflegt.'.
      RETURN.
    ENDIF.

    TRY.
        " Dasselbe Rechnungs-PDF wie beim Download in der Customer App.
        " Die PDF-Klasse prueft auch die Kundenleseberechtigung.
        DATA(lv_pdf) = zcl_cs03_order_pdf=>create_invoices_for_customer( iv_customerid ).
        IF lv_pdf IS INITIAL.
          rs_result-message = 'Keine gespeicherte Rechnung verfuegbar. Bitte zuerst Rechnungen erstellen.'.
          RETURN.
        ENDIF.

        DATA(lv_base64) = xco_cp=>xstring( lv_pdf
          )->as_string( xco_cp_binary=>text_encoding->base64 )->value.
        DATA(lv_filename) = |Musterrechnungen_{ iv_customerid }.pdf|.

        DATA(lv_json) = '{"from":"' && escape( val = lc_sender
          format = cl_abap_format=>e_json_string ) && '",' &&
          '"to":["' && escape( val = lc_recipient
            format = cl_abap_format=>e_json_string ) && '"],' &&
          '"subject":"SAP Customer Hub - Musterrechnung Team 03",' &&
          '"text":"Guten Tag, im Anhang finden Sie Ihre Musterrechnungen zu Schulungszwecken.",' &&
          '"attachments":[{"filename":"' && lv_filename &&
          '","content":"' && lv_base64 && '"}]}'.

        DATA(lo_destination) = cl_http_destination_provider=>create_by_url(
          'https://api.resend.com/emails' ).
        DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination(
          lo_destination ).
        DATA(lo_request) = lo_client->get_http_request( ).
        lo_request->set_header_field(
          i_name = 'Authorization' i_value = |Bearer { lc_api_key }| ).
        lo_request->set_header_field(
          i_name = 'Content-Type' i_value = 'application/json' ).
        lo_request->set_header_field(
          i_name = 'Accept' i_value = 'application/json' ).
        lo_request->set_text( lv_json ).

        DATA(lo_response) = lo_client->execute( if_web_http_client=>post ).
        DATA(ls_status) = lo_response->get_status( ).
        lo_client->close( ).

        IF ls_status-code >= 200 AND ls_status-code < 300.
          rs_result-ok = abap_true.
          rs_result-message = |Versandauftrag an { lc_recipient } angenommen.|.
        ELSE.
          rs_result-message = |Resend hat den Versand abgelehnt (HTTP { ls_status-code }).|.
        ENDIF.
      CATCH cx_root.
        " Technische Details und Zugangsdaten nicht an die UI weitergeben.
        rs_result-message = 'Versandstatus konnte nicht ermittelt werden. Bitte Resend und das Postfach pruefen.'.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


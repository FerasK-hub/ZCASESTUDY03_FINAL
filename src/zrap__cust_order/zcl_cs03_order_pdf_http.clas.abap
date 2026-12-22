CLASS zcl_cs03_order_pdf_http DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_cs03_order_pdf_http IMPLEMENTATION.






  METHOD if_http_service_extension~handle_request.
    TRY.
        response->set_header_field( i_name = 'Cache-Control' i_value = 'no-store' ).
        response->set_header_field( i_name = 'Content-Type' i_value = 'text/plain; charset=UTF-8' ).

        IF request->get_method( ) <> 'GET'.
          response->set_status( i_code = 405 i_reason = 'Method Not Allowed' ).
          response->set_header_field( i_name = 'Allow' i_value = 'GET' ).
          RETURN.
        ENDIF.

        DATA(lv_customerid) = request->get_form_field( i_name = 'customerid' ).
        IF strlen( lv_customerid ) <> 6 OR lv_customerid CN '0123456789'.
          response->set_status( i_code = 400 i_reason = 'Bad Request' ).
          response->set_text( 'Bitte eine sechsstellige Kundennummer angeben.' ).
          RETURN.
        ENDIF.

        DATA(lt_fields) = request->get_form_fields( ).
        DATA(lv_orderid) = VALUE string( lt_fields[ name = 'orderid' ]-value OPTIONAL ).
        DATA(lv_document) = VALUE string( lt_fields[ name = 'document' ]-value OPTIONAL ).
        DATA lv_pdf TYPE xstring.
        DATA lv_filename TYPE string.

        " Ohne Bestellnummer bleibt die bekannte Kundenuebersicht verfuegbar.
        IF lv_orderid IS INITIAL.
          IF lv_document = 'invoices'.
            lv_pdf = zcl_cs03_order_pdf=>create_invoices_for_customer( CONV #( lv_customerid ) ).
            lv_filename = |Musterrechnungen_{ lv_customerid }.pdf|.
          ELSE.
            lv_pdf = zcl_cs03_order_pdf=>create_for_customer( CONV #( lv_customerid ) ).
            lv_filename = |Bestellungen_{ lv_customerid }.pdf|.
          ENDIF.
        ELSE.
          IF strlen( lv_orderid ) <> 6 OR lv_orderid CN '0123456789'.
            response->set_status( i_code = 400 i_reason = 'Bad Request' ).
            response->set_text( 'Bitte eine sechsstellige Bestellnummer angeben.' ).
            RETURN.
          ENDIF.

          lv_pdf = zcl_cs03_order_pdf=>create_for_order(
            iv_customerid = CONV #( lv_customerid )
            iv_orderid    = CONV #( lv_orderid ) ).
          lv_filename = |Musterrechnung_{ lv_customerid }_{ lv_orderid }.pdf|.
        ENDIF.

        IF lv_pdf IS INITIAL.
          response->set_status( i_code = 404 i_reason = 'Not Found' ).
          IF lv_document = 'invoices' OR lv_orderid IS NOT INITIAL.
            response->set_text( 'Keine gespeicherte Rechnung verfügbar. Bitte zuerst „Rechnungen erstellen“ ausführen und die Berechtigung prüfen.' ).
          ELSE.
            response->set_text( 'Dokument nicht verfügbar. Bitte Kundennummer und Berechtigung prüfen.' ).
          ENDIF.
          RETURN.
        ENDIF.

        response->set_binary( lv_pdf ).
        response->set_header_field( i_name = 'Content-Type' i_value = 'application/pdf' ).
        response->set_header_field(
          i_name  = 'Content-Disposition'
          i_value = |attachment; filename="{ lv_filename }"| ).
        response->set_status( i_code = 200 i_reason = 'OK' ).

      CATCH cx_web_message_error cx_sy_conversion_codepage
            cx_sy_codepage_converter_init cx_parameter_invalid_range.
        response->set_status( i_code = 500 i_reason = 'PDF generation failed' ).
    ENDTRY.
  ENDMETHOD.










ENDCLASS.

CLASS zcl_cs03_invoice_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_invoice_test IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Eine sichtbare, gespeicherte Bestellung mit Positionen auswaehlen.
    CONSTANTS lc_customerid TYPE zcs03_customers-customerid VALUE '000423'.
    CONSTANTS lc_orderid    TYPE zcs03_custorders-orderid VALUE '000001'.

    TRY.
        DATA(ls_invoice) = zcl_cs03_order_pdf=>save_invoice(
          iv_customerid = lc_customerid
          iv_orderid    = lc_orderid ).

        IF ls_invoice-invoice_no IS INITIAL.
          ROLLBACK WORK.
          out->write( 'Rechnung nicht erstellt. Kunde, Bestellung, Berechtigung und Bestellbeträge prüfen.' ).
          RETURN.
        ENDIF.

        COMMIT WORK.
        out->write( |Rechnungsnummer: RE-{ ls_invoice-invoice_no }| ).
        out->write( |Kunde: { ls_invoice-customerid } / Bestellung: { ls_invoice-orderid }| ).
        out->write( |Rechnungsdatum: { ls_invoice-invoice_date DATE = USER }| ).
        out->write( |Netto: { ls_invoice-net_amount NUMBER = USER } { ls_invoice-currency }| ).
        out->write( |MwSt.: { ls_invoice-vat_amount NUMBER = USER } { ls_invoice-currency }| ).
        out->write( |Brutto: { ls_invoice-gross_amount NUMBER = USER } { ls_invoice-currency }| ).
        out->write( |PDF gespeichert: { xstrlen( ls_invoice-pdf_data ) } Bytes| ).
      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


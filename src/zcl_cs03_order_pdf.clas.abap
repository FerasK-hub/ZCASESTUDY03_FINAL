CLASS zcl_cs03_order_pdf DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CLASS-METHODS create_for_customer
      IMPORTING iv_customerid TYPE zcs03_customers-customerid
      RETURNING VALUE(rv_pdf) TYPE xstring
      RAISING   cx_sy_conversion_codepage cx_sy_codepage_converter_init
                cx_parameter_invalid_range.

    CLASS-METHODS create_for_order
      IMPORTING iv_customerid TYPE zcs03_customers-customerid
                iv_orderid    TYPE zcs03_custorders-orderid
      RETURNING VALUE(rv_pdf) TYPE xstring
      RAISING   cx_sy_conversion_codepage cx_sy_codepage_converter_init
                cx_parameter_invalid_range.

    CLASS-METHODS create_invoices_for_customer
      IMPORTING iv_customerid TYPE zcs03_customers-customerid
      RETURNING VALUE(rv_pdf) TYPE xstring
      RAISING   cx_sy_conversion_codepage cx_sy_codepage_converter_init
                cx_parameter_invalid_range.

    CLASS-METHODS save_invoice
      IMPORTING iv_customerid     TYPE zcs03_customers-customerid
                iv_orderid        TYPE zcs03_custorders-orderid
      RETURNING VALUE(rs_invoice) TYPE zcs03_invoice
      RAISING   cx_nr_object_not_found cx_number_ranges
                cx_sy_conversion_codepage cx_sy_codepage_converter_init
                cx_parameter_invalid_range cx_sy_open_sql_db.

    CLASS-METHODS can_create_invoice
      IMPORTING iv_customerid     TYPE zcs03_customers-customerid
                iv_orderid        TYPE zcs03_custorders-orderid
      RETURNING VALUE(rv_allowed) TYPE abap_bool.

    CLASS-METHODS prepare_invoice
      IMPORTING iv_customerid     TYPE zcs03_customers-customerid
                iv_orderid        TYPE zcs03_custorders-orderid
      RETURNING VALUE(ro_invoice) TYPE REF TO zcl_cs03_order_pdf.

    METHODS persist_prepared_invoice
      RETURNING VALUE(rs_invoice) TYPE zcs03_invoice
      RAISING   cx_nr_object_not_found cx_number_ranges
                cx_sy_conversion_codepage cx_sy_codepage_converter_init
                cx_parameter_invalid_range cx_sy_open_sql_db.

  PRIVATE SECTION.
    TYPES tt_lines TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    TYPES: BEGIN OF ty_invoice_document,
             invoice TYPE zcs03_invoice,
             lines   TYPE tt_lines,
           END OF ty_invoice_document.
    CONSTANTS lc_rows_per_page TYPE i VALUE 44.
    DATA ms_prepared_invoice TYPE ty_invoice_document.

    CLASS-METHODS build_invoice_document
      IMPORTING iv_customerid      TYPE zcs03_customers-customerid
                iv_orderid         TYPE zcs03_custorders-orderid
      RETURNING VALUE(rs_document) TYPE ty_invoice_document.

    CLASS-METHODS render_pdf
      IMPORTING it_lines      TYPE tt_lines
                iv_invoice    TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_pdf) TYPE xstring
      RAISING   cx_sy_conversion_codepage cx_sy_codepage_converter_init
                cx_parameter_invalid_range.

    CLASS-METHODS escape_pdf_text
      IMPORTING iv_text        TYPE string
      RETURNING VALUE(rv_text) TYPE string.
ENDCLASS.

CLASS zcl_cs03_order_pdf IMPLEMENTATION.
  METHOD create_for_customer.
    " CDS-Zugriff unter Beruecksichtigung der Kundenberechtigung (DCL).
    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid, Company, FirstName, LastName, Street, Postcode, City
      WHERE Customerid = @iv_customerid
      INTO @DATA(ls_customer).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    SELECT FROM zcs03r_custorders
      FIELDS Orderid, OrderDate, Status, OrderTotal, Currency
      WHERE Customerid = @iv_customerid
      ORDER BY OrderDate DESCENDING, Orderid DESCENDING
      INTO TABLE @DATA(lt_orders).

    DATA(lv_name) = CONV string( ls_customer-company ).
    IF lv_name IS INITIAL.
      lv_name = |{ ls_customer-FirstName } { ls_customer-LastName }|.
    ENDIF.

    DATA(lt_lines) = VALUE tt_lines(
      ( |Kundennummer: { ls_customer-Customerid }| )
      ( lv_name )
      ( CONV string( ls_customer-Street ) )
      ( |{ ls_customer-Postcode } { ls_customer-City }| )
      ( |Erstellt am: { cl_abap_context_info=>get_system_date( ) DATE = ISO }| )
      ( `` )
      ( |Anzahl Bestellungen: { lines( lt_orders ) }| )
      ( `` )
      ( |{ 'Bestellnr.' WIDTH = 16 }{ 'Datum' WIDTH = 14 }{ 'Status' WIDTH = 10 }{ 'Betrag' WIDTH = 20 ALIGN = RIGHT }  Währung| )
      ( repeat( val = `-` occ = 72 ) ) ).

    LOOP AT lt_orders INTO DATA(ls_order).
      DATA(lv_order_total_text) = zcl_cs03_currency=>format_currency_amount(
        iv_amount = CONV decfloat34( ls_order-OrderTotal )
        iv_currency = ls_order-Currency ).
      APPEND |{ ls_order-Orderid WIDTH = 16 }{ ls_order-OrderDate DATE = USER WIDTH = 14 }{ ls_order-Status WIDTH = 10 }{ lv_order_total_text WIDTH = 20 ALIGN = RIGHT }  { ls_order-Currency }| TO lt_lines.
    ENDLOOP.
    IF lt_orders IS INITIAL.
      APPEND `Keine Bestellungen vorhanden.` TO lt_lines.
    ENDIF.

    rv_pdf = render_pdf( lt_lines ).
  ENDMETHOD.

  METHOD create_for_order.
    " Auch beim direkten Download die Kundenberechtigung pruefen.
    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid
      WHERE Customerid = @iv_customerid
      INTO @DATA(lv_customerid).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    SELECT SINGLE FROM zcs03_invoice
      FIELDS pdf_data
      WHERE customerid = @iv_customerid AND orderid = @iv_orderid
        AND invoice_no <> '0000000000'
      INTO @rv_pdf.
  ENDMETHOD.

  METHOD create_invoices_for_customer.
    " Nur Bestellungen eines sichtbaren Kunden lesen.
    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid
      WHERE Customerid = @iv_customerid
      INTO @DATA(lv_customerid).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    " Ausschliesslich bereits ausgestellte Rechnungen aus der Rechnungstabelle.
    SELECT FROM zcs03_invoice
      FIELDS orderid, invoice_no, pdf_lines
      WHERE customerid = @lv_customerid AND invoice_no <> '0000000000'
      ORDER BY invoice_no
      INTO TABLE @DATA(lt_invoices).

    IF lt_invoices IS INITIAL.
      RETURN.
    ENDIF.

    IF lines( lt_invoices ) = 1.
      DATA(ls_single_invoice) = lt_invoices[ 1 ].
      SELECT SINGLE FROM zcs03_invoice
        FIELDS pdf_data
        WHERE customerid = @lv_customerid AND orderid = @ls_single_invoice-orderid
        INTO @rv_pdf.
      RETURN.
    ENDIF.

    DATA lt_all_lines TYPE tt_lines.
    DATA lt_unavailable TYPE tt_lines.
    DATA lt_invoice_lines TYPE tt_lines.

    LOOP AT lt_invoices INTO DATA(ls_invoice).
      IF ls_invoice-pdf_lines IS INITIAL.
        APPEND |Rechnung RE-{ ls_invoice-invoice_no }| TO lt_unavailable.
        CONTINUE.
      ENDIF.

      CLEAR lt_invoice_lines.
      SPLIT ls_invoice-pdf_lines AT cl_abap_char_utilities=>newline INTO TABLE lt_invoice_lines.
      APPEND LINES OF lt_invoice_lines TO lt_all_lines.

      " Jede Einzelrechnung endet an einer Seitengrenze.
      DATA(lv_padding) = ( lc_rows_per_page - ( lines( lt_all_lines ) MOD lc_rows_per_page ) )
                        MOD lc_rows_per_page.
      DO lv_padding TIMES.
        APPEND INITIAL LINE TO lt_all_lines.
      ENDDO.
    ENDLOOP.

    IF lt_all_lines IS INITIAL.
      RETURN.
    ENDIF.

    IF lt_unavailable IS NOT INITIAL.
      APPEND |Kundennummer: { lv_customerid }| TO lt_all_lines.
      APPEND `Folgende gespeicherte Rechnungen konnten nicht eingebunden werden:` TO lt_all_lines.
      APPEND LINES OF lt_unavailable TO lt_all_lines.
      APPEND `Bitte die PDF-Daten in der Rechnungstabelle prüfen.` TO lt_all_lines.
    ENDIF.

    rv_pdf = render_pdf( it_lines = lt_all_lines iv_invoice = abap_true ).
  ENDMETHOD.

  METHOD can_create_invoice.
    " Reine Pruefung fuer die RAP-Interaktionsphase.
    DATA(ls_document) = build_invoice_document(
      iv_customerid = iv_customerid
      iv_orderid    = iv_orderid ).
    rv_allowed = xsdbool( ls_document-lines IS NOT INITIAL ).
  ENDMETHOD.

  METHOD prepare_invoice.
    " CDS-Zugriffe und DCL-Pruefung ausschliesslich vor der Save-Sequenz.
    DATA(ls_document) = build_invoice_document(
      iv_customerid = iv_customerid
      iv_orderid    = iv_orderid ).
    IF ls_document-lines IS INITIAL.
      RETURN.
    ENDIF.

    ro_invoice = NEW zcl_cs03_order_pdf( ).
    ro_invoice->ms_prepared_invoice = ls_document.
  ENDMETHOD.

  METHOD save_invoice.
    " Berechtigung vor Zugriff auf die Rechnungstabelle kontrollieren.
    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid
      WHERE Customerid = @iv_customerid
      INTO @DATA(lv_customerid).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    SELECT SINGLE FROM zcs03_invoice
      FIELDS *
      WHERE customerid = @iv_customerid AND orderid = @iv_orderid
      INTO @rs_invoice.
    IF sy-subrc = 0.
      RETURN.
    ENDIF.

    DATA(lo_invoice) = prepare_invoice(
      iv_customerid = iv_customerid
      iv_orderid    = iv_orderid ).
    IF lo_invoice IS NOT BOUND.
      CLEAR rs_invoice.
      RETURN.
    ENDIF.

    rs_invoice = lo_invoice->persist_prepared_invoice( ).
  ENDMETHOD.

  METHOD persist_prepared_invoice.
    " Die Instanz enthaelt ausschliesslich zuvor gepruefte Rechnungsdaten.
    " Ab hier kein CDS-Zugriff mit DCL, damit die Methode im RAP-Save erlaubt ist.
    IF ms_prepared_invoice-lines IS INITIAL.
      RETURN.
    ENDIF.
    DATA(ls_document) = ms_prepared_invoice.
    DATA(lv_customerid) = ls_document-invoice-customerid.
    DATA(lv_orderid) = ls_document-invoice-orderid.

    SELECT SINGLE FROM zcs03_invoice
      FIELDS *
      WHERE customerid = @lv_customerid AND orderid = @lv_orderid
      INTO @rs_invoice.
    IF sy-subrc = 0.
      RETURN.
    ENDIF.

    " Primaerschluessel innerhalb derselben Datenbank-LUW reservieren.
    " Erst ein erfolgreicher INSERT berechtigt zum Abruf einer Nummer.
    DATA(ls_reservation) = ls_document-invoice.
    ls_reservation-due_date = ls_reservation-invoice_date + 14.
    INSERT zcs03_invoice FROM @ls_reservation.
    IF sy-subrc <> 0.
      CLEAR rs_invoice.
      SELECT SINGLE FROM zcs03_invoice
        FIELDS *
        WHERE customerid = @lv_customerid AND orderid = @lv_orderid
        INTO @rs_invoice.
      RETURN.
    ENDIF.

    TRY.
        cl_numberrange_runtime=>number_get(
          EXPORTING
            nr_range_nr = '01'
            object      = 'ZCS03_INV'
          IMPORTING
            number      = DATA(lv_number) ).

        IF lv_number IS NOT INITIAL.
          rs_invoice = ls_reservation.
          rs_invoice-invoice_no = CONV #( lv_number ).
          rs_invoice-created_by = cl_abap_context_info=>get_user_technical_name( ).
          GET TIME STAMP FIELD rs_invoice-created_at.
          rs_invoice-file_name = |Musterrechnung_RE-{ rs_invoice-invoice_no }.pdf|.
          rs_invoice-mime_type = 'application/pdf'.

          ls_document-lines[ 1 ] = |Rechnungsnummer: RE-{ rs_invoice-invoice_no }|.
          LOOP AT ls_document-lines ASSIGNING FIELD-SYMBOL(<line>).
            REPLACE ALL OCCURRENCES OF PCRE `[\x00-\x1F\x7F]` IN <line> WITH ` `.
          ENDLOOP.
          rs_invoice-pdf_lines = concat_lines_of(
            table = ls_document-lines sep = cl_abap_char_utilities=>newline ).
          rs_invoice-pdf_data = render_pdf( it_lines = ls_document-lines iv_invoice = abap_true ).

          UPDATE zcs03_invoice FROM @rs_invoice.
          IF sy-subrc <> 0.
            CLEAR rs_invoice.
          ENDIF.
        ENDIF.

      CLEANUP.
        DELETE FROM zcs03_invoice
          WHERE customerid = @lv_customerid AND orderid = @lv_orderid
            AND invoice_no = @ls_reservation-invoice_no.
    ENDTRY.

    IF rs_invoice-invoice_no IS INITIAL.
      DELETE FROM zcs03_invoice
        WHERE customerid = @lv_customerid AND orderid = @lv_orderid
          AND invoice_no = @ls_reservation-invoice_no.
    ENDIF.
    " COMMIT bzw. ROLLBACK wird vom Aufrufer ausgefuehrt.
  ENDMETHOD.

  METHOD build_invoice_document.
    " Kundenberechtigung wie bei der Bestelluebersicht beruecksichtigen.
    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid, Company, FirstName, LastName, Street, Postcode, City, Country
      WHERE Customerid = @iv_customerid
      INTO @DATA(ls_customer).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    SELECT SINGLE FROM zcs03r_custorders
      FIELDS Orderid, OrderDate, OrderTotal, Discount, Currency, Status
      WHERE Customerid = @iv_customerid
        AND Orderid = @iv_orderid
        AND Status <> 'BS'
      INTO @DATA(ls_order).
    IF sy-subrc <> 0 OR ls_order-Currency IS INITIAL
       OR ls_order-Discount < 0 OR ls_order-Discount > 100.
      RETURN.
    ENDIF.

    SELECT FROM zcs03r_orderitems
      FIELDS Orderitem, Itemid, Itemdescription, Quantity, Unit, Price, ItemTotal, Currency
      WHERE Customerid = @iv_customerid AND Orderid = @iv_orderid
      ORDER BY Orderitem
      INTO TABLE @DATA(lt_items).
    IF lt_items IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lv_name) = CONV string( ls_customer-Company ).
    IF lv_name IS INITIAL.
      lv_name = |{ ls_customer-FirstName } { ls_customer-LastName }|.
    ENDIF.

    DATA(lv_invoice_date) = cl_abap_context_info=>get_system_date( ).
    DATA(lt_lines) = VALUE tt_lines(
      ( |Musterbeleg: M-{ ls_customer-Customerid }-{ ls_order-Orderid }| )
      ( |Bestellnummer: { ls_order-Orderid }| )
      ( |Bestelldatum: { ls_order-OrderDate DATE = USER }| )
      ( |Belegdatum: { lv_invoice_date DATE = USER }| )
      ( `` )
      ( `RECHNUNGSEMPFÄNGER` )
      ( lv_name )
      ( CONV string( ls_customer-Street ) )
      ( |{ ls_customer-Postcode } { ls_customer-City }, { ls_customer-Country }| )
      ( |Kundennummer: { ls_customer-Customerid }| )
      ( `` )
      ( |Bestellpositionen                                              Währung: { ls_order-Currency }| )
      ( repeat( val = `-` occ = 80 ) )
      ( |{ 'Pos.' WIDTH = 7 }{ 'Art.-Nr.' WIDTH = 10 }{ 'Bezeichnung' WIDTH = 30 }| &&
        |{ 'Menge' WIDTH = 11 ALIGN = RIGHT }{ 'Preis' WIDTH = 11 ALIGN = RIGHT }{ 'Betrag' WIDTH = 11 ALIGN = RIGHT }| )
      ( repeat( val = `-` occ = 80 ) ) ).

    DATA lv_subtotal TYPE decfloat34.
    LOOP AT lt_items INTO DATA(ls_item).
      " Die gespeicherten Werte muessen zur Bestellberechnung passen.
      IF ls_item-Currency <> ls_order-Currency
         OR ls_item-Quantity < 0 OR ls_item-Price < 0.
        RETURN.
      ENDIF.
      DATA(lv_calculated_item) = round(
        val = CONV decfloat34( ls_item-Quantity ) * CONV decfloat34( ls_item-Price )
        dec = 2 mode = cl_abap_math=>round_half_up ).
      IF lv_calculated_item <> ls_item-ItemTotal.
        RETURN.
      ENDIF.

      lv_subtotal += ls_item-ItemTotal.
      DATA(lv_quantity) = |{ ls_item-Quantity NUMBER = USER } { ls_item-Unit }|.
      DATA(lv_price_text) = zcl_cs03_currency=>format_currency_amount(
        iv_amount = CONV decfloat34( ls_item-Price ) iv_currency = ls_item-Currency ).
      DATA(lv_item_total_text) = zcl_cs03_currency=>format_currency_amount(
        iv_amount = CONV decfloat34( ls_item-ItemTotal ) iv_currency = ls_item-Currency ).
      APPEND |{ ls_item-Orderitem WIDTH = 7 }{ ls_item-Itemid WIDTH = 10 }{ ls_item-Itemdescription WIDTH = 30 }| &&
             |{ lv_quantity WIDTH = 11 ALIGN = RIGHT }{ lv_price_text WIDTH = 11 ALIGN = RIGHT }| &&
             |{ lv_item_total_text WIDTH = 11 ALIGN = RIGHT }| TO lt_lines.
    ENDLOOP.

    DATA(lv_net) = round(
      val = lv_subtotal * ( 1 - CONV decfloat34( ls_order-Discount ) / 100 )
      dec = 2 mode = cl_abap_math=>round_half_up ).
    IF lv_net <> ls_order-OrderTotal.
      RETURN.
    ENDIF.
    DATA(lv_discount) = lv_net - lv_subtotal.

    " Ausschliesslich fuer das Schulungsdokument: Bestellbetrag als netto,
    " vereinfachter Uebungssteuersatz von 19 Prozent.
    DATA(lv_vat) = round( val = lv_net * 19 / 100 dec = 2
                          mode = cl_abap_math=>round_half_up ).
    DATA(lv_gross) = lv_net + lv_vat.
    DATA(lv_subtotal_text) = zcl_cs03_currency=>format_currency_amount(
      iv_amount = lv_subtotal iv_currency = ls_order-Currency ).
    DATA(lv_discount_text) = zcl_cs03_currency=>format_currency_amount(
      iv_amount = lv_discount iv_currency = ls_order-Currency ).
    DATA(lv_net_text) = zcl_cs03_currency=>format_currency_amount(
      iv_amount = lv_net iv_currency = ls_order-Currency ).
    DATA(lv_vat_text) = zcl_cs03_currency=>format_currency_amount(
      iv_amount = lv_vat iv_currency = ls_order-Currency ).
    DATA(lv_gross_text) = zcl_cs03_currency=>format_currency_amount(
      iv_amount = lv_gross iv_currency = ls_order-Currency ).
    APPEND repeat( val = `-` occ = 80 ) TO lt_lines.
    APPEND |{ 'Zwischensumme' WIDTH = 59 }{ lv_subtotal_text WIDTH = 15 ALIGN = RIGHT } { ls_order-Currency }| TO lt_lines.
    DATA(lv_discount_label) = |Rabatt { ls_order-Discount NUMBER = USER } %|.
    APPEND |{ lv_discount_label WIDTH = 59 }{ lv_discount_text WIDTH = 15 ALIGN = RIGHT } { ls_order-Currency }| TO lt_lines.
    APPEND |{ 'Nettobetrag' WIDTH = 59 }{ lv_net_text WIDTH = 15 ALIGN = RIGHT } { ls_order-Currency }| TO lt_lines.
    APPEND |{ 'MwSt. 19 % (Übungssteuersatz)' WIDTH = 59 }{ lv_vat_text WIDTH = 15 ALIGN = RIGHT } { ls_order-Currency }| TO lt_lines.
    APPEND repeat( val = `-` occ = 80 ) TO lt_lines.
    APPEND |{ 'RECHNUNGSBETRAG' WIDTH = 59 }{ lv_gross_text WIDTH = 15 ALIGN = RIGHT } { ls_order-Currency }| TO lt_lines.
    APPEND `` TO lt_lines.
    APPEND `MUSTERRECHNUNG - nur zu Schulungszwecken.` TO lt_lines.

    rs_document-lines = lt_lines.
    rs_document-invoice = VALUE #(
      customerid      = ls_customer-Customerid
      orderid         = ls_order-Orderid
      invoice_date    = lv_invoice_date
      currency        = ls_order-Currency
      subtotal_amount = lv_subtotal
      discount_amount = lv_discount
      net_amount      = lv_net
      vat_rate        = 19
      vat_amount      = lv_vat
      gross_amount    = lv_gross ).
  ENDMETHOD.

  METHOD render_pdf.
    " Schlankes PDF 1.4 mit Standardschriften, A4 und Seitenumbruch.
    " PDF-Syntax besteht aus ASCII-Zeichen, die sich direkt in UTF-8 kodieren lassen.
    DATA(lo_conv) = cl_abap_conv_codepage=>create_out( codepage = `UTF-8` ).
    DATA lt_objects TYPE tt_lines.
    DATA lt_offsets TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lv_kids TYPE string.

    DATA(lv_page_count) = ( lines( it_lines ) + lc_rows_per_page - 1 ) DIV lc_rows_per_page.
    IF lv_page_count = 0.
      lv_page_count = 1.
    ENDIF.

    DO lv_page_count TIMES.
      DATA(lv_page_obj) = 4 + ( sy-index - 1 ) * 2.
      lv_kids = lv_kids && |{ lv_page_obj } 0 R |.
    ENDDO.

    APPEND `<< /Type /Catalog /Pages 2 0 R >>` TO lt_objects.
    APPEND |<< /Type /Pages /Count { lv_page_count } /Kids [ { lv_kids } ] >>| TO lt_objects.
    APPEND `<< /Type /Font /Subtype /Type1 /BaseFont /Courier /Encoding /WinAnsiEncoding >>` TO lt_objects.

    DO lv_page_count TIMES.
      DATA(lv_page) = sy-index.
      DATA(lv_content_obj) = 5 + ( lv_page - 1 ) * 2.
      DATA(lv_first) = ( lv_page - 1 ) * lc_rows_per_page + 1.
      DATA(lv_last) = lv_page * lc_rows_per_page.

      DATA lv_stream TYPE string.
      IF iv_invoice = abap_true.
        " RB-Monogramm als nativer PDF-Vektor, ohne Bilddatei.
        lv_stream = |0.10 0.25 0.45 rg 42 778 42 42 re f\n| &&
          |1 1 1 rg BT /F1 24 Tf 49 790 Td (RB) Tj ET\n| &&
          |0.10 0.25 0.45 rg BT /F1 17 Tf 95 804 Td (RB Technikhandel) Tj ET\n| &&
          |0.25 0.30 0.35 rg BT /F1 10 Tf 95 787 Td (Raphael Bohl) Tj ET\n| &&
          |BT /F1 9 Tf 345 809 Td (Schulungsweg 3) Tj ET\n| &&
          |BT /F1 9 Tf 345 795 Td ({ escape_pdf_text( `80331 München` ) }) Tj ET\n| &&
          |BT /F1 9 Tf 345 781 Td (rafael.buhl@gmx.net) Tj ET\n| &&
          |0.65 0.72 0.80 RG 42 766 m 553 766 l S\n| &&
          |0.10 0.25 0.45 rg BT /F1 18 Tf 42 740 Td (MUSTERRECHNUNG) Tj ET\n| &&
          |0 0 0 rg BT /F1 10 Tf 14 TL 42 714 Td\n|.
      ELSE.
        lv_stream = |0.10 0.25 0.45 rg\nBT /F1 18 Tf 42 790 Td (Customer Hub - Team 03) Tj ET\n| &&
          |BT /F1 12 Tf 42 768 Td ({ escape_pdf_text( `Bestellübersicht` ) }) Tj ET\n| &&
          |0.65 0.72 0.80 RG 42 754 m 553 754 l S\n| &&
          |0 0 0 rg\nBT /F1 10 Tf 14 TL 42 735 Td\n|.
      ENDIF.

      LOOP AT it_lines INTO DATA(lv_line) FROM lv_first TO lv_last.
        lv_stream = lv_stream && |({ escape_pdf_text( lv_line ) }) Tj\nT*\n|.
      ENDLOOP.

      lv_stream = lv_stream && |ET\nBT /F1 9 Tf 42 42 Td (Seite { lv_page } von { lv_page_count }) Tj ET\n|.
      IF iv_invoice = abap_true.
        lv_stream = lv_stream &&
          |BT /F1 9 Tf 245 42 Td (Fiktiver Aussteller - Schulungsprojekt Team 03) Tj ET\n|.
      ENDIF.
      DATA(lv_stream_length) = xstrlen( lo_conv->convert( lv_stream ) ).

      APPEND |<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R >> >> /Contents { lv_content_obj } 0 R >>| TO lt_objects.
      APPEND |<< /Length { lv_stream_length } >>\nstream\n{ lv_stream }endstream| TO lt_objects.
    ENDDO.

    rv_pdf = lo_conv->convert( |%PDF-1.4\n| ).
    LOOP AT lt_objects INTO DATA(lv_object).
      DATA(lv_obj_num) = sy-tabix.
      APPEND xstrlen( rv_pdf ) TO lt_offsets.
      DATA(lv_bytes) = lo_conv->convert( |{ lv_obj_num } 0 obj\n{ lv_object }\nendobj\n| ).
      CONCATENATE rv_pdf lv_bytes INTO rv_pdf IN BYTE MODE.
    ENDLOOP.

    DATA(lv_xref_pos) = xstrlen( rv_pdf ).
    DATA(lv_size) = lines( lt_objects ) + 1.
    DATA(lv_xref) = |xref\n0 { lv_size }\n0000000000 65535 f \n|.
    LOOP AT lt_offsets INTO DATA(lv_offset).
      lv_xref = lv_xref && |{ lv_offset WIDTH = 10 ALIGN = RIGHT PAD = '0' } 00000 n \n|.
    ENDLOOP.
    lv_xref = lv_xref && |trailer\n<< /Size { lv_size } /Root 1 0 R >>\nstartxref\n{ lv_xref_pos }\n%%EOF\n|.

    lv_bytes = lo_conv->convert( lv_xref ).
    CONCATENATE rv_pdf lv_bytes INTO rv_pdf IN BYTE MODE.
  ENDMETHOD.

  METHOD escape_pdf_text.
    " Zeichen der Windows-1252-Belegung (Byte 128 bis 255).
    " Fragezeichen kennzeichnen unbelegte Bytes und werden nicht ersetzt.
    CONSTANTS lc_winansi TYPE string VALUE `€?‚ƒ„…†‡ˆ‰Š‹Œ?Ž??‘’“”•–—˜™š›œ?žŸ ¡¢£¤¥¦§¨©ª«¬­®¯°±²³´µ¶·¸¹º»¼½¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖ×ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõö÷øùúûüýþÿ`.

    rv_text = iv_text.
    REPLACE ALL OCCURRENCES OF PCRE `[\x00-\x1F\x7F]` IN rv_text WITH ` `.
    REPLACE ALL OCCURRENCES OF `\` IN rv_text WITH `\\`.
    REPLACE ALL OCCURRENCES OF `(` IN rv_text WITH `\(`.
    REPLACE ALL OCCURRENCES OF `)` IN rv_text WITH `\)`.

    " PDF-Literalstrings erlauben oktale Byte-Escapes (z. B. ü = \374).
    DO strlen( lc_winansi ) TIMES.
      DATA(lv_offset) = sy-index - 1.
      DATA(lv_character) = lc_winansi+lv_offset(1).
      IF lv_character = `?`.
        CONTINUE.
      ENDIF.

      DATA(lv_code) = 128 + lv_offset.
      DATA(lv_first_digit) = lv_code DIV 64.
      DATA(lv_second_digit) = ( lv_code DIV 8 ) MOD 8.
      DATA(lv_third_digit) = lv_code MOD 8.
      DATA(lv_octal) = |\\{ lv_first_digit }{ lv_second_digit }{ lv_third_digit }|.
      REPLACE ALL OCCURRENCES OF lv_character IN rv_text WITH lv_octal.
    ENDDO.

    " Standardschrift Courier / WinAnsi besitzt keine weiteren Unicode-Zeichen.
    REPLACE ALL OCCURRENCES OF PCRE `[^\x20-\x7E]` IN rv_text WITH `?`.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    " Hier eine fuer den angemeldeten Benutzer sichtbare Kundennummer eintragen.
    CONSTANTS lc_customerid TYPE zcs03_customers-customerid VALUE '000423'.

    TRY.
        DATA(lv_pdf) = create_for_customer( lc_customerid ).
        IF lv_pdf IS INITIAL.
          out->write( 'Kunde nicht gefunden oder keine Anzeigeberechtigung.' ).
          RETURN.
        ENDIF.
        out->write( |PDF für Kunde { lc_customerid } erstellt.| ).
        out->write( |Dateigröße: { xstrlen( lv_pdf ) } Bytes| ).
        out->write( |PDF-Header (Hex): { lv_pdf(5) }| ).
      CATCH cx_sy_conversion_codepage cx_sy_codepage_converter_init
            cx_parameter_invalid_range INTO DATA(lx_error).
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


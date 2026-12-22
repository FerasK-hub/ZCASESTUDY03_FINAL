CLASS zcl_cs03_order_pdf_link DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_cs03_order_pdf_link IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    INSERT `CUSTOMERID` INTO TABLE et_requested_orig_elements.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    TYPES: BEGIN OF ty_customer,
             customerid       TYPE zcs03_customers-customerid,
             orderpdftext     TYPE c LENGTH 40,
             orderpdfurl      TYPE c LENGTH 512,
             orderpdfhint     TYPE c LENGTH 80,
             hideorderpdflink TYPE abap_bool,
             hideorderpdfhint TYPE abap_bool,
           END OF ty_customer.
    TYPES: BEGIN OF ty_key,
             customerid TYPE zcs03_invoice-customerid,
           END OF ty_key.
    DATA lt_customers TYPE STANDARD TABLE OF ty_customer WITH EMPTY KEY.
    DATA lt_keys TYPE SORTED TABLE OF ty_key WITH UNIQUE KEY customerid.
    DATA lt_customers_with_invoice TYPE SORTED TABLE OF ty_key WITH UNIQUE KEY customerid.

    lt_customers = CORRESPONDING #( it_original_data ).

    LOOP AT lt_customers INTO DATA(ls_customer).
      IF ls_customer-customerid IS NOT INITIAL AND ls_customer-customerid <> '000000'.
        INSERT VALUE #( customerid = ls_customer-customerid ) INTO TABLE lt_keys.
      ENDIF.
    ENDLOOP.

    IF lt_keys IS NOT INITIAL.
      SELECT FROM zcs03_invoice
        FIELDS customerid
        FOR ALL ENTRIES IN @lt_keys
        WHERE customerid = @lt_keys-customerid
          AND invoice_no <> '0000000000'
        INTO TABLE @lt_customers_with_invoice.
    ENDIF.

    LOOP AT lt_customers ASSIGNING FIELD-SYMBOL(<customer>).
      IF <customer>-customerid IS INITIAL OR <customer>-customerid = '000000'.
        <customer>-hideorderpdflink = abap_true.
        <customer>-orderpdfhint = 'Bitte den Kunden und seine Bestellungen zuerst speichern.'.
        CONTINUE.
      ENDIF.

      IF NOT line_exists( lt_customers_with_invoice[ customerid = <customer>-customerid ] ).
        <customer>-hideorderpdflink = abap_true.
        <customer>-orderpdfhint = 'Noch keine Rechnung. Bitte „Rechnungen erstellen“ wählen.'.
        CONTINUE.
      ENDIF.

      <customer>-hideorderpdfhint = abap_true.
      <customer>-orderpdftext = 'Rechnungen als PDF herunterladen'.
      <customer>-orderpdfurl =
        `https://7cb06a6b-1093-4d2c-8f9a-971908223a64.abap-web.eu10.hana.ondemand.com` &&
        `/sap/bc/http/sap/ZCS03_ORDER_PDF?sap-client=100&customerid=` &&
        CONV string( <customer>-customerid ) && `&document=invoices`.
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_customers ).
  ENDMETHOD.
ENDCLASS.


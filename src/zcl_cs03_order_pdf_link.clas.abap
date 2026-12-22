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
             customerid   TYPE zcs03_customers-customerid,
             orderpdftext TYPE c LENGTH 40,
             orderpdfurl  TYPE c LENGTH 512,
           END OF ty_customer.
    DATA lt_customers TYPE STANDARD TABLE OF ty_customer WITH EMPTY KEY.

    lt_customers = CORRESPONDING #( it_original_data ).

    LOOP AT lt_customers ASSIGNING FIELD-SYMBOL(<customer>).
      IF <customer>-customerid IS INITIAL OR <customer>-customerid = '000000'.
        CONTINUE.
      ENDIF.

      <customer>-orderpdftext = 'Rechnungen als PDF herunterladen'.
      <customer>-orderpdfurl =
        `https://7cb06a6b-1093-4d2c-8f9a-971908223a64.abap-web.eu10.hana.ondemand.com` &&
        `/sap/bc/http/sap/ZCS03_ORDER_PDF?sap-client=100&customerid=` &&
        CONV string( <customer>-customerid ) && `&document=invoices`.
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_customers ).
  ENDMETHOD.
ENDCLASS.


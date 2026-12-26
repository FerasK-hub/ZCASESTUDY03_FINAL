CLASS lhc_invoice DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Invoice RESULT result.

    METHODS recordPayment FOR MODIFY
      IMPORTING keys FOR ACTION Invoice~recordPayment.
ENDCLASS.

CLASS lhc_invoice IMPLEMENTATION.
  METHOD get_instance_authorizations.
    IF keys IS INITIAL OR
       requested_authorizations-%action-recordPayment <> if_abap_behv=>mk-on.
      RETURN.
    ENDIF.

    TYPES: BEGIN OF ty_invoice_key,
             Customerid TYPE zcs03_invoice-customerid,
             Orderid    TYPE zcs03_invoice-orderid,
           END OF ty_invoice_key.
    DATA lt_visible TYPE HASHED TABLE OF ty_invoice_key
      WITH UNIQUE KEY Customerid Orderid.

    " Die bestehende Rechnungs-DCL begrenzt die Auswahl nach Kunden-PLZ.
    SELECT FROM zcs03i_invoice
      FIELDS Customerid, Orderid
      FOR ALL ENTRIES IN @keys
      WHERE Customerid = @keys-Customerid AND Orderid = @keys-Orderid
      INTO TABLE @lt_visible.

    result = VALUE #( FOR ls_key IN keys
      ( %tky = ls_key-%tky
        %action-recordPayment = COND #(
          WHEN line_exists( lt_visible[ Customerid = ls_key-Customerid
                                        Orderid = ls_key-Orderid ] )
            THEN if_abap_behv=>auth-allowed
          ELSE if_abap_behv=>auth-unauthorized ) ) ).
  ENDMETHOD.

  METHOD recordPayment.
    READ ENTITIES OF zcs03i_invoice IN LOCAL MODE
      ENTITY Invoice
        FIELDS ( PaidAt )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_invoices)
        FAILED failed
        REPORTED reported.

    DATA lv_paid_at TYPE zcs03_invoice-paid_at.
    lv_paid_at = utclong_current( ).
    DATA(lv_paid_by) = cl_abap_context_info=>get_user_technical_name( ).

    DATA lt_updates TYPE TABLE FOR UPDATE zcs03i_invoice.
    LOOP AT lt_invoices INTO DATA(ls_invoice).
      IF ls_invoice-PaidAt IS NOT INITIAL.
        APPEND VALUE #(
          %tky = ls_invoice-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-information
            text = 'Der Zahlungseingang wurde bereits erfasst.' )
        ) TO reported-Invoice.
        CONTINUE.
      ENDIF.

      APPEND VALUE #( %tky = ls_invoice-%tky
                      PaidAt = lv_paid_at
                      PaidBy = lv_paid_by ) TO lt_updates.
    ENDLOOP.

    IF lt_updates IS NOT INITIAL.
      MODIFY ENTITIES OF zcs03i_invoice IN LOCAL MODE
        ENTITY Invoice
          UPDATE FIELDS ( PaidAt PaidBy ) WITH lt_updates
          FAILED DATA(ls_update_failed)
          REPORTED DATA(ls_update_reported).

      APPEND LINES OF ls_update_failed-Invoice TO failed-Invoice.
      APPEND LINES OF ls_update_reported-Invoice TO reported-Invoice.
    ENDIF.

    LOOP AT failed-Invoice ASSIGNING FIELD-SYMBOL(<failed_invoice>).
      <failed_invoice>-%action-recordPayment = if_abap_behv=>mk-on.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


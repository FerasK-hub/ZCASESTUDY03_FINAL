CLASS lhc_portalinvoice DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS read FOR READ
      IMPORTING keys FOR READ PortalInvoice RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK PortalInvoice.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR PortalInvoice RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR PortalInvoice RESULT result.
    METHODS payInvoice FOR MODIFY
      IMPORTING keys FOR ACTION PortalInvoice~payInvoice.

    METHODS read_payment_status
      IMPORTING iv_customerid TYPE zcs03i_prt_invoice-customerid
                iv_orderid    TYPE zcs03i_prt_invoice-orderid
      RETURNING VALUE(rv_status) TYPE zcs03i_prt_invoice-PaymentStatus.
ENDCLASS.

CLASS lhc_portalinvoice IMPLEMENTATION.
  METHOD read_payment_status.
    SELECT SINGLE FROM zcs03i_prt_invoice
      FIELDS PaymentStatus
      WHERE Customerid = @iv_customerid AND Orderid = @iv_orderid
      INTO @rv_status.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(ls_key).
      SELECT SINGLE FROM zcs03i_prt_invoice
        FIELDS *
        WHERE Customerid = @ls_key-Customerid AND Orderid = @ls_key-Orderid
        INTO @DATA(ls_invoice).
      IF sy-subrc = 0.
        APPEND CORRESPONDING #( ls_invoice ) TO result.
      ELSE.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalInvoice.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
    LOOP AT keys INTO DATA(ls_key).
      IF read_payment_status( iv_customerid = ls_key-Customerid
                              iv_orderid    = ls_key-Orderid ) IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalInvoice.
        CONTINUE.
      ENDIF.

      SET LOCKS OF zcs03i_invoice
        ENTITY Invoice
        FROM VALUE #( ( Customerid = ls_key-Customerid Orderid = ls_key-Orderid ) )
        FAILED DATA(ls_lock_failed).

      IF ls_lock_failed IS NOT INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %fail-cause = if_abap_behv=>cause-locked )
          TO failed-PortalInvoice.
        APPEND VALUE #(
          Customerid = ls_key-Customerid Orderid = ls_key-Orderid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Die Rechnung wird gerade bearbeitet. Bitte erneut versuchen.' ) )
          TO reported-PortalInvoice.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
    IF requested_authorizations-%action-payInvoice <> if_abap_behv=>mk-on.
      RETURN.
    ENDIF.

    LOOP AT keys INTO DATA(ls_key).
      DATA(lv_status) = read_payment_status( iv_customerid = ls_key-Customerid
                                              iv_orderid = ls_key-Orderid ).
      APPEND VALUE #(
        Customerid = ls_key-Customerid Orderid = ls_key-Orderid
        %action-payInvoice = COND #(
          WHEN lv_status IS INITIAL THEN if_abap_behv=>auth-unauthorized
          ELSE if_abap_behv=>auth-allowed ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    IF requested_features-%action-payInvoice <> if_abap_behv=>mk-on.
      RETURN.
    ENDIF.

    LOOP AT keys INTO DATA(ls_key).
      DATA(lv_status) = read_payment_status( iv_customerid = ls_key-Customerid
                                              iv_orderid = ls_key-Orderid ).
      APPEND VALUE #(
        Customerid = ls_key-Customerid Orderid = ls_key-Orderid
        %action-payInvoice = COND #(
          WHEN lv_status IS INITIAL OR lv_status = 'Bezahlt' THEN if_abap_behv=>fc-o-disabled
          ELSE if_abap_behv=>fc-o-enabled ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD payInvoice.
    LOOP AT keys INTO DATA(ls_key).
      DATA(lv_status) = read_payment_status( iv_customerid = ls_key-Customerid
                                              iv_orderid = ls_key-Orderid ).
      IF lv_status IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %action-payInvoice = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalInvoice.
        CONTINUE.
      ENDIF.

      IF ls_key-%param-ConfirmTransfer <> abap_true.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %action-payInvoice = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-PortalInvoice.
        APPEND VALUE #(
          Customerid = ls_key-Customerid Orderid = ls_key-Orderid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Bitte die simulierte Überweisung bestätigen.' ) )
          TO reported-PortalInvoice.
        CONTINUE.
      ENDIF.

      MODIFY ENTITIES OF zcs03i_invoice
        ENTITY Invoice EXECUTE simulatePortalTransfer
        FROM VALUE #( ( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %param-ConfirmTransfer = ls_key-%param-ConfirmTransfer ) )
        FAILED DATA(ls_transfer_failed)
        REPORTED DATA(ls_transfer_reported).

      LOOP AT ls_transfer_reported-Invoice INTO DATA(ls_message).
        CHECK ls_message-%msg IS BOUND.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %msg = ls_message-%msg ) TO reported-PortalInvoice.
      ENDLOOP.

      IF ls_transfer_failed IS NOT INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %action-payInvoice = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-PortalInvoice.
        CONTINUE.
      ENDIF.

      APPEND VALUE #(
        Customerid = ls_key-Customerid Orderid = ls_key-Orderid
        %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-success
          text = 'Überweisung simuliert. Die Rechnung ist jetzt bezahlt.' ) )
        TO reported-PortalInvoice.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


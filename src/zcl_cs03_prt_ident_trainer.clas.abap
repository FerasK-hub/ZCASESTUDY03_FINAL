CLASS zcl_cs03_prt_ident_trainer DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_prt_ident_trainer IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    CONSTANTS lc_sap_user TYPE zcs03_prt_ident-sap_user VALUE 'CB9980000026'.
    CONSTANTS lc_customerid TYPE zcs03_prt_ident-customerid VALUE '000424'.

    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid
      WHERE Customerid = @lc_customerid
      INTO @DATA(lv_visible_customer).
    IF sy-subrc <> 0.
      out->write( 'Kunde nicht vorhanden oder keine Leseberechtigung.' ).
      RETURN.
    ENDIF.

    DATA(ls_identity) = VALUE zcs03_prt_ident(
      client     = sy-mandt
      sap_user   = lc_sap_user
      customerid = lc_customerid ).

    INSERT zcs03_prt_ident FROM @ls_identity.
    IF sy-subrc = 0.
      COMMIT WORK.
      out->write( |{ lc_sap_user } -> Kunde { lc_customerid } zugeordnet.| ).
    ELSE.
      ROLLBACK WORK.
      SELECT SINGLE FROM zcs03_prt_ident
        FIELDS customerid
        WHERE sap_user = @lc_sap_user
        INTO @DATA(lv_existing_customer).
      IF sy-subrc <> 0 OR lv_existing_customer <> lc_customerid.
        out->write( |Zuordnung konnte nicht angelegt werden. Vorhandener Kunde: { lv_existing_customer }| ).
        RETURN.
      ENDIF.
      out->write( |{ lc_sap_user } -> Kunde { lc_customerid } bereits zugeordnet.| ).
    ENDIF.

    SELECT SINGLE FROM zcs03_portal_usr
      FIELDS customerid
      WHERE customerid = @lc_customerid AND active = @abap_true
      INTO @DATA(lv_portal_customer).
    IF sy-subrc = 0.
      out->write( 'Portal-Konto ist aktiv.' ).
    ELSE.
      out->write( 'Bitte das Portal-Passwort fuer Kunde 000424 in der Customer App setzen.' ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.


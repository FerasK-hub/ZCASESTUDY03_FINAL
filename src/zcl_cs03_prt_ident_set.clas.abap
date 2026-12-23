CLASS zcl_cs03_prt_ident_set DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_prt_ident_set IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    " Feste Zuordnung fuer den eigenen SAP-Trainingsbenutzer.
    CONSTANTS lc_customerid TYPE zcs03_prt_ident-customerid VALUE '000423'.

    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid
      WHERE Customerid = @lc_customerid
      INTO @DATA(lv_visible_customer).

    IF sy-subrc <> 0.
      out->write( 'Kunde nicht vorhanden oder keine Leseberechtigung.' ).
      RETURN.
    ENDIF.

    SELECT SINGLE FROM zcs03_portal_usr
      FIELDS customerid
      WHERE customerid = @lc_customerid AND active = @abap_true
      INTO @DATA(lv_portal_customer).

    IF sy-subrc <> 0.
      out->write( 'Kein aktives Portal-Konto vorhanden.' ).
      RETURN.
    ENDIF.

    DATA(ls_identity) = VALUE zcs03_prt_ident(
      client = sy-mandt
      sap_user = sy-uname
      customerid = lc_customerid ).

    INSERT zcs03_prt_ident FROM @ls_identity.

    IF sy-subrc = 0.
      COMMIT WORK.
      out->write( |{ sy-uname } -> Kunde { lc_customerid } zugeordnet.| ).
    ELSE.
      ROLLBACK WORK.
      out->write( 'Für den SAP-Benutzer existiert bereits eine Zuordnung.' ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.


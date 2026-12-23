CLASS zcl_cs03_portal_auth DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CLASS-METHODS create_account
      IMPORTING iv_customerid TYPE zcs03_portal_usr-customerid
                iv_password   TYPE string
      RETURNING VALUE(rv_created) TYPE abap_bool
      RAISING cx_abap_message_digest cx_uuid_error.

    TYPES: BEGIN OF ty_verified_login,
             customerid TYPE zcs03_portal_usr-customerid,
             password_salt TYPE zcs03_portal_usr-password_salt,
           END OF ty_verified_login.

    CLASS-METHODS prepare_password
      IMPORTING iv_customerid TYPE zcs03_portal_usr-customerid
                iv_password   TYPE string
      RETURNING VALUE(rs_user) TYPE zcs03_portal_usr
      RAISING cx_abap_message_digest cx_uuid_error.

    CLASS-METHODS persist_prepared_password
      IMPORTING is_user TYPE zcs03_portal_usr
      RETURNING VALUE(rv_saved) TYPE abap_bool.

    CLASS-METHODS verify_credentials
      IMPORTING iv_username TYPE string
                iv_password TYPE string
      RETURNING VALUE(rs_login) TYPE ty_verified_login
      RAISING cx_abap_message_digest.

    CLASS-METHODS authenticate
      IMPORTING iv_username TYPE string
                iv_password TYPE string
      RETURNING VALUE(rv_customerid) TYPE zcs03_portal_usr-customerid
      RAISING cx_abap_message_digest.

  PRIVATE SECTION.
    CONSTANTS c_iterations TYPE i VALUE 600000.

    CLASS-METHODS derive_hash
      IMPORTING iv_password   TYPE string
                iv_salt       TYPE xstring
                iv_iterations TYPE i
      RETURNING VALUE(rv_hash) TYPE xstring
      RAISING cx_abap_message_digest.

ENDCLASS.


CLASS zcl_cs03_portal_auth IMPLEMENTATION.

  METHOD derive_hash.
    " PBKDF2-HMAC-SHA256, 32 Bytes (ein Block).
    CONSTANTS lc_block TYPE x LENGTH 4 VALUE '00000001'.
    DATA lv_message TYPE xstring.
    DATA lv_next TYPE xstring.

    DATA(lv_key) = cl_abap_hmac=>string_to_xstring( iv_password ).

    CONCATENATE iv_salt lc_block INTO lv_message IN BYTE MODE.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING if_algorithm   = 'SHA256'
                if_key         = lv_key
                if_data        = lv_message
      IMPORTING ef_hmacxstring = DATA(lv_u) ).

    rv_hash = lv_u.
    DATA(lv_rounds) = iv_iterations - 1.

    DO lv_rounds TIMES.
      cl_abap_hmac=>calculate_hmac_for_raw(
        EXPORTING if_algorithm   = 'SHA256'
                  if_key         = lv_key
                  if_data        = lv_u
        IMPORTING ef_hmacxstring = lv_next ).

      lv_u = lv_next.
      rv_hash = rv_hash BIT-XOR lv_u.
    ENDDO.
  ENDMETHOD.


  METHOD prepare_password.
    IF iv_customerid IS INITIAL
       OR strlen( iv_password ) < 12
       OR strlen( iv_password ) > 128.
      RETURN.
    ENDIF.

    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid
      WHERE Customerid = @iv_customerid
      INTO @DATA(lv_visible_customer).

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    " Bereits vorhandene Konto- und Erstellungsdaten beibehalten.
    SELECT SINGLE FROM zcs03_portal_usr
      FIELDS *
      WHERE customerid = @iv_customerid
      INTO @rs_user.

    IF sy-subrc <> 0.
      rs_user-client     = sy-mandt.
      rs_user-customerid = iv_customerid.
      rs_user-active     = abap_true.
      rs_user-created_by = sy-uname.
      GET TIME STAMP FIELD rs_user-created_at.
    ENDIF.

    rs_user-password_salt = cl_system_uuid=>create_uuid_x16_static( ).
    rs_user-iterations = c_iterations.
    rs_user-password_hash = derive_hash(
      iv_password   = iv_password
      iv_salt       = CONV xstring( rs_user-password_salt )
      iv_iterations = rs_user-iterations ).
  ENDMETHOD.


  METHOD create_account.
    SELECT SINGLE FROM zcs03_portal_usr
      FIELDS customerid
      WHERE customerid = @iv_customerid
      INTO @DATA(lv_existing).

    IF sy-subrc = 0.
      RETURN.
    ENDIF.

    DATA(ls_user) = prepare_password(
      iv_customerid = iv_customerid
      iv_password   = iv_password ).

    IF ls_user-customerid IS INITIAL.
      RETURN.
    ENDIF.

    INSERT zcs03_portal_usr FROM @ls_user.
    rv_created = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.


  METHOD persist_prepared_password.
    " Nur in der Save-Phase aufrufen. Kein COMMIT WORK.
    IF is_user-customerid IS INITIAL OR is_user-password_salt IS INITIAL
       OR is_user-password_hash IS INITIAL OR is_user-iterations <> c_iterations.
      RETURN.
    ENDIF.

    " Neues Konto anlegen oder am bestehenden nur das Passwort aendern.
    INSERT zcs03_portal_usr FROM @is_user.

    IF sy-subrc <> 0.
      UPDATE zcs03_portal_usr
        SET password_salt = @is_user-password_salt,
            password_hash = @is_user-password_hash,
            iterations    = @is_user-iterations
        WHERE customerid = @is_user-customerid.

      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDIF.

    DELETE FROM zcs03_port_sess
      WHERE customerid = @is_user-customerid.

    rv_saved = abap_true.
  ENDMETHOD.


  METHOD authenticate.
    DATA(ls_login) = verify_credentials(
      iv_username = iv_username
      iv_password = iv_password ).
    rv_customerid = ls_login-customerid.
  ENDMETHOD.


  METHOD verify_credentials.
    IF strlen( iv_username ) <> 6
       OR iv_username CN '0123456789'
       OR strlen( iv_password ) < 12
       OR strlen( iv_password ) > 128.
      RETURN.
    ENDIF.

    DATA lv_customerid TYPE zcs03_portal_usr-customerid.
    lv_customerid = iv_username.

    IF lv_customerid IS INITIAL.
      RETURN.
    ENDIF.

    SELECT SINGLE FROM zcs03_portal_usr
      FIELDS password_salt, password_hash, iterations, active
      WHERE customerid = @lv_customerid
      INTO @DATA(ls_user).

    IF sy-subrc <> 0 OR ls_user-active <> abap_true
       OR ls_user-iterations <> c_iterations.
      RETURN.
    ENDIF.

    DATA(lv_hash) = derive_hash(
      iv_password   = iv_password
      iv_salt       = CONV xstring( ls_user-password_salt )
      iv_iterations = ls_user-iterations ).

    IF cl_abap_hmac=>is_equal(
         if_hmaca = lv_hash
         if_hmacb = CONV xstring( ls_user-password_hash ) ) = abap_false.
      RETURN.
    ENDIF.

    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid
      WHERE Customerid = @lv_customerid
      INTO @DATA(lv_visible_customer).

    IF sy-subrc = 0.
      rs_login-customerid = lv_customerid.
      rs_login-password_salt = ls_user-password_salt.
    ENDIF.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    " Nur fuer einen selbst angelegten Testkunden ausfuellen.
    " Bei der ersten Ausfuehrung abap_true, danach abap_false.
    CONSTANTS lc_create     TYPE abap_bool VALUE abap_false.
    CONSTANTS lc_customerid TYPE zcs03_portal_usr-customerid VALUE '000000'.
    CONSTANTS lc_password   TYPE string VALUE ``.

    TRY.
        " Bekannter PBKDF2-SHA256-Testvektor.
        CONSTANTS lc_test_salt TYPE x LENGTH 4 VALUE '73616C74'.
        DATA(lv_test_hash) = derive_hash(
          iv_password   = `password`
          iv_salt       = CONV xstring( lc_test_salt )
          iv_iterations = 2 ).
        DATA lv_expected TYPE x LENGTH 32
          VALUE 'AE4D0C95AF6B46D32D0ADFF928F06DD02A303F8EF3C251DFD6E2D85A95474C43'.

        IF lv_test_hash <> CONV xstring( lv_expected ).
          out->write( 'PBKDF2-Selbsttest fehlgeschlagen.' ).
          RETURN.
        ENDIF.

        out->write( 'PBKDF2-Selbsttest: OK' ).

        IF lc_customerid IS INITIAL OR lc_password IS INITIAL.
          out->write( 'Fuer den Kontotest eine eigene Testkundennummer und ein Testpasswort eintragen.' ).
          RETURN.
        ENDIF.

        IF lc_create = abap_true.
          IF create_account(
               iv_customerid = lc_customerid
               iv_password   = lc_password ) = abap_true.
            COMMIT WORK.
            out->write( |Testkonto { lc_customerid } erfolgreich angelegt.| ).
          ELSE.
            ROLLBACK WORK.
            out->write( 'Anlegen fehlgeschlagen. Kundennummer, Berechtigung, Passwortlaenge und vorhandenes Konto pruefen.' ).
          ENDIF.
        ELSE.
          DATA(lv_customerid) = authenticate(
            iv_username = CONV string( lc_customerid )
            iv_password = lc_password ).

          IF lv_customerid IS NOT INITIAL.
            out->write( |Login erfolgreich. Kunde { lv_customerid }.| ).
          ELSE.
            out->write( 'Login fehlgeschlagen.' ).
          ENDIF.
        ENDIF.
      CATCH cx_root.
        ROLLBACK WORK.
        out->write( 'Technischer Fehler bei der Anmeldung oder Kontoanlage.' ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.


CLASS zcl_cs03_portal_http DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_service_extension.

  PRIVATE SECTION.
    CONSTANTS c_cookie TYPE string VALUE '__Secure-CS03Portal'.
    CONSTANTS c_cookie_path TYPE string VALUE '/sap/bc/http/sap/ZS03_PORTAL'.
    CONSTANTS c_lifetime TYPE i VALUE 1800.
    " Secure (1) und HttpOnly (16) fuer SET_COOKIE.
    CONSTANTS c_cookie_secure TYPE i VALUE 17.

    CLASS-METHODS hash_token
      IMPORTING iv_token       TYPE string
      RETURNING VALUE(rv_hash) TYPE zcs03_port_sess-session_hash
      RAISING   cx_abap_message_digest.

    CLASS-METHODS read_session
      IMPORTING io_request     TYPE REF TO if_web_http_request
      RETURNING VALUE(rv_hash) TYPE zcs03_port_sess-session_hash
      RAISING   cx_abap_message_digest.

    CLASS-METHODS session_customer
      IMPORTING iv_hash              TYPE zcs03_port_sess-session_hash
      RETURNING VALUE(rv_customerid) TYPE zcs03_port_sess-customerid.

    CLASS-METHODS can_open_fiori
      IMPORTING iv_customerid     TYPE zcs03_port_sess-customerid
      RETURNING VALUE(rv_allowed) TYPE abap_bool.

    CLASS-METHODS fiori_url
      IMPORTING iv_customerid TYPE zcs03_port_sess-customerid
      RETURNING VALUE(rv_url) TYPE string.

    CLASS-METHODS allow_attempt
      RETURNING VALUE(rv_allowed) TYPE abap_bool.

    CLASS-METHODS login
      IMPORTING io_request  TYPE REF TO if_web_http_request
                io_response TYPE REF TO if_web_http_response
                iv_old_hash TYPE zcs03_port_sess-session_hash
      RAISING   cx_web_message_error cx_abap_message_digest cx_uuid_error.

    CLASS-METHODS logout
      IMPORTING io_response TYPE REF TO if_web_http_response
                iv_hash     TYPE zcs03_port_sess-session_hash
      RAISING   cx_web_message_error.

    CLASS-METHODS page
      IMPORTING iv_customerid  TYPE zcs03_port_sess-customerid
                iv_logout      TYPE abap_bool DEFAULT abap_false
                iv_auto_logout TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_html) TYPE string.
ENDCLASS.


CLASS zcl_cs03_portal_http IMPLEMENTATION.

  METHOD hash_token.
    cl_abap_message_digest=>calculate_hash_for_char(
      EXPORTING if_algorithm   = 'SHA256'
                if_data        = iv_token
      IMPORTING ef_hashxstring = DATA(lv_hash) ).
    rv_hash = lv_hash.
  ENDMETHOD.


  METHOD read_session.
    TRY.
        DATA(ls_cookie) = io_request->get_cookie( i_name = c_cookie ).
      CATCH cx_web_message_error.
        RETURN.
    ENDTRY.

    IF strlen( ls_cookie-value ) = 96
       AND ls_cookie-value CO '0123456789ABCDEFabcdef'.
      rv_hash = hash_token( ls_cookie-value ).
    ENDIF.
  ENDMETHOD.


  METHOD session_customer.
    IF iv_hash IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lv_now) = utclong_current( ).

    SELECT SINGLE FROM zcs03_port_sess
      FIELDS customerid, password_salt
      WHERE session_hash = @iv_hash
        AND sap_user = @sy-uname
        AND expires_at > @lv_now
      INTO @DATA(ls_session).

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    DATA(lv_customerid) = ls_session-customerid.

    " Konto muss weiterhin aktiv sein.
    SELECT SINGLE FROM zcs03_portal_usr
      FIELDS customerid
      WHERE customerid = @lv_customerid
        AND active = @abap_true
        AND password_salt = @ls_session-password_salt
      INTO @DATA(lv_active).

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    " Bestehende CDS-Leseberechtigung bei jedem Zugriff pruefen.
    SELECT SINGLE FROM zcs03r_customers
      FIELDS Customerid
      WHERE Customerid = @lv_customerid
      INTO @DATA(lv_visible_customer).

    IF sy-subrc = 0.
      rv_customerid = lv_customerid.
    ENDIF.
  ENDMETHOD.


  METHOD can_open_fiori.
    IF iv_customerid IS INITIAL.
      RETURN.
    ENDIF.

    " Die Portal-View filtert bereits nach dem aktuellen SAP-Benutzer
    " und prueft, ob das Portal-Konto aktiv ist.
    SELECT SINGLE FROM zcs03r_prt_customer
      FIELDS Customerid
      WHERE Customerid = @iv_customerid
      INTO @DATA(lv_mapped_customer).

    rv_allowed = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.


  METHOD fiori_url.
    " Stabile ADT-Preview ohne temporaeren App-State.
    rv_url =
      `/sap/bc/adt/businessservices/odatav4/feap/C%C2%87u%C2%84C%C2%83%C2%84%C2%89C%C2%83xu%C2%88uHC%C2%87u` &&
      `%C2%84C%C2%8E%C2%89%7Dsw%C2%87DG%C2%86s%C2%84%C2%86%C2%88sw%C2%89%C2%87%C2%88%C2%83%C2%81y%C2%86s%C2` &&
      `%83HC%C2%87%C2%86%C2%8AxC%C2%87u%C2%84C%C2%8E%C2%89%7Dsw%C2%87DG%C2%86s%C2%84%C2%86%C2%88sw%C2%89%C2` &&
      `%87%C2%88%C2%83%C2%81y%C2%86s%C2%83HCDDDEC77nWsWgDGfsdfhsWighcaYf77sc%C2%86xy%C2%86%C2%8777nWsWgDGfs` &&
      `dfhscfXYf77ni%5DsWgDGfsdfhsWighcaYfscH77DDDE77ni%5DsWgDGfsdfhsWighcaYfscH/flp.html?sap-ui-xx-viewCac` &&
      `he=false&sap-ui-language=DE&sap-client=100#app-preview&/` &&
      |ZC_CS03R_PRT_CUSTOMER('{ iv_customerid }')|.
  ENDMETHOD.


  METHOD allow_attempt.
    " Pro SAP-Benutzer maximal fuenf Anmeldeversuche je Minute.
    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).
    DATA(lv_time) = cl_abap_context_info=>get_system_time( ).
    DATA lv_minute TYPE zcs03_port_try-minute_slot.
    lv_minute = lv_time+0(4).

    DELETE FROM zcs03_port_try
      WHERE sap_user = @sy-uname AND attempt_date < @lv_date.

    UPDATE zcs03_port_try SET attempts = attempts + 1
      WHERE sap_user = @sy-uname
        AND attempt_date = @lv_date
        AND minute_slot = @lv_minute
        AND attempts < 5.

    IF sy-subrc = 0.
      rv_allowed = abap_true.
    ELSE.
      DATA(ls_try) = VALUE zcs03_port_try(
        client       = sy-mandt
        sap_user     = sy-uname
        attempt_date = lv_date
        minute_slot  = lv_minute
        attempts     = 1 ).

      INSERT zcs03_port_try FROM @ls_try.
      rv_allowed = xsdbool( sy-subrc = 0 ).
    ENDIF.

    COMMIT WORK.
  ENDMETHOD.


  METHOD login.
    DATA(lv_nonce) = io_request->get_form_field( 'nonce' ).

    IF strlen( lv_nonce ) <> 64
       OR lv_nonce CN '0123456789ABCDEFabcdef'.
      io_response->set_status( i_code = 400 ).
      io_response->set_text( 'Ungültige Anfrage. Bitte Seite neu laden.' ).
      RETURN.
    ENDIF.

    IF allow_attempt( ) = abap_false.
      io_response->set_status( i_code = 429 ).
      io_response->set_text( 'Zu viele Anmeldeversuche. Bitte kurz warten.' ).
      RETURN.
    ENDIF.

    DATA(ls_login) = zcl_cs03_portal_auth=>verify_credentials(
      iv_username = io_request->get_form_field( 'username' )
      iv_password = io_request->get_form_field( 'password' ) ).
    DATA(lv_customerid) = ls_login-customerid.

    IF lv_customerid IS INITIAL.
      io_response->set_status( i_code = 400 ).
      io_response->set_text( 'Kundennummer oder Passwort ist ungültig.' ).
      RETURN.
    ENDIF.

    IF can_open_fiori( lv_customerid ) = abap_false.
      io_response->set_status( i_code = 403 ).
      io_response->set_text( 'Für dieses Kundenkonto besteht keine Fiori-Zuordnung zum SAP-Benutzer.' ).
      RETURN.
    ENDIF.

    " Browser liefert 256 Bit Zufall aus Web Crypto.
    " Der Server fuegt eine neue UUID hinzu und speichert nur den Hash.
    DATA(lv_uuid) = cl_system_uuid=>create_uuid_c32_static( ).
    DATA(lv_token) = lv_nonce && lv_uuid.
    DATA(lv_now) = utclong_current( ).

    DATA(ls_session) = VALUE zcs03_port_sess(
      client       = sy-mandt
      session_hash = hash_token( lv_token )
      customerid    = lv_customerid
      password_salt = ls_login-password_salt
      sap_user      = sy-uname
      expires_at   = utclong_add( val = lv_now seconds = c_lifetime ) ).

    DELETE FROM zcs03_port_sess
      WHERE sap_user = @sy-uname AND expires_at <= @lv_now.

    IF iv_old_hash IS NOT INITIAL.
      DELETE FROM zcs03_port_sess
        WHERE sap_user = @sy-uname AND session_hash = @iv_old_hash.
    ENDIF.

    INSERT zcs03_port_sess FROM @ls_session.

    IF sy-subrc <> 0.
      ROLLBACK WORK.
      io_response->set_status( i_code = 500 ).
      io_response->set_text( 'Anmeldung konnte nicht abgeschlossen werden.' ).
      RETURN.
    ENDIF.

    COMMIT WORK.

    io_response->set_cookie(
      i_name   = c_cookie
      i_value  = lv_token
      i_path   = c_cookie_path
      i_secure = c_cookie_secure ).
    io_response->set_status( i_code = 200 ).
    io_response->set_text( 'Anmeldung erfolgreich.' ).
  ENDMETHOD.


  METHOD logout.
    IF iv_hash IS NOT INITIAL.
      DELETE FROM zcs03_port_sess
        WHERE sap_user = @sy-uname AND session_hash = @iv_hash.
      COMMIT WORK.
    ENDIF.

    io_response->set_cookie(
      i_name    = c_cookie
      i_value   = ''
      i_path    = c_cookie_path
      i_expires = 'Thu, 01 Jan 1970 00:00:00 GMT'
      i_secure  = c_cookie_secure ).
    io_response->set_status( i_code = 200 ).
    io_response->set_text( 'Abgemeldet.' ).
  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.
    TRY.
        response->set_header_field( i_name = 'Cache-Control' i_value = 'no-store' ).
        response->set_header_field( i_name = 'X-Content-Type-Options' i_value = 'nosniff' ).
        response->set_header_field( i_name = 'Referrer-Policy' i_value = 'no-referrer' ).
        response->set_header_field( i_name = 'X-Frame-Options' i_value = 'DENY' ).
        response->set_header_field(
          i_name = 'Content-Security-Policy'
          i_value = `default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'` ).

        DATA(lv_hash) = read_session( request ).

        CASE request->get_method( ).
          WHEN 'GET'.
            DATA(lv_customerid) = session_customer( lv_hash ).

            IF request->get_header_field( 'X-CS03-Portal-Check' ) = '1'.
              IF can_open_fiori( lv_customerid ) = abap_false.
                response->set_status( i_code = 403 ).
              ELSE.
                response->set_header_field(
                  i_name  = 'X-CS03-Portal-Target'
                  i_value = fiori_url( lv_customerid ) ).
                response->set_status( i_code = 204 ).
              ENDIF.
              RETURN.
            ENDIF.

            IF request->get_form_field( 'logout' ) = '1'.
              IF lv_hash IS INITIAL.
                response->set_status( i_code = 303 ).
                response->set_header_field(
                  i_name  = 'Location'
                  i_value = |{ c_cookie_path }?sap-client={ sy-mandt }| ).
                RETURN.
              ENDIF.

              " Nur eine Navigation aus demselben Ursprung startet automatisch
              " den POST zum Abmelden. Sonst erscheint ein Bestaetigungsbutton.
              DATA(lv_auto_logout) = xsdbool(
                request->get_header_field( 'Sec-Fetch-Site' ) = 'same-origin' ).

              response->set_header_field(
                i_name = 'Content-Type' i_value = 'text/html; charset=UTF-8' ).
              response->set_text( page(
                iv_customerid  = lv_customerid
                iv_logout      = abap_true
                iv_auto_logout = lv_auto_logout ) ).
              RETURN.
            ENDIF.

            response->set_header_field( i_name = 'Content-Type' i_value = 'text/html; charset=UTF-8' ).
            response->set_text( page( iv_customerid = lv_customerid ) ).

          WHEN 'POST'.
            response->set_header_field( i_name = 'Content-Type' i_value = 'text/plain; charset=UTF-8' ).

            " Das eigene JavaScript setzt den Header fuer Same-Origin-POST.
            IF request->get_header_field( 'X-CS03-Portal' ) <> '1'.
              response->set_status( i_code = 403 ).
              response->set_text( 'Anfrage nicht erlaubt.' ).
              RETURN.
            ENDIF.

            CASE request->get_form_field( 'action' ).
              WHEN 'login'.
                login( io_request  = request
                       io_response = response
                       iv_old_hash = lv_hash ).
              WHEN 'logout'.
                logout( io_response = response
                        iv_hash     = lv_hash ).
              WHEN OTHERS.
                response->set_status( i_code = 400 ).
                response->set_text( 'Unbekannte Aktion.' ).
            ENDCASE.

          WHEN OTHERS.
            response->set_status( i_code = 405 ).
            response->set_header_field( i_name = 'Allow' i_value = 'GET, POST' ).
        ENDCASE.

      CATCH cx_root.
        ROLLBACK WORK.
        TRY.
            response->set_status( i_code = 500 ).
            response->set_header_field( i_name = 'Content-Type' i_value = 'text/plain; charset=UTF-8' ).
            response->set_text( 'Technischer Fehler. Bitte versuchen Sie es erneut.' ).
          CATCH cx_web_message_error.
        ENDTRY.
    ENDTRY.
  ENDMETHOD.

  METHOD page.
    rv_html =
      `<!doctype html>` &&
      `<html lang="de">` &&
      `<head>` &&
      `<meta charset="UTF-8">` &&
      `<meta name="viewport" content="width=device-width, initial-scale=1">` &&
      `<title>Kundenportal | Team 03</title>` &&
      `<style>` &&
      `*{box-sizing:border-box}` &&
      `:root{color-scheme:light;--ink:#172b44;--muted:#54677a;--blue:#065bb3;--line:#dce4ec}` &&
      `body{margin:0;min-height:100vh;background:#f3f6fa;color:var(--ink);font:16px/1.5 system-ui,-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}` &&
      `header{height:74px;padding:0 clamp(20px,5vw,68px);display:flex;align-items:center;gap:12px;background:#fff;border-bottom:1px solid var(--line)}` &&
      `.brand{background:var(--blue);color:#fff;font-size:13px;font-weight:800;letter-spacing:.07em;padding:8px 11px;border-radius:8px}` &&
      `header strong{font-size:17px}` &&
      `main{width:min(920px,calc(100% - 40px));margin:clamp(34px,10vh,115px) auto}` &&
      `.shell{display:grid;grid-template-columns:1fr 1.15fr;border-radius:20px;overflow:hidden;background:#fff;box-shadow:0 12px 50px #122d4a0f;border:1px solid var(--line)}` &&
      `.intro{display:flex;flex-direction:column;justify-content:center;min-height:420px;padding:44px;background:linear-gradient(145deg,#103c6b,#125fa9);color:white}` &&
      `.intro h1{font-size:clamp(30px,4vw,43px);line-height:1.15;margin:0 0 16px;letter-spacing:-.03em}` &&
      `.intro p{color:#e0edff;margin:0;font-size:16px}` &&
      `.content{padding:42px}` &&
      `h2{font-size:25px;margin:0 0 6px;letter-spacing:-.02em}` &&
      `.note{color:var(--muted);margin:0 0 28px}` &&
      `label{display:block;font-weight:650;font-size:14px;margin:0 0 7px}` &&
      `.field{margin-bottom:20px}` &&
      `input{font:inherit;width:100%;height:50px;border:1px solid #aebccd;border-radius:9px;padding:10px 13px;color:var(--ink);background:white}` &&
      `input:focus{outline:2px solid #0868c9;outline-offset:2px}` &&
      `.password{position:relative}` &&
      `.password input{padding-right:105px}` &&
      `.toggle{position:absolute;right:9px;top:7px;height:36px;border:0;background:white;color:var(--blue);font:600 13px system-ui;cursor:pointer}` &&
      `.primary{border:0;border-radius:9px;height:50px;padding:0 20px;width:100%;background:var(--blue);color:white;font:650 16px system-ui;cursor:pointer}` &&
      `.primary:hover{background:#084b91}` &&
      `.primary:disabled{opacity:.6;cursor:wait}` &&
      `.primary:focus-visible,.toggle:focus-visible{outline:2px solid #0868c9;outline-offset:3px}` &&
      `.message{margin:16px 0 0;color:#a81825;font-size:14px;min-height:21px}` &&
      `.account{max-width:560px;margin:0 auto;padding:36px;background:white;border:1px solid var(--line);border-radius:16px;box-shadow:0 12px 40px #122d4a0f}` &&
      `.portal-link{display:block;text-align:center;padding:12px 16px;margin-bottom:12px;border:1px solid #065bb3;border-radius:9px;color:#065bb3;font-weight:650;text-decoration:none}` &&
      `.success{display:inline-block;color:#17663c;background:#e6f4ea;padding:5px 12px;border-radius:6px;font-size:14px;margin-bottom:16px}` &&
      `.detail{display:flex;justify-content:space-between;align-items:center;padding:17px 0;margin:20px 0;border-top:1px solid var(--line);border-bottom:1px solid var(--line)}` &&
      `@media(max-width:720px){.shell{grid-template-columns:1fr}.intro{min-height:0;padding:30px}.content{padding:28px}.account{padding:25px}main{margin:26px auto}.intro h1{font-size:32px}}` &&
      `</style>` &&
      `</head>` &&
      `<body>` &&
      `<header><span class="brand">03</span><strong>Kundenportal</strong></header>` &&
      `<main>`.

    IF iv_logout = abap_true.
      DATA(lv_auto_logout) = COND string(
        WHEN iv_auto_logout = abap_true THEN 'true' ELSE 'false' ).

      rv_html = rv_html &&
        `<section class="account"><h2>Abmelden</h2>` &&
        `<p class="note">Sie kehren zur Login-Maske des Kundenportals zurück.</p>` &&
        `<form id="portalForm" method="post" data-auto-logout="` &&
        lv_auto_logout && `">` &&
        `<input type="hidden" name="action" value="logout">` &&
        `<button class="primary" type="submit">Abmelden</button>` &&
        `<p id="message" class="message" role="alert"></p>` &&
        `</form></section>`.
    ELSEIF iv_customerid IS INITIAL.
      rv_html = rv_html &&
        `<section class="shell">` &&
        `<div class="intro"><h1>Willkommen im Kundenportal</h1><p>Ihr persönlicher Zugang zu Ihren Kunden- und Bestellinformationen.</p></div>` &&
        `<div class="content">` &&
        `<h2>Anmelden</h2><p class="note">Geben Sie Ihre Zugangsdaten ein.</p>` &&
        `<form id="portalForm" method="post">` &&
        `<input type="hidden" name="action" value="login">` &&
        `<div class="field"><label for="username">Kundennummer</label>` &&
        `<input id="username" name="username" inputmode="numeric" pattern="[0-9]{6}" maxlength="6" placeholder="z. B. 000423" autocomplete="username" required autofocus></div>` &&
        `<div class="field"><label for="password">Passwort</label>` &&
        `<div class="password"><input id="password" type="password" name="password" minlength="12" maxlength="128" autocomplete="current-password" required>` &&
        `<button id="toggle" type="button" class="toggle" aria-controls="password" aria-pressed="false">Anzeigen</button></div></div>` &&
        `<button class="primary" type="submit">Anmelden</button>` &&
        `<p id="message" class="message" role="alert"></p>` &&
        `</form>` &&
        `</div></section>`.
    ELSE.
      rv_html = rv_html &&
        `<section class="account">` &&
        `<span class="success">Erfolgreich angemeldet</span>` &&
        `<h2>Willkommen in Ihrem Kundenportal</h2>` &&
        `<div class="detail"><span>Kundennummer</span><strong>` &&
        CONV string( iv_customerid ) &&
        `</strong></div>`.

      IF can_open_fiori( iv_customerid ) = abap_true.
        DATA(lv_link) = fiori_url( iv_customerid ).
        REPLACE ALL OCCURRENCES OF '&' IN lv_link WITH '&amp;'.
        rv_html = rv_html &&
          `<a class="portal-link" href="` && lv_link &&
          `">Meine Kundenübersicht öffnen</a>`.
      ENDIF.

      rv_html = rv_html &&
        `<form id="portalForm" method="post">` &&
        `<input type="hidden" name="action" value="logout">` &&
        `<button class="primary" type="submit">Abmelden</button>` &&
        `<p id="message" class="message" role="alert"></p>` &&
        `</form>` &&
        `</section>`.
    ENDIF.

    rv_html = rv_html &&
      `</main>` &&
      `<script>` &&
      `const form = document.getElementById("portalForm");` &&
      `const message = document.getElementById("message");` &&
      `const toggle = document.getElementById("toggle");` &&
      `const password = document.getElementById("password");` &&
      `if (toggle) {` &&
      `  toggle.addEventListener("click", () => {` &&
      `    const visible = password.type === "password";` &&
      `    password.type = visible ? "text" : "password";` &&
      `    toggle.textContent = visible ? "Ausblenden" : "Anzeigen";` &&
      `    toggle.setAttribute("aria-pressed", String(visible));` &&
      `  });` &&
      `}` &&
      `form.addEventListener("submit", async (event) => {` &&
      `  event.preventDefault();` &&
      `  const button = form.querySelector("button[type=submit]");` &&
      `  message.textContent = "";` &&
      `  button.disabled = true;` &&
      `  try {` &&
      `    const data = new URLSearchParams(new FormData(form));` &&
      `    if (data.get("action") === "login") {` &&
      `      const bytes = crypto.getRandomValues(new Uint8Array(32));` &&
      `      data.set("nonce", Array.from(bytes, b => b.toString(16).padStart(2, "0")).join(""));` &&
      `    }` &&
      `    const result = await fetch(window.location.href, {` &&
      `      method: "POST",` &&
      `      credentials: "same-origin",` &&
      `      headers: {"X-CS03-Portal": "1", "Content-Type": "application/x-www-form-urlencoded"},` &&
      `      body: data` &&
      `    });` &&
      `    if (result.redirected) { window.location.reload(); return; }` &&
      `    if (result.ok) {` &&
      `      if (data.get("action") === "login") {` &&
      `        const check = await fetch(window.location.href, {` &&
      `          credentials: "same-origin", cache: "no-store",` &&
      `          headers: {"X-CS03-Portal-Check": "1"}` &&
      `        });` &&
      `        if (check.status !== 204) {` &&
      `          message.textContent = "Anmeldung bestätigt, aber Sitzung konnte nicht geladen werden.";` &&
      `          return;` &&
      `        }` &&
      `        const target = check.headers.get("X-CS03-Portal-Target");` &&
      `        if (target && target.startsWith("/sap/bc/adt/businessservices/odatav4/feap/")) {` &&
      `          window.location.assign(target);` &&
      `          return;` &&
      `        }` &&
      `        message.textContent = "Fiori-Zieladresse konnte nicht geladen werden.";` &&
      `        return;` &&
      `      }` &&
      `      const portal = new URL(window.location.href);` &&
      `      portal.searchParams.delete("logout");` &&
      `      window.location.replace(portal.href);` &&
      `      return;` &&
      `    }` &&
      `    const type = result.headers.get("Content-Type") || "";` &&
      `    message.textContent = type.includes("text/plain") ? await result.text() : "Anfrage konnte nicht verarbeitet werden.";` &&
      `  } catch (error) {` &&
      `    message.textContent = "Verbindung fehlgeschlagen. Bitte erneut versuchen.";` &&
      `  } finally {` &&
      `    if (password) { password.value = ""; }` &&
      `    button.disabled = false;` &&
      `  }` &&
      `});` &&
      `if (form.dataset.autoLogout === "true") { form.requestSubmit(); }` &&
      `</script>` &&
      `</body></html>`.
  ENDMETHOD.

ENDCLASS.


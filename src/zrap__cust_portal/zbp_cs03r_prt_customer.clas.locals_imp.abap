CLASS lhc_portalcustomer DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS read FOR READ
      IMPORTING keys FOR READ PortalCustomer RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK PortalCustomer.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR PortalCustomer RESULT result.
    METHODS GetDefaultsForEditProfile FOR READ
      IMPORTING keys FOR FUNCTION PortalCustomer~GetDefaultsForEditProfile RESULT result.
    METHODS editProfile FOR MODIFY
      IMPORTING keys FOR ACTION PortalCustomer~editProfile RESULT result.

    METHODS read_profile
      IMPORTING iv_customerid TYPE zcs03r_prt_customer-customerid
      RETURNING VALUE(rs_profile) TYPE zcs03r_prt_customer.
ENDCLASS.

CLASS lhc_portalcustomer IMPLEMENTATION.
  METHOD read_profile.
    " Die Portal-View prüft die SAP-Benutzerzuordnung und das aktive Konto.
    SELECT SINGLE FROM zcs03r_prt_customer
      FIELDS *
      WHERE Customerid = @iv_customerid
      INTO @rs_profile.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_profile) = read_profile( ls_key-Customerid ).
      IF ls_profile IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalCustomer.
        CONTINUE.
      ENDIF.

      APPEND CORRESPONDING #( ls_profile ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
    DATA ls_lock_failed TYPE RESPONSE FOR FAILED EARLY zcs03r_customers.

    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_profile) = read_profile( ls_key-Customerid ).
      IF ls_profile IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalCustomer.
        CONTINUE.
      ENDIF.

      SET LOCKS OF zcs03r_customers
        ENTITY zcs03r_customers
        FROM VALUE #( ( Customerid = ls_profile-Customerid ) )
        FAILED ls_lock_failed.

      IF ls_lock_failed IS NOT INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %fail-cause = if_abap_behv=>cause-locked )
          TO failed-PortalCustomer.
        APPEND VALUE #(
          Customerid = ls_key-Customerid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Die Kundendaten konnten gerade nicht zum Bearbeiten gesperrt werden.' ) )
          TO reported-PortalCustomer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
    IF requested_authorizations-%action-editProfile <> if_abap_behv=>mk-on.
      RETURN.
    ENDIF.

    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_profile) = read_profile( ls_key-Customerid ).
      APPEND VALUE #(
        Customerid = ls_key-Customerid
        %action-editProfile = COND #(
          WHEN ls_profile IS NOT INITIAL THEN if_abap_behv=>auth-allowed
          ELSE if_abap_behv=>auth-unauthorized ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD GetDefaultsForEditProfile.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_profile) = read_profile( ls_key-Customerid ).
      IF ls_profile IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalCustomer.
        CONTINUE.
      ENDIF.

      APPEND VALUE #( Customerid = ls_key-Customerid
                      %param = CORRESPONDING #( ls_profile ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD editProfile.
    DATA ls_update TYPE STRUCTURE FOR UPDATE zcs03r_customers.
    DATA ls_update_failed TYPE RESPONSE FOR FAILED EARLY zcs03r_customers.
    DATA ls_update_reported TYPE RESPONSE FOR REPORTED EARLY zcs03r_customers.

    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_profile) = read_profile( ls_key-Customerid ).
      IF ls_profile IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %action-editProfile = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalCustomer.
        CONTINUE.
      ENDIF.

      TRY.
          ls_update = VALUE #(
            Customerid = ls_profile-Customerid
            %is_draft  = if_abap_behv=>mk-off
            Company    = EXACT #( ls_key-%param-Company )
            Salutation = EXACT #( ls_key-%param-Salutation )
            FirstName  = EXACT #( ls_key-%param-FirstName )
            LastName   = EXACT #( ls_key-%param-LastName )
            Street     = EXACT #( ls_key-%param-Street )
            Postcode   = EXACT #( ls_key-%param-Postcode )
            Phone      = EXACT #( ls_key-%param-Phone )
            Email      = EXACT #( ls_key-%param-Email )
            Language   = EXACT #( ls_key-%param-Language )
            Currency   = EXACT #( ls_key-%param-Currency ) ).
        CATCH cx_sy_conversion_error.
          APPEND VALUE #( Customerid = ls_key-Customerid
                          %action-editProfile = if_abap_behv=>mk-on
                          %fail-cause = if_abap_behv=>cause-unspecific )
            TO failed-PortalCustomer.
          APPEND VALUE #(
            Customerid = ls_key-Customerid
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = 'Mindestens eine Eingabe ist zu lang oder hat ein ungültiges Format.' ) )
            TO reported-PortalCustomer.
          CONTINUE.
      ENDTRY.

      MODIFY ENTITIES OF zcs03r_customers
        ENTITY zcs03r_customers
        UPDATE FIELDS ( Company Salutation FirstName LastName Street Postcode
                        Phone Email Language Currency )
        WITH VALUE #( ( ls_update ) )
        FAILED ls_update_failed
        REPORTED ls_update_reported.

      LOOP AT ls_update_reported-zcs03r_customers INTO DATA(ls_message).
        CHECK ls_message-%msg IS BOUND.
        APPEND VALUE #( Customerid = ls_key-Customerid %msg = ls_message-%msg )
          TO reported-PortalCustomer.
      ENDLOOP.

      IF ls_update_failed IS NOT INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %action-editProfile = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-PortalCustomer.
        APPEND VALUE #(
          Customerid = ls_key-Customerid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Die Kundendaten konnten nicht gespeichert werden.' ) )
          TO reported-PortalCustomer.
        CONTINUE.
      ENDIF.

      READ ENTITIES OF zcs03r_customers
        ENTITY zcs03r_customers
        FIELDS ( Company Salutation FirstName LastName Street Postcode City Country
                 Phone Email Language Currency LocalLastChangedAt )
        WITH VALUE #( ( Customerid = ls_profile-Customerid
                        %is_draft = if_abap_behv=>mk-off ) )
        RESULT DATA(lt_updated).

      IF lt_updated IS NOT INITIAL.
        ls_profile = CORRESPONDING #( BASE ( ls_profile ) lt_updated[ 1 ] ).
      ENDIF.
      APPEND VALUE #( Customerid = ls_key-Customerid
                      %param = CORRESPONDING #( ls_profile ) ) TO result.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


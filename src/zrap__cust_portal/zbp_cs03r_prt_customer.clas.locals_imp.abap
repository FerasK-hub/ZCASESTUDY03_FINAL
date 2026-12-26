CLASS lhc_portalorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS lc_cancelled TYPE zcs03r_prt_order-status VALUE 'BS'.

    METHODS read FOR READ
      IMPORTING keys FOR READ PortalOrder RESULT result.
    METHODS read_customer FOR READ
      IMPORTING keys   FOR READ PortalOrder\_Customer FULL result_requested
      RESULT    result LINK association_links.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR PortalOrder RESULT result.
    METHODS cancelPortalOrder FOR MODIFY
      IMPORTING keys FOR ACTION PortalOrder~cancelPortalOrder.

    METHODS read_order
      IMPORTING iv_customerid   TYPE zcs03r_prt_order-customerid
                iv_orderid      TYPE zcs03r_prt_order-orderid
      RETURNING VALUE(rs_order) TYPE zcs03r_prt_order.
ENDCLASS.

CLASS lhc_portalorder IMPLEMENTATION.
  METHOD read_order.
    SELECT SINGLE FROM zcs03r_prt_order
      FIELDS *
      WHERE Customerid = @iv_customerid AND Orderid = @iv_orderid
      INTO @rs_order.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_order) = read_order( iv_customerid = ls_key-Customerid
                                   iv_orderid = ls_key-Orderid ).
      IF ls_order IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalOrder.
      ELSE.
        APPEND CORRESPONDING #( ls_order ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_customer.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_order) = read_order( iv_customerid = ls_key-Customerid
                                   iv_orderid = ls_key-Orderid ).
      IF ls_order IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalOrder.
        CONTINUE.
      ENDIF.

      SELECT SINGLE FROM zcs03r_prt_customer
        FIELDS *
        WHERE Customerid = @ls_order-Customerid
        INTO @DATA(ls_customer).
      IF sy-subrc <> 0.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalOrder.
        CONTINUE.
      ENDIF.

      APPEND VALUE #( source-Customerid = ls_order-Customerid
                      source-Orderid = ls_order-Orderid
                      target-Customerid = ls_customer-Customerid ) TO association_links.
      IF result_requested = abap_true.
        APPEND CORRESPONDING #( ls_customer ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    IF requested_features-%action-cancelPortalOrder <> if_abap_behv=>mk-on.
      RETURN.
    ENDIF.

    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_order) = read_order( iv_customerid = ls_key-Customerid
                                   iv_orderid = ls_key-Orderid ).
      IF ls_order IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalOrder.
        CONTINUE.
      ENDIF.

      APPEND VALUE #(
        Customerid = ls_order-Customerid Orderid = ls_order-Orderid
        %action-cancelPortalOrder = COND #(
          WHEN ls_order-Status = lc_cancelled THEN if_abap_behv=>fc-o-disabled
          ELSE if_abap_behv=>fc-o-enabled ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD cancelPortalOrder.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_order) = read_order( iv_customerid = ls_key-Customerid
                                   iv_orderid = ls_key-Orderid ).
      IF ls_order IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %action-cancelPortalOrder = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalOrder.
        CONTINUE.
      ENDIF.

      IF ls_order-Status = lc_cancelled.
        CONTINUE.
      ENDIF.

      MODIFY ENTITIES OF zcs03r_customers
        ENTITY zcs03r_custorders
        UPDATE FIELDS ( Status )
        WITH VALUE #( ( Customerid = ls_order-Customerid Orderid = ls_order-Orderid
                        %is_draft = if_abap_behv=>mk-off Status = lc_cancelled ) )
        FAILED DATA(ls_update_failed)
        REPORTED DATA(ls_update_reported).

      LOOP AT ls_update_reported-zcs03r_custorders INTO DATA(ls_message).
        CHECK ls_message-%msg IS BOUND.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %msg = ls_message-%msg ) TO reported-PortalOrder.
      ENDLOOP.

      IF ls_update_failed IS NOT INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Orderid = ls_key-Orderid
                        %action-cancelPortalOrder = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-PortalOrder.
        APPEND VALUE #(
          Customerid = ls_key-Customerid Orderid = ls_key-Orderid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Die Bestellung konnte nicht storniert werden.' ) )
          TO reported-PortalOrder.
        CONTINUE.
      ENDIF.

      APPEND VALUE #(
        Customerid = ls_key-Customerid Orderid = ls_key-Orderid
        %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-success
          text = 'Bestellung storniert.' ) ) TO reported-PortalOrder.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.





CLASS lcl_cs03_wishlist DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES tt_items TYPE SORTED TABLE OF zcs03r_prt_wish
      WITH UNIQUE KEY customerid itemid.

    CLASS-METHODS owns_customer
      IMPORTING iv_customerid   TYPE zcs03r_prt_customer-customerid
      RETURNING VALUE(rv_owned) TYPE abap_bool.
    CLASS-METHODS read_customer_for_item
      IMPORTING iv_customerid      TYPE zcs03r_prt_wish-customerid
      RETURNING VALUE(rs_customer) TYPE zcs03r_prt_customer.
    CLASS-METHODS read_items
      IMPORTING iv_customerid   TYPE zcs03r_prt_wish-customerid
      RETURNING VALUE(rt_items) TYPE tt_items.
    CLASS-METHODS stage
      IMPORTING is_item    TYPE zcs03r_prt_wish
                iv_deleted TYPE abap_bool DEFAULT abap_false.
    CLASS-METHODS save.
    CLASS-METHODS clear_buffer.

  PRIVATE SECTION.
    TYPES BEGIN OF ty_change.
    INCLUDE TYPE zcs03r_prt_wish.
    TYPES deleted TYPE abap_bool.
    TYPES END OF ty_change.

    CLASS-DATA gt_changes TYPE HASHED TABLE OF ty_change
      WITH UNIQUE KEY customerid itemid.
ENDCLASS.

CLASS lcl_cs03_wishlist IMPLEMENTATION.
  METHOD owns_customer.
    SELECT SINGLE FROM zcs03r_prt_customer
      FIELDS Customerid
      WHERE Customerid = @iv_customerid
      INTO @DATA(lv_customerid).
    rv_owned = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD read_customer_for_item.
    SELECT SINGLE FROM zcs03r_prt_customer
      FIELDS *
      WHERE Customerid = @iv_customerid
      INTO @rs_customer.
  ENDMETHOD.

  METHOD read_items.
    IF read_customer_for_item( iv_customerid ) IS INITIAL.
      RETURN.
    ENDIF.

    SELECT FROM zcs03r_prt_wish
      FIELDS *
      WHERE Customerid = @iv_customerid
      INTO TABLE @rt_items.

    LOOP AT gt_changes INTO DATA(ls_change) WHERE customerid = iv_customerid.
      DELETE TABLE rt_items WITH TABLE KEY customerid = ls_change-customerid
                                           itemid     = ls_change-itemid.
      IF ls_change-deleted = abap_false.
        INSERT CORRESPONDING #( ls_change ) INTO TABLE rt_items.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD stage.
    DATA(ls_change) = CORRESPONDING ty_change( is_item ).
    ls_change-deleted = iv_deleted.
    DELETE TABLE gt_changes WITH TABLE KEY customerid = ls_change-customerid
                                           itemid     = ls_change-itemid.
    INSERT ls_change INTO TABLE gt_changes.
  ENDMETHOD.

  METHOD save.
    DATA lt_upserts TYPE STANDARD TABLE OF zcs03_prt_wish WITH EMPTY KEY.
    DATA lt_deletes TYPE STANDARD TABLE OF zcs03_prt_wish WITH EMPTY KEY.

    LOOP AT gt_changes INTO DATA(ls_change).
      DATA(ls_row) = VALUE zcs03_prt_wish(
        client = sy-mandt customerid = CONV zcs03_prt_wish-customerid( ls_change-customerid )
        itemid = ls_change-itemid quantity = ls_change-quantity ).
      IF ls_change-deleted = abap_true.
        APPEND ls_row TO lt_deletes.
      ELSE.
        APPEND ls_row TO lt_upserts.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_deletes INTO DATA(ls_delete).
      DELETE FROM zcs03_prt_wish
        WHERE customerid = @ls_delete-customerid
          AND itemid     = @ls_delete-itemid.
    ENDLOOP.
    IF lt_upserts IS NOT INITIAL.
      MODIFY zcs03_prt_wish FROM TABLE @lt_upserts.
    ENDIF.
  ENDMETHOD.

  METHOD clear_buffer.
    CLEAR gt_changes.
  ENDMETHOD.
ENDCLASS.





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
      IMPORTING iv_customerid     TYPE zcs03r_prt_customer-customerid
      RETURNING VALUE(rs_profile) TYPE zcs03r_prt_customer.

    METHODS create_wishlist FOR MODIFY
      IMPORTING keys FOR CREATE PortalCustomer\_Wishlist.
    METHODS read_wishlist FOR READ
      IMPORTING keys   FOR READ PortalCustomer\_Wishlist FULL result_requested
      RESULT    result LINK association_links.
    METHODS addwishitem FOR MODIFY
       keys FOR ACTION portalcustomer~addwishitem.

    METHODS removewishitem FOR MODIFY
       keys FOR ACTION portalcustomer~removewishitem.

ENDCLASS.

CLASS lhc_portalcustomer IMPLEMENTATION.

  " In der IMPLEMENTATION von lhc_portalcustomer ergänzen.
  METHOD create_wishlist.
    LOOP AT keys INTO DATA(ls_parent).
      IF lcl_cs03_wishlist=>owns_customer( ls_parent-Customerid ) = abap_false.
        APPEND VALUE #( Customerid = ls_parent-Customerid
                        %assoc-_Wishlist = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalCustomer.
        LOOP AT ls_parent-%target INTO DATA(ls_rejected).
          APPEND VALUE #( %cid = ls_rejected-%cid
                          %fail-cause = if_abap_behv=>cause-dependency )
            TO failed-WishlistItem.
        ENDLOOP.
        CONTINUE.
      ENDIF.

      DATA(lt_items) = lcl_cs03_wishlist=>read_items( ls_parent-Customerid ).
      LOOP AT ls_parent-%target INTO DATA(ls_input).
        DATA(lv_error) = CONV string( '' ).
        DATA(ls_item) = VALUE zcs03r_prt_wish(
          Customerid = ls_parent-Customerid
          Itemid     = ls_input-Itemid
          Quantity   = ls_input-Quantity ).

        IF ls_item-Itemid IS INITIAL.
          lv_error = 'Bitte einen Artikel auswählen.'.
        ELSEIF ls_item-Quantity <= 0.
          lv_error = 'Die Wunschmenge muss mindestens 1 Stück betragen.'.
        ELSEIF line_exists( lt_items[ customerid = ls_item-Customerid
                                        itemid = ls_item-Itemid ] ).
          lv_error = 'Dieser Artikel steht bereits in deiner Merkliste.'.
        ELSE.
          SELECT SINGLE FROM zcs03vh_article
            FIELDS Itemdescription, ImageUrl
            WHERE Itemid = @ls_item-Itemid
            INTO ( @ls_item-Itemdescription, @ls_item-ImageUrl ).
          IF sy-subrc <> 0.
            lv_error = 'Der gewählte Artikel wurde nicht gefunden.'.
          ENDIF.
        ENDIF.

        IF lv_error IS NOT INITIAL.
          APPEND VALUE #( %cid = ls_input-%cid
                          %fail-cause = if_abap_behv=>cause-unspecific )
            TO failed-WishlistItem.
          APPEND VALUE #(
            %cid = ls_input-%cid
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error text = lv_error ) )
            TO reported-WishlistItem.
          CONTINUE.
        ENDIF.

        lcl_cs03_wishlist=>stage( is_item = ls_item ).
        INSERT ls_item INTO TABLE lt_items.
        APPEND VALUE #( %cid = ls_input-%cid
                        Customerid = ls_item-Customerid Itemid = ls_item-Itemid )
          TO mapped-WishlistItem.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_wishlist.
    LOOP AT keys INTO DATA(ls_key).
      IF lcl_cs03_wishlist=>owns_customer( ls_key-Customerid ) = abap_false.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-PortalCustomer.
        CONTINUE.
      ENDIF.

      DATA(lt_items) = lcl_cs03_wishlist=>read_items( ls_key-Customerid ).
      LOOP AT lt_items INTO DATA(ls_item).
        APPEND VALUE #( source-Customerid = ls_key-Customerid
                        target-Customerid = ls_item-Customerid
                        target-Itemid = ls_item-Itemid ) TO association_links.
        IF result_requested = abap_true.
          APPEND CORRESPONDING #( ls_item ) TO result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.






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
    LOOP AT keys INTO DATA(ls_key).
      DATA(lv_authorization) = if_abap_behv=>auth-unauthorized.
      IF lcl_cs03_wishlist=>owns_customer( ls_key-Customerid ) = abap_true.
        lv_authorization = if_abap_behv=>auth-allowed.
      ENDIF.

      APPEND INITIAL LINE TO result ASSIGNING FIELD-SYMBOL(<authorization>).
      <authorization>-Customerid = ls_key-Customerid.
      IF requested_authorizations-%action-editProfile = if_abap_behv=>mk-on.
        <authorization>-%action-editProfile = lv_authorization.
      ENDIF.
      IF requested_authorizations-%update = if_abap_behv=>mk-on.
        <authorization>-%update = lv_authorization.
      ENDIF.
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



  METHOD addWishItem.
    LOOP AT keys INTO DATA(ls_key).
      " CREATE BY ASSOCIATION prüft Kundenzuordnung, Artikel und Wunschmenge.
      MODIFY ENTITIES OF zcs03r_prt_customer IN LOCAL MODE
        ENTITY PortalCustomer CREATE BY \_Wishlist
        FIELDS ( Itemid Quantity )
        WITH VALUE #( (
          Customerid = ls_key-Customerid
          %target = VALUE #( (
            %cid     = |W{ ls_key-Customerid }{ ls_key-%param-Itemid }|
            Itemid   = ls_key-%param-Itemid
            Quantity = ls_key-%param-Quantity ) ) ) )
        FAILED DATA(ls_failed)
        REPORTED DATA(ls_reported).

      LOOP AT ls_reported-WishlistItem INTO DATA(ls_message).
        CHECK ls_message-%msg IS BOUND.
        APPEND VALUE #( Customerid = ls_key-Customerid %msg = ls_message-%msg )
          TO reported-PortalCustomer.
      ENDLOOP.

      IF ls_failed IS NOT INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %action-addWishItem = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-PortalCustomer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



  METHOD removeWishItem.
    LOOP AT keys INTO DATA(ls_key).
      " Der Kundenbezug stammt aus dem Aktionsschlüssel der Portal-Kundenseite.
      MODIFY ENTITIES OF zcs03r_prt_customer IN LOCAL MODE
        ENTITY WishlistItem DELETE FROM VALUE #( (
          Customerid = CONV zcs03r_prt_wish-customerid( ls_key-Customerid )
          Itemid     = ls_key-%param-Itemid ) )
        FAILED DATA(ls_failed).

      IF ls_failed IS NOT INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid
                        %action-removeWishItem = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-PortalCustomer.
        APPEND VALUE #(
          Customerid = ls_key-Customerid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Der Artikel wurde in deiner Merkliste nicht gefunden.' ) )
          TO reported-PortalCustomer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



ENDCLASS.

CLASS lhc_wishlistitem DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS read FOR READ
      IMPORTING keys FOR READ WishlistItem RESULT result.
    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE WishlistItem.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE WishlistItem.
    METHODS read_customer FOR READ
      IMPORTING keys   FOR READ WishlistItem\_Customer FULL result_requested
      RESULT    result LINK association_links.

    METHODS find_item
      IMPORTING iv_customerid  TYPE zcs03r_prt_wish-customerid
                iv_itemid      TYPE zcs03_prt_wish-itemid
      RETURNING VALUE(rs_item) TYPE zcs03r_prt_wish.

    METHODS changeWishQty FOR MODIFY
      IMPORTING keys FOR ACTION WishlistItem~changeWishQty.
    METHODS GetDefaultsForChangeWishQty FOR READ
      IMPORTING keys   FOR FUNCTION WishlistItem~GetDefaultsForChangeWishQty
      RESULT    result.

    METHODS sendWishRequest FOR MODIFY
      IMPORTING keys FOR ACTION WishlistItem~sendWishRequest.
ENDCLASS.

CLASS lhc_wishlistitem IMPLEMENTATION.
  METHOD find_item.
    DATA(lt_items) = lcl_cs03_wishlist=>read_items( iv_customerid ).
    READ TABLE lt_items WITH TABLE KEY customerid = iv_customerid
                                        itemid = iv_itemid INTO rs_item.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_item) = find_item( iv_customerid = ls_key-Customerid
                                    iv_itemid = ls_key-Itemid ).
      IF ls_item IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Itemid = ls_key-Itemid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-WishlistItem.
      ELSE.
        APPEND CORRESPONDING #( ls_item ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities INTO DATA(ls_input).
      DATA(ls_item) = find_item( iv_customerid = ls_input-Customerid
                                    iv_itemid = ls_input-Itemid ).
      IF ls_item IS INITIAL.
        APPEND VALUE #( Customerid = ls_input-Customerid Itemid = ls_input-Itemid
                        %update = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-WishlistItem.
        CONTINUE.
      ENDIF.

      CHECK ls_input-%control-Quantity = if_abap_behv=>mk-on.
      IF ls_input-Quantity <= 0.
        APPEND VALUE #( Customerid = ls_input-Customerid Itemid = ls_input-Itemid
                        %update = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-WishlistItem.
        APPEND VALUE #(
          Customerid = ls_input-Customerid Itemid = ls_input-Itemid
          %element-Quantity = if_abap_behv=>mk-on
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Die Wunschmenge muss mindestens 1 Stück betragen.' ) )
          TO reported-WishlistItem.
        CONTINUE.
      ENDIF.

      ls_item-Quantity = ls_input-Quantity.
      lcl_cs03_wishlist=>stage( is_item = ls_item ).
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_item) = find_item( iv_customerid = ls_key-Customerid
                                    iv_itemid = ls_key-Itemid ).
      IF ls_item IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Itemid = ls_key-Itemid
                        %delete = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-WishlistItem.
        CONTINUE.
      ENDIF.

      lcl_cs03_wishlist=>stage( is_item = ls_item iv_deleted = abap_true ).
    ENDLOOP.
  ENDMETHOD.

  METHOD read_customer.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_item) = find_item( iv_customerid = ls_key-Customerid
                                    iv_itemid = ls_key-Itemid ).
      IF ls_item IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Itemid = ls_key-Itemid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-WishlistItem.
        CONTINUE.
      ENDIF.

      DATA(ls_customer) = lcl_cs03_wishlist=>read_customer_for_item( ls_item-Customerid ).
      IF ls_customer IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Itemid = ls_key-Itemid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-WishlistItem.
        CONTINUE.
      ENDIF.

      APPEND VALUE #(
   source-Customerid = ls_item-Customerid
   source-Itemid     = ls_item-Itemid
   target-Customerid = ls_customer-Customerid
      ) TO association_links.

      IF result_requested = abap_true.
        APPEND CORRESPONDING #( ls_customer ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD GetDefaultsForChangeWishQty.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_item) = find_item( iv_customerid = ls_key-Customerid
                                    iv_itemid = ls_key-Itemid ).
      IF ls_item IS INITIAL.
        APPEND VALUE #( Customerid = ls_key-Customerid Itemid = ls_key-Itemid
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-WishlistItem.
        CONTINUE.
      ENDIF.

      APPEND VALUE #( Customerid = ls_item-Customerid Itemid = ls_item-Itemid
                      %param-Quantity = ls_item-Quantity ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD changeWishQty.
    LOOP AT keys INTO DATA(ls_key).
      MODIFY ENTITIES OF zcs03r_prt_customer IN LOCAL MODE
        ENTITY WishlistItem UPDATE FIELDS ( Quantity )
        WITH VALUE #( ( Customerid = ls_key-Customerid Itemid = ls_key-Itemid
                        Quantity = ls_key-%param-Quantity ) )
        FAILED DATA(ls_failed)
        REPORTED DATA(ls_reported).

      APPEND LINES OF ls_reported-WishlistItem TO reported-WishlistItem.
      LOOP AT ls_failed-WishlistItem INTO DATA(ls_failure).
        APPEND VALUE #( Customerid = ls_failure-Customerid Itemid = ls_failure-Itemid
                        %action-changeWishQty = if_abap_behv=>mk-on
                        %fail-cause = ls_failure-%fail-cause )
          TO failed-WishlistItem.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD sendWishRequest.

    IF keys IS INITIAL.
      RETURN.
    ENDIF.

    DATA lt_selected TYPE lcl_cs03_wishlist=>tt_items.
    LOOP AT keys INTO DATA(ls_key).
      " find_item liest ausschließlich die eigene Merkliste.
      DATA(ls_item) = find_item( iv_customerid = ls_key-Customerid
                                 iv_itemid    = ls_key-Itemid ).
      IF ls_item IS INITIAL.
        APPEND VALUE #(
          Customerid = ls_key-Customerid
          Itemid     = ls_key-Itemid
          %fail-cause = if_abap_behv=>cause-not_found
          %action-sendWishRequest = if_abap_behv=>mk-on )
          TO failed-WishlistItem.
        CONTINUE.
      ENDIF.
      INSERT ls_item INTO TABLE lt_selected.
    ENDLOOP.

    IF failed-WishlistItem IS NOT INITIAL.
      APPEND new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text = 'Artikel in der Merkliste nicht gefunden.' )
        TO reported-%other.
      RETURN.
    ENDIF.

    LOOP AT lt_selected INTO ls_item.
      lcl_cs03_wishlist=>stage( is_item = ls_item iv_deleted = abap_true ).
    ENDLOOP.

    APPEND new_message_with_text(
      severity = if_abap_behv_message=>severity-success
      text = 'Bestellanfrage simuliert.' )
      TO reported-%other.
  ENDMETHOD.


ENDCLASS.


CLASS lsc_zcs03r_prt_customer DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_zcs03r_prt_customer IMPLEMENTATION.
  METHOD save.
    lcl_cs03_wishlist=>save( ).
  ENDMETHOD.

  METHOD cleanup.
    lcl_cs03_wishlist=>clear_buffer( ).
  ENDMETHOD.

  METHOD cleanup_finalize.
    lcl_cs03_wishlist=>clear_buffer( ).
  ENDMETHOD.
ENDCLASS.







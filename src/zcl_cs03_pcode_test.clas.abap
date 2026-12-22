CLASS zcl_cs03_pcode_test DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_pcode_test IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_postcodes TYPE STANDARD TABLE OF zcs03_customers-postcode
      WITH EMPTY KEY.
    lt_postcodes = VALUE #( ( '22000' ) ( '22117' ) ( '22200' )
                            ( '22201' ) ( '28195' ) ).

    out->write( |Benutzer: { cl_abap_context_info=>get_user_technical_name( ) }| ).
    LOOP AT lt_postcodes INTO DATA(lv_postcode).
      AUTHORITY-CHECK OBJECT 'ZCS3PCODE'
        ID 'ACTVT' FIELD '03'
        ID 'ZPCODEZC3' FIELD lv_postcode.
      DATA(lv_subrc) = sy-subrc.
      out->write( |PLZ { lv_postcode }: {
        COND string( WHEN lv_subrc = 0 THEN 'erlaubt' ELSE 'nicht erlaubt' )
        } (SY-SUBRC { lv_subrc })| ).
    ENDLOOP.

    SELECT COUNT( * ) FROM zcs03r_customers
      INTO @DATA(lv_visible).
    out->write( |Kunden über ZCS03R_CUSTOMERS: { lv_visible }| ).
  ENDMETHOD.
ENDCLASS.


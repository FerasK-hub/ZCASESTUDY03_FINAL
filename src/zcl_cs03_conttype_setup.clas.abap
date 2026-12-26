CLASS zcl_cs03_conttype_setup DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_conttype_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_types TYPE STANDARD TABLE OF zcs03_cont_type WITH EMPTY KEY.
    lt_types = VALUE #(
      ( contact_type = 'PHONE' contact_type_text = 'Telefon' )
      ( contact_type = 'EMAIL' contact_type_text = 'E-Mail' )
      ( contact_type = 'FAX'   contact_type_text = 'Fax' ) ).

    INSERT zcs03_cont_type FROM TABLE @lt_types ACCEPTING DUPLICATE KEYS.
    COMMIT WORK.

    SELECT FROM zcs03_cont_type
      FIELDS contact_type, contact_type_text
      ORDER BY contact_type
      INTO TABLE @DATA(lt_saved).
    out->write( lt_saved ).
  ENDMETHOD.
ENDCLASS.


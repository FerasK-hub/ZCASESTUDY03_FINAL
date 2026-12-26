CLASS zcl_cs03_art_doctyp_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_art_doctyp_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_values TYPE STANDARD TABLE OF zcs03_art_doctyp
      WITH EMPTY KEY.

    lt_values = VALUE #(
      ( document_type = 'Anleitung' )
      ( document_type = 'Datenblatt' )
      ( document_type = 'Sonstiges' )
    ).

    INSERT zcs03_art_doctyp FROM TABLE @lt_values
      ACCEPTING DUPLICATE KEYS.
    COMMIT WORK.

    SELECT FROM zcs03_art_doctyp
      FIELDS document_type
      ORDER BY document_type
      INTO TABLE @DATA(lt_actual).

    out->write( lt_actual ).
  ENDMETHOD.
ENDCLASS.

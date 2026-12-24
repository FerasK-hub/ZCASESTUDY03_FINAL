CLASS zcl_cs03_doctype_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_doctype_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_values TYPE STANDARD TABLE OF zcs03_doc_type WITH EMPTY KEY.
    lt_values = VALUE #(
      ( document_type = 'Vertrag' )
      ( document_type = 'Angebot' )
      ( document_type = 'Sonstige Dokumente' )
    ).

    INSERT zcs03_doc_type FROM TABLE @lt_values ACCEPTING DUPLICATE KEYS.
    COMMIT WORK.

    SELECT FROM zcs03_doc_type
      FIELDS document_type
      ORDER BY document_type
      INTO TABLE @DATA(lt_actual).
    out->write( lt_actual ).
  ENDMETHOD.
ENDCLASS.


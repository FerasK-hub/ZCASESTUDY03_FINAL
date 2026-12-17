CLASS zcx_cs03_postcode_query DEFINITION
  PUBLIC INHERITING FROM cx_rap_query_provider
  FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS constructor
      IMPORTING iv_text TYPE string
                previous TYPE REF TO cx_root OPTIONAL.
    METHODS get_text REDEFINITION.

  PRIVATE SECTION.
    DATA error_text TYPE string.
ENDCLASS.

CLASS zcx_cs03_postcode_query IMPLEMENTATION.
  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    error_text = iv_text.
  ENDMETHOD.

  METHOD get_text.
    result = error_text.
  ENDMETHOD.
ENDCLASS.


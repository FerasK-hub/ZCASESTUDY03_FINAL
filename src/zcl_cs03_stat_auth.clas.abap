CLASS zcl_cs03_stat_auth DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CLASS-METHODS is_allowed
      RETURNING VALUE(rv_allowed) TYPE abap_bool.
ENDCLASS.

CLASS zcl_cs03_stat_auth IMPLEMENTATION.
  METHOD is_allowed.
    AUTHORITY-CHECK OBJECT 'ZCS03_ST'
      ID 'ACTVT' FIELD '03'.

    rv_allowed = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    out->write( |Benutzer: { cl_abap_context_info=>get_user_technical_name( ) }| ).
    IF is_allowed( ) = abap_true.
      out->write( 'Statistik anzeigen: erlaubt' ).
    ELSE.
      out->write( 'Statistik anzeigen: nicht erlaubt' ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.


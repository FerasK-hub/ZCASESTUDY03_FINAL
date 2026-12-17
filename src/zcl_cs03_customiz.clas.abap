CLASS zcl_cs03_customiz DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS get_value
      IMPORTING iv_key          TYPE zcs03_customiz-datakey
      RETURNING VALUE(rv_value) TYPE string.

    CLASS-METHODS get_language
      RETURNING VALUE(rv_language) TYPE zcs03_customers-language.

    CLASS-METHODS is_valid_email
      IMPORTING iv_email        TYPE string
      RETURNING VALUE(rv_valid) TYPE abap_bool.
ENDCLASS.

CLASS zcl_cs03_customiz IMPLEMENTATION.
  METHOD get_value.
    SELECT SINGLE FROM zcs03_customiz
      FIELDS config_value
      WHERE datakey = @iv_key AND active = @abap_true
      INTO @DATA(lv_value).
    IF sy-subrc = 0.
      rv_value = lv_value.
    ENDIF.
  ENDMETHOD.

  METHOD get_language.
    DATA(lv_language) = get_value( 'DEFAULT_LANGUAGE' ).
    IF strlen( lv_language ) <> 1.
      RETURN.
    ENDIF.

    SELECT SINGLE FROM I_Language
      FIELDS LanguageISOCode
      WHERE Language = @lv_language
      INTO @DATA(lv_iso).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    DATA(lo_type) =
    cl_abap_typedescr=>describe_by_data( rv_language ).

    DATA(lv_length) =
      lo_type->length / cl_abap_char_utilities=>charsize.
    IF lv_length = 1.
      rv_language = lv_language.
    ELSE.
      rv_language = lv_iso.
    ENDIF.
  ENDMETHOD.

  METHOD is_valid_email.
    IF iv_email IS INITIAL OR strlen( iv_email ) > 254.
      RETURN.
    ENDIF.

    SELECT SINGLE FROM zcs03_customiz
      FIELDS config_value, active
      WHERE datakey = 'EMAILCHECK'
      INTO @DATA(ls_config).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    IF ls_config-active = abap_false.
      rv_valid = abap_true.
      RETURN.
    ENDIF.

    DATA(lv_pattern) = CONV string( ls_config-config_value ).
    IF lv_pattern IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        FIND FIRST OCCURRENCE OF PCRE lv_pattern IN iv_email
          MATCH LENGTH DATA(lv_match_length).
        IF sy-subrc <> 0 OR lv_match_length <> strlen( iv_email ).
          RETURN.
        ENDIF.
      CATCH cx_sy_invalid_regex cx_sy_regex_too_complex.
        RETURN.
    ENDTRY.

    DATA lv_local TYPE string.
    DATA lv_domain TYPE string.
    SPLIT iv_email AT '@' INTO lv_local lv_domain.
    rv_valid = xsdbool( strlen( lv_local ) <= 64
                       AND strlen( lv_domain ) <= 253 ).
  ENDMETHOD.
ENDCLASS.


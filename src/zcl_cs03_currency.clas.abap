CLASS zcl_cs03_currency DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_result,
        ok           TYPE abap_bool,
        amount       TYPE zcs03_customers-sales_volume_target,
        rate_date    TYPE zcs03_customers-change_rate_date,
        rate         TYPE decfloat34,
        error_number TYPE symsgno,
      END OF ty_result.

    CLASS-METHODS convert
      IMPORTING iv_amount        TYPE zcs03_customers-sales_volume
                iv_source        TYPE zcs03_customers-currency
                iv_target        TYPE zcs03_customers-currency_target
                iv_date          TYPE zcs03_customers-change_rate_date OPTIONAL
      RETURNING VALUE(rs_result) TYPE ty_result.
ENDCLASS.

CLASS zcl_cs03_currency IMPLEMENTATION.
  METHOD convert.
    CONSTANTS lc_max_amount TYPE decfloat34 VALUE '99999999.99'.
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).
    rs_result-rate_date = iv_date.

    IF iv_target IS INITIAL.
      rs_result-ok = abap_true.
      RETURN.
    ENDIF.

    IF iv_source IS INITIAL.
      rs_result-error_number = '039'.
      RETURN.
    ENDIF.

    DATA(lv_source) = to_upper( iv_source ).
    DATA(lv_target) = to_upper( iv_target ).

    IF lv_source <> 'EUR' AND lv_source <> 'USD'
       AND lv_source <> 'GBP' AND lv_source <> 'CHF'.
      rs_result-error_number = '040'.
      RETURN.
    ENDIF.
    IF lv_target <> 'EUR' AND lv_target <> 'USD'
       AND lv_target <> 'GBP' AND lv_target <> 'CHF'.
      rs_result-error_number = '040'.
      RETURN.
    ENDIF.

    DATA(lv_requested_date) = COND d(
      WHEN iv_date IS INITIAL THEN lv_today ELSE iv_date ).
    IF lv_requested_date > lv_today.
      rs_result-error_number = '044'.
      RETURN.
    ENDIF.

    IF lv_source = lv_target.
      rs_result-rate = 1.
      rs_result-rate_date = lv_requested_date.
    ELSE.
      TYPES:
        BEGIN OF ty_rate,
          date  TYPE string,
          base  TYPE string,
          quote TYPE string,
          rate  TYPE decfloat34,
        END OF ty_rate.
      DATA ls_rate TYPE ty_rate.

      TRY.
          DATA(lv_url) =
            |https://api.frankfurter.dev/v2/rate/{ lv_source }/{ lv_target }| &&
            |?date={ lv_requested_date DATE = ISO }&providers=ecb|.
          DATA(lo_destination) =
            cl_http_destination_provider=>create_by_url( lv_url ).
          DATA(lo_client) =
            cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

          lo_client->get_http_request( )->set_header_field(
            i_name = 'Accept' i_value = 'application/json' ).

          DATA(lo_response) = lo_client->execute( if_web_http_client=>get ).
          DATA(ls_status) = lo_response->get_status( ).
          DATA(lv_body) = lo_response->get_text( ).
          lo_client->close( ).

          IF ls_status-code <> 200.
            rs_result-error_number = '041'.
            RETURN.
          ENDIF.

          xco_cp_json=>data->from_string( lv_body )->apply( VALUE #(
            ( xco_cp_json=>transformation->camel_case_to_underscore )
          ) )->write_to( REF #( ls_rate ) ).
          IF to_upper( ls_rate-base ) <> lv_source
             OR to_upper( ls_rate-quote ) <> lv_target
             OR ls_rate-rate <= 0
             OR strlen( ls_rate-date ) <> 10.
            rs_result-error_number = '041'.
            RETURN.
          ENDIF.

          DATA(lv_actual_date) = ls_rate-date.
          REPLACE ALL OCCURRENCES OF '-' IN lv_actual_date WITH ''.
          IF strlen( lv_actual_date ) <> 8
             OR lv_actual_date CN '0123456789'.
            rs_result-error_number = '041'.
            RETURN.
          ENDIF.
          DATA(lv_rate_date) = CONV d( lv_actual_date ).
          IF lv_rate_date IS INITIAL OR lv_rate_date > lv_requested_date.
            rs_result-error_number = '041'.
            RETURN.
          ENDIF.

          rs_result-rate = ls_rate-rate.
          rs_result-rate_date = lv_rate_date.
        CATCH cx_root.
          rs_result-error_number = '041'.
          RETURN.
      ENDTRY.
    ENDIF.

**********************************************************************
    TRY.
        DATA(lv_amount) = CONV decfloat34( iv_amount ) * rs_result-rate.
        DATA(lv_rounded) = round(
          val = lv_amount dec = 2 mode = cl_abap_math=>round_half_up ).
        IF abs( lv_rounded ) > lc_max_amount.
          rs_result-error_number = '042'.
          RETURN.
        ENDIF.

        rs_result-amount = EXACT #( lv_rounded ).
        rs_result-ok = abap_true.
      CATCH cx_sy_conversion_error cx_sy_arithmetic_error.
        CLEAR rs_result-amount.
        rs_result-error_number = '042'.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


CLASS zcl_cs03_postcode_query DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
    TYPES tt_result TYPE STANDARD TABLE OF zcs03vh_postcode
                    WITH EMPTY KEY.

    CLASS-METHODS get_localities
      IMPORTING iv_postcode      TYPE string
      RETURNING VALUE(rt_result) TYPE tt_result
      RAISING   cx_rap_query_provider.

  PRIVATE SECTION.
    CLASS-METHODS fetch_postcode
      IMPORTING iv_postcode      TYPE string
                iv_preview       TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rt_result) TYPE tt_result
      RAISING   cx_rap_query_provider.
ENDCLASS.

CLASS zcl_cs03_postcode_query IMPLEMENTATION.
  METHOD get_localities.
    IF strlen( iv_postcode ) = 5 AND iv_postcode CO '0123456789'.
      rt_result = fetch_postcode( iv_postcode ).
      SORT rt_result BY Postcode Country City.
      DELETE ADJACENT DUPLICATES FROM rt_result
        COMPARING Postcode Country City.
    ENDIF.
  ENDMETHOD.

  METHOD fetch_postcode.
    TYPES:
      BEGIN OF ty_locality,
        postal_code TYPE string,
        name        TYPE string,
      END OF ty_locality.
    DATA lt_localities TYPE STANDARD TABLE OF ty_locality WITH EMPTY KEY.
    DATA lv_page TYPE i VALUE 1.
    DATA(lv_query) = COND string(
      WHEN iv_preview = abap_true THEN '%5E'
      WHEN strlen( iv_postcode ) = 5 THEN iv_postcode
      ELSE |%5E{ iv_postcode }| ).

    TRY.
        DO.
          DATA(lo_destination) =
            cl_http_destination_provider=>create_by_url(
              |https://openplzapi.org/de/Localities?postalCode={ lv_query }&pageSize=50&page={ lv_page }| ).

          DATA(lo_client) =
            cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

          lo_client->get_http_request( )->set_header_field(
            i_name = 'Accept' i_value = 'application/json' ).

          DATA(lo_response) = lo_client->execute( if_web_http_client=>get ).
          DATA(ls_status) = lo_response->get_status( ).
          DATA(lv_body) = lo_response->get_text( ).
          DATA(lv_total_pages) = lo_response->get_header_field( 'x-total-pages' ).
          lo_client->close( ).

          IF ls_status-code <> 200.
            RAISE EXCEPTION TYPE zcx_cs03_postcode_query
              EXPORTING
                iv_text = |OpenPLZ HTTP { ls_status-code }: { ls_status-reason }|.
          ENDIF.

          CLEAR lt_localities.
          xco_cp_json=>data->from_string( lv_body )->apply( VALUE #(
            ( xco_cp_json=>transformation->camel_case_to_underscore )
          ) )->write_to( REF #( lt_localities ) ).

          LOOP AT lt_localities INTO DATA(ls_locality).
            IF ( iv_preview = abap_true
                 OR substring( val = ls_locality-postal_code len = strlen( iv_postcode ) ) = iv_postcode )
               AND ls_locality-name IS NOT INITIAL
               AND strlen( ls_locality-name ) <= 30.
              APPEND VALUE #(
                Postcode = ls_locality-postal_code
                Country  = 'DE'
                City     = ls_locality-name
              ) TO rt_result.
            ENDIF.
          ENDLOOP.

          IF iv_preview = abap_true OR lines( lt_localities ) < 50
             OR ( lv_total_pages IS NOT INITIAL
                  AND lv_page >= CONV i( lv_total_pages ) ).
            EXIT.
          ENDIF.
          lv_page += 1.
        ENDDO.
      CATCH cx_rap_query_provider INTO DATA(lx_query).
        RAISE EXCEPTION lx_query.
      CATCH cx_root INTO DATA(lx_error).
        RAISE EXCEPTION TYPE zcx_cs03_postcode_query
          EXPORTING
            iv_text  = lx_error->get_text( )
            previous = lx_error.
    ENDTRY.
  ENDMETHOD.

  METHOD if_rap_query_provider~select.
    DATA lt_result TYPE tt_result.
    DATA lt_postcodes TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lr_postcode TYPE RANGE OF zcs03vh_postcode-Postcode.
    DATA lr_country  TYPE RANGE OF zcs03vh_postcode-Country.
    DATA lr_city     TYPE RANGE OF zcs03vh_postcode-City.
    DATA lv_supported TYPE abap_bool VALUE abap_true.

    TRY.
        DATA(lt_filters) = io_request->get_filter( )->get_as_ranges( ).
        LOOP AT lt_filters INTO DATA(ls_filter).
          CASE ls_filter-name.
            WHEN 'POSTCODE'.
              lr_postcode = CORRESPONDING #( ls_filter-range ).
              LOOP AT ls_filter-range INTO DATA(ls_range).
                DATA(lv_filter_postcode) = CONV string( ls_range-low ).
                IF ls_range-sign = 'I' AND ls_range-option = 'CP'
                   AND lv_filter_postcode CP '*#*'.
                  lv_filter_postcode = substring( val = lv_filter_postcode
                    len = strlen( lv_filter_postcode ) - 1 ).
                ENDIF.
                IF ls_range-sign = 'I'
                   AND ( ( ls_range-option = 'EQ' AND strlen( lv_filter_postcode ) = 5 )
                      OR ( ls_range-option = 'CP' AND strlen( lv_filter_postcode ) >= 3
                           AND strlen( lv_filter_postcode ) <= 5 ) )
                   AND lv_filter_postcode CO '0123456789'.
                  INSERT lv_filter_postcode INTO TABLE lt_postcodes.
                ELSE.
                  lv_supported = abap_false.
                ENDIF.
              ENDLOOP.
            WHEN 'COUNTRY'.
              lr_country = CORRESPONDING #( ls_filter-range ).
            WHEN 'CITY'.
              lr_city = CORRESPONDING #( ls_filter-range ).
            WHEN OTHERS.
              lv_supported = abap_false.
          ENDCASE.
        ENDLOOP.
      CATCH cx_rap_query_filter_no_range.
        lv_supported = abap_false.
    ENDTRY.

    DATA(lv_search) = io_request->get_search_expression( ).
    IF lv_search IS NOT INITIAL.
      REPLACE ALL OCCURRENCES OF '"' IN lv_search WITH ''.
      IF strlen( lv_search ) >= 3 AND strlen( lv_search ) <= 5
         AND lv_search CO '0123456789'.
        CLEAR lt_postcodes.
        INSERT lv_search INTO TABLE lt_postcodes.
      ELSE.
        lv_supported = abap_false.
      ENDIF.
    ENDIF.

    IF lv_supported = abap_true AND 'DE' IN lr_country.
      IF lt_postcodes IS INITIAL AND lr_postcode IS INITIAL
         AND lv_search IS INITIAL AND lr_city IS INITIAL.
        lt_result = fetch_postcode( iv_postcode = '' iv_preview = abap_true ).
      ENDIF.
      LOOP AT lt_postcodes INTO DATA(lv_postcode).
        APPEND LINES OF fetch_postcode( lv_postcode ) TO lt_result.
      ENDLOOP.
      DELETE lt_result WHERE City NOT IN lr_city OR Postcode NOT IN lr_postcode.
    ENDIF.

    SORT lt_result BY Postcode Country City.
    DELETE ADJACENT DUPLICATES FROM lt_result COMPARING Postcode Country City.

    DATA lt_sort TYPE abap_sortorder_tab.
    LOOP AT io_request->get_sort_elements( ) INTO DATA(ls_sort).
      IF ls_sort-element_name = 'POSTCODE'
         OR ls_sort-element_name = 'COUNTRY'
         OR ls_sort-element_name = 'CITY'.
        APPEND VALUE #( name = ls_sort-element_name
                        descending = ls_sort-descending ) TO lt_sort.
      ENDIF.
    ENDLOOP.
    IF lt_sort IS NOT INITIAL.
      SORT lt_result STABLE BY (lt_sort).
    ENDIF.

    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( lt_result ) ).
    ENDIF.

    IF io_request->is_data_requested( ).
      DATA(lv_skip) = io_request->get_paging( )->get_offset( ).
      DATA(lv_top) = io_request->get_paging( )->get_page_size( ).
      DATA lt_page TYPE tt_result.

      LOOP AT lt_result INTO DATA(ls_result).
        IF sy-tabix <= lv_skip.
          CONTINUE.
        ENDIF.
        IF lv_top >= 0 AND lines( lt_page ) >= lv_top.
          EXIT.
        ENDIF.
        APPEND ls_result TO lt_page.
      ENDLOOP.

      io_response->set_data( lt_page ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.


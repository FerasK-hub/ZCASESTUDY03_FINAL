CLASS zcl_cs03_postcode_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_postcode_test IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    TRY.
        DATA(lo_destination) =
          cl_http_destination_provider=>create_by_url(
            'https://openplzapi.org/de/Localities?postalCode=28195' ).

        DATA(lo_client) =
          cl_web_http_client_manager=>create_by_http_destination(
            lo_destination ).

        lo_client->get_http_request( )->set_header_field(
          i_name = 'Accept'
          i_value = 'application/json' ).

        DATA(lo_response) = lo_client->execute( if_web_http_client=>get ).
        DATA(ls_status) = lo_response->get_status( ).
        DATA(lv_body) = lo_response->get_text( ).
        lo_client->close( ).

        out->write( |HTTP { ls_status-code }: { ls_status-reason }| ).
        out->write( lv_body ).

      CATCH cx_root INTO DATA(lx_error).
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


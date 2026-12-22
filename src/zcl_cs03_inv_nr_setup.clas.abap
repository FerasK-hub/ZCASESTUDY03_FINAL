CLASS zcl_cs03_inv_nr_setup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs03_inv_nr_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    CONSTANTS lc_object TYPE cl_numberrange_intervals=>nr_object VALUE 'ZCS03_INV'.

    TRY.
        cl_numberrange_intervals=>read(
          EXPORTING
            object       = lc_object
            nr_range_nr1 = space
            nr_range_nr2 = space
            subobject    = space
          IMPORTING
            interval     = DATA(lt_intervals) ).

        IF line_exists( lt_intervals[ nrrangenr = '01' ] ).
          out->write( 'Intervall 01 ist bereits vorhanden.' ).
          out->write( lt_intervals ).
          RETURN.
        ENDIF.

        cl_numberrange_intervals=>create(
          EXPORTING
            object   = lc_object
            interval = VALUE #(
              ( nrrangenr  = '01'
                fromnumber = '0000000001'
                tonumber   = '9999999999'
                externind  = space
                procind    = 'I' ) )
          IMPORTING
            error     = DATA(lv_error)
            error_inf = DATA(ls_error)
            error_iv  = DATA(lt_error_iv)
            warning   = DATA(lv_warning) ).

        IF lv_error IS NOT INITIAL.
          out->write( ls_error ).
          out->write( lt_error_iv ).
          RETURN.
        ENDIF.

        COMMIT WORK.
        out->write( 'Intervall 01 wurde angelegt.' ).
        IF lv_warning IS NOT INITIAL.
          out->write( lv_warning ).
        ENDIF.

        cl_numberrange_intervals=>read(
          EXPORTING
            object       = lc_object
            nr_range_nr1 = space
            nr_range_nr2 = space
            subobject    = space
          IMPORTING
            interval     = lt_intervals ).
        out->write( lt_intervals ).

      CATCH cx_root INTO DATA(lx_error).
        out->write( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


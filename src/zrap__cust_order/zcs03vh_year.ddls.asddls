@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Jahresauswahl für die Statistik'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZCS03VH_YEAR
  as select from zcs03_custorders
{
      @EndUserText.label: 'Geschäftsjahr'
      @UI.lineItem: [{ position: 10 }]
  key cast( substring( cast( order_date as abap.char(8) ), 1, 4 )
            as abap.char(4) ) as FiscalYear
}
where
      dats_is_valid( order_date ) =  1
  and order_date                  <= $session.system_date
  and status                      <> 'BS'

union

select from I_CalendarYear
{
  key cast( CalendarYear as abap.char(4) ) as FiscalYear
}
where
  cast( CalendarYear as abap.char(4) ) = substring( cast( $session.system_date as abap.char(8) ), 1, 4 )

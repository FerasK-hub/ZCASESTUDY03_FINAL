@EndUserText.label: 'Parameter für die Statistik'
define abstract entity ZA_CS03_STATPARAM
{
  @EndUserText.label: 'Geschäftsjahr'
  @Consumption.valueHelpDefinition: [{
    entity: { name: 'ZCS03VH_YEAR', element: 'FiscalYear' },
    qualifier: 'FiscalYearVH',
    useForValidation: true
  }]
  FiscalYear : abap.char(4);

  @EndUserText.label: 'Ausgabewährung'
  @Consumption.valueHelpDefinition: [{
    entity: { name: 'ZCS03VH_CURRENCY', element: 'Currency' },
    qualifier: 'StatisticsCurrencyVH',
    useForValidation: true
  }]
  Currency : abap.cuky;

  @EndUserText.label: 'Stichtag / Kursdatum'
  KeyDate : abap.dats;
}

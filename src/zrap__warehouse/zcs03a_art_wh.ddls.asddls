@EndUserText.label: 'Artikel einem Werkslager zuordnen'
define abstract entity ZCS03A_ART_WH
{
  @EndUserText.label: 'Werkslager'
  @Consumption.valueHelpDefinition: [ {
    entity: { name: 'ZCS03VH_ART_WAREHOUSE', element: 'FactoryWarehouse' },
    useForValidation: true
  } ]
  FactoryWarehouse : abap.char(4);

  @EndUserText.label: 'Anfangsbestand (ST)'
  InitialQuantity : abap.int4;
}

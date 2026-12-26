@EndUserText.label: 'Artikel hinzufügen'
define abstract entity ZA_CS03_WISH_ADD
{
  @EndUserText.label: 'Artikelnummer'
  @Consumption.valueHelpDefinition: [{
    entity: { name: 'ZCS03VH_ARTICLE', element: 'Itemid' }
  }]
  Itemid   : abap.char(10);

  @EndUserText.label: 'Wunschmenge (ST)'
  Quantity : abap.int4;
}

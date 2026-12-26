@EndUserText.label: 'Artikel aus Merkliste entfernen'
define abstract entity ZA_CS03_WISH_REMOVE
{
  @EndUserText.label: 'Artikel aus meiner Merkliste'
  @Consumption.valueHelpDefinition: [{
    entity: { name: 'ZC_CS03R_PRT_WISH', element: 'Itemid' }
  }]
  Itemid : abap.char(10);
}

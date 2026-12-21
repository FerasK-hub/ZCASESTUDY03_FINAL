@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Werkslager zur Artikelzuordnung'
define view entity ZCS03VH_ART_WAREHOUSE
  as select from zcs03_warehouse
{
  @EndUserText.label: 'Werkslager'
  @ObjectModel.text.element: ['City']
  @UI.textArrangement: #TEXT_LAST
  key factory_warehouse as FactoryWarehouse,
      @EndUserText.label: 'Standort'
      @Semantics.text: true
      city as City
}

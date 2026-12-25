@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Preisstaffeln'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_CS03R_ART_PRICE
  as projection on ZCS03R_ART_PRICE
{
  key Itemid,
      @Consumption.valueHelpDefinition: [{
      entity: {
      name: 'ZCS03VH_CURRENCY',
      element: 'Currency'
      },
      useForValidation: true
      }]
  key Currency,
  key MinQuantity,
      @Semantics.amount.currencyCode: 'Currency'
      UnitPrice,
      /* Associations */
      _Article : redirected to parent ZC_CS03R_ARTICLE
}

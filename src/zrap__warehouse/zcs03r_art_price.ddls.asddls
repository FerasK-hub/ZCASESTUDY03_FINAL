@EndUserText.label: 'Preisstaffeln zum Artikel'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity ZCS03R_ART_PRICE
  as select from zcs03_price_scl
  
  association to parent ZCS03R_ARTICLE as _Article
    on $projection.Itemid = _Article.Itemid
{
  key itemid       as Itemid,
  key currency     as Currency,
  key min_quantity as MinQuantity,

      @Semantics.amount.currencyCode: 'Currency'
      unit_price   as UnitPrice,

      _Article
}

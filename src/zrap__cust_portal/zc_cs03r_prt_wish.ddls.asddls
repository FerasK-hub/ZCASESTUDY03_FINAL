@EndUserText.label: 'Meine Merkliste'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view entity ZC_CS03R_PRT_WISH
  
  as projection on ZCS03R_PRT_WISH
{
  key Customerid,
  key Itemid,
      Itemdescription,
      Quantity,

      @Semantics.imageUrl: true
      ImageUrl,

      _Customer : redirected to parent ZC_CS03R_PRT_CUSTOMER
}

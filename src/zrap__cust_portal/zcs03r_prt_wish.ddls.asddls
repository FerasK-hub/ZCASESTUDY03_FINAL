@EndUserText.label: 'Meine Merkliste Team 03'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCS03R_PRT_WISH
  as select from zcs03_prt_wish as Wish
    inner join zcs03_prt_ident as PortalUser
      on PortalUser.customerid = Wish.customerid
    inner join zcs03_portal_usr as Account
      on Account.customerid = Wish.customerid
    left outer join ZCS03VH_ARTICLE as Article
      on Article.Itemid = Wish.itemid
  association to parent ZCS03R_PRT_CUSTOMER as _Customer
    on $projection.Customerid = _Customer.Customerid
{
      @EndUserText.label: 'Kundennummer'
key cast( Wish.customerid as zcustomerid08 ) as Customerid,

      @EndUserText.label: 'Artikelnummer'
  key Wish.itemid as Itemid,

      @EndUserText.label: 'Artikelbezeichnung'
      Article.Itemdescription as Itemdescription,

      @EndUserText.label: 'Produktbild'
      @Semantics.imageUrl: true
      Article.ImageUrl as ImageUrl,

      @EndUserText.label: 'Wunschmenge (ST)'
      Wish.quantity as Quantity,

      _Customer
}
where PortalUser.sap_user = $session.user
  and Account.active = 'X'

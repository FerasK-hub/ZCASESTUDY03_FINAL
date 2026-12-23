@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Meine Bestellpositionen'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define view entity ZCS03R_PRT_ITEM
  as select from ZCS03R_ORDERITEMS as Item
    inner join zcs03_prt_ident as PortalUser
      on PortalUser.customerid = Item.Customerid
    inner join zcs03_portal_usr as Account
      on Account.customerid = PortalUser.customerid
    inner join ZCS03R_CUSTOMERS as Customer
      on Customer.Customerid = Item.Customerid
  association to parent ZCS03R_PRT_ORDER as _Order
    on  $projection.Customerid = _Order.Customerid
    and $projection.Orderid = _Order.Orderid
{
      @EndUserText.label: 'Kundennummer'
  key Item.Customerid as Customerid,
      @EndUserText.label: 'Bestellnummer'
  key Item.Orderid as Orderid,
      @EndUserText.label: 'Positionsnummer'
  key Item.Orderitem as Orderitem,

      @EndUserText.label: 'Artikelnummer'
      Item.Itemid as Itemid,
      @EndUserText.label: 'Artikelbezeichnung'
      Item.Itemdescription as Itemdescription,

      @EndUserText.label: 'Menge'
      @Semantics.quantity.unitOfMeasure: 'Unit'
      Item.Quantity as Quantity,
      @EndUserText.label: 'Mengeneinheit'
      Item.Unit as Unit,

      @EndUserText.label: 'Einzelpreis'
      @Semantics.amount.currencyCode: 'Currency'
      Item.Price as Price,

      @EndUserText.label: 'Positionsbetrag'
      @Semantics.amount.currencyCode: 'Currency'
      Item.ItemTotal as ItemTotal,
      @EndUserText.label: 'Währung'
      Item.Currency as Currency,

      @UI.hidden: true
      Customer.Postcode as Postcode,

      _Order
}
where PortalUser.sap_user = $session.user
  and Account.active = 'X'

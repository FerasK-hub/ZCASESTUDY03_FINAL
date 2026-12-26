@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Meine Bestellungen'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define view entity ZCS03R_PRT_ORDER
  as select from    ZCS03R_CUSTORDERS   as Orders
    inner join      zcs03_prt_ident     as PortalUser  on PortalUser.customerid = Orders.Customerid
    inner join      zcs03_portal_usr    as Account     on Account.customerid = PortalUser.customerid
    inner join      ZCS03R_CUSTOMERS    as Customer    on Customer.Customerid = Orders.Customerid
    left outer join ZCS03VH_ORDERSTATUS as OrderStatus on OrderStatus.Status = Orders.Status

  association to parent ZCS03R_PRT_CUSTOMER as _Customer on $projection.Customerid = _Customer.Customerid


  composition [0..*] of ZCS03R_PRT_ITEM     as _Items
{
      @EndUserText.label: 'Kundennummer'
  key Orders.Customerid      as Customerid,
      @EndUserText.label: 'Bestellnummer'
  key Orders.Orderid         as Orderid,

      @EndUserText.label: 'Bestelldatum'
      Orders.OrderDate       as OrderDate,
      @EndUserText.label: 'Bestellbetrag'
      @Semantics.amount.currencyCode: 'Currency'
      Orders.OrderTotal      as OrderTotal,

      @EndUserText.label: 'Währung'
      Orders.Currency        as Currency,
      @EndUserText.label: 'Bestellstatus'
      Orders.Status          as Status,

      @EndUserText.label: 'Bestellstatus'
      OrderStatus.StatusText as StatusText,

      @UI.hidden: true
      Customer.Postcode      as Postcode,

      _Customer,
      _Items
}
where
      PortalUser.sap_user = $session.user
  and Account.active      = 'X'

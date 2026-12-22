@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Kundenbestellungen'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define view entity ZCS03R_CUSTORDERS
  as select from zcs03_custorders

  association to parent ZCS03R_CUSTOMERS  as _Customer on $projection.Customerid = _Customer.Customerid
  
  association [0..1] to ZCS03VH_ORDERSTATUS as _OrderStatus on $projection.Status = _OrderStatus.Status

  composition [0..*] of ZCS03R_ORDERITEMS as _Items

{
  key customerid            as Customerid,
  key orderid               as Orderid,
      order_date            as OrderDate,
      @Semantics.amount.currencyCode: 'Currency'
      order_total           as OrderTotal,
      discount              as Discount,
      info                  as Info,
      status                as Status,
      currency              as Currency,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      _Customer,
      _Items,
      _OrderStatus

}

@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Kundenbestellungen'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CS03R_CUSTORDERS
  as projection on ZCS03R_CUSTORDERS

  association [1..1] to ZCS03R_CUSTORDERS as _BaseEntity on  $projection.Customerid = _BaseEntity.Customerid
                                                         and $projection.Orderid    = _BaseEntity.Orderid
{
      @EndUserText: {
        label: 'Kunde',
        quickInfo: 'Datenelement Kunde'
      }
  key Customerid,
      @EndUserText: {
        label: 'Order',
        quickInfo: 'Order'
      }
  key Orderid,
      @EndUserText: {
        label: 'order date',
        quickInfo: 'order date'
      }
      OrderDate,
      @EndUserText: {
        label: 'total order',
        quickInfo: 'Order total'
      }
      @Semantics: {
        amount.currencyCode: 'Currency'
      }
      OrderTotal,
      @EndUserText: {
        label: 'DISCOUNT',
        quickInfo: 'Discount'
      }
      Discount,
      @EndUserText: {
        label: 'Information',
        quickInfo: 'information'
      }
      Info,
      @EndUserText: {
        label: 'order status',
        quickInfo: 'order status'
      }
      @Consumption.valueHelpDefinition: [{
      entity: {
        name: 'ZCS03VH_ORDERSTATUS',
        element: 'Status'
      },
      useForValidation: true
      }]
      @ObjectModel.text.element: ['StatusText']
      @UI.textArrangement: #TEXT_ONLY
      Status,
      @EndUserText.label: 'Statusbezeichnung'
      @Semantics.text: true
      _OrderStatus.StatusText as StatusText,
      @EndUserText: {
        label: 'CURRENCY',
        quickInfo: 'CURRENCY'
      }
      Currency,
      @EndUserText: {
        label: 'Angelegt von',
        quickInfo: 'Angelegt von Benutzer'
      }
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @EndUserText: {
        label: 'Angelegt am',
        quickInfo: 'Anlegedatum/-uhrzeit'
      }
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @EndUserText: {
        label: 'Geändert von (lokal)',
        quickInfo: 'Letzte Änderung der lokalen Instanz durch Benutzer'
      }
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      LocalLastChangedBy,
      @EndUserText: {
        label: 'Geändert am (lokal)',
        quickInfo: 'Datum und Uhrzeit der letzten Änderung der lokalen Instanz'
      }
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      @EndUserText: {
        label: 'Geändert am',
        quickInfo: 'Datum und Uhrzeit der letzten Änderung'
      }
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,
      _Customer : redirected to parent ZC_CS03R_CUSTOMERS,
      _Items    : redirected to composition child ZC_CS03R_ORDERITEMS,
      _BaseEntity,
      _OrderStatus

}

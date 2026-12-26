@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Meine Kundendaten'
}
@ObjectModel: {
  supportedCapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS03R_PRT_CUSTOMER
  provider contract transactional_query
  as projection on ZCS03R_PRT_CUSTOMER

  association [1..1] to ZCS03R_PRT_CUSTOMER as _BaseEntity on $projection.Customerid = _BaseEntity.Customerid

  association [0..*] to ZCS03I_PRT_INVOICE  as _Invoices   on $projection.Customerid = _Invoices.Customerid

{
          @EndUserText: {
            label: 'Kundennummer',
            quickInfo: 'Datenelement Kunde'
          }
  key     Customerid,
          @EndUserText: {
            label: 'Firmenname',
            quickInfo: 'COMPANY'
          }
          Company,
          @EndUserText: {
            label: 'Anrede',
            quickInfo: 'SALUTATION'
          }
          Salutation,
          @EndUserText: {
            label: 'Vorname',
            quickInfo: 'First Name'
          }
          FirstName,
          @EndUserText: {
            label: 'Nachname',
            quickInfo: 'LAST_NAME'
          }
          LastName,
          @EndUserText: {
            label: 'Straße und Hausnummer',
            quickInfo: 'STREET'
          }
          Street,
          @EndUserText: {
            label: 'Postleitzahl',
            quickInfo: 'Flight Reference Scenario: Postal Code'
          }
          Postcode,
          @EndUserText: {
            label: 'Ort',
            quickInfo: 'CITY'
          }
          City,
          @EndUserText: {
            label: 'Land'
          }
          Country,
          @EndUserText: {
            label: 'Telefon',
            quickInfo: 'PHONE Number'
          }
          Phone,
          @EndUserText: {
            label: 'E-Mail-Adresse',
            quickInfo: 'EMAIL Adress'
          }
          Email,
          @EndUserText: {
            label: 'Sprache',
            quickInfo: 'LANGUAGE'
          }
          Language,
          @EndUserText: {
            label: 'Währung',
            quickInfo: 'CURRENCY'
          }
          Currency,

          PortalLogoutText,
          PortalLogoutUrl,

          LocalLastChangedAt,

          PortalWishlistCount,
          PortalWishlistCriticality,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_PRT_HEADER'
  virtual PortalOrderCount          : abap.int4,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_PRT_HEADER'
  virtual PortalOpenInvoiceCount    : abap.int4,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_PRT_HEADER'
  virtual PortalOverdueInvoiceCount : abap.int4,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_PRT_HEADER'
  virtual PortalOpenCriticality     : abap.int1,

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS03_PRT_HEADER'
  virtual PortalOverdueCriticality  : abap.int1,


          _Orders   : redirected to composition child ZC_CS03R_PRT_ORDER,
          _Wishlist : redirected to composition child ZC_CS03R_PRT_WISH,
          _BaseEntity,
          _Invoices
}

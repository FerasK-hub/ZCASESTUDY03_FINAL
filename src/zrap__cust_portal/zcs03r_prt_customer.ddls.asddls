@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Meine Kundendaten'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [#UI_PROVIDER_PROJECTION_SOURCE]
define root view entity ZCS03R_PRT_CUSTOMER
  as select from ZCS03R_CUSTOMERS as Customer
    inner join zcs03_prt_ident as PortalUser
      on PortalUser.customerid = Customer.Customerid
    inner join zcs03_portal_usr as Account
      on Account.customerid = PortalUser.customerid
  composition [0..*] of ZCS03R_PRT_ORDER as _Orders
{
      @EndUserText.label: 'Kundennummer'
  key Customer.Customerid as Customerid,

      @EndUserText.label: 'Firmenname'
      Customer.Company as Company,

      @EndUserText.label: 'Anrede'
      Customer.Salutation as Salutation,
      @EndUserText.label: 'Vorname'
      Customer.FirstName as FirstName,
      @EndUserText.label: 'Nachname'
      Customer.LastName as LastName,

      @EndUserText.label: 'Straße und Hausnummer'
      Customer.Street as Street,
      @EndUserText.label: 'Postleitzahl'
      Customer.Postcode as Postcode,
      @EndUserText.label: 'Ort'
      Customer.City as City,
      @EndUserText.label: 'Land'
      Customer.Country as Country,

      @EndUserText.label: 'Telefon'
      Customer.Phone as Phone,
      @EndUserText.label: 'E-Mail-Adresse'
      Customer.Email as Email,
      @EndUserText.label: 'Sprache'
      Customer.Language as Language,
      @EndUserText.label: 'Währung'
      Customer.Currency as Currency,

      _Orders
}
where PortalUser.sap_user = $session.user
  and Account.active = 'X'

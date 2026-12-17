@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Kunden mit Kontakten und Bestellungen'
}
@Objectmodel: {
  Supportedcapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS03R_CUSTOMERS
  provider contract TRANSACTIONAL_QUERY
  as projection on ZCS03R_CUSTOMERS
  association [1..1] to ZCS03R_CUSTOMERS as _BaseEntity on $projection.CUSTOMERID = _BaseEntity.CUSTOMERID
{
  @Endusertext: {
    Label: 'Kunde', 
    Quickinfo: 'Datenelement Kunde'
  }
  key Customerid,
  @Endusertext: {
    Label: 'SALUTATION', 
    Quickinfo: 'SALUTATION'
  }
  Salutation,
  @Endusertext: {
    Label: 'Last Name', 
    Quickinfo: 'LAST_NAME'
  }
  LastName,
  @Endusertext: {
    Label: 'FIRST NAME', 
    Quickinfo: 'First Name'
  }
  FirstName,
  @Endusertext: {
    Label: 'COMPANY', 
    Quickinfo: 'COMPANY'
  }
  Company,
  @Endusertext: {
    Label: 'STREET', 
    Quickinfo: 'STREET'
  }
  Street,
  @Endusertext: {
    Label: 'CITY', 
    Quickinfo: 'CITY'
  }
  City,
  Country,
  @Endusertext: {
    Label: 'Postal Code', 
    Quickinfo: 'Flight Reference Scenario: Postal Code'
  }
  Postcode,
  @Endusertext: {
    Label: '', 
    Quickinfo: 'ACC_LOCK'
  }
  AccLock,
  @Endusertext: {
    Label: 'LAST_DATE', 
    Quickinfo: 'LAST_DATE'
  }
  LastDate,
  @Endusertext: {
    Label: 'SALES_VOLUME', 
    Quickinfo: 'SALES_VOLUME'
  }
  @Semantics: {
    Amount.Currencycode: 'Currency'
  }
  SalesVolume,
  @Endusertext: {
    Label: 'Total sale target', 
    Quickinfo: 'Total sale target'
  }
  @Semantics: {
    Amount.Currencycode: 'CurrencyTarget'
  }
  SalesVolumeTarget,
  @Endusertext: {
    Label: 'CHANGE_RATE_DATE', 
    Quickinfo: 'CHANGE_RATE_DATE'
  }
  ChangeRateDate,
  @Endusertext: {
    Label: 'FAX', 
    Quickinfo: 'FAX'
  }
  Fax,
  @Endusertext: {
    Label: 'PHONE Number', 
    Quickinfo: 'PHONE Number'
  }
  Phone,
  @Endusertext: {
    Label: 'EMAIL Adress', 
    Quickinfo: 'EMAIL Adress'
  }
  Email,
  @Endusertext: {
    Label: 'URL Adresse', 
    Quickinfo: 'URL Adresse'
  }
  Url,
  @Endusertext: {
    Label: 'CURRENCY', 
    Quickinfo: 'CURRENCY'
  }
  Currency,
  @Endusertext: {
    Label: 'CURRENCY_TARGET', 
    Quickinfo: 'CURRENCY_TARGET'
  }
  CurrencyTarget,
  @Endusertext: {
    Label: 'LANGUAGE', 
    Quickinfo: 'LANGUAGE'
  }
  Language,
  @Endusertext: {
    Label: 'Weblogin for Cust', 
    Quickinfo: 'Weblogin for Customer'
  }
  Weblogin,
  @Endusertext: {
    Label: 'Webpassword', 
    Quickinfo: 'Webpassword'
  }
  Webpw,
  @Endusertext: {
    Label: 'all information', 
    Quickinfo: 'All Information'
  }
  Memo,
  @Endusertext: {
    Label: 'Angelegt von', 
    Quickinfo: 'Angelegt von Benutzer'
  }
  @Semantics: {
    User.Createdby: true
  }
  CreatedBy,
  @Endusertext: {
    Label: 'Angelegt am', 
    Quickinfo: 'Anlegedatum/-uhrzeit'
  }
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  CreatedAt,
  @Endusertext: {
    Label: 'Geändert von (lokal)', 
    Quickinfo: 'Letzte Änderung der lokalen Instanz durch Benutzer'
  }
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  LocalLastChangedBy,
  @Endusertext: {
    Label: 'Geändert am (lokal)', 
    Quickinfo: 'Datum und Uhrzeit der letzten Änderung der lokalen Instanz'
  }
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LocalLastChangedAt,
  @Endusertext: {
    Label: 'Geändert am', 
    Quickinfo: 'Datum und Uhrzeit der letzten Änderung'
  }
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LastChangedAt,
  _Contacts : redirected to composition child ZC_CS03R_CONTACTS,
  _Orders : redirected to composition child ZC_CS03R_CUSTORDERS,
  _BaseEntity
}

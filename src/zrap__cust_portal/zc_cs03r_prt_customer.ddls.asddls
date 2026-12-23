@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Meine Kundendaten'
}
@Objectmodel: {
  Supportedcapabilities: [ #UI_PROVIDER_PROJECTION_SOURCE ]
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS03R_PRT_CUSTOMER
  provider contract TRANSACTIONAL_QUERY
  as projection on ZCS03R_PRT_CUSTOMER
  association [1..1] to ZCS03R_PRT_CUSTOMER as _BaseEntity on $projection.CUSTOMERID = _BaseEntity.CUSTOMERID
{
  @Endusertext: {
    Label: 'Kundennummer', 
    Quickinfo: 'Datenelement Kunde'
  }
  key Customerid,
  @Endusertext: {
    Label: 'Firmenname', 
    Quickinfo: 'COMPANY'
  }
  Company,
  @Endusertext: {
    Label: 'Anrede', 
    Quickinfo: 'SALUTATION'
  }
  Salutation,
  @Endusertext: {
    Label: 'Vorname', 
    Quickinfo: 'First Name'
  }
  FirstName,
  @Endusertext: {
    Label: 'Nachname', 
    Quickinfo: 'LAST_NAME'
  }
  LastName,
  @Endusertext: {
    Label: 'Straße und Hausnummer', 
    Quickinfo: 'STREET'
  }
  Street,
  @Endusertext: {
    Label: 'Postleitzahl', 
    Quickinfo: 'Flight Reference Scenario: Postal Code'
  }
  Postcode,
  @Endusertext: {
    Label: 'Ort', 
    Quickinfo: 'CITY'
  }
  City,
  @Endusertext: {
    Label: 'Land'
  }
  Country,
  @Endusertext: {
    Label: 'Telefon', 
    Quickinfo: 'PHONE Number'
  }
  Phone,
  @Endusertext: {
    Label: 'E-Mail-Adresse', 
    Quickinfo: 'EMAIL Adress'
  }
  Email,
  @Endusertext: {
    Label: 'Sprache', 
    Quickinfo: 'LANGUAGE'
  }
  Language,
  @Endusertext: {
    Label: 'Währung', 
    Quickinfo: 'CURRENCY'
  }
  Currency,
  _Orders : redirected to composition child ZC_CS03R_PRT_ORDER,
  _BaseEntity
}

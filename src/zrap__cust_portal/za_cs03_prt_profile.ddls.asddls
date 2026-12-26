@EndUserText.label: 'Meine Kundendaten'
define abstract entity ZA_CS03_PRT_PROFILE
{
  @EndUserText.label: 'Firmenname'
  Company    : abap.char(120);
  @EndUserText.label: 'Anrede'
  Salutation : abap.char(20);
  @EndUserText.label: 'Vorname'
  FirstName  : abap.char(80);
  @EndUserText.label: 'Nachname'
  LastName   : abap.char(80);
  @EndUserText.label: 'Straße und Hausnummer'
  Street     : abap.char(120);
  @EndUserText.label: 'Postleitzahl'
  Postcode   : abap.char(20);
  @EndUserText.label: 'Ort'
  City       : abap.char(80);
  @EndUserText.label: 'Land'
  Country    : abap.char(3);
  @EndUserText.label: 'Telefon'
  Phone      : abap.char(60);
  @EndUserText.label: 'E-Mail-Adresse'
  Email      : abap.char(254);
  @EndUserText.label: 'Sprache'
  Language   : abap.lang;
  @EndUserText.label: 'Währung'
  Currency   : abap.cuky;
}

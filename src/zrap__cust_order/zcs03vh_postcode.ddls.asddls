@EndUserText.label: 'Postleitzahlen und Orte (OpenPLZ)'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_CS03_POSTCODE_QUERY'
@Search.searchable: true
define custom entity ZCS03VH_POSTCODE
{
  @EndUserText.label: 'Postleitzahl'
  @Search.defaultSearchElement: true
  key Postcode : abap.char(8);

  @EndUserText.label: 'Land'
  key Country : abap.char(3);

  @EndUserText.label: 'Ort'
  key City : abap.char(30);
}

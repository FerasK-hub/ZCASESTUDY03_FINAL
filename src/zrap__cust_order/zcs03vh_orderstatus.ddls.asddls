@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bestellstatus-Auswahl'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZCS03VH_ORDERSTATUS
  as select from zcs03_ordstatus
{
  @EndUserText.label: 'Bestellstatus'
  @ObjectModel.text.element: ['StatusText']
  @UI.textArrangement: #TEXT_ONLY
  key status as Status,

  @EndUserText.label: 'Bezeichnung'
  @Semantics.text: true
  status_text as StatusText
}

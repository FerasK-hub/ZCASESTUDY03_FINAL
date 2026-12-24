@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dokumentenart-Auswahl'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZCS03VH_DOCTYPE
  as select from zcs03_doc_type
{
  @EndUserText.label: 'Dokumentenart'
  key document_type as DocumentType
}

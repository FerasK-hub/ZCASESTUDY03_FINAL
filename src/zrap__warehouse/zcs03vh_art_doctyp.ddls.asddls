@EndUserText.label: 'Dokumentarten für Artikel'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZCS03VH_ART_DOCTYP
  as select from zcs03_art_doctyp
{
  @EndUserText.label: 'Dokumentart'
  key document_type as DocumentType
}

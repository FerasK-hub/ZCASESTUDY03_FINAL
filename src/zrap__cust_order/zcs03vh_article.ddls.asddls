@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikelauswahl'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
@Search.searchable: true
define view entity ZCS03VH_ARTICLE
  as select from zcs03_article
{
      @EndUserText.label: 'Leistungsnummer'
      @ObjectModel.text.element: ['Itemdescription']
      @UI.textArrangement: #TEXT_LAST
      @Search.defaultSearchElement: true
  key itemid          as Itemid,

      @EndUserText.label: 'Leistungsbezeichnung'
      @Semantics.text: true
      @Search.defaultSearchElement: true
      itemdescription as Itemdescription
}

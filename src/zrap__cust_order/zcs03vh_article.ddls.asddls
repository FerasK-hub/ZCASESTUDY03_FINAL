@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Artikelauswahl'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
define view entity ZCS03VH_ARTICLE
  as select from zcs03_article
{
      @EndUserText.label: 'Leistungsnummer'
      @ObjectModel.text.element: ['Itemdescription']
      @UI.textArrangement: #TEXT_LAST
      @UI.lineItem: [ { position: 20 } ]
      @Search.defaultSearchElement: true
  key itemid          as Itemid,

      @EndUserText.label: 'Leistungsbezeichnung'
      @Semantics.text: true
      @Search.defaultSearchElement: true
      @UI.lineItem: [ { position: 30 } ]
      itemdescription as Itemdescription,

      @EndUserText.label: 'Produktbild'
      @Semantics.imageUrl: true
      @UI.lineItem: [ { position: 10 } ]
      image_url       as ImageUrl
}

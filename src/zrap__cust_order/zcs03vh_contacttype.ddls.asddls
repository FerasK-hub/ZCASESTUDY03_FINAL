@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Kontaktart-Auswahl Team 03'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZCS03VH_CONTACTTYPE
  as select from zcs03_cont_type
{
      @EndUserText.label: 'Kontaktart'
      @ObjectModel.text.element: [ 'ContactTypeText' ]
      @UI.textArrangement: #TEXT_ONLY
  key contact_type as ContactType,

      @EndUserText.label: 'Bezeichnung'
      @Semantics.text: true
      contact_type_text as ContactTypeText
}
